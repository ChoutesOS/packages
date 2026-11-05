<p align="center">
  <img src="https://raw.githubusercontent.com/ChoutesOS/.github/main/assets/banner.png" alt="ChoutesOS" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com"><b>Website</b></a> &nbsp;&middot;&nbsp;
  <a href="https://discord.gg/nYdsKv7Fra"><b>Discord</b></a> &nbsp;&middot;&nbsp;
  <a href="https://sociabuzz.com/choutesos/donate"><b>Donate</b></a>
</p>

# choutes-pkgs

Package sources and tooling for the signed ChoutesOS pacman repository.

## Status

ChoutesOS systems use this repository automatically: the `[choutesos]` entry in `pacman.conf` reads its mirror list from `choutesos-release`. It is meant for ChoutesOS only and should not be added to other Arch-based systems.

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
| `choutesos-welcome` | ChoutesOS desktop tools: the Welcome window, Driver Manager (detects the hardware and installs missing drivers), Software Update (checks ChoutesOS every day and Arch every 3 days), and About ChoutesOS |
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


## Help and bug reports

Questions, bug reports, and ideas are handled on the [ChoutesOS Discord server](https://discord.gg/nYdsKv7Fra). To contribute, read the [contributing guide](https://github.com/ChoutesOS/.github/blob/main/CONTRIBUTING.md).

## Independence

ChoutesOS is an independent project and is not affiliated with Arch Linux.

## License

Source code and documentation in this repository are licensed under the GNU General Public License, version 3 or (at your option) any later version. See [LICENSE](LICENSE).

The ChoutesOS name, logo and wallpapers are not covered by that license.

---

<sub>ChoutesOS is copyrighted since 2026 by the ChoutesOS project. The ChoutesOS name, logo, and artwork are trademarks of the ChoutesOS project. All rights reserved.<br>
Linux® is the registered trademark of Linus Torvalds in the U.S. and other countries. Arch Linux, KDE, and Plasma are trademarks of their respective owners.</sub>
