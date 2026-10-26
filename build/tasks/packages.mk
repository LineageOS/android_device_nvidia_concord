# Copyright (C) 2022-2024 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

ifeq ($(TARGET_REFERENCE_DEVICE), concord)
TEGRAFLASH_BL    := $(BUILD_TOP)/vendor/nvidia/common/r39/tegraflash
TEGRAFLASH_USER  := $(BUILD_TOP)/vendor/nvidia/common/r36/tegraflash
T234_BL          := $(BUILD_TOP)/vendor/nvidia/t234/r39/bootloader
T234_USER        := $(BUILD_TOP)/vendor/nvidia/t234/r36/bootloader
CONCORD_BCT_BL   := $(BUILD_TOP)/vendor/nvidia/concord/r39/BCT
CONCORD_BCT_USER := $(BUILD_TOP)/vendor/nvidia/concord/r36/BCT
CONCORD_FLASH    := $(BUILD_TOP)/device/nvidia/concord/flash_package
COMMON_FLASH     := $(BUILD_TOP)/device/nvidia/tegra-common/flash_package

TNSPEC_PY      := $(BUILD_TOP)/vendor/nvidia/common/rel-24/tegraflash/tnspec.py
CONCORD_TNSPEC := $(BUILD_TOP)/device/nvidia/concord/tnspec/concord.json

INSTALLED_BMP_BLOB_TARGET      := $(PRODUCT_OUT)/bmp.blob
INSTALLED_KERNEL_TARGET        := $(PRODUCT_OUT)/kernel
INSTALLED_SUPER_EMPTY_TARGET   := $(PRODUCT_OUT)/super_empty.img
INSTALLED_BOOT_TARGET          := $(PRODUCT_OUT)/boot.img
INSTALLED_INITBOOT_TARGET      := $(PRODUCT_OUT)/init_boot.img
INSTALLED_VENDORBOOT_TARGET    := $(PRODUCT_OUT)/vendor_boot.img
INSTALLED_TOS_TARGET           := $(PRODUCT_OUT)/tos-$(if $(filter-out default,$(TARGET_SECURITY_KEYMINT_HAL)),$(TARGET_SECURITY_KEYMINT_HAL),mon-only).img
INSTALLED_TIANOCORE_TARGET     := $(PRODUCT_OUT)/tianocore.bin
INSTALLED_EDK2_DTBO_TARGETS    := $(PRODUCT_OUT)/AndroidConfiguration.dtbo $(PRODUCT_OUT)/SetEkd2TestFmpPkcs7Cert.dtbo

TOYBOX_HOST  := $(HOST_OUT_EXECUTABLES)/toybox
AVBTOOL_HOST := $(HOST_OUT_EXECUTABLES)/avbtool
LPFLASH_HOST := $(HOST_OUT_EXECUTABLES)/lpflash

ifneq ($(TARGET_PREBUILT_KERNEL),)
DTB_PATH := $(dir $(TARGET_PREBUILT_KERNEL))
else ifneq ($(TARGET_KERNEL_PLATFORM_TARGET),)
DTB_PATH := $(abspath $(KERNEL_OUT))
endif

_p3710_package_archive := $(call intermediates-dir-for,ETC,p3710_flash_package)/p3710_flash_package.txz

$(_p3710_package_archive): $(INSTALLED_KERNEL_TARGET) $(INSTALLED_BOOT_TARGET) $(INSTALLED_INITBOOT_TARGET) $(INSTALLED_VENDORBOOT_TARGET) $(TOYBOX_HOST) $(AVBTOOL_HOST) $(INSTALLED_SUPER_EMPTY_TARGET) $(LPFLASH_HOST) $(INSTALLED_TIANOCORE_TARGET) $(INSTALLED_EDK2_DTBO_TARGETS) $(INSTALLED_TOS_TARGET) $(INSTALLED_BMP_BLOB_TARGET)
	@rm -f $(abspath $@)
	@mkdir -p $(dir $@)/bootloader/tegraflash
	@mkdir -p $(dir $@)/user/tegraflash
	@mkdir -p $(dir $@)/scripts
	@cp $(TEGRAFLASH_BL)/tegraflash* $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/*_v2 $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/tegraopenssl $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/tegrasign_v3* $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/sw_memcfg_overlay.pl $(dir $@)/bootloader/tegraflash/
	@cp -R $(TEGRAFLASH_BL)/pyfdt $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/dtbcheck.py $(TEGRAFLASH_BL)/t234.py $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegraflash* $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/*_v2 $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegraopenssl $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegrasign_v3* $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/sw_memcfg_overlay.pl $(dir $@)/user/tegraflash/
	@cp -R $(TEGRAFLASH_USER)/pyfdt $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/dtbcheck.py $(TEGRAFLASH_USER)/t194.py $(TEGRAFLASH_USER)/t234.py $(dir $@)/user/tegraflash/
	@sed -i '/def tegraflash_flash_bct/a\        return' $(dir $@)/user/tegraflash/tegraflash_impl_t234.py
	@sed -i '/def sparseUpdateQspi/a\        return' $(dir $@)/user/tegraflash/tegraflash_impl_t234.py
	@cp $(COMMON_FLASH)/*.sh $(dir $@)/scripts/
	@cp $(CONCORD_FLASH)/p3710.sh $(dir $@)/flash.sh
	@LINEAGEVER=$(shell BUILD_TOP=$(abspath $(BUILD_TOP)) python $(COMMON_FLASH)/get_branch_name.py) && \
	$(TOYBOX_HOST) sed -i "s/REPLACEME/$${LINEAGEVER}/" $(dir $@)/flash.sh
	@cp $(CONCORD_FLASH)/flash_android_t234_qspi_agx.xml $(dir $@)/bootloader/
	@cp $(CONCORD_FLASH)/flash_android_t234_qspi_emmc.xml $(dir $@)/user/
	@cp $(T234_BL)/* $(dir $@)/bootloader/
	@cp $(T234_USER)/* $(dir $@)/user/
	@rm $(dir $@)/bootloader/tos-optee_t234.img
	@cp $(INSTALLED_TOS_TARGET) $(dir $@)/bootloader/tos.img
	@mv $(dir $@)/user/tos-optee_t234.img $(dir $@)/user/tos.img
	@rm $(dir $@)/bootloader/BOOTAA64.efi
	@rm $(dir $@)/bootloader/uefi_jetson.bin
	@cp $(INSTALLED_TIANOCORE_TARGET) $(dir $@)/bootloader/uefi_jetson.bin
	@rm $(dir $@)/bootloader/bpmp_t234-TE950M-A1_prod.bin
	@rm $(dir $@)/bootloader/bpmp_t234-TE980M-A1_prod.bin
	@rm $(dir $@)/user/bpmp_t234-TE950M-A1_prod.bin
	@rm $(dir $@)/user/bpmp_t234-TE980M-A1_prod.bin
	@cp $(INSTALLED_BMP_BLOB_TARGET) $(dir $@)/user/
	@python3 $(TNSPEC_PY) nct new p3710-0000-devkit -o $(dir $@)/bootloader/p3710-0000-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3710-0004-devkit -o $(dir $@)/bootloader/p3710-0004-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3710-0005-devkit -o $(dir $@)/bootloader/p3710-0005-devkit.bin --spec $(CONCORD_TNSPEC)
	@$(AVBTOOL_HOST) make_vbmeta_image --flags 2 --padding_size 256 --output $(dir $@)/user/vbmeta_skip.img
	@cp $(INSTALLED_BOOT_TARGET) $(dir $@)/user/
	@cp $(INSTALLED_INITBOOT_TARGET) $(dir $@)/user/
	@cp $(INSTALLED_VENDORBOOT_TARGET) $(dir $@)/user/
	@touch $(dir $@)/user/super_meta_only.img
	@$(LPFLASH_HOST) $(dir $@)/user/super_meta_only.img $(INSTALLED_SUPER_EMPTY_TARGET)
	@cp $(INSTALLED_EDK2_DTBO_TARGETS) $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3701-0000-p3737-0000.dtb $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3737-overlay.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-android-bl.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-carveouts.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/dtbo_t23x.img $(dir $@)/bootloader/dtbo.img
	@cp $(INSTALLED_EDK2_DTBO_TARGETS) $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3701-0000-p3737-0000.dtb $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3737-overlay.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-android-bl.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-carveouts.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/dtbo_t23x.img $(dir $@)/user/dtbo.img
	@cp $(CONCORD_BCT_BL)/* $(dir $@)/bootloader/
	@cp $(CONCORD_BCT_USER)/* $(dir $@)/user/
	@cp $(CONCORD_FLASH)/tegra234-mb2-bct-scr-p3701-0000-lineage.dts $(dir $@)/bootloader/
	@rm -f $(dir $@)/bootloader/*p3767*
	@echo -n boot-recovery > $(dir $@)/user/misc.txt
	@cd $(dir $@); tar -cJf $(abspath $@) *

$(PRODUCT_OUT)/p3710_flash_package.txz: $(_p3710_package_archive)
	$(hide) cp $< $@

.PHONY: p3710_flash_package
p3710_flash_package: $(PRODUCT_OUT)/p3710_flash_package.txz


_p3766_package_archive := $(call intermediates-dir-for,ETC,p3766_flash_package)/p3766_flash_package.txz

$(_p3766_package_archive): $(INSTALLED_KERNEL_TARGET) $(INSTALLED_BOOT_TARGET) $(INSTALLED_INITBOOT_TARGET) $(INSTALLED_VENDORBOOT_TARGET) $(TOYBOX_HOST) $(AVBTOOL_HOST) $(INSTALLED_SUPER_EMPTY_TARGET) $(LPFLASH_HOST) $(INSTALLED_TIANOCORE_TARGET) $(INSTALLED_EDK2_DTBO_TARGETS) $(INSTALLED_TOS_TARGET) $(INSTALLED_BMP_BLOB_TARGET)
	@rm -f $(abspath $@)
	@mkdir -p $(dir $@)/bootloader/tegraflash
	@mkdir -p $(dir $@)/user/tegraflash
	@mkdir -p $(dir $@)/scripts
	@cp $(TEGRAFLASH_BL)/tegraflash* $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/*_v2 $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/tegraopenssl $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/tegrasign_v3* $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/sw_memcfg_overlay.pl $(dir $@)/bootloader/tegraflash/
	@cp -R $(TEGRAFLASH_BL)/pyfdt $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_BL)/dtbcheck.py $(TEGRAFLASH_BL)/t234.py $(dir $@)/bootloader/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegraflash* $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/*_v2 $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegraopenssl $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/tegrasign_v3* $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/sw_memcfg_overlay.pl $(dir $@)/user/tegraflash/
	@cp -R $(TEGRAFLASH_USER)/pyfdt $(dir $@)/user/tegraflash/
	@cp $(TEGRAFLASH_USER)/dtbcheck.py $(TEGRAFLASH_USER)/t194.py $(TEGRAFLASH_USER)/t234.py $(dir $@)/user/tegraflash/
	@sed -i '/def tegraflash_flash_bct/a\        return' $(dir $@)/user/tegraflash/tegraflash_impl_t234.py
	@sed -i '/def sparseUpdateQspi/a\        return' $(dir $@)/user/tegraflash/tegraflash_impl_t234.py
	@cp $(COMMON_FLASH)/*.sh $(dir $@)/scripts/
	@cp $(CONCORD_FLASH)/p3766.sh $(dir $@)/flash.sh
	@LINEAGEVER=$(shell BUILD_TOP=$(abspath $(BUILD_TOP)) python $(COMMON_FLASH)/get_branch_name.py) && \
	$(TOYBOX_HOST) sed -i "s/REPLACEME/$${LINEAGEVER}/" $(dir $@)/flash.sh
	@cp $(CONCORD_FLASH)/flash_android_t234_qspi_nx.xml $(dir $@)/bootloader
	@cp $(CONCORD_FLASH)/flash_android_t234_qspi_nvme.xml $(dir $@)/user
	@cp $(CONCORD_FLASH)/flash_android_t234_qspi_sd.xml $(dir $@)/user
	@cp $(T234_BL)/* $(dir $@)/bootloader/
	@cp $(T234_USER)/* $(dir $@)/user/
	@rm $(dir $@)/bootloader/tos-optee_t234.img
	@cp $(INSTALLED_TOS_TARGET) $(dir $@)/bootloader/tos.img
	@mv $(dir $@)/user/tos-optee_t234.img $(dir $@)/user/tos.img
	@rm $(dir $@)/bootloader/BOOTAA64.efi
	@rm $(dir $@)/bootloader/uefi_jetson.bin
	@cp $(INSTALLED_TIANOCORE_TARGET) $(dir $@)/bootloader/uefi_jetson.bin
	@rm $(dir $@)/bootloader/bpmp_t234-TE990M-A1_prod.bin
	@rm $(dir $@)/user/bpmp_t234-TE990M-A1_prod.bin
	@cp $(INSTALLED_BMP_BLOB_TARGET) $(dir $@)/user/
	@python3 $(TNSPEC_PY) nct new p3766-0000-devkit -o $(dir $@)/bootloader/p3766-0000-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3766-0001-devkit -o $(dir $@)/bootloader/p3766-0001-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3766-0002-devkit -o $(dir $@)/bootloader/p3766-0002-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3766-0003-devkit -o $(dir $@)/bootloader/p3766-0003-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3766-0004-devkit -o $(dir $@)/bootloader/p3766-0004-devkit.bin --spec $(CONCORD_TNSPEC)
	@python3 $(TNSPEC_PY) nct new p3766-0005-devkit -o $(dir $@)/bootloader/p3766-0005-devkit.bin --spec $(CONCORD_TNSPEC)
	@$(AVBTOOL_HOST) make_vbmeta_image --flags 2 --padding_size 256 --output $(dir $@)/user/vbmeta_skip.img
	@cp $(INSTALLED_BOOT_TARGET) $(dir $@)/user/
	@cp $(INSTALLED_INITBOOT_TARGET) $(dir $@)/user/
	@cp $(INSTALLED_VENDORBOOT_TARGET) $(dir $@)/user/
	@touch $(dir $@)/user/super_meta_only.img
	@$(LPFLASH_HOST) $(dir $@)/user/super_meta_only.img $(INSTALLED_SUPER_EMPTY_TARGET)
	@cp $(INSTALLED_EDK2_DTBO_TARGETS) $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3767-0000-p3768-0000-a0-android.dtb $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3767-0001-p3768-0000-a0-android.dtb $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3767-0003-p3768-0000-a0-android.dtb $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3767-0004-p3768-0000-a0-android.dtb $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-p3767-overlay.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-android-bl.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/tegra234-carveouts.dtbo $(dir $@)/bootloader/
	@cp $(DTB_PATH)/dtbo_t23x.img $(dir $@)/bootloader/dtbo.img
	@cp $(INSTALLED_EDK2_DTBO_TARGETS) $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3767-0000-p3768-0000-a0-android.dtb $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3767-0001-p3768-0000-a0-android.dtb $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3767-0003-p3768-0000-a0-android.dtb $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3767-0004-p3768-0000-a0-android.dtb $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-p3767-overlay.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-android-bl.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/tegra234-carveouts.dtbo $(dir $@)/user/
	@cp $(DTB_PATH)/dtbo_t23x.img $(dir $@)/user/dtbo.img
	@cp $(CONCORD_BCT_BL)/* $(dir $@)/bootloader/
	@cp $(CONCORD_BCT_USER)/* $(dir $@)/user/
	@rm -f $(dir $@)/bootloader/*p3701*
	@rm -f $(dir $@)/user/*p3701*
	@cp $(CONCORD_BCT_BL)/tegra234-mb2-bct-scr-p3701-0000-override.dts $(dir $@)/bootloader/
	@cp $(CONCORD_BCT_USER)/tegra234-mb2-bct-scr-p3701-0000-override.dts $(dir $@)/user/
	@cp $(CONCORD_FLASH)/tegra234-mb2-bct-scr-p3767-0000-lineage.dts $(dir $@)/bootloader/
	@echo -n boot-recovery > $(dir $@)/user/misc.txt
	@cd $(dir $@); tar -cJf $(abspath $@) *

$(PRODUCT_OUT)/p3766_flash_package.txz: $(_p3766_package_archive)
	$(hide) cp $< $@

.PHONY: p3766_flash_package
p3766_flash_package: $(PRODUCT_OUT)/p3766_flash_package.txz


ifeq ($(word 2,$(subst _, ,$(TARGET_PRODUCT))),concord)
BUILT_TARGET_FILES_ZIPROOT := $(call intermediates-dir-for,PACKAGING,target_files)/$(TARGET_PRODUCT)-target_files
$(BUILT_TARGET_FILES_ZIPROOT).zip: $(BUILT_TARGET_FILES_ZIPROOT)/IMAGES/p3710_flash_package.txz $(BUILT_TARGET_FILES_ZIPROOT)/IMAGES/p3766_flash_package.txz

$(BUILT_TARGET_FILES_ZIPROOT)/IMAGES/p3710_flash_package.txz: $(BUILT_TARGET_FILES_ZIPROOT).zip.list $(PRODUCT_OUT)/p3710_flash_package.txz
	@mkdir -p $(dir $@)
	@cp $(PRODUCT_OUT)/p3710_flash_package.txz $@
	@echo $@ >> $(BUILT_TARGET_FILES_ZIPROOT).zip.list

$(BUILT_TARGET_FILES_ZIPROOT)/IMAGES/p3766_flash_package.txz: $(BUILT_TARGET_FILES_ZIPROOT).zip.list $(PRODUCT_OUT)/p3766_flash_package.txz
	@mkdir -p $(dir $@)
	@cp $(PRODUCT_OUT)/p3766_flash_package.txz $@
	@echo $@ >> $(BUILT_TARGET_FILES_ZIPROOT).zip.list
endif
endif
