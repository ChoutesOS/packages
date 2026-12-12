// ChoutesOS authentication dialog (polkit agent). One request at a time: the window shows what asks, the user whose
// password is wanted and the password field; polkit itself checks the password (PAM) through the session.
// SPDX-License-Identifier: GPL-3.0-or-later
#include "listener.h"

#include <PolkitQt1/ActionDescription>
#include <PolkitQt1/Authority>

#include <QFile>
#include <QFileInfo>
#include <QQuickWindow>

#include <pwd.h>
#include <sys/types.h>
#include <unistd.h>

AuthListener::AuthListener(QObject *parent)
    : PolkitQt1::Agent::Listener(parent)
{
}

void AuthListener::setWindow(QQuickWindow *window)
{
    m_window = window;
}

static uid_t uidOf(const PolkitQt1::Identity &identity, bool *ok)
{
    const QString text = identity.toString();          // "unix-user:1000"
    *ok = false;
    if (!text.startsWith(QLatin1String("unix-user:")))
        return 0;
    return static_cast<uid_t>(text.mid(10).toUInt(ok));
}

void AuthListener::chooseIdentity(const PolkitQt1::Identity::List &identities)
{
    // The user of this session when polkit accepts that user, otherwise the first one polkit offers.
    m_identity = identities.isEmpty() ? PolkitQt1::Identity() : identities.first();
    for (const PolkitQt1::Identity &identity : identities) {
        bool ok = false;
        if (uidOf(identity, &ok) == getuid() && ok) {
            m_identity = identity;
            break;
        }
    }
    bool ok = false;
    const uid_t uid = uidOf(m_identity, &ok);
    m_userLogin.clear();
    m_userName.clear();
    m_userPicture.clear();
    if (ok) {
        if (const struct passwd *pw = getpwuid(uid)) {
            m_userLogin = QString::fromLocal8Bit(pw->pw_name);
            m_userName = QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
            const QString face = QString::fromLocal8Bit(pw->pw_dir) + QLatin1String("/.face.icon");
            const QString accounts = QLatin1String("/var/lib/AccountsService/icons/") + m_userLogin;
            if (QFileInfo(accounts).isReadable())
                m_userPicture = accounts;
            else if (QFileInfo(face).isReadable())
                m_userPicture = face;
        }
    }
    if (m_userName.isEmpty())
        m_userName = m_userLogin.isEmpty() ? m_identity.toString() : m_userLogin;
}

void AuthListener::initiateAuthentication(const QString &actionId, const QString &message, const QString &iconName,
                                          const PolkitQt1::Details &details, const QString &cookie,
                                          const PolkitQt1::Identity::List &identities,
                                          PolkitQt1::Agent::AsyncResult *result)
{
    if (m_active) {
        // One question at a time; polkit tells the app that it was not allowed.
        result->setError(QStringLiteral("Another authentication is in progress."));
        result->setCompleted();
        return;
    }
    m_active = true;
    m_cancelled = false;
    m_result = result;
    m_cookie = cookie;
    m_actionId = actionId;
    m_message = message;
    m_iconName = iconName;
    m_error.clear();
    m_prompt.clear();
    m_waiting = false;

    // What asks: the description and the vendor of the polkit action (installed on this computer), and the program
    // that pkexec runs, if any.
    m_appName = message;
    m_publisher.clear();
    const PolkitQt1::ActionDescription::List actions = PolkitQt1::Authority::instance()->enumerateActionsSync();
    for (const PolkitQt1::ActionDescription &action : actions) {
        if (action.actionId() == actionId) {
            if (!action.description().isEmpty())
                m_appName = action.description();
            m_publisher = action.vendorName();
            if (m_iconName.isEmpty())
                m_iconName = action.iconName();
            break;
        }
    }
    m_program = details.lookup(QStringLiteral("command_line"));
    if (m_program.isEmpty())
        m_program = details.lookup(QStringLiteral("program"));
    if (m_iconName.isEmpty())
        m_iconName = QStringLiteral("dialog-password");

    chooseIdentity(identities);
    Q_EMIT clearField();
    Q_EMIT changed();
    startSession();
    if (m_window) {
        m_window->show();
        m_window->raise();
        m_window->requestActivate();
    }
}

void AuthListener::startSession()
{
    if (m_session) {
        m_session->deleteLater();
        m_session = nullptr;
    }
    m_session = new PolkitQt1::Agent::Session(m_identity, m_cookie, m_result, this);
    connect(m_session.data(), &PolkitQt1::Agent::Session::request, this, &AuthListener::onRequest);
    connect(m_session.data(), &PolkitQt1::Agent::Session::completed, this, &AuthListener::onCompleted);
    connect(m_session.data(), &PolkitQt1::Agent::Session::showError, this, &AuthListener::onShowError);
    connect(m_session.data(), &PolkitQt1::Agent::Session::showInfo, this, &AuthListener::onShowInfo);
    m_session->initiate();
}

void AuthListener::onRequest(const QString &request, bool echo)
{
    m_prompt = request;
    m_echo = echo;
    m_waiting = true;
    Q_EMIT changed();
}

void AuthListener::onCompleted(bool gainedAuthorization)
{
    m_waiting = false;
    if (gainedAuthorization || m_cancelled) {
        finish();
        return;
    }
    // A wrong password: ask again with a new session (as KDE's own agent does).
    m_error = QStringLiteral("The password is incorrect. Try again.");
    Q_EMIT clearField();
    Q_EMIT changed();
    startSession();
}

void AuthListener::onShowError(const QString &text)
{
    m_error = text;
    Q_EMIT changed();
}

void AuthListener::onShowInfo(const QString &text)
{
    m_error = text;
    Q_EMIT changed();
}

void AuthListener::submit(const QString &response)
{
    if (!m_session || !m_waiting)
        return;
    m_waiting = false;
    m_error.clear();
    Q_EMIT changed();
    m_session->setResponse(response);
}

void AuthListener::cancel()
{
    if (!m_active)
        return;
    m_cancelled = true;
    if (m_session)
        m_session->cancel();
    finish();
}

void AuthListener::cancelAuthentication()
{
    // polkit gave up (the app closed, a time-out): close the window.
    m_cancelled = true;
    if (m_session)
        m_session->cancel();
    finish();
}

void AuthListener::finish()
{
    if (!m_active)
        return;
    if (m_result) {
        m_result->setCompleted();
        m_result = nullptr;
    }
    if (m_session) {
        m_session->deleteLater();
        m_session = nullptr;
    }
    m_active = false;
    m_waiting = false;
    m_prompt.clear();
    m_error.clear();
    Q_EMIT clearField();
    Q_EMIT changed();
    if (m_window)
        m_window->hide();
}

bool AuthListener::initiateAuthenticationFinish()
{
    return true;
}
