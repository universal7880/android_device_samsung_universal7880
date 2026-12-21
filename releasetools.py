# Copyright (C) 2017 The LineageOS Project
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

import re
from pathlib import Path

def FullOTA_Assertions(info):
  AddBootloaderAssertion(info, info.input_zip)
  info.script.AppendExtra(
      'assert((getprop("ro.boot.dynamic_partitions_retrofit") == "true" && '
      'getprop("ro.boot.super_partition") == "SYSTEM") || '
      'abort("Install a recovery with retrofit dynamic partition support first."));')


def FullOTA_InstallBegin(info):
  # A stock SYSTEM partition has no logical mapping before the full OTA
  # initializes retrofit metadata. Guard the packaged addon.d helper before
  # it resolves an empty device path and tries to unmount matching mounts.
  backuptool = Path(info.input_tmp) / "INSTALL/bin/backuptool.sh"
  if not backuptool.is_file():
    return
  script = backuptool.read_text()
  guard = """
if [ ! -b "$2" ]; then
    echo "Skipping addon.d $1: System block device is unavailable."
    exit 0
fi
"""
  if guard not in script:
    shebang, newline, body = script.partition("\n")
    backuptool.write_text(shebang + newline + guard + body)


def IncrementalOTA_Assertions(info):
  AddBootloaderAssertion(info, info.target_zip)


def AddBootloaderAssertion(info, input_zip):
  android_info = input_zip.read("OTA/android-info.txt").decode("utf-8")
  m = re.search(r"require\s+version-bootloader\s*=\s*(\S+)", android_info)
  if m:
    bootloaders = m.group(1).split("|")
    if "*" not in bootloaders:
      info.script.AssertSomeBootloader(*bootloaders)
    info.metadata["pre-bootloader"] = m.group(1)
