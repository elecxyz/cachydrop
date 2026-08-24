#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

packages=(base-devel cmake dolphin git iw libev libnl libnotify libpcap python python-pip tcpdump bluez bluez-utils)
missing=()
for package in "${packages[@]}"; do
  pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package")
done
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Installing CachyOS dependencies: ${missing[*]}"
  sudo pacman -S --needed "${missing[@]}"
fi

git submodule update --init --recursive
cmake -S owl -B owl/build \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build owl/build --target owl -j"$(nproc)"

python -m venv --clear .venv-opendrop
.venv-opendrop/bin/pip install 'opendrop==0.13.0' 'setuptools<81'
site=$(.venv-opendrop/bin/python -c 'import site; print(site.getsitepackages()[0])')
for name in \
  ios26-airdrop recv-window py314-send mdns-repeat find-report \
  tls-keylog upload-arms ask-confirm mdns-reannounce chunk-reader \
  received-hook stable-receiver
do
  git apply --check --unsafe-paths --directory="$site" "patches/opendrop-$name.patch"
  git apply --unsafe-paths --directory="$site" "patches/opendrop-$name.patch"
done

.venv-opendrop/bin/python -m compileall -q "$site/opendrop"
.venv-opendrop/bin/opendrop --help >/dev/null

mkdir -p "$HOME/.local/bin" "${XDG_CONFIG_HOME:-$HOME/.config}/cachydrop"
ln -sfn "$ROOT/bin/cachydrop" "$HOME/.local/bin/cachydrop"

config="${XDG_CONFIG_HOME:-$HOME/.config}/cachydrop/config"
if [ ! -e "$config" ]; then
  printf '%s\n' \
    'AIRDROP_NAME="CachyDrop"' \
    'REG="00"' \
    'RECV_TIME="${RECV_TIME:-900}"' \
    > "$config"
fi

echo
echo "CachyDrop is built. Run: $HOME/.local/bin/cachydrop doctor"
