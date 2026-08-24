# Third-party notices

This file records the provenance of code that CachyDrop adapts, patches, or
includes by reference. Project names and public repository links are included
for attribution; private contact details are deliberately omitted.

## CachyDrop

New CachyDrop-specific desktop integration and documentation were authored in
2026 by **elecxyz**. They are distributed under the GNU General Public License
version 3; see `LICENSE`.

That statement applies only to the new CachyDrop work. It does not replace or
claim ownership of the projects and adapted code listed below.

## airdrop-mt7921

- Project: [airdrop-mt7921](https://github.com/jedbillyb/airdrop-mt7921)
- Author: Jed Blenkhorn (`jedbillyb`)
- Licence: GNU General Public License version 3
- Use here: starting point for the experimental command-line scripts, daemon,
  diagnostic tools, and part of the OpenDrop compatibility work

CachyDrop substantially changes and extends that work for a dedicated MT7601U
USB adapter and KDE Plasma. The public Git history is squashed for privacy, but
the original project's authorship, licence, and public source location remain
credited here.

## OWL

- Included fork: [jedbillyb/owl](https://github.com/jedbillyb/owl)
- Upstream project: [seemoo-lab/owl](https://github.com/seemoo-lab/owl)
- Principal upstream credit: the Open Wireless Link Project and Milan Stute
- Downstream fork changes: Jed Blenkhorn
- Licence: GNU General Public License version 3; many source headers permit
  version 3 or any later version
- Use here: AWDL link-layer implementation, included as the `owl/` Git
  submodule at a pinned commit

The OWL checkout retains its own copyright headers and `COPYING` file. It also
retains notices for code contained within OWL, including GoogleTest's BSD
3-Clause licence, the radiotap library's ISC-style licence, and the MIT notice
in `src/log.c`. Those files are authoritative for the contents of the
submodule.

## OpenDrop

- Project: [seemoo-lab/opendrop](https://github.com/seemoo-lab/opendrop)
- Authors credited upstream: Milan Stute and Alexander Heinrich
- Licence: GNU General Public License version 3
- Version patched by CachyDrop: OpenDrop 0.13.0
- Use here: AirDrop discovery, HTTPS protocol, archive handling, and transfers

The files under `patches/opendrop-*.patch` are modifications to GPL-covered
OpenDrop source. They are distributed under GPL-3.0 consistently with OpenDrop
and the repository-level `LICENSE`. CachyDrop's setup script downloads the
unmodified OpenDrop 0.13.0 package, applies these patches locally, and preserves
OpenDrop's licence inside the generated virtual environment.

## Installed dependencies

OpenDrop declares Pillow, fleep, ifaddr, libarchive-c, requests,
requests-toolbelt, and python-zeroconf as Python dependencies. They are fetched
by `pip`; their source is not stored in this repository. In particular:

- [python-zeroconf](https://github.com/python-zeroconf/python-zeroconf) is
  LGPL-2.1-or-later.
- [python-libarchive-c](https://github.com/Changaco/python-libarchive-c) is
  dedicated under CC0-1.0 and dynamically accesses the separately installed
  libarchive library.

System packages such as KDE Plasma, BlueZ, NetworkManager, systemd, libarchive,
libev, libnl, libpcap, and tcpdump are also installed separately and are not
redistributed in this source tree.

If CachyDrop is later distributed as a binary, system image, package containing
the Python virtual environment, or other self-contained bundle, the distributor
must audit that exact bundle and reproduce all licence and notice files required
by the included dependency versions. This source-level notice is not a
substitute for a binary-distribution licence audit.

## Trademarks and independence

Apple, AirDrop, iPhone, iOS, and macOS are trademarks of Apple Inc. CachyDrop is
an independent compatibility project and is not affiliated with, sponsored by,
or endorsed by Apple or any of the upstream projects listed above.
