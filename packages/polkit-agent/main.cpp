// ChoutesOS authentication dialog (polkit agent): registers with polkit for this session and shows Dialog.qml when an
// app needs the administrator. Exits with an error when it cannot register, so that KDE's own agent takes over.
// SPDX-License-Identifier: GPL-3.0-or-later
#include "listener.h"

#include <PolkitQt1/Subject>

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QUrl>

#include <cstdio>
#include <unistd.h>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("choutes-polkit-agent"));
    app.setDesktopFileName(QStringLiteral("choutes-polkit-agent"));
    app.setQuitOnLastWindowClosed(false);

    AuthListener listener;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("auth"), &listener);
    const QString qml = qEnvironmentVariableIsSet("CHOUTES_POLKIT_QML")
        ? qEnvironmentVariable("CHOUTES_POLKIT_QML") : QStringLiteral("/usr/share/choutes/polkit/Dialog.qml");
    engine.load(QUrl::fromLocalFile(qml));
    if (engine.rootObjects().isEmpty()) {
        std::fprintf(stderr, "choutes-polkit-agent: the dialog %s could not be loaded\n", qPrintable(qml));
        return 1;
    }
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (!window) {
        std::fprintf(stderr, "choutes-polkit-agent: the dialog is not a window\n");
        return 1;
    }
    listener.setWindow(window);

    PolkitQt1::UnixSessionSubject session(getpid());
    if (!listener.registerListener(session, QStringLiteral("/org/choutes/PolicyKit1/AuthenticationAgent"))) {
        std::fprintf(stderr, "choutes-polkit-agent: could not register with polkit (another agent runs?)\n");
        return 1;
    }
    return app.exec();
}
