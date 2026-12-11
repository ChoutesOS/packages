# ChoutesOS packages

The signed pacman repository of ChoutesOS. Every installed system uses it to receive new versions of the
desktop, the applications, and the themes, together with the updates of the Arch Linux repositories.
The published packages and every file of the mirror are listed on [packages.choutes.com](https://packages.choutes.com).

> [!IMPORTANT]
> This repository is made for ChoutesOS only. Do not add it to other Arch-based systems.

## How ChoutesOS uses it

The packages and the database are published on [packages.choutes.com](https://packages.choutes.com) and in the
[`repo-x86_64`](https://github.com/ChoutesOS/packages/releases/tag/repo-x86_64) release of this repository, the
fallback. `choutes-release` installs the addresses:

```ini
# /etc/pacman.d/choutes-mirrorlist
Server = https://packages.choutes.com/$arch
Server = https://github.com/ChoutesOS/packages/releases/download/repo-$arch
```

The `[choutes]` section is placed before `[core]`, so a ChoutesOS package always takes the place of a package
with the same name. The Arch Linux packages come from one fixed, tested date (`/etc/pacman.d/choutes-snapshot`):
first from `packages.choutes.com/archive`, then from the Arch Linux Archive. A new version of `choutes-release`
moves that date after it was tested, and is a new version of ChoutesOS.

## Signatures

Every package and the database are signed; pacman refuses files without a valid signature. The key comes with
`choutes-keyring`.

```
45EE 66CD 70D6 F24F 3188  C04B 9E96 425D 7F3A 3F8A
```

## Links

- Website: https://choutes.com
- Help Center: https://help.choutes.com
- Security problems: [security policy](https://github.com/ChoutesOS/.github/blob/main/SECURITY.md)

<sub>Developed by Choutes Project. Each package carries the license of its contents; the packages made for
ChoutesOS are licensed under the GNU GPL, version 3 or later. The ChoutesOS name, logo, and artwork are not
covered by that license.</sub>
