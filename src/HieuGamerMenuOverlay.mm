#import "HieuGamerMenuOverlay.h"
#include "MenuConfig.h"
#include "MemoryBridge.h"

@interface HGOverlayMenuVC : UIViewController
@property (nonatomic, strong) UISegmentedControl *tabBar;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIStackView *contentStack;
@end

@implementation HGOverlayMenuVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];

    UITapGestureRecognizer *hideTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onClose)];
    hideTap.numberOfTouchesRequired = 3;
    hideTap.numberOfTapsRequired = 3;
    [self.view addGestureRecognizer:hideTap];

    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    panel.backgroundColor = [UIColor colorWithRed:0.08 green:0.10 blue:0.16 alpha:0.96];
    panel.layer.cornerRadius = 18;
    panel.layer.borderWidth = 1.3;
    panel.layer.borderColor = [UIColor colorWithRed:0.18 green:0.74 blue:1.0 alpha:0.75].CGColor;
    [self.view addSubview:panel];

    UILabel *authorLbl = [[UILabel alloc] init];
    authorLbl.translatesAutoresizingMaskIntoConstraints = NO;
    authorLbl.text = @"HIẾU GAMER • HUD MENU";
    authorLbl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBlack];
    authorLbl.textColor = [UIColor colorWithRed:0.35 green:0.84 blue:1.0 alpha:1.0];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [closeBtn setTitle:@"✕" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    closeBtn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.12];
    closeBtn.layer.cornerRadius = 14;
    [closeBtn addTarget:self action:@selector(onClose) forControlEvents:UIControlEventTouchUpInside];

    self.tabBar = [[UISegmentedControl alloc] initWithItems:@[@"Aimbot", @"Định Vị", @"Chiến Đấu", @"Hệ Thống"]];
    self.tabBar.translatesAutoresizingMaskIntoConstraints = NO;
    self.tabBar.selectedSegmentIndex = 0;
    self.tabBar.selectedSegmentTintColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.96 alpha:1.0];
    [self.tabBar setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.75 alpha:1.0]} forState:UIControlStateNormal];
    [self.tabBar setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor]} forState:UIControlStateSelected];
    [self.tabBar addTarget:self action:@selector(onTabChanged:) forControlEvents:UIControlEventValueChanged];

    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;

    self.contentStack = [[UIStackView alloc] init];
    self.contentStack.translatesAutoresizingMaskIntoConstraints = NO;
    self.contentStack.axis = UILayoutConstraintAxisVertical;
    self.contentStack.spacing = 10;
    [self.scrollView addSubview:self.contentStack];

    UILabel *footer = [[UILabel alloc] init];
    footer.translatesAutoresizingMaskIntoConstraints = NO;
    footer.text = @"3 ngón tay chạm 3 lần liên tục để Hiện / Ẩn • Tác giả: Hiếu Gamer";
    footer.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
    footer.textColor = [UIColor colorWithWhite:0.55 alpha:1.0];
    footer.textAlignment = NSTextAlignmentCenter;

    [panel addSubview:authorLbl];
    [panel addSubview:closeBtn];
    [panel addSubview:self.tabBar];
    [panel addSubview:self.scrollView];
    [panel addSubview:footer];

    [NSLayoutConstraint activateConstraints:@[
        [panel.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [panel.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [panel.widthAnchor constraintEqualToConstant:340],
        [panel.heightAnchor constraintEqualToConstant:440],

        [authorLbl.topAnchor constraintEqualToAnchor:panel.topAnchor constant:14],
        [authorLbl.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:16],

        [closeBtn.centerYAnchor constraintEqualToAnchor:authorLbl.centerYAnchor],
        [closeBtn.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-14],
        [closeBtn.widthAnchor constraintEqualToConstant:28],
        [closeBtn.heightAnchor constraintEqualToConstant:28],

        [self.tabBar.topAnchor constraintEqualToAnchor:authorLbl.bottomAnchor constant:12],
        [self.tabBar.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:14],
        [self.tabBar.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-14],
        [self.tabBar.heightAnchor constraintEqualToConstant:32],

        [self.scrollView.topAnchor constraintEqualToAnchor:self.tabBar.bottomAnchor constant:12],
        [self.scrollView.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:14],
        [self.scrollView.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-14],
        [self.scrollView.bottomAnchor constraintEqualToAnchor:footer.topAnchor constant:-8],

        [self.contentStack.topAnchor constraintEqualToAnchor:self.scrollView.topAnchor],
        [self.contentStack.leadingAnchor constraintEqualToAnchor:self.scrollView.leadingAnchor],
        [self.contentStack.trailingAnchor constraintEqualToAnchor:self.scrollView.trailingAnchor],
        [self.contentStack.bottomAnchor constraintEqualToAnchor:self.scrollView.bottomAnchor],
        [self.contentStack.widthAnchor constraintEqualToAnchor:self.scrollView.widthAnchor],

        [footer.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-10],
        [footer.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:12],
        [footer.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-12],
    ]];

    [self rebuildTab:0];
}

- (void)onClose { [[HieuGamerMenuOverlay shared] hideMenu]; }
- (void)onTabChanged:(UISegmentedControl *)s { [self rebuildTab:s.selectedSegmentIndex]; }

- (void)addSwitch:(NSString *)title val:(BOOL)v cb:(void (^)(BOOL))cb {
    UIView *row = [[UIView alloc] init];
    row.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    row.layer.cornerRadius = 10;

    UILabel *lbl = [[UILabel alloc] init];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    lbl.text = title;
    lbl.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    lbl.textColor = [UIColor whiteColor];

    UISwitch *sw = [[UISwitch alloc] init];
    sw.translatesAutoresizingMaskIntoConstraints = NO;
    sw.on = v;
    sw.onTintColor = [UIColor colorWithRed:0.12 green:0.65 blue:1.0 alpha:1.0];
    [sw addAction:[UIAction actionWithHandler:^(__kindof UIAction * _Nonnull a) {
        (void)a;
        if (cb) cb(sw.isOn);
    }] forControlEvents:UIControlEventValueChanged];

    [row addSubview:lbl];
    [row addSubview:sw];
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:44],
        [lbl.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:12],
        [lbl.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [sw.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-12],
        [sw.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
    ]];
    [self.contentStack addArrangedSubview:row];
}

- (void)addSlider:(NSString *)title unit:(NSString *)unit min:(float)mn max:(float)mx val:(float)v cb:(void (^)(float))cb {
    UIView *row = [[UIView alloc] init];
    row.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.06];
    row.layer.cornerRadius = 10;

    UILabel *lbl = [[UILabel alloc] init];
    lbl.translatesAutoresizingMaskIntoConstraints = NO;
    lbl.text = [NSString stringWithFormat:@"%@: %.0f%@", title, v, unit];
    lbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    lbl.textColor = [UIColor whiteColor];

    UISlider *sl = [[UISlider alloc] init];
    sl.translatesAutoresizingMaskIntoConstraints = NO;
    sl.minimumValue = mn;
    sl.maximumValue = mx;
    sl.value = v;
    sl.minimumTrackTintColor = [UIColor colorWithRed:0.12 green:0.65 blue:1.0 alpha:1.0];
    [sl addAction:[UIAction actionWithHandler:^(__kindof UIAction * _Nonnull a) {
        (void)a;
        lbl.text = [NSString stringWithFormat:@"%@: %.0f%@", title, sl.value, unit];
        if (cb) cb(sl.value);
    }] forControlEvents:UIControlEventValueChanged];

    [row addSubview:lbl];
    [row addSubview:sl];
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:62],
        [lbl.topAnchor constraintEqualToAnchor:row.topAnchor constant:8],
        [lbl.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:12],
        [sl.topAnchor constraintEqualToAnchor:lbl.bottomAnchor constant:4],
        [sl.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:12],
        [sl.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-12],
    ]];
    [self.contentStack addArrangedSubview:row];
}

- (void)rebuildTab:(NSInteger)tab {
    for (UIView *v in self.contentStack.arrangedSubviews) {
        [self.contentStack removeArrangedSubview:v];
        [v removeFromSuperview];
    }
    auto &st = HieuGamer::SharedMenuState();
    if (tab == 0) {
        [self addSwitch:@"Aim Silent (Đạn Đuổi)" val:st.aimSilent cb:^(BOOL on){ HieuGamer::SharedMenuState().aimSilent = on; }];
        [self addSwitch:@"Aim Touch (Kéo Tâm)" val:st.aimTouch cb:^(BOOL on){ HieuGamer::SharedMenuState().aimTouch = on; }];
        [self addSwitch:@"Hiện Vòng Tròn FOV" val:st.drawFovCircle cb:^(BOOL on){ HieuGamer::SharedMenuState().drawFovCircle = on; }];
        [self addSwitch:@"Check Tường (Aim)" val:st.aimVisibleCheck cb:^(BOOL on){ HieuGamer::SharedMenuState().aimVisibleCheck = on; }];
        [self addSwitch:@"Bỏ Qua Địch Gục" val:st.ignoreKnocked cb:^(BOOL on){ HieuGamer::SharedMenuState().ignoreKnocked = on; }];
        [self addSwitch:@"Bỏ Qua Bot" val:st.ignoreBots cb:^(BOOL on){ HieuGamer::SharedMenuState().ignoreBots = on; }];
        [self addSlider:@"Bán Kính FOV" unit:@"°" min:10 max:360 val:st.aimbotFov cb:^(float v){ HieuGamer::SharedMenuState().aimbotFov = v; }];
        [self addSlider:@"Khoảng Cách Aim" unit:@"m" min:20 max:300 val:st.aimbotDistance cb:^(float v){ HieuGamer::SharedMenuState().aimbotDistance = v; }];
        [self addSlider:@"Tỉ Lệ HS Đạn Đuổi" unit:@"%" min:0 max:100 val:st.bulletTrackHsRate cb:^(float v){ HieuGamer::SharedMenuState().bulletTrackHsRate = v; }];
        [self addSlider:@"Tốc Độ Kéo Touch" unit:@"" min:1 max:20 val:st.aimTouchSpeed cb:^(float v){ HieuGamer::SharedMenuState().aimTouchSpeed = v; }];
    } else if (tab == 1) {
        [self addSwitch:@"Bật ESP 3D (Định Vị)" val:st.enableEsp3D cb:^(BOOL on){ HieuGamer::SharedMenuState().enableEsp3D = on; }];
        [self addSwitch:@"Check Núp Tường" val:st.espVisibleCheck cb:^(BOOL on){ HieuGamer::SharedMenuState().espVisibleCheck = on; }];
        [self addSwitch:@"Hiện Khung Box" val:st.drawBox cb:^(BOOL on){ HieuGamer::SharedMenuState().drawBox = on; }];
        [self addSwitch:@"Đường Kẻ Dây (Line)" val:st.drawLine cb:^(BOOL on){ HieuGamer::SharedMenuState().drawLine = on; }];
        [self addSwitch:@"Khung Xương (Skeleton)" val:st.drawSkeleton cb:^(BOOL on){ HieuGamer::SharedMenuState().drawSkeleton = on; }];
        [self addSwitch:@"Tên & Khoảng Cách" val:st.espName cb:^(BOOL on){ HieuGamer::SharedMenuState().espName = on; }];
        [self addSwitch:@"Thanh Máu Địch" val:st.espLife cb:^(BOOL on){ HieuGamer::SharedMenuState().espLife = on; }];
        [self addSwitch:@"Icon Vũ Khí" val:st.drawWeaponIcon cb:^(BOOL on){ HieuGamer::SharedMenuState().drawWeaponIcon = on; }];
        [self addSwitch:@"Mũi Tên Hướng" val:st.directionArrow cb:^(BOOL on){ HieuGamer::SharedMenuState().directionArrow = on; }];
        [self addSwitch:@"Đếm Địch & Bot" val:st.playerBotCount cb:^(BOOL on){ HieuGamer::SharedMenuState().playerBotCount = on; }];
    } else if (tab == 2) {
        [self addSwitch:@"Đổi Vũ Khí Nhanh" val:st.fastWeaponSwap cb:^(BOOL on){ HieuGamer::SharedMenuState().fastWeaponSwap = on; }];
        [self addSwitch:@"Bom Keo Vô Hạn" val:st.infiniteGlooWall cb:^(BOOL on){ HieuGamer::SharedMenuState().infiniteGlooWall = on; }];
        [self addSwitch:@"Hiện Điểm Chạm Touch" val:st.showTouchPos cb:^(BOOL on){ HieuGamer::SharedMenuState().showTouchPos = on; }];
    } else {
        [self addSwitch:@"Ẩn Quay Màn Hình" val:st.streamerMode cb:^(BOOL on){ HieuGamer::SharedMenuState().streamerMode = on; }];
        UILabel *info = [[UILabel alloc] init];
        info.numberOfLines = 0;
        info.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
        info.textColor = [UIColor colorWithWhite:0.78 alpha:1.0];
        info.text = [NSString stringWithFormat:
            @"Tác giả: Hiếu Gamer\n"
            @"Trạng thái bộ nhớ ngoài: %@\n"
            @"Offset Free Fire: %@",
            HieuGamer::ExternalMemoryBridge::Shared().statusText(),
            HieuGamer::SharedOffsets().hasCoreOffsets() ? @"Đã nạp" : @"Chưa gán (std::nullopt)"];
        [self.contentStack addArrangedSubview:info];
    }
}
@end

@interface HieuGamerMenuOverlay ()
@property (nonatomic, strong) UIWindow *menuWindow;
@property (nonatomic, weak) UIWindow *hostWindow;
@property (nonatomic, assign) BOOL gestureInstalled;
@end

@implementation HieuGamerMenuOverlay

+ (instancetype)shared {
    static HieuGamerMenuOverlay *inst = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ inst = [[HieuGamerMenuOverlay alloc] init]; });
    return inst;
}

- (void)installGestureOnWindow:(UIWindow *)hostWindow {
    self.hostWindow = hostWindow;
    if (self.gestureInstalled || !hostWindow) return;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onThreeFingerTripleTap:)];
    tap.numberOfTouchesRequired = 3;
    tap.numberOfTapsRequired = 3;
    tap.cancelsTouchesInView = NO;
    [hostWindow addGestureRecognizer:tap];
    self.gestureInstalled = YES;
}

- (void)onThreeFingerTripleTap:(UITapGestureRecognizer *)gr {
    if (gr.state == UIGestureRecognizerStateEnded) {
        [self toggleMenu];
    }
}

- (BOOL)isMenuVisible {
    return (self.menuWindow != nil && !self.menuWindow.hidden);
}

- (void)toggleMenu {
    if ([self isMenuVisible]) [self hideMenu];
    else [self showMenu];
}

- (void)showMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.menuWindow) {
            UIWindow *win = self.hostWindow.windowScene
                ? [[UIWindow alloc] initWithWindowScene:self.hostWindow.windowScene]
                : [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
            win.windowLevel = UIWindowLevelAlert + 1;
            win.backgroundColor = [UIColor clearColor];
            win.rootViewController = [[HGOverlayMenuVC alloc] init];
            self.menuWindow = win;
        }
        self.menuWindow.hidden = NO;
        [self.menuWindow makeKeyAndVisible];
    });
}

- (void)hideMenu {
    dispatch_async(dispatch_get_main_queue(), ^{
        self.menuWindow.hidden = YES;
    });
}
@end
