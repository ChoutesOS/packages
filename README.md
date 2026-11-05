<p align="center">
  <img src="https://raw.githubusercontent.com/ChoutesOS/.github/main/assets/banner.png" alt="ChoutesOS" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com">Website</a> &middot;
  <a href="https://github.com/ChoutesOS/choutesos/discussions">Discussions</a> &middot;
  <a href="https://discord.gg/nYdsKv7Fra">Discord</a> &middot;
  <a href="https://github.com/ChoutesOS/choutesos/issues/new/choose">Report an issue</a> &middot;
  <a href="https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md">Contributing</a> &middot;
  <a href="https://sociabuzz.com/choutesos/donate">Donate</a>
</p>
<p align="center">
  <img alt="License: GPL-3.0-or-later" src="https://img.shields.io/badge/license-GPL--3.0--or--later-5B18E5">
  <img alt="Based on Arch Linux" src="https://img.shields.io/badge/based%20on-Arch%20Linux-9660F8">
  <img alt="Desktop: KDE Plasma" src="https://img.shields.io/badge/desktop-KDE%20Plasma-26223C">
  <a href="https://discord.gg/nYdsKv7Fra"><img alt="Join the Discord server" src="https://img.shields.io/badge/chat-Discord-9660F8"></a>
  <a href="https://sociabuzz.com/choutesos/donate"><img alt="Donate" src="https://img.shields.io/badge/donate-Sociabuzz-5B18E5"></a>
</p>

# choutes-pkgs

Package sources and tooling for the signed ChoutesOS pacman repository.

## Status

This repository is at its initial setup stage. The package repository is under development and is not yet in use, so it should not be added to `pacman.conf` for now.

## Repository layout

| Path | Contents |
| --- | --- |
| `packages/` | One directory per package, each with a `PKGBUILD` |
| `scripts/release.sh` | Builds, signs, and optionally publishes the repository |
| `.github/workflows/publish.yml` | Automation that publishes the repository from the `main` branch |

## Packages

| Package | Description |
| --- | --- |
| `choutesos-keyring` | ChoutesOS package signing keys for pacman |
| `choutesos-release` | ChoutesOS identity (`os-release`), repository mirror list, and the hook that applies the identity |
| `choutesos-branding` | ChoutesOS logos, application icon, and boot splash |
| `choutesos-wallpapers` | ChoutesOS wallpaper collection |
| `choutesos-settings` | Kernel and gaming tuning, zram, I/O scheduler, ntsync for Wine and Proton, default applications, and the system update helper |
| `plasma-setup` | The KDE first start wizard that creates the first user account, built from the KDE release that matches the Plasma version of ChoutesOS (Arch Linux does not package it) |

Repository packages are signed with GPG using a dedicated signing subkey. Private keys are never stored in this repository.

## Building locally

Requirements: `base-devel`, `pacman-contrib`, the build dependencies printed by `scripts/build-deps.sh` (install them with `sudo pacman -S --needed $(scripts/build-deps.sh)`), and a GPG key whose fingerprint is passed in `GPG_FINGERPRINT`.

```
GPG_FINGERPRINT=<key fingerprint> scripts/release.sh
```

The repository is written to `out/x86_64/`. Packages are built for `x86_64` only.

## Publishing

On every change to `packages/` or `scripts/` on `main`, the workflow builds all packages in an Arch Linux container, signs them, creates the repository database, and uploads everything to the `repo-x86_64` release of this repository. pacman downloads from that release directly (`https://github.com/ChoutesOS/choutes-pkgs/releases/download/repo-x86_64`).

Version strings must not contain an epoch (`:`) or `+`, because GitHub changes those characters in file names and the repository database would no longer match.

## Related repositories

- [choutesos](https://github.com/ChoutesOS/choutesos): official hub for bug reports, feature requests, and discussions
- [choutesos-iso](https://github.com/ChoutesOS/choutesos-iso): ISO build profile
- [choutesos-calamares-config](https://github.com/ChoutesOS/choutesos-calamares-config): installer configuration
- [choutes-pkgs](https://github.com/ChoutesOS/choutes-pkgs): package sources and pacman repository tooling

## Getting help and contributing

Report problems and ask questions in the [official hub](https://github.com/ChoutesOS/choutesos). To contribute, read the [contributing guide](https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/ChoutesOS/.github/blob/main/CODE_OF_CONDUCT.md).

## Independence

ChoutesOS is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The ChoutesOS name, logo and wallpapers are not covered by that license.
