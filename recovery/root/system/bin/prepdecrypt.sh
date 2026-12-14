#!/system/bin/sh
# Stage Beanpod TEE, Keymaster 4.1, Gatekeeper 1.0, and BootControl 1.2 from vendor
# into recovery RAM rootfs before decryption starts (keeps boot.img blob-free and under 32 MiB).

set -u

SLOT="$(getprop ro.boot.slot_suffix)"
[ -z "$SLOT" ] && SLOT="_a"

# Ensure Microtrust / Beanpod TEE device nodes have expected permissions
for dev in /dev/teei_client /dev/teei_config /dev/tz_vfs /dev/teei_fp /dev/ut_keymaster /dev/rpmb0 /dev/mmcblk0rpmb /dev/emmcrpmb0; do
    [ -e "$dev" ] && chmod 0660 "$dev"
done
[ -e /dev/isee_tee0 ] && chmod 0666 /dev/isee_tee0

resetprop ro.hardware.gatekeeper beanpod

# Wait briefly if recovery temporarily mounted /vendor read-only while parsing fstab
for i in 1 2 3 4 5 6 7 8 9 10; do
    grep -q ' /vendor ' /proc/mounts || break
    sleep 0.2
done

# Wait briefly for super logical partition mapper to expose vendor
VENDOR_BLK=""
for i in 1 2 3 4 5 6 7 8 9 10; do
    if [ -e "/dev/block/mapper/vendor${SLOT}" ]; then
        VENDOR_BLK="/dev/block/mapper/vendor${SLOT}"
        break
    elif [ -e "/dev/block/mapper/vendor_a" ]; then
        VENDOR_BLK="/dev/block/mapper/vendor_a"
        break
    fi
    sleep 0.5
done

if [ -z "$VENDOR_BLK" ]; then
    exit 0
fi

mkdir -p /mnt/vendor_ro /vendor/bin/hw /vendor/lib64/hw
if ! grep -q ' /mnt/vendor_ro ' /proc/mounts; then
    mount -t ext4 -o ro "$VENDOR_BLK" /mnt/vendor_ro 2>/dev/null || exit 0
fi

# Symlink Beanpod TA directory (c09c9c5daa504b78b0e46eda61556c3a.ta etc.)
ln -sfn /mnt/vendor_ro/thh /vendor/thh

# Copy binaries and libraries into /vendor (RAM tmpfs) so libhardware realpath() passes
cp -f /mnt/vendor_ro/bin/teei_daemon /vendor/bin/ 2>/dev/null
cp -f /mnt/vendor_ro/bin/hw/android.hardware.keymaster@4.1-service.beanpod /vendor/bin/hw/ 2>/dev/null
cp -f /mnt/vendor_ro/bin/hw/android.hardware.gatekeeper@1.0-service /vendor/bin/hw/ 2>/dev/null
cp -f /mnt/vendor_ro/bin/hw/android.hardware.boot@1.2-service /vendor/bin/hw/ 2>/dev/null
chmod 0755 /vendor/bin/teei_daemon \
    /vendor/bin/hw/android.hardware.keymaster@4.1-service.beanpod \
    /vendor/bin/hw/android.hardware.gatekeeper@1.0-service \
    /vendor/bin/hw/android.hardware.boot@1.2-service 2>/dev/null

for lib in \
    libteei_daemon_vfs.so \
    libTEECommon.so \
    libimsg_log.so \
    libmtk_bsg.so \
    libkeymaster4.so \
    libkeymaster41.so \
    libkeymaster4support.so \
    libkeymaster4_1support.so \
    libkeymaster_messages.so \
    libkeymaster_portable.so \
    libpuresoftkeymasterdevice.so \
    libsoft_attestation_cert.so \
    libcppbor_external.so \
    libcppcose_rkp.so \
    android.hardware.boot@1.0.so \
    android.hardware.boot@1.1.so \
    android.hardware.boot@1.2.so \
    android.hardware.gatekeeper@1.0.so \
    android.hardware.keymaster@3.0.so \
    android.hardware.keymaster@4.0.so \
    android.hardware.keymaster@4.1.so; do
    [ -f "/mnt/vendor_ro/lib64/$lib" ] && cp -f "/mnt/vendor_ro/lib64/$lib" /vendor/lib64/
done

for hwlib in \
    android.hardware.boot@1.0-impl-1.2-mtkimpl.so \
    android.hardware.gatekeeper@1.0-impl.so \
    gatekeeper.beanpod.so; do
    [ -f "/mnt/vendor_ro/lib64/hw/$hwlib" ] && cp -f "/mnt/vendor_ro/lib64/hw/$hwlib" /vendor/lib64/hw/
done

# Match Keymaster OS version and security patch props to the installed ROM
if [ -f /mnt/vendor_ro/build.prop ]; then
    VPATCH="$(grep -m1 '^ro.vendor.build.security_patch=' /mnt/vendor_ro/build.prop | cut -d= -f2)"
    [ -n "$VPATCH" ] && resetprop ro.vendor.build.security_patch "$VPATCH"
fi

SYS_BLK="/dev/block/mapper/system${SLOT}"
if [ -e "$SYS_BLK" ]; then
    mkdir -p /mnt/system_ro
    if mount -t ext4 -o ro "$SYS_BLK" /mnt/system_ro 2>/dev/null; then
        SPROP=""
        [ -f /mnt/system_ro/system/build.prop ] && SPROP=/mnt/system_ro/system/build.prop
        [ -z "$SPROP" ] && [ -f /mnt/system_ro/build.prop ] && SPROP=/mnt/system_ro/build.prop
        if [ -n "$SPROP" ]; then
            OSVER="$(grep -m1 '^ro.build.version.release=' "$SPROP" | cut -d= -f2)"
            SPATCH="$(grep -m1 '^ro.build.version.security_patch=' "$SPROP" | cut -d= -f2)"
            [ -n "$OSVER" ] && resetprop ro.build.version.release "$OSVER"
            [ -n "$SPATCH" ] && resetprop ro.build.version.security_patch "$SPATCH"
        fi
        umount /mnt/system_ro 2>/dev/null || true
    fi
fi

exit 0
