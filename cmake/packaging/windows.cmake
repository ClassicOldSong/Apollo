# windows specific packaging
install(TARGETS sunshine RUNTIME DESTINATION "." COMPONENT application)

# Hardening: include zlib1.dll (loaded via LoadLibrary() in openssl's libcrypto.a)
install(FILES "${ZLIB}" DESTINATION "." COMPONENT application)

# Zako Virtual Mouse driver and nefcon helper (pinned release assets).
set(ZAKO_STAGE_DIR "${CMAKE_BINARY_DIR}/zako-vmouse")
set(ZAKO_DRIVER_DIR "${ZAKO_STAGE_DIR}/driver")
set(NEFCON_ARCHIVE "${ZAKO_STAGE_DIR}/nefcon_v1.18.74.zip")
file(MAKE_DIRECTORY "${ZAKO_DRIVER_DIR}")

set(ZAKO_RELEASE_URL "https://github.com/AlkaidLab/zako-vmouse-release/releases/download/v1.3.2")
foreach(ZAKO_ASSET IN ITEMS
        "ZakoVirtualMouse.cat|9e2118bc24f3d4d4382197d81a02c0924e85c7546385c8d678a4b5c025d2543c"
        "ZakoVirtualMouse.cer|5345f6ee35a9907c84e96e5f4575e8950a498513b35685f1811185f8b44868b7"
        "ZakoVirtualMouse.dll|d85afe625e100e1d702737e153ad995a8cce21d5f264170d13781fb392e98ce4"
        "ZakoVirtualMouse.inf|0c42096ad1321ac6bc1c8b398ac3f6c3df990b1d7c4cccd9da3c1ec2c54e7fbd")
    string(REPLACE "|" ";" ZAKO_ASSET_PARTS "${ZAKO_ASSET}")
    list(GET ZAKO_ASSET_PARTS 0 ZAKO_ASSET_NAME)
    list(GET ZAKO_ASSET_PARTS 1 ZAKO_ASSET_HASH)
    file(DOWNLOAD
            "${ZAKO_RELEASE_URL}/${ZAKO_ASSET_NAME}"
            "${ZAKO_DRIVER_DIR}/${ZAKO_ASSET_NAME}"
            EXPECTED_HASH "SHA256=${ZAKO_ASSET_HASH}"
            TLS_VERIFY ON
            TIMEOUT 60
            STATUS ZAKO_DOWNLOAD_STATUS)
    list(GET ZAKO_DOWNLOAD_STATUS 0 ZAKO_DOWNLOAD_CODE)
    if(NOT ZAKO_DOWNLOAD_CODE EQUAL 0)
        message(FATAL_ERROR "Failed to download pinned Zako asset ${ZAKO_ASSET_NAME}: ${ZAKO_DOWNLOAD_STATUS}")
    endif()
endforeach()

file(DOWNLOAD
        "https://github.com/nefarius/nefcon/releases/download/v1.18.74/nefcon_v1.18.74.zip"
        "${NEFCON_ARCHIVE}"
        EXPECTED_HASH "SHA256=625abcdea9e84577d094ab65a8542c9977eb50f2371d216961af01cf4901f172"
        TLS_VERIFY ON
        TIMEOUT 60
        STATUS NEFCON_DOWNLOAD_STATUS)
list(GET NEFCON_DOWNLOAD_STATUS 0 NEFCON_DOWNLOAD_CODE)
if(NOT NEFCON_DOWNLOAD_CODE EQUAL 0)
    message(FATAL_ERROR "Failed to download pinned nefcon archive: ${NEFCON_DOWNLOAD_STATUS}")
endif()
set(NEFCON_EXTRACT_DIR "${ZAKO_STAGE_DIR}/nefcon")
file(ARCHIVE_EXTRACT INPUT "${NEFCON_ARCHIVE}" DESTINATION "${NEFCON_EXTRACT_DIR}")
file(GLOB_RECURSE NEFCONW_CANDIDATES "${NEFCON_EXTRACT_DIR}/x64/nefconw.exe")
if(NOT NEFCONW_CANDIDATES)
    message(FATAL_ERROR "Pinned nefcon archive did not contain x64/nefconw.exe")
endif()
list(GET NEFCONW_CANDIDATES 0 NEFCONW_EXE)

install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/vmouse/"
        DESTINATION "scripts/vmouse"
        COMPONENT assets
        PATTERN "driver" EXCLUDE)
install(FILES
        "${ZAKO_DRIVER_DIR}/ZakoVirtualMouse.cat"
        "${ZAKO_DRIVER_DIR}/ZakoVirtualMouse.cer"
        "${ZAKO_DRIVER_DIR}/ZakoVirtualMouse.dll"
        "${ZAKO_DRIVER_DIR}/ZakoVirtualMouse.inf"
        DESTINATION "scripts/vmouse/driver"
        COMPONENT assets)
install(FILES "${NEFCONW_EXE}"
        DESTINATION "tools"
        COMPONENT application)

# ViGEmBus installer
set(VIGEMBUS_INSTALLER "${CMAKE_BINARY_DIR}/vigembus_installer.exe")
file(DOWNLOAD
        "https://github.com/nefarius/ViGEmBus/releases/download/v1.21.442.0/ViGEmBus_1.21.442_x64_x86_arm64.exe"
        ${VIGEMBUS_INSTALLER}
        SHOW_PROGRESS
        EXPECTED_HASH SHA256=155c50f1eec07bdc28d2f61a3e3c2c6c132fee7328412de224695f89143316bc
        TIMEOUT 60
)
install(FILES ${VIGEMBUS_INSTALLER}
        DESTINATION "scripts"
        RENAME "vigembus_installer.exe"
        COMPONENT gamepad)

# Adding tools
install(TARGETS dxgi-info RUNTIME DESTINATION "tools" COMPONENT dxgi)
install(TARGETS audio-info RUNTIME DESTINATION "tools" COMPONENT audio)

# Mandatory tools
install(TARGETS sunshinesvc RUNTIME DESTINATION "tools" COMPONENT application)

# Drivers
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/drivers/sudovda"
        DESTINATION "drivers"
        COMPONENT sudovda)

# Mandatory scripts
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/service/"
        DESTINATION "scripts"
        COMPONENT assets)
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/migration/"
        DESTINATION "scripts"
        COMPONENT assets)
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/path/"
        DESTINATION "scripts"
        COMPONENT assets)

# Configurable options for the service
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/autostart/"
        DESTINATION "scripts"
        COMPONENT autostart)

# scripts
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/firewall/"
        DESTINATION "scripts"
        COMPONENT firewall)
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/misc/gamepad/"
        DESTINATION "scripts"
        COMPONENT gamepad)

# Sunshine assets
install(DIRECTORY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/assets/"
        DESTINATION "${SUNSHINE_ASSETS_DIR}"
        COMPONENT assets)

# copy assets (excluding shaders) to build directory, for running without install
file(COPY "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/assets/"
        DESTINATION "${CMAKE_BINARY_DIR}/assets"
        PATTERN "shaders" EXCLUDE)
# use junction for shaders directory
cmake_path(CONVERT "${SUNSHINE_SOURCE_ASSETS_DIR}/windows/assets/shaders"
        TO_NATIVE_PATH_LIST shaders_in_build_src_native)
cmake_path(CONVERT "${CMAKE_BINARY_DIR}/assets/shaders" TO_NATIVE_PATH_LIST shaders_in_build_dest_native)
execute_process(COMMAND cmd.exe /c mklink /J "${shaders_in_build_dest_native}" "${shaders_in_build_src_native}")

set(CPACK_PACKAGE_ICON "${CMAKE_SOURCE_DIR}\\\\apollo.ico")

# The name of the directory that will be created in C:/Program files/
set(CPACK_PACKAGE_INSTALL_DIRECTORY "${CPACK_PACKAGE_NAME}")

# Setting components groups and dependencies
set(CPACK_COMPONENT_GROUP_CORE_EXPANDED true)

# sunshine binary
set(CPACK_COMPONENT_APPLICATION_DISPLAY_NAME "${CMAKE_PROJECT_NAME}")
set(CPACK_COMPONENT_APPLICATION_DESCRIPTION "${CMAKE_PROJECT_NAME} main application and required components.")
set(CPACK_COMPONENT_APPLICATION_GROUP "Core")
set(CPACK_COMPONENT_APPLICATION_REQUIRED true)
set(CPACK_COMPONENT_APPLICATION_DEPENDS assets)

# service auto-start script
set(CPACK_COMPONENT_AUTOSTART_DISPLAY_NAME "Launch on Startup")
set(CPACK_COMPONENT_AUTOSTART_DESCRIPTION "If enabled, launches Apollo automatically on system startup.")
set(CPACK_COMPONENT_AUTOSTART_GROUP "Core")

# assets
set(CPACK_COMPONENT_ASSETS_DISPLAY_NAME "Required Assets")
set(CPACK_COMPONENT_ASSETS_DESCRIPTION "Shaders, default box art, and web UI.")
set(CPACK_COMPONENT_ASSETS_GROUP "Core")
set(CPACK_COMPONENT_ASSETS_REQUIRED true)

# drivers
set(CPACK_COMPONENT_SUDOVDA_DISPLAY_NAME "SudoVDA")
set(CPACK_COMPONENT_SUDOVDA_DESCRIPTION "Driver required for Virtual Display to function.")
set(CPACK_COMPONENT_SUDOVDA_GROUP "Drivers")
set(CPACK_COMPONENT_SUDOVDA_REQUIRED true)

# audio tool
set(CPACK_COMPONENT_AUDIO_DISPLAY_NAME "audio-info")
set(CPACK_COMPONENT_AUDIO_DESCRIPTION "CLI tool providing information about sound devices.")
set(CPACK_COMPONENT_AUDIO_GROUP "Tools")

# display tool
set(CPACK_COMPONENT_DXGI_DISPLAY_NAME "dxgi-info")
set(CPACK_COMPONENT_DXGI_DESCRIPTION "CLI tool providing information about graphics cards and displays.")
set(CPACK_COMPONENT_DXGI_GROUP "Tools")

# firewall scripts
set(CPACK_COMPONENT_FIREWALL_DISPLAY_NAME "Add Firewall Exclusions")
set(CPACK_COMPONENT_FIREWALL_DESCRIPTION "Scripts to enable or disable firewall rules.")
set(CPACK_COMPONENT_FIREWALL_GROUP "Scripts")

# gamepad scripts
set(CPACK_COMPONENT_GAMEPAD_DISPLAY_NAME "Virtual Gamepad")
set(CPACK_COMPONENT_GAMEPAD_DESCRIPTION "Scripts to install and uninstall Virtual Gamepad.")
set(CPACK_COMPONENT_GAMEPAD_GROUP "Scripts")

# include specific packaging
include(${CMAKE_MODULE_PATH}/packaging/windows_nsis.cmake)
include(${CMAKE_MODULE_PATH}/packaging/windows_wix.cmake)
