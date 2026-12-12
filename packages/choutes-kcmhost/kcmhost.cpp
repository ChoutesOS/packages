// ChoutesOS Settings: KDE settings modules inside the Settings window (see kcmhost.h).
// SPDX-License-Identifier: GPL-3.0-or-later
#include "kcmhost.h"

#include <KPluginMetaData>
#include <KQuickConfigModule>
#include <KQuickConfigModuleLoader>

#include <QQmlEngine>
#include <QtQml>

#include <memory>

KcmView::KcmView(QQuickItem *parent)
    : QQuickItem(parent)
{
    setFlag(ItemHasContents, false);
    setClip(true);
}

KcmView::~KcmView()
{
    unload();
}

void KcmView::setModule(const QString &module)
{
    if (module == m_module)
        return;
    m_module = module;
    Q_EMIT moduleChanged();
    if (m_complete)
        loadModule();
}

void KcmView::componentComplete()
{
    QQuickItem::componentComplete();
    m_complete = true;
    if (!m_module.isEmpty())
        loadModule();
}

void KcmView::setStatus(const QString &status, const QString &error)
{
    m_status = status;
    m_error = error;
    Q_EMIT statusChanged();
    Q_EMIT needsSaveChanged();
    Q_EMIT representsDefaultsChanged();
}

void KcmView::unload()
{
    for (const QPointer<QQuickItem> &page : std::as_const(m_pages)) {
        if (page) {
            page->setVisible(false);
            page->setParentItem(nullptr);
        }
    }
    m_pages.clear();
    if (m_kcm) {
        disconnect(m_kcm.data(), nullptr, this, nullptr);
        m_kcm->deleteLater();
        m_kcm = nullptr;
    }
}

static KPluginMetaData findModule(const QString &id, bool *widgets)
{
    *widgets = false;
    const QStringList quick = {QStringLiteral("plasma/kcms/systemsettings"), QStringLiteral("plasma/kcms/kinfocenter"),
                               QStringLiteral("plasma/kcms")};
    for (const QString &dir : quick) {
        const KPluginMetaData md = KPluginMetaData::findPluginById(dir, id);
        if (md.isValid())
            return md;
    }
    const QStringList widgetDirs = {QStringLiteral("plasma/kcms/systemsettings_qwidgets"),
                                    QStringLiteral("plasma/kcms/kinfocenter_qwidgets")};
    for (const QString &dir : widgetDirs) {
        const KPluginMetaData md = KPluginMetaData::findPluginById(dir, id);
        if (md.isValid()) {
            *widgets = true;
            return md;
        }
    }
    return KPluginMetaData();
}

void KcmView::loadModule()
{
    unload();
    Q_EMIT depthChanged();
    m_title.clear();
    if (m_module.isEmpty()) {
        setStatus(QString());
        return;
    }
    bool widgets = false;
    const KPluginMetaData md = findModule(m_module, &widgets);
    if (!md.isValid()) {
        setStatus(QStringLiteral("missing"), QStringLiteral("This settings module is not installed."));
        return;
    }
    m_title = md.name();
    if (widgets) {
        setStatus(QStringLiteral("widgets"));
        return;
    }
    QQmlEngine *engine = qmlEngine(this);
    if (!engine) {
        setStatus(QStringLiteral("error"), QStringLiteral("No QML engine."));
        return;
    }
    // The engine belongs to the Settings window; the module only uses it (no ownership).
    std::shared_ptr<QQmlEngine> shared(engine, [](QQmlEngine *) {});
    const auto result = KQuickConfigModuleLoader::loadModule(md, this, QVariantList(), shared);
    if (!result) {
        setStatus(QStringLiteral("error"), result.errorString);
        return;
    }
    m_kcm = result.plugin;
    connect(m_kcm.data(), &KQuickConfigModule::needsSaveChanged, this, &KcmView::needsSaveChanged);
    connect(m_kcm.data(), &KQuickConfigModule::representsDefaultsChanged, this, &KcmView::representsDefaultsChanged);
    connect(m_kcm.data(), &KQuickConfigModule::pagePushed, this, &KcmView::addPage);
    connect(m_kcm.data(), &KQuickConfigModule::pageRemoved, this, [this]() {
        if (m_pages.size() > 1) {
            QPointer<QQuickItem> last = m_pages.takeLast();
            if (last) {
                last->setVisible(false);
                last->setParentItem(nullptr);
            }
            layoutPages();
            Q_EMIT depthChanged();
        }
    });
    m_kcm->load();
    QQuickItem *ui = m_kcm->mainUi();
    if (!ui) {
        setStatus(QStringLiteral("error"), QStringLiteral("The settings module has no page."));
        unload();
        return;
    }
    addPage(ui);
    setStatus(QStringLiteral("ready"));
}

void KcmView::addPage(QQuickItem *page)
{
    if (!page)
        return;
    page->setParentItem(this);
    m_pages.append(page);
    layoutPages();
    Q_EMIT depthChanged();
}

void KcmView::layoutPages()
{
    // Only the last page is shown, over the whole area (as one column of System Settings).
    for (int i = 0; i < m_pages.size(); ++i) {
        QQuickItem *page = m_pages.at(i);
        if (!page)
            continue;
        page->setPosition(QPointF(0, 0));
        page->setSize(size());
        page->setVisible(i == m_pages.size() - 1);
    }
}

void KcmView::geometryChange(const QRectF &newGeometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(newGeometry, oldGeometry);
    layoutPages();
}

bool KcmView::hasApply() const
{
    return m_kcm && m_kcm->buttons().testFlag(KQuickConfigModule::Apply);
}

bool KcmView::hasDefaults() const
{
    return m_kcm && m_kcm->buttons().testFlag(KQuickConfigModule::Default);
}

bool KcmView::needsSave() const
{
    return m_kcm && m_kcm->needsSave();
}

bool KcmView::representsDefaults() const
{
    return m_kcm && m_kcm->representsDefaults();
}

void KcmView::save()
{
    if (m_kcm)
        m_kcm->save();
}

void KcmView::load()
{
    if (m_kcm)
        m_kcm->load();
}

void KcmView::defaults()
{
    if (m_kcm)
        m_kcm->defaults();
}

void KcmView::back()
{
    if (m_kcm && m_pages.size() > 1)
        m_kcm->pop();
}

void KcmHostPlugin::registerTypes(const char *uri)
{
    qmlRegisterType<KcmView>(uri, 1, 0, "KcmView");
}
