// ChoutesOS Settings: KcmView shows a KDE settings module (KCM) inside the ChoutesOS Settings window, as KDE's own
// System Settings does: the module is loaded with KCMUtils into the same QML engine, its pages are shown one at a
// time (Back returns), and Apply, Reset and Defaults call the module. Modules that still use QtWidgets cannot be
// placed in a QML window: status "widgets" tells the page to offer them in their own window.
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QList>
#include <QPointer>
#include <QQmlExtensionPlugin>
#include <QQuickItem>
#include <QString>

class KQuickConfigModule;

class KcmView : public QQuickItem
{
    Q_OBJECT
    Q_PROPERTY(QString module READ module WRITE setModule NOTIFY moduleChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(QString errorText READ errorText NOTIFY statusChanged)
    Q_PROPERTY(QString title READ title NOTIFY statusChanged)
    Q_PROPERTY(bool hasApply READ hasApply NOTIFY statusChanged)
    Q_PROPERTY(bool hasDefaults READ hasDefaults NOTIFY statusChanged)
    Q_PROPERTY(bool needsSave READ needsSave NOTIFY needsSaveChanged)
    Q_PROPERTY(bool representsDefaults READ representsDefaults NOTIFY representsDefaultsChanged)
    Q_PROPERTY(int depth READ depth NOTIFY depthChanged)

public:
    explicit KcmView(QQuickItem *parent = nullptr);
    ~KcmView() override;

    QString module() const { return m_module; }
    void setModule(const QString &module);
    QString status() const { return m_status; }
    QString errorText() const { return m_error; }
    QString title() const { return m_title; }
    bool hasApply() const;
    bool hasDefaults() const;
    bool needsSave() const;
    bool representsDefaults() const;
    int depth() const { return m_pages.size(); }

    Q_INVOKABLE void save();
    Q_INVOKABLE void load();
    Q_INVOKABLE void defaults();
    Q_INVOKABLE void back();

Q_SIGNALS:
    void moduleChanged();
    void statusChanged();
    void needsSaveChanged();
    void representsDefaultsChanged();
    void depthChanged();

protected:
    void geometryChange(const QRectF &newGeometry, const QRectF &oldGeometry) override;
    void componentComplete() override;

private:
    void unload();
    void loadModule();
    void addPage(QQuickItem *page);
    void layoutPages();
    void setStatus(const QString &status, const QString &error = QString());

    QString m_module;
    QString m_status;
    QString m_error;
    QString m_title;
    bool m_complete = false;
    QPointer<KQuickConfigModule> m_kcm;
    QList<QPointer<QQuickItem>> m_pages;
};

class KcmHostPlugin : public QQmlExtensionPlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)
public:
    void registerTypes(const char *uri) override;
};
