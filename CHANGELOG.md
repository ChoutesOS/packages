# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Choutes Project 2026.11.13

- Boot splash: a real light version for the Light theme (with the same animation), and an update screen whose progress is shown by the dots of the C.
- System and driver updates are installed while the computer restarts: Restart Now or Restart Later.
- Drivers: search for any driver (printers, controllers, Wi-Fi, graphics) and install it.
- New design and new icons for Software, Drivers, Cleaner, and Welcome; the mascot moves in the apps, the installer, and the first start.
- Welcome: a short tour with Everyday, Gaming, or Both (gaming mode switches on by itself when a game runs), dark or light and an accent colour.
- Windows App Support: .exe and .msi files open with a double-click (Wine, or Proton through Faugus Launcher for games).
- New system sounds, window animations, a new fastfetch with the real logo, a browser start page, and a notice after a crash.
- Plasma Setup: a Make It Yours page (dark or light and an accent colour).
- The login and lock screens follow a change between Light and Dark at once.
- Choutes Project everywhere: names of the themes, colours, icons, sounds, login screen, lock screen, and messages.
- `choutesos-branding` 5.0.2: the Choutes Project mascot (`/usr/share/choutesos/mascot`) and a new background for the first start.
- `choutesos-plasma-theme` 0.12.0: the purple logo on the menu button; login and lock screens on contour lines without the logo, with a larger and sharper logo; new previews of the themes.
- `plasma-setup` 6.8.2-5: Choutes Project Setup with the waving mascot, the new background, and the celebrating mascot when it is done.
- `choutesos-settings` 0.18.0: computers installed with an older image get ONLYOFFICE, qBittorrent, Haruna, and GParted once.
- `choutesos-apps` 5.1.0: Welcome shows the mascot of Choutes Project.

### ChoutesOS 2026.11.07

- `choutesos-welcome` 2.7.1: the App Store is renamed the ChoutesOS Store. Everything that needs the administrator password (updates, applications, drivers, AUR packages) goes through one root session (`system-update session`, `root-session`: a socket that only the user can open, ending 20 minutes after its last task), so the password is asked once and remembered for 20 minutes, for the ChoutesOS Store and Driver Manager together, also after they are reopened; paru installs the AUR packages it builds through `store-sudo`. A restart is asked for only when an update changes the system. A failed task offers Copy Log and the ChoutesOS Discord server. Every update shows its short release notes (ChoutesOS notes, Flathub release notes), or nothing. The status icon turns only while checking. Driver Manager has a picture and checks drivers only when the computer is online.
- `choutesos-plasma-theme` 0.10.0: the login screen shows the picture of a user only when the user chose one (`face_USER`), otherwise the first letter of the name, as the lock screen; a ChoutesOS lock screen that is the screen of the ChoutesOS login screen (background, logo, computer name, version, clock, user card, password field), laid over the lock screen of the installed Plasma, which still checks the password and takes over when needed (`lockscreen-build`, run again after every Plasma update). The login and lock screens get the settings of the users from `greeter-sync` right after a login, a change of the settings, a new account, or a change of the language of the system (`choutesos-greeter-sync.path`; no polkit rule any more). The login screen clock follows the time format of Plasma (12 or 24 hours, AM/PM in the language of the user, for example PG/PTG). Fewer favourites in the menu (also on installed systems), and Konsole is no longer pinned. Larger login splash logo.
- `choutesos-settings` 0.12.1: the ChoutesOS pacman guard: updates of installed packages are allowed only from the ChoutesOS Store and installer, and other desktop environments cannot be installed. `pacman` in a terminal (`/usr/local/bin/pacman`, also with sudo, paru, and yay) stops system updates and fresh package lists before anything is downloaded. `choutesos-update` opens the ChoutesOS Store.
- `choutesos-branding` 0.9.0: the boot splash logo is larger and follows the size of the screen. A light boot splash (`choutesos-light`) for ChoutesOS Light: `boot-splash` (choutesos-boot-splash.service, started by `greeter-sync`) chooses it after the colours of the first user and makes the boot images again only when it changes.
- `choutesos-release` 2026.11.07: ChoutesOS 2026.11.07.
- `plasma-setup` 6.8.2-4: no Restart and Shut Down buttons on the welcome screen of the first start wizard.
- README: the trademark notice of other projects is removed.

### Added

- `choutesos-welcome` 2.6.0: the App Store runs in the background (`choutesos-welcome --background`), started at login through `~/.config/autostart/choutesos-app-store.desktop`, which is added once for every user and shows in System Settings > Autostart. It checks ChoutesOS and Flatpak one minute after login and every 6 hours, the system packages and the AUR once a week, and tells about waiting updates at every login and about new ones later, with "Update Now" (opens the App Store and installs everything) and "View Updates". The systemd timer of 2.5.0 is removed.
- `choutesos-welcome` 2.6.0: a new version of ChoutesOS (a newer `choutesos-release` in the ChoutesOS repository) is told in its own notification ("ChoutesOS YYYY.MM.DD is available", the version of the computer is out of date), on the Updates page, and in Welcome.
- `choutesos-welcome` 2.6.0: Discover shows large pictures of the picks and the lists "Popular on Flathub", "Trending now", and "New and updated" (`flathub.org/api/v2/collection`); every card shows the developer (Flathub) or maintainer (AUR); AUR pages show the votes, the maintainer, the last update, and the licence (`aur.archlinux.org/rpc/v5/info`).
- `choutesos-welcome` 2.6.0: a Driver Manager icon (`choutesos-drivers`).
- `choutesos-release` 2026.11.06: the ChoutesOS version (`VERSION`, `VERSION_ID`) is part of `os-release`; the package version is the ChoutesOS version.
- `choutesos-plasma-theme` 0.9.0: the bottom panel follows the screen height (40, 42, 44, or 48 pixels); a Plasma update script adjusts panels that still have the earlier height of 46.

- `choutesos-welcome` 2.5.0: the App Store searches Flathub online (`flathub.org/api/v2/search`) and reads missing descriptions and screenshots from `flathub.org/api/v2/appstream`; it downloads the Flathub list (`flatpak update --appstream`) when it is missing. The shop shows Flathub applications; the same application from the Arch or ChoutesOS repositories is another source on its page.
- `choutesos-welcome` 2.5.0: background update check with notifications (`notify-send`, "Open App Store"): ChoutesOS and Flatpak at every start and every 6 hours, Arch Linux and the AUR once a week; only new updates are notified. `libnotify` is a new dependency.
- `choutesos-welcome` 2.4.0: the ChoutesOS App Store (`choutesos-welcome --app store`): applications and games from Flathub, the Arch and ChoutesOS repositories (AppStream data of `archlinux-appstream-data`), and the AUR (searched online, built with `paru` in a terminal), with their official icons, screenshots, descriptions, versions, and licences; install, open, and remove them (parts of ChoutesOS cannot be removed). Its Updates page installs the ChoutesOS system update, the Flatpak applications, and the AUR packages, and recommends a restart after a system update. It replaces Bazaar and Software Update; `--app update` opens its Updates page.
- `choutesos-plasma-theme` 0.8.0: window decorations "ChoutesOS" and "ChoutesOS Light" (Aurorae): the title bar in the header colour of ChoutesOS, rounded top corners, a thin outline, a soft shadow, and minimise, maximise, and close on the right as on Windows (close turns red). ChoutesOS Dark and ChoutesOS Light choose them; `aurorae` is a new dependency.
- `choutesos-plasma-theme` 0.8.0: a complete modern ChoutesOS sound theme (46 sounds, every event name of the freedesktop sound theme that KDE uses, including the sample `theme-demo` played by System Settings). Nothing falls back to Ocean any more.
- `choutesos-plasma-theme` 0.8.0: the login screen lists the accounts of the computer at the bottom left (with their pictures, as on Windows) and "Other user" to type a user name; a "Larger text" button; the keyboard layout can be changed with a click; the computer name and the ChoutesOS version at the top right.
- `choutesos-wallpapers` 0.2.0-2: the default wallpaper "ChoutesOS (light and dark)": white contour lines with a light colour scheme, black ones with a dark colour scheme.
- `choutesos-welcome` 2.3.0: Software Update updates the Flatpak applications too ("Applications", from Flathub), after the system update.
- `choutesos-plasma-theme` 0.7.0-9: the ChoutesOS login screen (SDDM theme `choutesos`, Qt 6), now the default instead of Breeze: clock and date, a login card with the picture or first letter of the account, a password field that can show the password, Caps Lock and wrong-password warnings, user and session choice, and Sleep, Restart, and Shut Down, on the ChoutesOS contour lines without the logo. Another theme can still be chosen in System Settings.

### Changed

- `choutesos-welcome` 2.6.0: the App Store installs from Flathub and the AUR only; system packages are shown when they are installed (labelled "ChoutesOS" or "System"). Installed shows applications, or everything with "Everything". The message after an installation goes away by itself.
- `choutesos-welcome` 2.6.0: new About ChoutesOS window with the tabs Overview, Project, Support, and Legal. Driver Manager builds the NVIDIA 580 legacy driver from the AUR itself, without a terminal.
- `choutesos-branding` 0.7.0 and `choutesos-plasma-theme` 0.9.0: the boot and login splash have a light behind the logo that breathes, a sheen of light that glides across the logo every few seconds, and a progress bar with a glowing end and a shine; nothing turns.
- `choutesos-plasma-theme` 0.9.0: the favourites of the menu name Helium and Dolphin by their launchers instead of `preferred://browser` and `preferred://filemanager`, which some systems showed as Helium twice; `favorites-fix` corrects existing users once before Plasma starts.
- `choutesos-welcome` 2.5.0: AUR packages are built and installed by the App Store itself (`paru --noconfirm --skipreview --removemake --sudo pkexec`), without a terminal; the details of the build are hidden until shown. The Updates page no longer opens on its own; a notification tells about new updates.
- `choutesos-branding` 0.6.0 and `choutesos-plasma-theme` 0.8.2: the boot and login splash show a thin rounded progress bar under the ChoutesOS logo instead of the orbit; nothing turns.
- `choutesos-plasma-theme` 0.8.1: the window decoration is Breeze again (the ChoutesOS Aurorae decorations of 0.8.0 are removed; users who had them get Breeze at the next login). The App Store replaces Bazaar and Software Update on the panel and in the favourites.
- `choutesos-plasma-theme` 0.8.1 and `choutesos-branding` 0.5.0: new login splash and boot splash: the horizontal ChoutesOS logo, larger, with the ChoutesOS orbit below it, a light that travels around a ring like the one of the ChoutesOS mark.
- `choutesos-welcome` 2.4.0: `system-update` also installs (`install`) and removes (`remove`) single applications for the App Store; without fresh package lists it installs the application together with a full system update, never as a partial update.
- `choutesos-plasma-theme` 0.8.0: new login splash for ChoutesOS Dark and ChoutesOS Light: the ChoutesOS mark with a soft purple light and a five-dot spinner, as the boot splash; System Settings shows its preview.
- `choutesos-plasma-theme` 0.8.0: the login screen no longer moves in the background; animations only answer what the user does (buttons, each dot of the password, checking the password, a wrong password). Every size follows the screen size, from 1024x600 to 4K and portrait screens.
- `choutesos-plasma-theme` 0.8.0: the login screen follows the colours of the chosen user: light (ChoutesOS Light) or dark, and the accent colour chosen in System Settings. `choutesos-greeter-sync` copies them with the clock format; the user path unit also watches `kdeglobals`.
- `choutesos-plasma-theme` 0.8.0: ChoutesOS Light changes the wallpaper and the lock screen to the white contour lines (the global themes use "ChoutesOS (light and dark)"). Plasma updates desktops with the ChoutesOS Contour wallpaper once for every user.
- `choutesos-plasma-theme` 0.8.0: the application menu has 16 favourites (browser, files, Steam, Bazaar, Software Update, System Settings, Konsole, Kate, Spotify, Vesktop, ZapZap, Spectacle, Gwenview, Okular, KCalc, Driver Manager).
- `choutesos-branding` 0.4.0: new boot splash (Plymouth): the ChoutesOS mark with a soft purple light and a spinner, sized for every screen; "Shutting down" and "Restarting" at the end; a rounded field for the passphrase of an encrypted disk. A pacman hook makes the boot images again after an update of the boot splash, so the new splash shows at the next start.
- `choutesos-welcome` 2.3.0: Software Update installs one ChoutesOS system update: the ChoutesOS and Arch packages together (`pacman -Syyu`); the separate ChoutesOS and Arch choices are gone. Updates are checked after every login and every 12 hours.
- `choutesos-welcome` 2.3.0: Welcome, Driver Manager, Software Update, and About ChoutesOS follow the accent colour chosen in System Settings (the ChoutesOS purple by default) and change with it.
- `choutesos-settings` 0.11.0-3: the terminal update runs `pacman -Syyu` and then `flatpak update`, and points to Software Update.
- `choutesos-plasma-theme` 0.7.0-10: new design of the ChoutesOS login screen: a frosted glass card over the blurred contour lines, a greeting by the time of day, a ring around the user picture that turns while the password is checked, two soft purple lights that drift slowly, session and keyboard layout at the bottom left, round Sleep, Restart, and Shut Down buttons with their names at the bottom right, and short animations when the screen appears, after a wrong password, and when the session starts.
- `choutesos-plasma-theme` 0.7.0-10: the clock of the login screen follows the time format of each user in Plasma (Digital Clock 12-Hour or 24-Hour, otherwise the time format of Region & Language). `choutesos-greeter-sync.service` copies it to the theme at boot and whenever a user changes it (a user path unit starts it; a polkit rule allows only this service).
- `choutesos-welcome` 2.2.2: Software Update shows the time of the last check in the 12 or 24 hour format of Plasma.

### Fixed

- `choutesos-welcome` 2.2.1: after a check, the icon of Software Update (and every other ChoutesOS icon that turns while it works) could stay tilted or upside down; the turning icon is now a separate copy, so the icon itself is always upright.
- `choutesos-welcome` 2.2.1: the light behind the ChoutesOS logo on the Welcome page reached past the rounded corners of the card and showed square edges; it now stays inside the card. The logo no longer moves up and down.

## [2026.11.06] - 2026-11-06

First release of ChoutesOS.

### Added

- `choutesos-welcome` 2.2.0: Driver Manager scans every device and shows whether its driver is installed, missing, or out of date, with Install, Update, and Fix All. NVIDIA graphics get the NVIDIA driver with the open kernel modules (GeForce 16, RTX 20, and newer, built for every installed kernel, with `nvidia-prime` on computers with two graphics chips), or the NVIDIA 580 legacy driver from the AUR for GeForce 900 and 10 cards, built as the user in a terminal. The boot images are made again after the NVIDIA driver is installed or removed.
- `choutesos-welcome` 2.2.0: Software Update shows for every update what it is, its kind (bug-fix, feature, major update, new release, or rebuild), its category, its download size, whether a restart is needed, and, for ChoutesOS updates, what changed (from `choutesos-notes.json`, published with the repository).
- `choutesos-welcome` 2.2.0: Welcome shows an overview of the computer (processor, graphics, memory), the waiting updates, and quick actions; the ChoutesOS applications use their own line icons, which look right in ChoutesOS Dark and ChoutesOS Light.

### Changed

- `choutesos-release` 0.3.0: the packages are downloaded from the public `ChoutesOS/packages` repository. `scripts/release.sh --publish` publishes from the computer of the maintainer; the GitHub workflow was removed.
- `choutesos-welcome` 2.1.0: new design of Welcome to ChoutesOS, Driver Manager, Software Update, and About ChoutesOS. The windows follow the light or dark colours of the system and change with them, and share one set of buttons, check boxes, labels, and progress bars. Software Update shows its state with an icon (checking, up to date, updates available, problem), opens and closes the package lists with an animation, shows a progress bar and the details on request while it installs, and the result afterwards. Driver Manager marks devices that need action and animates the choices. Welcome moves its page highlight and shows the page with a short fade; page dots show where you are.
- `choutesos-welcome` 2.1.0: About ChoutesOS describes ChoutesOS as made in Malaysia together with the ChoutesOS community.
- `choutesos-welcome` 2.0.1: Software Update names its two sources "ChoutesOS updates" and "Arch updates" (from the Arch repositories) and uses a generic package icon for the Arch updates.

### Fixed

- `choutesos-plasma-theme` 0.7.0-8: with ChoutesOS Light, the panel and system tray icons (network, sound, battery) were white on the light panel. ChoutesOS Light now uses the light companion of the icon theme, with dark panel icons; ChoutesOS Dark keeps the white ones.
- `choutesos-welcome` 2.0.1: About ChoutesOS could not be scrolled to the end, so the Support ChoutesOS box, the links, and the notice at the bottom were out of reach. The window now scrolls to its end and shows the ChoutesOS copyright and trademark notice. The package check now fails when a page of Welcome, Driver Manager, Software Update, or About ChoutesOS cannot be scrolled to its end.
- `choutesos-plasma-theme` 0.7.0-7: with ChoutesOS Light, the start menu showed the white ChoutesOS logo on the light panel. The ChoutesOS Light icon theme now has the logo in the dark text colour of the theme; ChoutesOS Dark keeps the white logo.

### Added

- `choutesos-welcome` 1.0.0: the Welcome to ChoutesOS window, shown at login until it is turned off, with step-by-step guides for drivers, updates, applications, and gaming, and help through the ChoutesOS Discord server; and Drivers & Hardware, which shows the processor, microcode, graphics, Vulkan, OpenGL, video decoding, network, and audio drivers in use.
- Repository documentation, license, and changelog.
- Links to the ChoutesOS Discord server and donation page, and a Sponsor button through `FUNDING.yml`.
- `choutesos-keyring` package with the ChoutesOS package signing key.
- `choutesos-release` package with the ChoutesOS identity, mirror list, and `os-release` hook.
- `scripts/release.sh` to build, sign, and publish the repository.
- GitHub Actions workflow that publishes the signed repository to a release.
- `plasma-setup` 6.8.2, the KDE first start wizard, built from the KDE release tag; `scripts/build-deps.sh` lists the build dependencies of compiled packages, which the workflow installs.
- `choutesos-branding`, `choutesos-wallpapers`, and `choutesos-settings` packages.
- `choutesos-wallpapers` 0.2.0: 1920x1080 versions of all 31 wallpapers, next to the 3840x2160 versions.

### Changed

- `choutesos-settings` 0.11.0-2: the terminal System Update entry is hidden from the menu; Software Update replaces it.
- `choutesos-plasma-theme` 0.7.0-6: global themes ChoutesOS Dark and ChoutesOS Light (with the ChoutesOS Light colours and icons and the white Contour wallpaper); Plasma's day and night switching uses them.
- `choutesos-welcome` 2.0.0: Driver Manager is its own application, as in Linux Mint: it detects the hardware, shows the driver of every device with its choices, marks the recommended ones, installs or removes them with Apply Changes, and points to driver updates. Software Update checks the ChoutesOS repository every day and Arch Linux every 3 days, opens when updates are waiting, shows where each update comes from (ChoutesOS is recommended), installs both together or one of them, and can remind again in 7 days. About ChoutesOS tells why ChoutesOS exists, who makes it, and how to support it. The Welcome window opens these applications.
- `choutesos-plasma-theme` 0.7.0-5: the login screen always uses the Bibata cursor: `zz-choutesos-cursor.conf` is read after every other SDDM setting file (also after `kde_settings.conf`), and the greeter account gets Bibata as its default cursor theme and mouse setting through systemd-tmpfiles at every start.
- `choutesos-welcome` 1.1.0: Drivers & Hardware lists the drivers that the computer still needs (processor microcode, Broadcom Wi-Fi, missing firmware, HP printers) and installs them with one click through a polkit-protected helper that installs only known driver packages; devices without a driver link to help on the ChoutesOS Discord server.
- `choutesos-plasma-theme` 0.7.0-4: the default cursor of the system (`/usr/share/icons/default`) is no longer replaced, because it belongs to the Arch Linux package `default-cursors` and the two packages could not be installed together; the login screen keeps the Bibata cursor through its own settings.
- `choutesos-release` 0.2.0-2: the support and bug report addresses of the system (`os-release`) point to the ChoutesOS Discord server.
- README: help and bug reports through the ChoutesOS Discord server.
- `plasma-setup` 6.8.2-2: ChoutesOS welcome screen (logo, name, and the ChoutesOS Contour wallpaper instead of the Plasma defaults), no page that would switch the global theme to Breeze, and the theme of the setup session is no longer copied to the new user, who now starts with the ChoutesOS desktop.
- `choutesos-plasma-theme` 0.7.0-2: the ChoutesOS Contour wallpaper is the default wallpaper of the global theme, so every place where Plasma uses a default wallpaper shows it.
- `choutesos-plasma-theme` 0.7.0: Bazaar keeps its own application icon instead of the unrelated WhiteSur icon.
- `choutesos-settings` 0.11.0: GRUB no longer prints "Loading Linux" and "Loading initial ramdisk" before the boot splash (a pacman hook updates `/etc/grub.d/10_linux` after every GRUB update); the welcome notification is replaced by the Welcome window.
- `choutesos-branding` 0.3.0: the boot splash shows messages, such as the request to remove the installation medium before restarting; background of the first start wizard.
- `plasma-setup` 6.8.2-3: the first start wizard uses the ChoutesOS setup background, without a second logo, and the Begin Setup button has a plain arrow icon.
- `choutesos-plasma-theme` 0.7.0-3: Bibata Modern Classic is the default cursor, including on the login screen.
- `choutesos-settings` 0.10.0: the welcome notification is not shown in the first start session of Plasma Setup.
- `choutesos-settings` 0.9.0: gaming and performance tuning. `ntsync` is loaded at startup and `/dev/ntsync` is usable by Wine and Proton; split lock mitigation and the NMI watchdog are off; dirty pages are written in smaller batches; the zram device is as large as the memory, up to 8 GB.
- `choutesos-settings` 0.8.0: Flatpak applications may read the GTK settings written by Plasma, so GTK and GNOME applications such as Bazaar use the same window buttons and colours as the rest of the desktop.

- `choutesos-plasma-theme` 0.6.0: the ChoutesOS icon theme is based on WhiteSur (dark, pinned to the 2026-09-10 release) with folders in the ChoutesOS purple; Dolphin keeps the ChoutesOS violet folder as its application icon.

- `choutesos-release` 0.2.0: pacman downloads ChoutesOS packages directly from the `repo-x86_64` release on GitHub.
- `choutesos-plasma-theme` 0.5.0: Bibata Modern Classic cursor and the ChoutesOS Contour (black) wallpaper by default on the desktop, lock screen, and login screen; Dolphin's application icon uses the violet folder.
- `choutesos-settings` 0.7.0: one native welcome notification after the first login, with a shortcut to the network settings.

- `choutesos-settings` 0.4.0: the Fastfetch logo is the official ChoutesOS icon in its own white and purple colours.
- `choutesos-plasma-theme` 0.2.0: the application launcher uses a generic menu icon instead of the ChoutesOS logo.
- `choutesos-plasma-theme` 0.3.0: complete global theme. Refined colour scheme with purple-tinted dark surfaces, white text, and the official purple accent; ChoutesOS Plasma style with translucent, blurred panels; original ChoutesOS sound theme (login, logout, notifications, warnings, errors, devices, power) with login and logout sounds enabled; Inter for the interface and JetBrains Mono for terminals; login splash with a progress line that matches the boot splash; ChoutesOS logo and black wallpaper on the login screen; floating bottom panel; window decorations without title bar separator and with larger shadows.
- `choutesos-plasma-theme` 0.4.0: the application launcher shows the white one-colour ChoutesOS mark (`choutesos-menu`).
- `choutesos-settings` 0.6.0: the Fastfetch logo is character art drawn from the official icon, with the white mark on purple.
- `choutesos-settings` 0.5.0: Helium opens https://choutes.com the first time each user starts it. The Helium package files are not changed; a pacman hook keeps a ChoutesOS copy of its launcher in `/var/lib/choutesos/xdg`, which is listed first in `XDG_DATA_DIRS`.

### Fixed

- `choutesos-plasma-theme` 0.2.0: ordinary folders in Dolphin were blue. The icon theme linked only the explicitly named violet icons, while Papirus defines `folder` and `inode-directory` in its places directories as links to the blue icons. Every default folder name is now linked to its violet counterpart, and the build fails if a generic folder icon is not violet.
