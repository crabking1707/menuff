#import "RootViewController.h"
#import "KeyGateManager.h"
#import "HieuGamerMenuOverlay.h"
#import "PiPHUDManager.h"
#include "MenuConfig.h"
#include "DSClient.h"

@interface RootViewController ()
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *keyInfoLabel;
@property (nonatomic, strong) UITextField *hostField;
@property (nonatomic, strong) UITextField *portField;
@property (nonatomic, strong) UITextField *pidField;
@property (nonatomic, strong) UIButton *pipBtn;
@end

@implementation RootViewController

- (UITextField *)makeInput:(NSString *)placeholder text:(NSString *)val keyboard:(UIKeyboardType)kb {
    UITextField *tf = [[UITextField alloc] init];
    tf.translatesAutoresizingMaskIntoConstraints = NO;
    tf.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    tf.textColor = [UIColor whiteColor];
    tf.text = val;
    tf.keyboardType = kb;
    tf.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightSemibold];
    tf.attributedPlaceholder = [[NSAttributedString alloc]
        initWithString:placeholder
            attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.55 alpha:1.0]}];
    tf.layer.cornerRadius = 8;
    tf.layer.borderWidth = 1.0;
    tf.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.16].CGColor;
    tf.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 1)];
    tf.leftViewMode = UITextFieldViewModeAlways;
    return tf;
}

- (UIButton *)makeButton:(NSString *)title color:(UIColor *)bg action:(SEL)sel {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.translatesAutoresizingMaskIntoConstraints = NO;
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    b.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    b.backgroundColor = bg;
    b.layer.cornerRadius = 11;
    [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside];
    return b;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.05 green:0.07 blue:0.11 alpha:1.0];

    UITapGestureRecognizer *dismissKb = [[UITapGestureRecognizer alloc] initWithTarget:self.view action:@selector(endEditing:)];
    dismissKb.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:dismissKb];

    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 14;
    [scroll addSubview:stack];

    UILabel *header = [[UILabel alloc] init];
    header.text = @"HIẾU GAMER • FF DS";
    header.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBlack];
    header.textColor = [UIColor colorWithRed:0.32 green:0.84 blue:1.0 alpha:1.0];

    UILabel *sub = [[UILabel alloc] init];
    sub.text = @"HUD Nổi PiP + DebugServer (DS) cho iOS 17–18.7.1 không Jailbreak";
    sub.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    sub.textColor = [UIColor colorWithWhite:0.68 alpha:1.0];
    sub.numberOfLines = 0;

    // Status Card
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.13 blue:0.20 alpha:1.0];
    card.layer.cornerRadius = 14;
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
    [NSLayoutConstraint activateConstraints:@[
        [self.statusLabel.topAnchor constraintEqualToAnchor:card.topAnchor constant:14],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:14],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        [self.keyInfoLabel.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:8],
        [self.keyInfoLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:14],
        [self.keyInfoLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        [self.keyInfoLabel.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-14],
    ]];

    // DS Connection Inputs
    self.hostField = [self makeInput:@"IP Loopback (vd: 127.0.0.1)" text:@"127.0.0.1" keyboard:UIKeyboardTypeNumbersAndPunctuation];
    self.portField = [self makeInput:@"Port DS (vd: 12345)" text:@"12345" keyboard:UIKeyboardTypeNumberPad];
    self.pidField  = [self makeInput:@"PID Free Fire (tùy chọn)" text:@"" keyboard:UIKeyboardTypeNumberPad];

    UIStackView *hpRow = [[UIStackView alloc] initWithArrangedSubviews:@[self.hostField, self.portField]];
    hpRow.axis = UILayoutConstraintAxisHorizontal;
    hpRow.distribution = UIStackViewDistributionFillEqually;
    hpRow.spacing = 10;

    UIButton *connectBtn = [self makeButton:@"KẾT NỐI DEBUGSERVER (DS)" color:[UIColor colorWithRed:0.15 green:0.45 blue:0.85 alpha:1.0] action:@selector(onConnectDS)];
    self.pipBtn = [self makeButton:@"BẬT HUD NỔI ĐÈ LÊN GAME (PiP)" color:[UIColor colorWithRed:0.10 green:0.62 blue:0.48 alpha:1.0] action:@selector(onTogglePiP)];
    UIButton *menuBtn = [self makeButton:@"MỞ MENU CÀI ĐẶT (3 NGÓN x3)" color:[UIColor colorWithRed:0.18 green:0.24 blue:0.36 alpha:1.0] action:@selector(onOpenMenu)];
    UIButton *logoutBtn = [self makeButton:@"Đổi Key / Đăng xuất" color:[UIColor colorWithRed:0.45 green:0.16 blue:0.18 alpha:1.0] action:@selector(onResetKey)];

    [stack addArrangedSubview:header];
    [stack addArrangedSubview:sub];
    [stack addArrangedSubview:card];
    [stack addArrangedSubview:hpRow];
    [stack addArrangedSubview:self.pidField];
    [stack addArrangedSubview:connectBtn];
    [stack addArrangedSubview:self.pipBtn];
    [stack addArrangedSubview:menuBtn];
    [stack addArrangedSubview:logoutBtn];

    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor],

        [stack.topAnchor constraintEqualToAnchor:scroll.topAnchor constant:16],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.bottomAnchor constant:-20],
        [stack.widthAnchor constraintEqualToAnchor:scroll.widthAnchor constant:-36],

        [self.hostField.heightAnchor constraintEqualToConstant:42],
        [self.portField.heightAnchor constraintEqualToConstant:42],
        [self.pidField.heightAnchor constraintEqualToConstant:42],
        [connectBtn.heightAnchor constraintEqualToConstant:46],
        [self.pipBtn.heightAnchor constraintEqualToConstant:48],
        [menuBtn.heightAnchor constraintEqualToConstant:44],
        [logoutBtn.heightAnchor constraintEqualToConstant:42],
    ]];

    [[PiPHUDManager shared] attachHostView:self.view];
    [self refreshDashboard];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    __weak typeof(self) weakSelf = self;
    [[KeyGateManager shared] ensureUnlockedFromWindow:self.view.window onUnlocked:^{
        [[HieuGamerMenuOverlay shared] installGestureOnWindow:weakSelf.view.window];
        [weakSelf refreshDashboard];
    }];
}

- (void)refreshDashboard {
    NSString *pairing = HieuGamer::DSClient::findPairingFileInDocuments();
    self.statusLabel.text = [NSString stringWithFormat:
        @"iOS: %@\n"
        @"DS: %@\n"
        @"Pairing file: %@\n"
        @"HUD Nổi (PiP): %@\n"
        @"Offset game: %@",
        [UIDevice currentDevice].systemVersion,
        HieuGamer::DSClient::Shared().statusText(),
        pairing ? pairing.lastPathComponent : @"Chưa chép vào Documents",
        [[PiPHUDManager shared] isPiPActive] ? @"Đang chạy" : @"Đang tắt",
        HieuGamer::SharedOffsets().hasCoreOffsets() ? @"Đã nạp" : @"Chưa gán (std::nullopt)"];
    self.keyInfoLabel.text = [NSString stringWithFormat:
        @"Key: %@ • Còn lại: %@",
        [[KeyGateManager shared] savedKey],
        [[KeyGateManager shared] remainingTimeString]];
}

- (void)onConnectDS {
    [self.view endEditing:YES];
    NSString *host = self.hostField.text.length ? self.hostField.text : @"127.0.0.1";
    int port = self.portField.text.intValue > 0 ? self.portField.text.intValue : 12345;
    int pid = self.pidField.text.intValue;

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        auto &ds = HieuGamer::DSClient::Shared();
        if (ds.connectToServer(host.UTF8String, static_cast<uint16_t>(port)) && pid > 0) {
            ds.attachToPid(pid);
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf refreshDashboard];
        });
    });
}

- (void)onTogglePiP {
    if (![[KeyGateManager shared] hasValidKey]) {
        [self viewDidAppear:YES];
        return;
    }
    if ([[PiPHUDManager shared] isPiPActive]) {
        [[PiPHUDManager shared] stopPiPHUD];
        [self.pipBtn setTitle:@"BẬT HUD NỔI ĐÈ LÊN GAME (PiP)" forState:UIControlStateNormal];
    } else {
        [[PiPHUDManager shared] startPiPHUD];
        [self.pipBtn setTitle:@"TẮT HUD NỔI (PiP)" forState:UIControlStateNormal];
    }
    [self refreshDashboard];
}

- (void)onOpenMenu {
    if (![[KeyGateManager shared] hasValidKey]) {
        [self viewDidAppear:YES];
        return;
    }
    [[HieuGamerMenuOverlay shared] toggleMenu];
}

- (void)onResetKey {
    [[KeyGateManager shared] clearSavedKey];
    [[HieuGamerMenuOverlay shared] hideMenu];
    [[PiPHUDManager shared] stopPiPHUD];
    [self viewDidAppear:YES];
}

@end
