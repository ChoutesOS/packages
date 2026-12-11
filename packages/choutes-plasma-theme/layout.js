// ChoutesOS default desktop (design v1, directive v12 §44): the wallpaper Choutes-Day (§35.3.1) and three
// floating glass islands at the bottom instead of one panel:
//   left   the Menu button (the ChoutesOS logo and the word "Menu", §28.3), fit to its content;
//   centre the everyday apps (§34.1), pinned, with the running and active marks of the Plasma style;
//   right  the system tray (network, sound, battery, notifications) and the clock with the date.
// Each island is a real Plasma panel (KDE capability, ChoutesOS look); a panel that cannot be made is
// reported in the log and the others still work.

var wallpaper = "file:///usr/share/wallpapers/Choutes-Day/";
var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var desktop = desktopsArray[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", wallpaper);
    desktop.writeConfig("FillMode", 2);
}

// The height follows the screen (logical pixels after scaling): 44 up to 800, 48 up to 1080, 52 above.
var screenHeight = 1080;
try { screenHeight = screenGeometry(0).height; } catch (error) { print("ChoutesOS: " + error); }
var height = screenHeight <= 800 ? 44 : screenHeight <= 1080 ? 48 : 52;

function island(align) {
    var p = new Panel;
    p.location = "bottom";
    p.height = height;
    p.floating = true;
    p.hiding = "none";
    try { p.alignment = align; } catch (error) { print("ChoutesOS: alignment " + error); }
    try { p.lengthMode = "fit"; } catch (error) {
        // Older scripting API: a custom length that the content fills.
        print("ChoutesOS: lengthMode " + error);
        try { p.minimumLength = 1; } catch (e2) {}
    }
    try { p.opacity = "adaptive"; } catch (error) {}
    return p;
}

// The web browser of this computer: Helium (§42.4) unless another one is the only one installed.
var browser = "helium.desktop";
var browsers = ["helium.desktop", "firefox.desktop", "org.mozilla.firefox.desktop"];
try {
    if (typeof applicationExists === "function") {
        for (var b = 0; b < browsers.length; b++) {
            if (applicationExists(browsers[b])) { browser = browsers[b]; break; }
        }
    }
} catch (error) { print("ChoutesOS: " + error); }

// The everyday apps (§34.1 / §35.5): Files, Helium, Software, Settings, Terminal, Text Editor, Calculator,
// Photos (Gwenview), Media Player (Haruna), Music (Elisa), Task Manager (Mission Center).
var everyday = ["org.kde.dolphin.desktop", browser, "choutes-store.desktop", "choutesos-settings.desktop",
                "org.kde.konsole.desktop", "org.kde.kate.desktop", "org.kde.kcalc.desktop", "org.kde.gwenview.desktop",
                "org.kde.haruna.desktop", "org.kde.elisa.desktop", "io.missioncenter.MissionCenter.desktop"];
var pinned = [];
for (var a = 0; a < everyday.length; a++) {
    var ok = true;
    try { if (typeof applicationExists === "function") ok = applicationExists(everyday[a]); } catch (error) {}
    if (ok) pinned.push("applications:" + everyday[a]);
}

// Left island: the Menu.
var left = island("left");
var launcher = left.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "choutes-menu");
launcher.writeConfig("menuLabel", "Menu");
launcher.writeConfig("favorites", pinned.join(",").replace(/applications:/g, ""));
launcher.writeConfig("primaryActions", 0);
launcher.writeConfig("showActionButtonCaptions", true);

// Centre island: the apps.
var centre = island("center");
var tasks = centre.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", pinned.join(","));
tasks.writeConfig("showOnlyCurrentDesktop", false);
tasks.writeConfig("groupingStrategy", 1);
tasks.writeConfig("iconSpacing", 1);

// Right island: tray and clock.
var right = island("right");
right.addWidget("org.kde.plasma.systemtray");
var clock = right.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateDisplayFormat", "BelowTime");
clock.writeConfig("use24hFormat", 2);
