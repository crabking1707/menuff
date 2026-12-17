#pragma once
#include <cstdint>
#include <optional>

namespace HieuGamer {

// ============================================================================
// 1. FREE FIRE EXTERNAL OFFSETS (GATED / UNSET)
// ============================================================================
// Toàn bộ offset game Free Fire để std::nullopt vì 113 slot trong FF_DS
// đang bị mã hóa tĩnh trên đĩa. Khi bạn dump được RVA thật từ UnityFramework
// (Il2CppDumper) hoặc từ RAM của FF_DS (OffsetDumper.dylib), điền vào đây.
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
// 2. TRẠNG THÁI MENU (Tương đương UdpDataManager trong FF_DS)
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
    int   aimTargetMode     = 0;     // 0: Đầu, 1: Cổ, 2: Ngực
    int   aimActivationMode = 0;     // 0: Khi Bắn, 1: Khi Ngắm, 2: Bắn + Ngắm
    int   aimRangeMode      = 0;     // 0: 180°, 1: 360°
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

    // Hỗ trợ chiến đấu & Hệ thống
    bool  fastWeaponSwap    = false;
    bool  infiniteGlooWall  = false;
    bool  streamerMode      = false;
    int   vmMode            = 0;     // 0: Auto, 1: Mach VM, 2: Kernel R/W
    bool  hudActive         = false;
};

inline MenuState& SharedMenuState() {
    static MenuState s;
    return s;
}

inline FreeFireOffsets& SharedOffsets() {
    static FreeFireOffsets o;
    return o;
}

} // namespace HieuGamer
