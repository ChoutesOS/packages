<p align="center">
  <img src="https://raw.githubusercontent.com/Choutes-Project/.github/main/assets/banner.png" alt="Choutes Project" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com"><b>Website</b></a> &nbsp;&middot;&nbsp;
  <a href="https://discord.gg/nYdsKv7Fra"><b>Discord</b></a> &nbsp;&middot;&nbsp;
  <a href="https://sociabuzz.com/choutesproject/tribe"><b>Donate</b></a>
</p>

# choutes-pkgs

Package sources and tooling for the signed Choutes Project pacman repository.

## Status

Choutes Project systems use the published repository automatically: the `[choutes]` entry in `pacman.conf` reads its mirror list from `choutes-release`. It is meant for Choutes Project only and should not be added to other Arch-based systems.

## Repository layout

| Path | Contents |
| --- | --- |
| `packages/` | One directory per package, each with a `PKGBUILD` |
| `scripts/release.sh` | Builds, signs, and optionally publishes the repository |
| `notes.json` | What changed in the Choutes Project packages, shown by the Choutes Project Store |

## Packages

| Package | Description |
| --- | --- |
| `choutes-keyring` | Choutes Project package signing keys for pacman |
| `choutes-release` | Choutes Project identity (`os-release`), repository mirror list, and the hook that applies the identity |
| `choutes-branding` | Choutes Project logos, application icon, and boot splash |
| `choutes-wallpapers` | Choutes Project wallpaper collection |
| `choutes-settings` | Kernel and gaming tuning, zram, I/O scheduler, ntsync for Wine and Proton, default applications, and the system update helper |
| `choutes-welcome` | Choutes Project desktop tools: the Welcome window, the Choutes Project Store (Flathub and the AUR, and the updates of the system, checked in the background with notifications), Driver Manager (finds missing and outdated drivers, including NVIDIA), and About Choutes Project |
| `plasma-setup` | The KDE first start wizard that creates the first user account, built from the KDE release that matches the Plasma version of Choutes Project (Arch Linux does not package it) |

Repository packages are signed with GPG using a dedicated signing subkey. Private keys are never stored in this repository.

## Building locally

Requirements: `base-devel`, `pacman-contrib`, the build dependencies printed by `scripts/build-deps.sh` (install them with `sudo pacman -S --needed $(scripts/build-deps.sh)`), and a GPG key whose fingerprint is passed in `GPG_FINGERPRINT`.

```
GPG_FINGERPRINT=<key fingerprint> scripts/release.sh
```

The repository is written to `out/x86_64/`. Packages are built for `x86_64` only.

## Publishing

This repository is private. The signed repository is published in the public [Choutes-Project/packages](https://github.com/Choutes-Project/packages) repository, from the computer of the maintainer:

```
GPG_FINGERPRINT=<key fingerprint> scripts/release.sh --publish
```

The files are uploaded to the `repo-x86_64` release of Choutes-Project/packages; pacman downloads from that release directly (`https://github.com/Choutes-Project/packages/releases/download/repo-x86_64`). Packages are uploaded before the database, and files that are no longer part of the repository are removed afterwards.

Version strings must not contain an epoch (`:`) or `+`, because GitHub changes those characters in file names and the repository database would no longer match.

## Help and bug reports

Questions, bug reports, and ideas are handled on the [Choutes Project Discord server](https://discord.gg/nYdsKv7Fra). To contribute, read the [contributing guide](https://github.com/Choutes-Project/.github/blob/main/CONTRIBUTING.md).

## Independence

Choutes Project is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The Choutes Project name, logo and wallpapers are not covered by that license.

---

<sub>© 2026 Choutes Project. All rights reserved. Choutes Project and the Choutes Project logo are trademarks of Choutes Project.</sub>
