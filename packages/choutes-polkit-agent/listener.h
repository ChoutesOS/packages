// ChoutesOS authentication dialog (polkit agent): the listener that polkit asks when an app needs the administrator.
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QPointer>
#include <QString>
#include <QStringList>

#include <PolkitQt1/Agent/Listener>
#include <PolkitQt1/Agent/Session>
#include <PolkitQt1/Details>
#include <PolkitQt1/Identity>

class QQuickWindow;

class AuthListener : public PolkitQt1::Agent::Listener
{
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY changed)
    Q_PROPERTY(QString title READ title NOTIFY changed)
    Q_PROPERTY(QString appName READ appName NOTIFY changed)
    Q_PROPERTY(QString publisher READ publisher NOTIFY changed)
    Q_PROPERTY(QString program READ program NOTIFY changed)
    Q_PROPERTY(QString iconName READ iconName NOTIFY changed)
    Q_PROPERTY(QString actionId READ actionId NOTIFY changed)
    Q_PROPERTY(QString message READ message NOTIFY changed)
    Q_PROPERTY(QString userName READ userName NOTIFY changed)
    Q_PROPERTY(QString userLogin READ userLogin NOTIFY changed)
    Q_PROPERTY(QString userPicture READ userPicture NOTIFY changed)
    Q_PROPERTY(QString prompt READ prompt NOTIFY changed)
    Q_PROPERTY(bool echo READ echo NOTIFY changed)
    Q_PROPERTY(QString error READ error NOTIFY changed)
    Q_PROPERTY(bool waiting READ waiting NOTIFY changed)

public:
    explicit AuthListener(QObject *parent = nullptr);
    void setWindow(QQuickWindow *window);

    bool active() const { return m_active; }
    QString title() const { return m_title; }
    QString appName() const { return m_appName; }
    QString publisher() const { return m_publisher; }
    QString program() const { return m_program; }
    QString iconName() const { return m_iconName; }
    QString actionId() const { return m_actionId; }
    QString message() const { return m_message; }
    QString userName() const { return m_userName; }
    QString userLogin() const { return m_userLogin; }
    QString userPicture() const { return m_userPicture; }
    QString prompt() const { return m_prompt; }
    bool echo() const { return m_echo; }
    QString error() const { return m_error; }
    bool waiting() const { return m_waiting; }

    Q_INVOKABLE void submit(const QString &response);
    Q_INVOKABLE void cancel();

Q_SIGNALS:
    void changed();
    void clearField();

public Q_SLOTS:
    void initiateAuthentication(const QString &actionId, const QString &message, const QString &iconName,
                                const PolkitQt1::Details &details, const QString &cookie,
                                const PolkitQt1::Identity::List &identities,
                                PolkitQt1::Agent::AsyncResult *result) override;
    bool initiateAuthenticationFinish() override;
    void cancelAuthentication() override;

private Q_SLOTS:
    void onRequest(const QString &request, bool echo);
    void onCompleted(bool gainedAuthorization);
    void onShowError(const QString &text);
    void onShowInfo(const QString &text);

private:
    void startSession();
    void finish();
    void chooseIdentity(const PolkitQt1::Identity::List &identities);

    QPointer<QQuickWindow> m_window;
    QPointer<PolkitQt1::Agent::Session> m_session;
    PolkitQt1::Agent::AsyncResult *m_result = nullptr;
    PolkitQt1::Identity m_identity;
    QString m_cookie;
    bool m_active = false;
    bool m_cancelled = false;
    bool m_waiting = false;
    bool m_echo = false;
    QString m_title, m_appName, m_publisher, m_program, m_iconName, m_actionId, m_message;
    QString m_userName, m_userLogin, m_userPicture, m_prompt, m_error;
};
