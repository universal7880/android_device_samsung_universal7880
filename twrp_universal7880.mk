# SPDX-License-Identifier: Apache-2.0

$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_m.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_NAME := twrp_universal7880
PRODUCT_DEVICE := universal7880
PRODUCT_BRAND := samsung
PRODUCT_MODEL := Galaxy A5/A7 (2017)
PRODUCT_MANUFACTURER := samsung

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

PRODUCT_PACKAGES += \
    fastbootd \
    init.recovery.samsungexynos7880.rc \
    universal7880_recovery_health

PRODUCT_SOONG_NAMESPACES += hardware/samsung

PRODUCT_HOST_PACKAGES += \
    dtbhtoolExynos \
    samsung_pack_dtbh_bootimg
