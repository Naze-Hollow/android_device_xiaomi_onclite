#
# Copyright (C) 2017-2024 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from onclite device
$(call inherit-product, device/xiaomi/onclite/device.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)
-include vendor/lineage-priv/keys/keys.mk
-include vendor/lineage-priv/keys/ota/onclite/server.mk

# Device identifier. This must come after all inclusions.
PRODUCT_NAME := lineage_onclite
PRODUCT_DEVICE := onclite
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := Redmi 7
PRODUCT_MANUFACTURER := Xiaomi

# AxionFlags
AXION_CAMERA_REAR_INFO := 200
AXION_CAMERA_FRONT_INFO := 108
AXION_MAINTAINER := Nazephyrus
AXION_PROCESSOR := Snapdragon_632_Ultra_Ai
TARGET_INCLUDE_AXFX := true
BYPASS_CHARGE_SUPPORTED := false
TARGET_DISABLE_EPPE := true
# Enable activity open override fix for low-end devices or devices affected by activity open/exit freezing issue
PERF_ANIM_OVERRIDE := true
# doze flags
# for devices with doze/sensor related issues
TARGET_NEEDS_DOZE_FIX := true
# doze gestures
TARGET_DOZE_TAP_PULSE_SUPPORTED ?= true
TARGET_DOZE_DOUBLE_TAP_PULSE_SUPPORTED ?= true
TARGET_DOZE_PICKUP_PULSE_SUPPORTED ?= true
TARGET_SUPPORTED_REFRESH_RATES := 60
$(call soong_config_set,surfaceflinger,frame_rate_category_high,60)
$(call soong_config_set,surfaceflinger,frame_rate_category_min,60)
SURFACE_FLINGER_BOOST := true

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="onc-user 9 PKQ1.181021.001 V11.0.3.0.PFLMIXM release-keys" \
    BuildFingerprint=xiaomi/onc/onc:9/PKQ1.181021.001/V11.0.3.0.PFLMIXM:user/release-keys

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi
