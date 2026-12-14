# packages

The signed pacman repository of ChoutesOS. Every installed system receives the new versions of the desktop,
the applications, and the themes from it, together with the Arch Linux updates. The published packages and
every file of the mirror are listed on [packages.choutes.com](https://packages.choutes.com).

> [!IMPORTANT]
> This repository is made for ChoutesOS only. Do not add it to other Arch-based systems.

## How ChoutesOS uses it

The packages and the database are published on [packages.choutes.com](https://packages.choutes.com) and, as a
fallback, in the [`repo-x86_64`](https://github.com/ChoutesOS/packages/releases/tag/repo-x86_64) release of this
repository. `choutes-release` installs both addresses:

```ini
# /etc/pacman.d/choutes-mirrorlist
Server = https://packages.choutes.com/$arch
Server = https://github.com/ChoutesOS/packages/releases/download/repo-$arch
```

The `[choutes]` section comes before `[core]`, so a ChoutesOS package always replaces a package with the same
name. The Arch Linux packages come from one fixed, tested date (`/etc/pacman.d/choutes-snapshot`): first from
`packages.choutes.com/archive`, then from the Arch Linux Archive. A new version of `choutes-release` moves that
date once it has been tested, and is a new version of ChoutesOS.

## Signatures

Every package and the database are signed, and pacman refuses files without a valid signature. The key comes
with `choutes-keyring`:

```
45EE 66CD 70D6 F24F 3188  C04B 9E96 425D 7F3A 3F8A
```

## Links

- Website: [choutes.com](https://choutes.com)
- Help Center: [help.choutes.com](https://help.choutes.com)
- Security problems: [security policy](https://github.com/ChoutesOS/.github/blob/main/SECURITY.md)

<sub>Developed by Choutes Project. Each package carries the license of its contents; the packages made for
ChoutesOS are licensed under the GNU GPL, version 3 or later. The ChoutesOS name, logo, and artwork are not
covered by that license.</sub>
