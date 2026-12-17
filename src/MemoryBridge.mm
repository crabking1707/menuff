#include "MemoryBridge.h"
#include "MenuConfig.h"
#include <unistd.h>

namespace HieuGamer {

ExternalMemoryBridge& ExternalMemoryBridge::Shared() {
    static ExternalMemoryBridge instance;
    return instance;
}

NSString* ExternalMemoryBridge::statusText() const {
    switch (status_) {
        case BackendStatus::Disconnected:      return @"Chưa kết nối";
        case BackendStatus::NoKernelPrimitive: return @"Chưa gắn Kernel R/W (Sandbox iOS)";
        case BackendStatus::WaitingForGame:    return @"Đang chờ mở Free Fire...";
        case BackendStatus::OffsetsUnset:      return @"Thiếu Offset Free Fire (std::nullopt)";
        case BackendStatus::Ready:             return @"Sẵn sàng (Đã kết nối)";
    }
    return @"Không xác định";
}

void ExternalMemoryBridge::startPolling() {
    if (polling_) return;
    polling_ = true;
    tick();
}

void ExternalMemoryBridge::stopPolling() {
    polling_ = false;
    status_ = BackendStatus::Disconnected;
}

void ExternalMemoryBridge::tick() {
    if (!polling_) return;

    // Kiểm tra quyền root / TrollStore (uid == 0 hoặc có entitlement kernel)
    if (geteuid() != 0) {
        status_ = BackendStatus::NoKernelPrimitive;
    } else if (!SharedOffsets().hasCoreOffsets()) {
        status_ = BackendStatus::OffsetsUnset;
    } else {
        status_ = BackendStatus::WaitingForGame;
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                   dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        this->tick();
    });
}

bool ExternalMemoryBridge::readMemory(uint64_t address, void* outBuf, size_t size) const {
    if (address == 0 || outBuf == nullptr || size == 0) return false;
    if (status_ != BackendStatus::Ready) return false;
    // Gắn mach_vm_read_overwrite / kreadbuf tại đây khi có kernel primitive.
    return false;
}

bool ExternalMemoryBridge::writeMemory(uint64_t address, const void* inBuf, size_t size) const {
    if (address == 0 || inBuf == nullptr || size == 0) return false;
    if (status_ != BackendStatus::Ready) return false;
    // Gắn mach_vm_write / kwritebuf tại đây khi có kernel primitive.
    return false;
}

} // namespace HieuGamer
