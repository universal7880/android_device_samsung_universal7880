# SPDX-License-Identifier: Apache-2.0

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_PRODUCT),twrp_universal7880)
include $(CLEAR_VARS)
LOCAL_MODULE := universal7880_recovery_health
LOCAL_MODULE_PATH := $(TARGET_RECOVERY_ROOT_OUT)/system/bin
LOCAL_SRC_FILES := recovery_health.cpp
LOCAL_SHARED_LIBRARIES := android.hardware.health@2.1 libbase libdl libhidlbase libutils
include $(BUILD_EXECUTABLE)
endif
