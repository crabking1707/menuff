#include "DSClient.h"
#include "MenuConfig.h"
#include <arpa/inet.h>
#include <cerrno>
#include <cstdio>
#include <cstring>
#include <netinet/in.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>

namespace HieuGamer {

DSClient& DSClient::Shared() {
    static DSClient inst;
    return inst;
}

DSClient::~DSClient() {
    disconnect();
}

NSString* DSClient::statusText() const {
    switch (state_) {
        case DSState::Disconnected: return @"Chưa kết nối DS";
        case DSState::Connecting:   return @"Đang kết nối DebugServer...";
        case DSState::Connected:    return @"Đã kết nối DS (Chưa attach PID)";
        case DSState::Attached:     return @"Đã Attach vào Free Fire";
        case DSState::Error:        return [NSString stringWithFormat:@"Lỗi DS: %s", lastError_.c_str()];
    }
    return @"Không xác định";
}

NSString* DSClient::lastError() const {
    return [NSString stringWithUTF8String:lastError_.c_str()] ?: @"";
}

NSString* DSClient::findPairingFileInDocuments() {
    NSArray<NSString *> *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *docs = paths.firstObject;
    if (!docs) return nil;
    NSArray<NSString *> *files = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:docs error:nil];
    for (NSString *f in files) {
        NSString *low = f.lowercaseString;
        if ([low hasSuffix:@".mobiledevicepairing"] || [low hasSuffix:@".plist"] || [low containsString:@"pairing"]) {
            return [docs stringByAppendingPathComponent:f];
        }
    }
    return nil;
}

uint8_t DSClient::computeChecksum(const std::string& s) {
    uint8_t sum = 0;
    for (unsigned char c : s) {
        sum = static_cast<uint8_t>(sum + c);
    }
    return sum;
}

bool DSClient::connectToServer(const std::string& host, uint16_t port) {
    disconnect();
    state_ = DSState::Connecting;

    int fd = ::socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) {
        state_ = DSState::Error;
        lastError_ = "Không thể tạo socket TCP";
        return false;
    }

    struct timeval tv{};
    tv.tv_sec = 3;
    tv.tv_usec = 0;
    ::setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));
    ::setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof(tv));

    struct sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(port);
    if (::inet_pton(AF_INET, host.c_str(), &addr.sin_addr) != 1) {
        ::close(fd);
        state_ = DSState::Error;
        lastError_ = "Địa chỉ IP không hợp lệ";
        return false;
    }

    if (::connect(fd, reinterpret_cast<struct sockaddr*>(&addr), sizeof(addr)) < 0) {
        int err = errno;
        ::close(fd);
        state_ = DSState::Error;
        lastError_ = std::string("Không kết nối được ") + host + ":" + std::to_string(port) + " (errno=" + std::to_string(err) + ")";
        return false;
    }

    sockFd_ = fd;
    noAckMode_ = false;
    state_ = DSState::Connected;
    lastError_ = "OK";

    // Bật QStartNoAckMode cho phiên debugserver nhanh hơn
    std::string reply;
    if (sendRawPacket("QStartNoAckMode") && recvPacket(reply, 1500) && reply == "OK") {
        noAckMode_ = true;
    }
    return true;
}

void DSClient::disconnect() {
    if (sockFd_ >= 0) {
        ::close(sockFd_);
        sockFd_ = -1;
    }
    noAckMode_ = false;
    unityBase_ = 0;
    state_ = DSState::Disconnected;
}

bool DSClient::sendRawPacket(const std::string& payload) {
    if (sockFd_ < 0) return false;
    char hdr[8];
    std::snprintf(hdr, sizeof(hdr), "#%02x", computeChecksum(payload));
    std::string pkt = "$" + payload + hdr;
    ssize_t sent = ::send(sockFd_, pkt.data(), pkt.size(), 0);
    if (sent != static_cast<ssize_t>(pkt.size())) {
        return false;
    }
    if (!noAckMode_) {
        char ack = 0;
        ssize_t r = ::recv(sockFd_, &ack, 1, 0);
        if (r != 1 || ack != '+') {
            return false;
        }
    }
    return true;
}

bool DSClient::recvPacket(std::string& outPayload, int timeoutMs) {
    outPayload.clear();
    if (sockFd_ < 0) return false;

    fd_set rfds;
    FD_ZERO(&rfds);
    FD_SET(sockFd_, &rfds);
    struct timeval tv{};
    tv.tv_sec = timeoutMs / 1000;
    tv.tv_usec = (timeoutMs % 1000) * 1000;
    if (::select(sockFd_ + 1, &rfds, nullptr, nullptr, &tv) <= 0) {
        return false;
    }

    char ch = 0;
    bool inPkt = false;
    while (::recv(sockFd_, &ch, 1, 0) == 1) {
        if (!inPkt) {
            if (ch == '$') inPkt = true;
            continue;
        }
        if (ch == '#') {
            char csum[2];
            if (::recv(sockFd_, csum, 2, 0) != 2) return false;
            if (!noAckMode_) {
                char plus = '+';
                ::send(sockFd_, &plus, 1, 0);
            }
            return true;
        }
        outPayload.push_back(ch);
        if (outPayload.size() > 65536) return false;
    }
    return false;
}

bool DSClient::attachToPid(int32_t pid) {
    if (sockFd_ < 0 || pid <= 0) return false;
    char cmd[64];
    std::snprintf(cmd, sizeof(cmd), "vAttach;%x", static_cast<unsigned int>(pid));
    std::string reply;
    if (!sendRawPacket(cmd) || !recvPacket(reply, 3000)) {
        state_ = DSState::Error;
        lastError_ = "vAttach thất bại";
        return false;
    }
    if (!reply.empty() && reply[0] == 'E') {
        state_ = DSState::Error;
        lastError_ = "DebugServer từ chối attach: " + reply;
        return false;
    }
    state_ = DSState::Attached;
    // Cho tiến trình game chạy tiếp để không bị treo màn hình
    continueExecution();
    return true;
}

bool DSClient::continueExecution() {
    if (sockFd_ < 0) return false;
    return sendRawPacket("c");
}

bool DSClient::detach() {
    if (sockFd_ < 0) return false;
    std::string reply;
    sendRawPacket("D");
    recvPacket(reply, 1000);
    state_ = DSState::Connected;
    return true;
}

bool DSClient::readMemory(uint64_t address, void* outBuf, size_t size) {
    if (sockFd_ < 0 || state_ != DSState::Attached || address == 0 || !outBuf || size == 0 || size > 4096) {
        return false;
    }
    char cmd[64];
    std::snprintf(cmd, sizeof(cmd), "m%llx,%zx", static_cast<unsigned long long>(address), size);
    std::string reply;
    if (!sendRawPacket(cmd) || !recvPacket(reply, 1500)) return false;
    if (reply.size() != size * 2) return false;

    auto hexVal = [](char c) -> int {
        if (c >= '0' && c <= '9') return c - '0';
        if (c >= 'a' && c <= 'f') return c - 'a' + 10;
        if (c >= 'A' && c <= 'F') return c - 'A' + 10;
        return -1;
    };
    uint8_t* dst = static_cast<uint8_t*>(outBuf);
    for (size_t i = 0; i < size; ++i) {
        int hi = hexVal(reply[i * 2]);
        int lo = hexVal(reply[i * 2 + 1]);
        if (hi < 0 || lo < 0) return false;
        dst[i] = static_cast<uint8_t>((hi << 4) | lo);
    }
    return true;
}

bool DSClient::writeMemory(uint64_t address, const void* inBuf, size_t size) {
    if (sockFd_ < 0 || state_ != DSState::Attached || address == 0 || !inBuf || size == 0 || size > 1024) {
        return false;
    }
    char hdr[64];
    std::snprintf(hdr, sizeof(hdr), "M%llx,%zx:", static_cast<unsigned long long>(address), size);
    std::string cmd = hdr;
    const uint8_t* src = static_cast<const uint8_t*>(inBuf);
    static const char kHex[] = "0123456789abcdef";
    for (size_t i = 0; i < size; ++i) {
        cmd.push_back(kHex[(src[i] >> 4) & 0xF]);
        cmd.push_back(kHex[src[i] & 0xF]);
    }
    std::string reply;
    return sendRawPacket(cmd) && recvPacket(reply, 1500) && reply == "OK";
}

} // namespace HieuGamer
