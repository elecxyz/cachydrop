# CachyDrop

CachyDrop is an experimental AirDrop receiver for CachyOS and KDE Plasma. It
uses a dedicated MT7601U USB Wi-Fi adapter for Apple Wireless Direct Link
(AWDL), leaving the computer's normal network connection alone.

> **A fair warning:** This started as an experimental learning project. It
> works, but honestly, it fricken barely works. Expect rough edges,
> slow transfers, and breakage on hardware or software combinations that have
> not been tested. If you want to try this, I suggest using an install you don't
> care about. Using Codex or Claude to parse this repo and help with setup will
> save you buckets of time. Use it at your own risk.

When the supported USB adapter is connected, CachyDrop appears in the Plasma
panel and starts a ten-minute receive window. Removing the adapter stops the
receiver and removes the panel item. Completed files are saved to `~/Downloads`
and produce a KDE notification with a **Show in Folder** action.

## Status

- Receiving from an iPhone in **Everyone for 10 Minutes** mode works.
- iOS 26 photo transfers using `application/x-dvzip` are supported.
- The receiver has been tested with the MT7601U USB ID `148f:7601` and Linux's
  in-tree `mt7601u` driver.
- The adapter is dedicated to AWDL while CachyDrop is active. It is not used for
  the computer's normal internet connection.
- Contacts-only AirDrop is not supported because it requires Apple-issued
  identity material.
- Throughput is limited by the small single-band adapter and AWDL channel
  availability; compatibility is currently prioritised over speed.

This is an independent compatibility project. It is not affiliated with or
endorsed by Apple.

## Requirements

- CachyOS or a compatible Arch Linux system
- KDE Plasma 6
- An MT7601U USB Wi-Fi adapter with USB ID `148f:7601`
- An iPhone configured for **AirDrop → Everyone for 10 Minutes**
- Internet access during the initial build

The setup script installs the required CachyOS packages, builds the bundled OWL
submodule, creates a Python virtual environment, installs OpenDrop 0.13.0, and
applies the compatibility patches in `patches/`.

## Install

Clone with submodules, then run the two installers:

```sh
git clone --recurse-submodules YOUR_REPOSITORY_URL cachydrop
cd cachydrop
./scripts/setup.sh
./scripts/install-desktop.sh
```

The installation step needs administrator authorization. Routine use does not
ask for a password: the installed sudo rule permits only the root-owned,
closed-command radio helper.

If the repository was cloned without submodules:

```sh
git submodule update --init --recursive
```

### Wireless regulatory domain

Before installing the Plasma integration, set `REG` in
`~/.config/cachydrop/config` to the ISO 3166-1 alpha-2 code for the country where
the radio is being used, then run `./scripts/install-desktop.sh`. The default
`REG="00"` selects Linux's conservative world regulatory domain; `00` is not a
country code.

The installer validates the value and copies only that two-character code to
the root-owned `/etc/cachydrop/regdomain` file. The privileged radio helper
reads that file, so it does not source user-writable configuration. After
changing `REG`, rerun `./scripts/install-desktop.sh` to apply it.

The taskbar receiver is fixed to universally available 2.4 GHz channel 6 and
will normally work under `00`. The legacy experimental command-line tools also
use 5 GHz AWDL channels such as 36 and 149; transmission on those channels may
be restricted under the world domain. Always use the correct country code and
obey local radio regulations.

## Receive a file

1. Connect the supported USB Wi-Fi adapter.
2. On the iPhone, enable **AirDrop → Everyone for 10 Minutes**.
3. Open the iPhone share sheet.
4. Select **CachyDrop**.

The panel entry shows the receiver state and remaining time. Clicking it starts
or stops a ten-minute receive window. A successful transfer is written to
`~/Downloads`; incomplete uploads do not produce a completion notification.

The command-line controller exposes the same operations:

```sh
cachydrop start
cachydrop stop
cachydrop toggle
cachydrop status --json
```

The broader experimental CLI also retains `receive`, `find`, and `send`
commands. Those paths support additional hardware experiments and are less
integrated than the Plasma receiver.

## How it works

CachyDrop combines:

- OWL for the AWDL link layer
- a patched OpenDrop receiver for modern iOS protocol behaviour
- two monitor interfaces and an `awdl0` virtual interface on channel 6
- a systemd service bound to the USB network device
- udev hotplug handling
- a Plasma panel applet
- a narrowly scoped root helper for radio configuration

The OpenDrop receiver runs as the desktop user. Only radio preparation and
restoration run through the root-owned helper. The helper validates the network
interface, kernel driver, USB vendor/product IDs, and interface type before
making changes.

The Bonjour service uses the dedicated `cachydrop.local` hostname and stores a
stable receiver identifier in `~/.opendrop/service_id`. This prevents stale
AirDrop identities from accumulating on iOS after restarts. Orderly shutdowns
also withdraw the Bonjour record before releasing the adapter.

## Runtime files and privacy

Runtime state is intentionally outside the repository:

- received files: `~/Downloads`
- current state: `/run/cachydrop/state.json`
- receiver logs: `~/.local/state/cachydrop/runs/`
- OpenDrop keys and stable service ID: `~/.opendrop/`
- local configuration: `~/.config/cachydrop/config`

These locations can contain filenames, device-generated identifiers, packet
metadata, or cryptographic keys. They are excluded from source control and
should not be published with bug reports without review.

No Wi-Fi passwords, account credentials, received files, packet captures,
generated keys, machine hostnames, local usernames, or local network details
belong in this repository.

## Updating or rebuilding

Normal system updates do not overwrite files installed under `/usr/local` or
the CachyDrop configuration in `/etc`. If a Python, Plasma, kernel, or dependency
update breaks compatibility, rebuild and reinstall from the source tree:

```sh
./scripts/setup.sh
./scripts/install-desktop.sh
```

`setup.sh` recreates the OpenDrop virtual environment and reapplies every patch,
including the persistent receiver identity and clean-shutdown fixes.

## Repository layout

```text
bin/          command-line entry point
desktop/      Plasma applet, service, udev, Polkit, and radio helpers
patches/      OpenDrop compatibility patches and technical descriptions
scripts/      build and installation scripts
tools/        diagnostics plus the received-file tidy helper
owl/          AWDL implementation included as a Git submodule
daemon/       legacy experimental always-on receiver path
waybar/       legacy status integration
```

The old session-by-session research journals are deliberately not included in
the public source tree because they contained machine- and device-specific
capture data. Reusable protocol fixes are documented with the patches instead.

## Credits and licence

CachyDrop began with GPL-3.0 experimental work from
[airdrop-mt7921](https://github.com/jedbillyb/airdrop-mt7921) by Jed Blenkhorn
and builds on the [OWL](https://github.com/seemoo-lab/owl) and
[OpenDrop](https://github.com/seemoo-lab/opendrop) projects. Their copyrights
and licences remain with their respective authors.

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for detailed provenance,
modification notices, dependency attribution, and packaging guidance. The
repository-level GPL-3.0 terms are in `LICENSE`; the OWL submodule and installed
Python distributions retain their own licence files.

The public root history is intentionally squashed to a single CachyDrop release
commit. Upstream projects remain credited through their dependency links and
licence notices. CachyDrop-specific integration and documentation are provided
under the repository's GPL-3.0 licence.
