#import "RootViewController.h"
#import "KeyGateManager.h"
#import "HieuGamerMenuOverlay.h"
#include "MenuConfig.h"
#include "MemoryBridge.h"

@interface RootViewController ()
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *keyInfoLabel;
@property (nonatomic, strong) UIButton *hudToggleBtn;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1.0];

    UILabel *header = [[UILabel alloc] init];
    header.translatesAutoresizingMaskIntoConstraints = NO;
    header.text = @"HIẾU GAMER • FF HUD";
    header.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBlack];
    header.textColor = [UIColor colorWithRed:0.32 green:0.82 blue:1.0 alpha:1.0];

    UILabel *sub = [[UILabel alloc] init];
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    sub.text = @"Ứng dụng điều khiển HUD & Menu ngoài cho Free Fire";
    sub.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    sub.textColor = [UIColor colorWithWhite:0.68 alpha:1.0];

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.13 blue:0.20 alpha:1.0];
    card.layer.cornerRadius = 16;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithRed:0.20 green:0.70 blue:1.0 alpha:0.35].CGColor;

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.numberOfLines = 0;
    self.statusLabel.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightMedium];
    self.statusLabel.textColor = [UIColor whiteColor];

    self.keyInfoLabel = [[UILabel alloc] init];
    self.keyInfoLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.keyInfoLabel.numberOfLines = 0;
    self.keyInfoLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    self.keyInfoLabel.textColor = [UIColor colorWithRed:0.45 green:0.95 blue:0.65 alpha:1.0];

    [card addSubview:self.statusLabel];
    [card addSubview:self.keyInfoLabel];

    self.hudToggleBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    self.hudToggleBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [self.hudToggleBtn setTitle:@"BẬT HUD / MỞ MENU" forState:UIControlStateNormal];
    [self.hudToggleBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.hudToggleBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    self.hudToggleBtn.backgroundColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.96 alpha:1.0];
    self.hudToggleBtn.layer.cornerRadius = 12;
    [self.hudToggleBtn addTarget:self action:@selector(onToggleHUD) forControlEvents:UIControlEventTouchUpInside];

    UIButton *logoutBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    logoutBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [logoutBtn setTitle:@"Đổi Key / Đăng xuất" forState:UIControlStateNormal];
    [logoutBtn setTitleColor:[UIColor colorWithRed:1.0 green:0.55 blue:0.55 alpha:1.0] forState:UIControlStateNormal];
    logoutBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [logoutBtn addTarget:self action:@selector(onResetKey) forControlEvents:UIControlEventTouchUpInside];

    UILabel *hint = [[UILabel alloc] init];
    hint.translatesAutoresizingMaskIntoConstraints = NO;
    hint.text = @"Mẹo: Chạm 3 ngón tay 3 lần liên tục ở bất kỳ đâu để Hiện / Ẩn Menu";
    hint.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    hint.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    hint.textAlignment = NSTextAlignmentCenter;
    hint.numberOfLines = 2;

    [self.view addSubview:header];
    [self.view addSubview:sub];
    [self.view addSubview:card];
    [self.view addSubview:self.hudToggleBtn];
    [self.view addSubview:logoutBtn];
    [self.view addSubview:hint];

    [NSLayoutConstraint activateConstraints:@[
        [header.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:24],
        [header.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],

        [sub.topAnchor constraintEqualToAnchor:header.bottomAnchor constant:6],
        [sub.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [sub.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [card.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:20],
        [card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],

        [self.statusLabel.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],

        [self.keyInfoLabel.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:10],
        [self.keyInfoLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [self.keyInfoLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [self.keyInfoLabel.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16],

        [self.hudToggleBtn.topAnchor constraintEqualToAnchor:card.bottomAnchor constant:20],
        [self.hudToggleBtn.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [self.hudToggleBtn.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [self.hudToggleBtn.heightAnchor constraintEqualToConstant:48],

        [logoutBtn.topAnchor constraintEqualToAnchor:self.hudToggleBtn.bottomAnchor constant:12],
        [logoutBtn.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],

        [hint.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-16],
        [hint.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [hint.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
    ]];

    [self refreshDashboard];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    __weak typeof(self) weakSelf = self;
    [[KeyGateManager shared] ensureUnlockedFromWindow:self.view.window onUnlocked:^{
        [[HieuGamerMenuOverlay shared] installGestureOnWindow:weakSelf.view.window];
        HieuGamer::ExternalMemoryBridge::Shared().startPolling();
        [weakSelf refreshDashboard];
    }];
}

- (void)refreshDashboard {
    auto &bridge = HieuGamer::ExternalMemoryBridge::Shared();
    self.statusLabel.text = [NSString stringWithFormat:
        @"Môi trường: iOS %@\n"
        @"Bộ nhớ ngoài: %@\n"
        @"Offset game: %@",
        [UIDevice currentDevice].systemVersion,
        bridge.statusText(),
        HieuGamer::SharedOffsets().hasCoreOffsets() ? @"Đã nạp" : @"Chưa gán (std::nullopt)"];
    self.keyInfoLabel.text = [NSString stringWithFormat:
        @"Key: %@ • Còn lại: %@",
        [[KeyGateManager shared] savedKey],
        [[KeyGateManager shared] remainingTimeString]];
}

- (void)onToggleHUD {
    if (![[KeyGateManager shared] hasValidKey]) {
        [self viewDidAppear:YES];
        return;
    }
    HieuGamer::SharedMenuState().hudActive = !HieuGamer::SharedMenuState().hudActive;
    [[HieuGamerMenuOverlay shared] toggleMenu];
    [self refreshDashboard];
}

- (void)onResetKey {
    [[KeyGateManager shared] clearSavedKey];
    [[HieuGamerMenuOverlay shared] hideMenu];
    [self viewDidAppear:YES];
}
@end
