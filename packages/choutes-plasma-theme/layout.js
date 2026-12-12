// ChoutesOS default desktop (pack 321, in the ChoutesOS 27 design): the wallpaper Choutes-Day
// (directive §35.3.1) and the ChoutesOS taskbar (taskbar.js, below).
var wallpaper = "file:///usr/share/wallpapers/Choutes-Day/";
var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var desktop = desktopsArray[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", wallpaper);
    desktop.writeConfig("FillMode", 2);
}

// ChoutesOS taskbar (pack 321, in the ChoutesOS 27 design). One bar over the whole width at the
// bottom: the ChoutesOS Start button, the search box, Task view, the pinned and running apps, then the
// system tray, the clock with the date, and Show desktop. "win11": the Start button and the apps in the
// middle; "win10": on the left. Needs: var style ("win11" or "win10") and var pins (the launchers, or "").
// Used by the desktop layout of the ChoutesOS themes and by /usr/lib/choutes/taskbar-style.
function choutesTaskbar(style, pins) {
    var screenHeight = 1080;
    try { screenHeight = screenGeometry(0).height; } catch (error) { print("ChoutesOS: " + error); }
    var p = new Panel;
    p.location = "bottom";
    p.height = screenHeight <= 800 ? 40 : 46;
    try { p.floating = false; } catch (error) {}
    p.hiding = "none";
    try { p.lengthMode = "fill"; } catch (error) {}
    try { p.opacity = "opaque"; } catch (error) {}

    if (style !== "win10") {
        var lead = p.addWidget("org.kde.plasma.panelspacer");
        lead.currentConfigGroup = ["General"];
        lead.writeConfig("expanding", true);
    }
    var start = p.addWidget("org.kde.plasma.kickoff");
    start.currentConfigGroup = ["General"];
    start.writeConfig("icon", "choutesos");
    start.writeConfig("menuLabel", "");
    start.writeConfig("favoritesDisplay", 0);          // pinned apps as a grid
    start.writeConfig("applicationsDisplay", 1);       // all apps as a list
    start.writeConfig("primaryActions", 0);
    start.writeConfig("showActionButtonCaptions", true);
    start.writeConfig("favorites", pins.replace(/applications:/g, ""));
    p.addWidget("org.choutes.searchbox");
    p.addWidget("org.choutes.taskview");
    var tasks = p.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", pins);
    tasks.writeConfig("showOnlyCurrentDesktop", false);
    tasks.writeConfig("groupingStrategy", 1);
    tasks.writeConfig("iconSpacing", 1);
    tasks.writeConfig("maxStripes", 1);
    var trail = p.addWidget("org.kde.plasma.panelspacer");
    trail.currentConfigGroup = ["General"];
    trail.writeConfig("expanding", true);
    p.addWidget("org.kde.plasma.systemtray");
    var clock = p.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", "true");
    clock.writeConfig("dateDisplayFormat", "BelowTime");
    clock.writeConfig("dateFormat", "shortDate");
    clock.writeConfig("use24hFormat", 2);
    p.addWidget("org.kde.plasma.showdesktop");
    return p;
}

// The everyday apps (directive §34.1, §35.5; Helium §42.4), pinned when installed.
function choutesPins() {
    var everyday = ["org.kde.dolphin.desktop", "helium.desktop", "choutes-store.desktop", "choutesos-settings.desktop",
                    "org.kde.konsole.desktop", "org.kde.kate.desktop", "org.kde.kcalc.desktop", "org.kde.gwenview.desktop",
                    "org.kde.haruna.desktop", "org.kde.elisa.desktop", "choutes-task-manager.desktop"];
    var pinned = [];
    for (var a = 0; a < everyday.length; a++) {
        var ok = true;
        try { if (typeof applicationExists === "function") ok = applicationExists(everyday[a]); } catch (error) {}
        if (ok) pinned.push("applications:" + everyday[a]);
    }
    return pinned.join(",");
}

// The style chosen in ChoutesOS Setup (/etc/xdg/choutesrc) or later in Settings (~/.config/choutesrc).
function choutesStyle() {
    var style = "win11";
    try {
        var cfg = ConfigFile("choutesrc");
        cfg.group = "Setup";
        var value = String(cfg.readEntry("TaskbarStyle"));
        if (value === "win10" || value === "win11") style = value;
    } catch (error) { print("ChoutesOS: " + error); }
    return style;
}

choutesTaskbar(choutesStyle(), choutesPins());
