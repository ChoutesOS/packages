// ChoutesOS default desktop: the ChoutesOS wallpaper (white contour lines with ChoutesOS
// Light, black ones with ChoutesOS Dark) and one floating bottom panel.

var wallpaper = "file:///usr/share/wallpapers/ChoutesOS/";
var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var desktop = desktopsArray[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", wallpaper);
}

var panel = new Panel;
panel.location = "bottom";
panel.floating = true;
// The panel follows the size of the screen (in logical pixels, after scaling), so that it is
// never too large on small screens and laptops: 40 up to 800 pixels high, 42 up to 1080
// (1080p, and 1440p scaled by 1.25 or more), 44 up to 1440, and 48 above.
var screenHeight = 1080;
try {
    screenHeight = screenGeometry(panel.screen).height;
} catch (error) {
    print("ChoutesOS: " + error);
}
panel.height = screenHeight <= 800 ? 40 : screenHeight <= 1080 ? 42 : screenHeight <= 1440 ? 44 : 48;

// The white one-colour ChoutesOS mark on the menu button, and the favourites of the menu.
var launcher = panel.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "choutesos-menu");
launcher.writeConfig("favorites", "helium.desktop,org.kde.dolphin.desktop,steam.desktop,"
    + "choutesos-store.desktop,choutesos-welcome.desktop,systemsettings.desktop,"
    + "org.kde.konsole.desktop,org.kde.kate.desktop,com.spotify.Client.desktop,vesktop.desktop,"
    + "com.rtosta.zapzap.desktop,org.kde.spectacle.desktop,org.kde.gwenview.desktop,"
    + "org.kde.okular.desktop,org.kde.kcalc.desktop,choutesos-drivers.desktop");

var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", "applications:org.kde.dolphin.desktop,applications:helium.desktop,applications:org.kde.konsole.desktop,applications:steam.desktop,applications:choutesos-store.desktop,applications:systemsettings.desktop");

panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");

var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateDisplayFormat", "BelowTime");

panel.addWidget("org.kde.plasma.showdesktop");
