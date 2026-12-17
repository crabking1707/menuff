#pragma once
#import <Foundation/Foundation.h>
#include <cstddef>
#include <cstdint>
#include <string>

namespace HieuGamer {

enum class DSState : int {
    Disconnected = 0,
    Connecting   = 1,
    Connected    = 2,
    Attached     = 3,
    Error        = 4
};

// GDB Remote Serial Protocol (RSP) client kết nối tới debugserver qua VPN loopback / tunnel
class DSClient {
public:
    static DSClient& Shared();

    DSState state() const { return state_; }
    NSString* statusText() const;
    NSString* lastError() const;
    uint64_t unityBase() const { return unityBase_; }

    bool connectToServer(const std::string& host, uint16_t port);
    void disconnect();

    // GDB RSP commands
    bool attachToPid(int32_t pid);
    bool detach();
    bool continueExecution();
    bool readMemory(uint64_t address, void* outBuf, size_t size);
    bool writeMemory(uint64_t address, const void* inBuf, size_t size);

    // Kiểm tra pairing file trong thư mục Documents
    static NSString* findPairingFileInDocuments();

private:
    DSClient() = default;
    ~DSClient();

    bool sendRawPacket(const std::string& payload);
    bool recvPacket(std::string& outPayload, int timeoutMs = 2000);
    static uint8_t computeChecksum(const std::string& s);

    int         sockFd_     = -1;
    bool        noAckMode_  = false;
    DSState     state_      = DSState::Disconnected;
    uint64_t    unityBase_  = 0;
    std::string lastError_  = "Chưa kết nối";
};

} // namespace HieuGamer
