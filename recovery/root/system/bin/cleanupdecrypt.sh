#!/system/bin/sh
# Release vendor read-only mount once decryption is finished so flashing super/vendor works cleanly.
rm -f /vendor/thh 2>/dev/null || true
umount /mnt/vendor_ro 2>/dev/null || true
exit 0
