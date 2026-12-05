// SPDX-License-Identifier: Apache-2.0

#include <android-base/logging.h>
#include <android/hardware/health/2.1/IHealth.h>
#include <dlfcn.h>
#include <hidl/HidlTransportSupport.h>

int main() {
    using android::hardware::health::V2_1::IHealth;
    constexpr char instance[] = "default";
    constexpr char implementation[] = "/system/lib64/hw/android.hardware.health@2.0-impl-2.1.so";

    // Keep the implementation loaded for as long as the HIDL service is registered.
    void* library = dlopen(implementation, RTLD_NOW | RTLD_LOCAL);
    CHECK(library != nullptr) << implementation << ": " << dlerror();
    auto fetch = reinterpret_cast<IHealth* (*)(const char*)>(
            dlsym(library, "HIDL_FETCH_IHealth"));
    CHECK(fetch != nullptr) << "Cannot load HIDL_FETCH_IHealth: " << dlerror();

    android::sp<IHealth> health = fetch(instance);
    CHECK(health != nullptr) << "Cannot initialize recovery Health HAL";
    android::hardware::configureRpcThreadpool(1, true);
    CHECK_EQ(health->registerAsService(instance), android::OK);
    android::hardware::joinRpcThreadpool();
    return 1;
}
