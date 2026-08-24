#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
DESKTOP="$ROOT/desktop"
INSTALL_USER=$(id -un)
INSTALL_GROUP=$(id -gn)
INSTALL_HOME=$HOME
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

# Read the unprivileged CachyDrop configuration, then copy only the validated
# regulatory code into a root-owned plain-text file. The privileged helper
# never sources user-writable shell configuration.
REG_OVERRIDE=${REG-}
USER_CONFIG="${XDG_CONFIG_HOME:-$INSTALL_HOME/.config}/cachydrop/config"
if [ -r "$USER_CONFIG" ]; then
  # shellcheck disable=SC1090
  . "$USER_CONFIG"
fi
if [ -n "$REG_OVERRIDE" ]; then REG=$REG_OVERRIDE; fi
REG=${REG:-00}
REG=${REG^^}
[[ "$REG" == 00 || "$REG" =~ ^[A-Z]{2}$ ]] || {
  echo "Invalid REG '$REG'; use 00 or an ISO 3166-1 alpha-2 country code" >&2
  exit 1
}
printf '%s\n' "$REG" > "$tmpdir/cachydrop-regdomain"

for required in "$ROOT/owl/build/daemon/owl" "$ROOT/.venv-opendrop/bin/opendrop"; do
  [ -x "$required" ] || { echo "Missing $required; run cachydrop setup first" >&2; exit 1; }
done
for required in notify-send dolphin; do
  command -v "$required" >/dev/null || { echo "Missing $required; run cachydrop setup first" >&2; exit 1; }
done

sed -e "s|@USER@|$INSTALL_USER|g" \
    -e "s|@GROUP@|$INSTALL_GROUP|g" \
    -e "s|@HOME@|$INSTALL_HOME|g" \
    -e "s|@PROJECT@|$ROOT|g" \
    "$DESKTOP/cachydrop-receive@.service.in" > "$tmpdir/cachydrop-receive@.service"
printf '%s ALL=(root) NOPASSWD: /usr/local/libexec/cachydrop/radio\n' "$INSTALL_USER" \
  > "$tmpdir/cachydrop-sudoers"
chmod 0440 "$tmpdir/cachydrop-sudoers"
sudo visudo -cf "$tmpdir/cachydrop-sudoers"

sudo install -d -o root -g root -m 0755 /usr/local/libexec/cachydrop
sudo install -d -o root -g root -m 0755 /etc/cachydrop
sudo install -o root -g root -m 0755 "$DESKTOP/cachydrop-radio" /usr/local/libexec/cachydrop/radio
sudo install -o root -g root -m 0755 "$DESKTOP/cachydrop-session" /usr/local/libexec/cachydrop/session
sudo install -o root -g root -m 0755 "$DESKTOP/cachydrop-notify" /usr/local/libexec/cachydrop/notify
sudo install -o root -g root -m 0755 "$ROOT/owl/build/daemon/owl" /usr/local/libexec/cachydrop/owl
sudo install -o root -g root -m 0755 "$DESKTOP/cachydrop-control" /usr/local/bin/cachydrop-control
sudo install -o root -g root -m 0644 "$tmpdir/cachydrop-receive@.service" /etc/systemd/system/cachydrop-receive@.service
sudo install -o root -g root -m 0644 "$DESKTOP/90-cachydrop.rules" /etc/udev/rules.d/90-cachydrop.rules
sudo install -o root -g root -m 0644 "$DESKTOP/49-cachydrop-polkit.rules" /etc/polkit-1/rules.d/49-cachydrop.rules
sudo install -o root -g root -m 0440 "$tmpdir/cachydrop-sudoers" /etc/sudoers.d/cachydrop
sudo install -o root -g root -m 0644 "$tmpdir/cachydrop-regdomain" /etc/cachydrop/regdomain
sudo systemctl daemon-reload
sudo udevadm control --reload-rules

mkdir -p "$INSTALL_HOME/.local/bin"
ln -sfn "$ROOT/bin/cachydrop" "$INSTALL_HOME/.local/bin/cachydrop"
if kpackagetool6 --type Plasma/Applet --show org.cachydrop.airdrop >/dev/null 2>&1; then
  kpackagetool6 --type Plasma/Applet --upgrade "$DESKTOP/plasmoid"
else
  kpackagetool6 --type Plasma/Applet --install "$DESKTOP/plasmoid"
fi
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
  "$(<"$DESKTOP/add-widget.js")" >/dev/null

iface=$(/usr/local/bin/cachydrop-control status | python -c 'import json,sys; print(json.load(sys.stdin).get("interface") or "")')
if [ -n "$iface" ]; then systemctl start --no-block "cachydrop-receive@$iface.service"; fi

echo "CachyDrop Plasma integration installed (regulatory domain: $REG)."
