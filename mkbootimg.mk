# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

include hardware/samsung/mkbootimg.mk

# Keep recovery small enough for the bootloader while boot uses gzip.
$(recovery_ramdisk): COMPRESSION_COMMAND := $(XZ) -f -c --check=crc32 --lzma2=dict=32MiB
$(recovery_ramdisk): $(XZ)

ifneq ($(strip $(INSTALLED_RECOVERYIMAGE_TARGET)),)
# A520F sboot copies the ramdisk forward to 0x42200000 from the image
# staged at 0x40000800. Its 2048-byte header starts the payload at 0x40001000.
universal7880_recovery_size_stamp := $(PRODUCT_OUT)/obj/PACKAGING/recovery_intermediates/sboot-size-checked
$(INSTALLED_RECOVERYIMAGE_TARGET): $(universal7880_recovery_size_stamp)
$(universal7880_recovery_size_stamp): $(recovery_kernel) $(recovery_ramdisk) $(BOARD_CUSTOM_BOOTIMG_MK)
	$(hide) set -e; \
	    kernel_size=$$(stat -c %s "$(recovery_kernel)"); \
	    ramdisk_size=$$(stat -c %s "$(recovery_ramdisk)"); \
	    payload_size=$$(( ((kernel_size + 2047) / 2048 + (ramdisk_size + 2047) / 2048) * 2048 )); \
	    limit=$$((0x021ff000)); \
	    if [ "$$payload_size" -gt "$$limit" ]; then \
	        echo "error: recovery kernel and ramdisk overlap in sboot ($$payload_size > $$limit bytes)" >&2; \
	        exit 1; \
	    fi; \
	    mkdir -p "$(dir $@)"; \
	    touch "$@"
endif
