# ChoutesOS Settings: the QML type that shows a KDE settings module inside the Settings window (org.choutes.kcmhost).
# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.16)
project(choutes-kcmhost VERSION 1.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick)
find_package(KF6CoreAddons REQUIRED)
find_package(KF6KCMUtils REQUIRED)
add_library(choutes_kcmhostplugin MODULE kcmhost.cpp kcmhost.h)
target_link_libraries(choutes_kcmhostplugin PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick
                      KF6::CoreAddons KF6::KCMUtilsCore KF6::KCMUtilsQuick)
set(QMLDIR "lib/qt6/qml/org/choutes/kcmhost")
install(TARGETS choutes_kcmhostplugin LIBRARY DESTINATION ${QMLDIR})
install(FILES qmldir DESTINATION ${QMLDIR})
