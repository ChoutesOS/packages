<p align="center">
  <img src="https://raw.githubusercontent.com/ChoutesOS/.github/main/assets/banner.png" alt="ChoutesOS" width="100%">
</p>

<p align="center">
  <a href="https://choutes.com"><b>Website</b></a> &nbsp;&middot;&nbsp;
  <a href="https://packages.choutes.com"><b>Package mirror</b></a> &nbsp;&middot;&nbsp;
  <a href="https://help.choutes.com"><b>Help Center</b></a> &nbsp;&middot;&nbsp;
  <a href="https://discord.gg/nYdsKv7Fra"><b>Discord</b></a>
</p>

# ChoutesOS package repository

The signed pacman repository of ChoutesOS. Every installed system uses it automatically to receive new versions of the desktop, the applications, and the themes, together with the updates from the Arch Linux repositories. The packages that are published now, and every file of the mirror, are listed on [packages.choutes.com](https://packages.choutes.com), with search and download.

> [!IMPORTANT]
> This repository is made for ChoutesOS only. Do not add it to other Arch-based systems.

## How ChoutesOS uses it

The packages and the repository database are published on the ChoutesOS mirror [packages.choutes.com](https://packages.choutes.com) and in the [`repo-x86_64`](https://github.com/ChoutesOS/packages/releases/tag/repo-x86_64) release of this repository, the fallback. ChoutesOS reads the addresses from `/etc/pacman.d/choutes-mirrorlist`, which comes with the `choutes-release` package:

```ini
# /etc/pacman.conf: the repository is moved before [core] by itself, so that a
# ChoutesOS package always takes the place of a package with the same name
[choutes]
Include = /etc/pacman.d/choutes-mirrorlist

# /etc/pacman.d/choutes-mirrorlist
Server = https://packages.choutes.com/$arch
Server = https://github.com/ChoutesOS/packages/releases/download/repo-$arch
```

Software checks this repository in the background and installs its updates together with the other system updates. A new version of `choutes-release` is a new version of ChoutesOS.

The packages of Arch Linux come from one fixed, tested date (`/etc/pacman.d/choutes-snapshot`, from `choutes-release`): first from the mirror (`https://packages.choutes.com/archive/repos/DATE/`), then from the Arch Linux Archive. A new version of `choutes-release` moves that date after it was tested, KDE Plasma included. `choutes-notes.json` holds the short notes that Software shows for each update, and `choutes-index.json` is the list of packages on [packages.choutes.com](https://packages.choutes.com).

## Packages

| Package | Contents |
| --- | --- |
| `choutes-keyring` | The key that signs the ChoutesOS packages |
| `choutes-release` | The ChoutesOS identity and version (`os-release`) and the address of this repository |
| `choutes-branding` | The ChoutesOS logo, icons, and boot splash |
| `choutes-wallpapers` | The ChoutesOS wallpapers, each in a light and a dark version |
| `choutes-plasma-theme` | The Choutes Dark and Choutes Light themes for KDE Plasma, the login screen, and the panel layout |
| `choutes-settings` | Kernel and gaming tuning, zram, defaults, Fastfetch, diagnostics (`choutes-diag`), and the order of the repositories |
| `choutes-app-base` | The shared parts of the ChoutesOS applications, Game Center, Restore Points, System Health, Windows App Support, and Kernel Manager |
| `choutes-store` | Software: applications and games from Flathub and the AUR, and the updates of ChoutesOS |
| `choutes-driver-manager` | Drivers: drivers for graphics, Wi-Fi, printers, and processors |
| `choutes-cleaner` | Cleaner: frees space, also by itself once a week |
| `choutes-welcome` | Welcome: the first steps after the installation |
| `choutes-calamares-config` | The ChoutesOS installer: its pages (also the kernel, the boot loader, and the applications), artwork, and the online installation |
| `linux-choutesproject` | The ChoutesOS kernel ([choutesos-kernel](https://github.com/ChoutesOS/choutesos-kernel)), for processors with x86-64-v3 (with `linux-choutesproject-headers`) |
| `linux-choutesproject-lts` | The ChoutesOS LTS kernel, for every processor (with `linux-choutesproject-lts-headers`) |
| `plasma-setup` | The first start of ChoutesOS (the KDE first start wizard with the ChoutesOS look and pages): the account, Gaming, Daily Use, or Both, the look, the picture, and the clock |

## Signatures

Every package and the database are signed with a dedicated signing subkey; pacman refuses files without a valid signature. The key is installed by `choutes-keyring`.

| | |
| --- | --- |
| **Fingerprint** | `45EE 66CD 70D6 F24F 3188  C04B 9E96 425D 7F3A 3F8A` |

## Security

Report security problems privately, as described in the [security policy](https://github.com/ChoutesOS/.github/blob/main/SECURITY.md).

## License

Each package carries the license of its contents. The ChoutesOS packages are licensed under the GNU General Public License, version 3 or later; the ChoutesOS name, logo, and artwork are not covered by that license.

---

<sub>&copy; 2026 Choutes Project. ChoutesOS, its logo, and its stick figure are trademarks of Choutes Project, the developer of ChoutesOS.<br>
Linux&reg; is the registered trademark of Linus Torvalds in the U.S. and other countries. ChoutesOS is built on Arch Linux and is not affiliated with or endorsed by the Arch Linux project. KDE&reg; is a registered trademark of KDE e.V. Other names and logos belong to their owners.<br>
ChoutesOS is free and shows no advertising; it is kept alive by donations from its users. <a href="https://choutes.com/terms.html">Terms of Use</a> &middot; <a href="https://choutes.com/privacy.html">Privacy Policy</a> &middot; <a href="https://choutes.com/cookies.html">Cookie Policy</a></sub>
