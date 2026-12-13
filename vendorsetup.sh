#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

FDEVICE="t482l"

fox_get_target_device() {
    local chkdev=$(echo "$BASH_SOURCE" | grep -w "$FDEVICE")
    if [ -n "$chkdev" ]; then
        FOX_BUILD_DEVICE="$FDEVICE"
    else
        chkdev=$(set | grep BASH_ARGV | grep -w "$FDEVICE")
        [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
    fox_get_target_device
fi

if [ "$1" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
    export FOX_VANILLA_BUILD=1
    export FOX_ENABLE_APP_MANAGER=1
    export FOX_VIRTUAL_AB_DEVICE=1
    export FOX_RECOVERY_BOOT_PARTITION="/dev/block/by-name/boot"
    export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
    export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"
    export FOX_USE_BASH_SHELL=1
    export FOX_ASH_IS_BASH=1
    export FOX_USE_TAR_BINARY=1
    export FOX_USE_SED_BINARY=1
    export FOX_USE_XZ_UTILS=1
    export FOX_USE_NANO_EDITOR=1
    export FOX_DELETE_AROMAFM=1
    export FOX_BUGGED_AOSP_ARB_WORKAROUND="1616300800"

    # Screen settings (800x1280 8-inch tablet, no notch)
    export OF_SCREEN_H=1280
    export OF_STATUS_H=48
    export OF_STATUS_INDENT_LEFT=16
    export OF_STATUS_INDENT_RIGHT=16
    export OF_HIDE_NOTCH=0
    export OF_CLOCK_POS=1
    export OF_ALLOW_DISABLE_NAVBAR=0

    # Asserts
    export FOX_TARGET_DEVICES="t482l,AcerOne8T4-82L,AcerOne8T4-82Lxiii,tb8766p1_64_bsp"
    export TARGET_DEVICE_ALT="AcerOne8T4-82L,AcerOne8T4-82Lxiii,tb8766p1_64_bsp"

    # Maintainability
    export OF_MAINTAINER="aLpHa-Git-69"
    export FOX_VARIANT="Astryx"
    export OF_FORCE_PREBUILT_KERNEL=1
    export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
fi
