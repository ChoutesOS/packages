// ChoutesOS default desktop (pack 327): the wallpaper "Choutes" (Choutes Night with the dark theme, Choutes Day with the light one)
// (directive §35.3.1) and the ChoutesOS taskbar (taskbar.js, below).
var wallpaper = "file:///usr/share/wallpapers/Choutes/";
var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var desktop = desktopsArray[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", wallpaper);
    desktop.writeConfig("FillMode", 2);
}

// ChoutesOS taskbar (pack 326, the owner's design): three floating islands at the bottom, the only layout.
//   left    the Menu (the ChoutesOS logo) and the search box (org.choutes.start);
//   centre  the pinned and running apps;
//   right   the tray (^ and the icons of apps), Quick Settings (Wi-Fi, sound, battery) and the clock with the bell.
// Each island is a real Plasma panel that fits its content. Used by the desktop layout of the ChoutesOS themes
// and by /usr/lib/choutes/taskbar-style (which only rebuilds it). The arguments style and keep stay for older
// callers; pins: the launchers of the centre island.
function choutesIsland(align, height) {
    var p = new Panel;
    p.location = "bottom";
    p.height = height;
    try { p.floating = true; } catch (error) {}
    // Pack 327: an island hides when a window covers it and comes back when the pointer reaches the bottom edge under it.
    p.hiding = "dodgewindows";
    try { p.alignment = align; } catch (error) { print("ChoutesOS: alignment " + error); }
    try { p.lengthMode = "fit"; } catch (error) {
        print("ChoutesOS: lengthMode " + error);
        try { p.minimumLength = 1; } catch (e2) {}
    }
    try { p.opacity = "adaptive"; } catch (error) {}
    return p;
}

function choutesTaskbar(style, pins, keep) {
    var screenHeight = 1080;
    try { screenHeight = screenGeometry(0).height; } catch (error) { print("ChoutesOS: " + error); }
    var height = screenHeight <= 800 ? 48 : 54;
    var taskPins = keep ? pins : pins.split(",").filter(function (p) {
        return /(org\.kde\.dolphin|helium|choutes-store|choutesos-settings|org\.kde\.konsole|org\.kde\.kate|org\.kde\.gwenview|choutes-task-manager|org\.choutesos\.taskmanager)\.desktop$/.test(p);
    }).join(",");

    // Left island: the Menu (logo only) and the search box.
    var left = choutesIsland("left", height);
    var start = left.addWidget("org.choutes.start");
    start.currentConfigGroup = ["General"];
    start.writeConfig("favorites", choutesPins().replace(/applications:/g, "").split(","));
    // The Meta key opens the Menu (Plasma sends it to the launcher that has a shortcut, as for Kickoff).
    start.currentConfigGroup = ["Shortcuts"];
    start.writeConfig("global", "Alt+F1");

    // Centre island: the apps.
    var centre = choutesIsland("center", height);
    var tasks = centre.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", taskPins);
    tasks.writeConfig("showOnlyCurrentDesktop", false);
    tasks.writeConfig("groupingStrategy", 1);
    tasks.writeConfig("iconSpacing", 0);   // pack 338: the apps close together
    tasks.writeConfig("maxStripes", 1);

    // Right island: the tray, Quick Settings and the clock with the notifications.
    var right = choutesIsland("right", height);
    var tray = right.addWidget("org.kde.plasma.systemtray");
    try {
        var trayBox = desktopById(tray.readConfig("SystrayContainmentId"));
        if (trayBox) {
            trayBox.currentConfigGroup = ["General"];
            trayBox.writeConfig("hiddenItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume",
                                                "org.kde.plasma.notifications", "org.kde.plasma.clipboard",
                                                "org.kde.plasma.battery", "org.kde.plasma.brightness",
                                                "org.kde.plasma.devicenotifier"]);
            trayBox.reloadConfig();
        }
    } catch (error) { print("ChoutesOS: " + error); }
    right.addWidget("org.choutes.quicksettings");
    right.addWidget("org.choutes.clock");
    return centre;
}

// The everyday apps (directive §34.1, §35.5; Helium §42.4): pinned in the Menu when installed.
function choutesPins() {
    var everyday = ["org.kde.dolphin.desktop", "helium.desktop", "choutes-store.desktop", "choutesos-settings.desktop",
                    "org.kde.konsole.desktop", "org.kde.kate.desktop", "org.kde.kcalc.desktop", "org.kde.gwenview.desktop",
                    "org.kde.haruna.desktop", "org.kde.elisa.desktop", "org.choutesos.taskmanager.desktop"];
    var pinned = [];
    for (var a = 0; a < everyday.length; a++) {
        var ok = true;
        try { if (typeof applicationExists === "function") ok = applicationExists(everyday[a]); } catch (error) {}
        if (ok) pinned.push("applications:" + everyday[a]);
    }
    return pinned.join(",");
}

// One layout only since pack 326 (the owner's design); kept for the layout script and taskbar-style.
function choutesStyle() {
    return "islands";
}

choutesTaskbar(choutesStyle(), choutesPins());
// Pack 338: the panels are locked for everyday use (no Add Widgets, Panel Configuration or Edit Mode).
locked = true;
