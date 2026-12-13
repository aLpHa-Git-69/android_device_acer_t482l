#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/acer/t482l/device.mk)

PRODUCT_BUILD_RECOVERY_IMAGE := true

PRODUCT_DEVICE := t482l
PRODUCT_NAME := twrp_t482l
PRODUCT_BRAND := Acer
PRODUCT_MODEL := Acer One 8 T4-82L
PRODUCT_MANUFACTURER := Acer

PRODUCT_GMS_CLIENTID_BASE := android-acer

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="sys_mssi_t_64_cn-user 13 TP1A.220624.014 1715770883 release-keys"

BUILD_FINGERPRINT := Acer/AcerOne8T4-82Lxiii/AcerOne8T4-82L:13/TP1A.220624.014/1715770883:user/release-keys
