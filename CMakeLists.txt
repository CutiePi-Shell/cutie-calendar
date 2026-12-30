cmake_minimum_required(VERSION 3.16)
project(cutie-calendar VERSION 1.0 LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

include(GNUInstallDirs)

find_package(Qt6 REQUIRED COMPONENTS Core Quick Qml)

qt_standard_project_setup()

set(cutie-calendar_SOURCES
    src/main.cpp
)

qt_add_resources(APP_RESOURCES
    ${CMAKE_SOURCE_DIR}/src/qml/qml.qrc
)

qt_add_executable(cutie-calendar ${cutie-calendar_SOURCES} ${APP_RESOURCES})

target_include_directories(cutie-calendar PUBLIC src)

target_link_libraries(cutie-calendar PUBLIC Qt::Core Qt::Quick Qt::Qml)

install(TARGETS cutie-calendar RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}")
install(FILES cutie-calendar.desktop DESTINATION "${CMAKE_INSTALL_DATADIR}/applications")
install(FILES cutie-calendar.svg DESTINATION "${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps")
