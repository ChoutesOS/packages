#!/usr/bin/env python3
"""ChoutesOS Files: build Dolphin's version control interface (libdolphinvcs, the DolphinVcs CMake package and its
headers) inside the tree again, as upstream Dolphin does. On Arch Linux it is part of the dolphin package, which Files
replaces, so the version control plugins of dolphin-plugins keep loading. files-vcs.py FILES-TREE"""
import sys
from pathlib import Path

root = Path(sys.argv[1])
top = root / "CMakeLists.txt"
t = top.read_text(encoding="utf-8")
a = t.index("find_package(DolphinVcs REQUIRED)")
b = t.index(")", t.index("set_package_properties(DolphinVcs", a)) + 1
t = t[:a] + '''# ChoutesOS: the version control interface is built here, as in upstream Dolphin.
ecm_setup_version(${RELEASE_SERVICE_VERSION} VARIABLE_PREFIX DOLPHINVCS
                  VERSION_HEADER "${CMAKE_CURRENT_BINARY_DIR}/src/dolphinvcs_version.h"
                  PACKAGE_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/DolphinVcsConfigVersion.cmake"
                  SOVERSION 6
)''' + t[b:]
marker = "# ChoutesOS: no DolphinVcs CMake package, no development headers."
i = t.index(marker)
t = t[:i] + '''set(CMAKECONFIG_INSTALL_DIR "${KDE_INSTALL_CMAKEPACKAGEDIR}/DolphinVcs")
configure_package_config_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/DolphinVcsConfig.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/DolphinVcsConfig.cmake"
    INSTALL_DESTINATION ${CMAKECONFIG_INSTALL_DIR}
)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/DolphinVcsConfig.cmake" "${CMAKE_CURRENT_BINARY_DIR}/DolphinVcsConfigVersion.cmake"
        DESTINATION "${CMAKECONFIG_INSTALL_DIR}" COMPONENT Devel)
install(EXPORT DolphinVcsTargets DESTINATION "${CMAKECONFIG_INSTALL_DIR}" FILE DolphinVcsTargets.cmake)

''' + t[i:]
top.write_text(t, encoding="utf-8")

src = root / "src" / "CMakeLists.txt"
s = src.read_text(encoding="utf-8")
anchor = "add_library(dolphinprivate SHARED)"
s = s.replace(anchor, '''add_library(dolphinvcs SHARED)
add_library(DolphinVcs ALIAS dolphinvcs)
target_sources(dolphinvcs PRIVATE views/versioncontrol/kversioncontrolplugin.cpp)
generate_export_header(dolphinvcs BASE_NAME dolphinvcs)
target_include_directories(dolphinvcs PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/views/versioncontrol>"
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}>"
    "$<INSTALL_INTERFACE:${KDE_INSTALL_INCLUDEDIR}/Dolphin>")
target_link_libraries(dolphinvcs PUBLIC Qt6::Widgets KF6::KIOCore)
set_target_properties(dolphinvcs PROPERTIES VERSION ${DOLPHINVCS_VERSION} SOVERSION ${DOLPHINVCS_SOVERSION} EXPORT_NAME DolphinVcs)
install(TARGETS dolphinvcs EXPORT DolphinVcsTargets ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
install(FILES views/versioncontrol/kversioncontrolplugin.h ${CMAKE_CURRENT_BINARY_DIR}/dolphinvcs_export.h
        DESTINATION ${KDE_INSTALL_INCLUDEDIR}/Dolphin COMPONENT Devel)

''' + anchor, 1)
if s.count("add_library(dolphinvcs SHARED)") != 1:
    sys.exit("files-vcs: the library could not be added")
src.write_text(s, encoding="utf-8")
print("files-vcs: libdolphinvcs is built with Files")
