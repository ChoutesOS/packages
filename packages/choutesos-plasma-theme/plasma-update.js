// ChoutesOS: runs once for every user, when Plasma starts after the update to
// choutesos-plasma-theme 0.8.0.
// 1. A desktop with the ChoutesOS Contour wallpaper (black or white) gets the ChoutesOS
//    wallpaper, which follows light and dark: ChoutesOS Light shows the white contour lines,
//    ChoutesOS Dark the black ones. Other wallpapers are not changed.
// 2. The application menu gets more favourites (added after the ones already there).
// 3. Users who still have the Breeze window decoration of the first release get the
//    ChoutesOS window decoration (ChoutesOS Light with light colours), and users of ChoutesOS
//    Light get its light login splash. Both apply at the next login.

var wallpaper = "file:///usr/share/wallpapers/ChoutesOS/";
var all = desktops();
for (var i = 0; i < all.length; i++) {
    var desktop = all[i];
    if (desktop.wallpaperPlugin !== "org.kde.image")
        continue;
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    var image = String(desktop.readConfig("Image", ""));
    if (image.indexOf("ChoutesOS-Contour-Black") >= 0 || image.indexOf("ChoutesOS-Contour-White") >= 0)
        desktop.writeConfig("Image", wallpaper);
}

var favorites = "preferred://browser,preferred://filemanager,steam.desktop,"
    + "io.github.kolunmi.Bazaar.desktop,choutesos-software-update.desktop,systemsettings.desktop,"
    + "org.kde.konsole.desktop,org.kde.kate.desktop,com.spotify.Client.desktop,vesktop.desktop,"
    + "com.rtosta.zapzap.desktop,org.kde.spectacle.desktop,org.kde.gwenview.desktop,"
    + "org.kde.okular.desktop,org.kde.kcalc.desktop,choutesos-drivers.desktop";
var bars = panels();
for (var p = 0; p < bars.length; p++) {
    var menus = bars[p].widgets("org.kde.plasma.kickoff");
    for (var m = 0; m < menus.length; m++) {
        menus[m].currentConfigGroup = ["General"];
        menus[m].writeConfig("favorites", favorites);
        // The menu adds these favourites to its own list the next time it loads.
        menus[m].writeConfig("favoritesPortedToKAstats", "false");
    }
}

try {
    var scheme = String(ConfigFile("kdeglobals", "General").readEntry("ColorScheme"));
    var light = scheme.indexOf("Light") >= 0;
    var deco = ConfigFile("kwinrc", "org.kde.kdecoration2");
    var library = String(deco.readEntry("library"));
    if (library === "" || library === "undefined" || library === "org.kde.breeze") {
        deco.writeEntry("library", "org.kde.kwin.aurorae");
        deco.writeEntry("theme", light ? "__aurorae__svg__ChoutesOS-Light" : "__aurorae__svg__ChoutesOS");
    }
    var splash = ConfigFile("ksplashrc", "KSplash");
    if (light && String(splash.readEntry("Theme")) === "org.choutesos.desktop")
        splash.writeEntry("Theme", "org.choutesos.light.desktop");
} catch (error) {
    print("ChoutesOS: " + error);
}
