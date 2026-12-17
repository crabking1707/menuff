#pragma once
#include <cstdint>
#include <optional>
#include <string>

namespace HieuGamer {

// ============================================================================
// 1. FREE FIRE EXTERNAL OFFSETS (GATED / UNSET)
// ============================================================================
// Điền RVA thật của UnityFramework sau khi dump bằng Il2CppDumper hoặc OffsetDumper.dylib.
struct FreeFireOffsets {
    static constexpr const char* kTargetBundleId   = "com.dts.freefireth";
    static constexpr const char* kTargetModuleName = "UnityFramework";
    static constexpr const char* kBuildTag         = "UNKNOWN_BUILD";

    std::optional<uint64_t> rva_MatchManager       = std::nullopt;
    std::optional<uint64_t> rva_LocalPlayer        = std::nullopt;
    std::optional<uint64_t> rva_CameraMain         = std::nullopt;
    std::optional<uint64_t> rva_EntityList         = std::nullopt;
    std::optional<uint64_t> rva_AimSilentHook      = std::nullopt;
    std::optional<uint64_t> rva_FastWeaponSwap     = std::nullopt;
    std::optional<uint64_t> rva_InfiniteGlooWall   = std::nullopt;

    bool hasCoreOffsets() const {
        return rva_MatchManager.has_value() && rva_LocalPlayer.has_value() && rva_CameraMain.has_value();
    }
};

// ============================================================================
// 2. CẤU HÌNH KẾT NỐI DS (DEBUGSERVER / LOOPBACK TUNNEL)
// ============================================================================
struct DSConnectionConfig {
    std::string host = "127.0.0.1";
    uint16_t    port = 12345;
    int32_t     targetPid = 0;
    std::string pairingFilePath;
};

// ============================================================================
// 3. TRẠNG THÁI MENU (Hiếu Gamer)
// ============================================================================
struct MenuState {
    // Aimbot
    bool  aimSilent         = false;
    bool  aimTouch          = false;
    bool  showTouchPos      = false;
    bool  drawFovCircle     = false;
    bool  aimVisibleCheck   = true;
    bool  ignoreKnocked     = true;
    bool  ignoreBots        = false;
    float aimbotFov         = 90.0f;
    float aimbotDistance    = 150.0f;
    float bulletTrackHsRate = 80.0f;
    float aimTouchSpeed     = 5.0f;

    // Định vị (ESP)
    bool  enableEsp3D       = false;
    bool  espVisibleCheck   = false;
    bool  drawBox           = true;
    bool  drawLine          = true;
    bool  drawSkeleton      = false;
    bool  espName           = true;
    bool  espLife           = true;
    bool  drawWeaponIcon    = false;
    bool  directionArrow    = false;
    bool  playerBotCount    = true;

    // Chiến đấu & Hệ thống
    bool  fastWeaponSwap    = false;
    bool  infiniteGlooWall  = false;
    bool  streamerMode      = false;
    bool  pipHudActive      = false;
};

inline MenuState& SharedMenuState() {
    static MenuState s;
    return s;
}

inline FreeFireOffsets& SharedOffsets() {
    static FreeFireOffsets o;
    return o;
}

inline DSConnectionConfig& SharedDSConfig() {
    static DSConnectionConfig c;
    return c;
}

} // namespace HieuGamer
