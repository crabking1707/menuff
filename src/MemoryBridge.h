#pragma once
#import <Foundation/Foundation.h>
#include <cstddef>
#include <cstdint>

namespace HieuGamer {

enum class BackendStatus : int {
    Disconnected = 0,
    NoKernelPrimitive = 1,
    WaitingForGame = 2,
    OffsetsUnset = 3,
    Ready = 4
};

// Giao diện đọc/ghi bộ nhớ ngoài (tách rời để bạn gắn libkrw / TrollStore / kernel R/W sau)
class ExternalMemoryBridge {
public:
    static ExternalMemoryBridge& Shared();

    BackendStatus status() const { return status_; }
    NSString* statusText() const;
    pid_t targetPid() const { return targetPid_; }
    uint64_t unityBase() const { return unityBase_; }

    // Bắt đầu / dừng vòng lặp kiểm tra tiến trình Free Fire
    void startPolling();
    void stopPolling();

    // Đọc bộ nhớ an toàn (hiện trả false nếu chưa gắn kernel primitive)
    bool readMemory(uint64_t address, void* outBuf, size_t size) const;
    bool writeMemory(uint64_t address, const void* inBuf, size_t size) const;

private:
    ExternalMemoryBridge() = default;
    void tick();

    BackendStatus status_ = BackendStatus::NoKernelPrimitive;
    pid_t targetPid_      = 0;
    uint64_t unityBase_   = 0;
    bool polling_         = false;
};

} // namespace HieuGamer
