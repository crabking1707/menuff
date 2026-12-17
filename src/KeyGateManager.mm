#import "KeyGateManager.h"
#include <unistd.h>

static NSString *const kGetKeyURL        = @"https://get-key.shiroko-1707.workers.dev";
static NSString *const kVerifyAPIURL     = @"https://keygate-api.shiroko-1707.workers.dev/api/verify";
static NSString *const kDefaultsKey      = @"kg_verified_key";
static NSString *const kDefaultsExpires  = @"kg_expires_at";
static const NSInteger kExitCountdownSec = 60;

static NSString *FormatRemaining(double seconds) {
    if (seconds <= 0) return @"00:00:00";
    if (seconds > 365.0 * 86400.0 * 10.0) return @"Vĩnh viễn";
    long long total = (long long)seconds;
    long long d = total / 86400;
    long long h = (total % 86400) / 3600;
    long long m = (total % 3600) / 60;
    long long s = total % 60;
    if (d > 0) return [NSString stringWithFormat:@"%lld ngày %02lld:%02lld:%02lld", d, h, m, s];
    return [NSString stringWithFormat:@"%02lld:%02lld:%02lld", h, m, s];
}

@interface HGKeyGateModalVC : UIViewController <UITextFieldDelegate>
@property (nonatomic, copy) void (^onSuccess)(void);
@property (nonatomic, strong) UITextField *keyField;
@property (nonatomic, strong) UILabel *countdownLabel;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *confirmButton;
@property (nonatomic, strong) UIActivityIndicatorView *spinner;
@property (nonatomic, strong) NSTimer *exitTimer;
@property (nonatomic, assign) NSInteger remainingSec;
@property (nonatomic, assign) BOOL verifying;
@end

@implementation HGKeyGateModalVC

- (void)dealloc {
    [self.exitTimer invalidate];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.04 green:0.06 blue:0.10 alpha:0.96];
    self.remainingSec = kExitCountdownSec;

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.12 blue:0.18 alpha:1.0];
    card.layer.cornerRadius = 18;
    card.layer.borderWidth = 1.2;
    card.layer.borderColor = [UIColor colorWithRed:0.20 green:0.72 blue:1.0 alpha:0.6].CGColor;
    [self.view addSubview:card];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"HIẾU GAMER • XÁC THỰC KEY";
    title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightHeavy];
    title.textColor = [UIColor whiteColor];
    title.textAlignment = NSTextAlignmentCenter;

    UILabel *sub = [[UILabel alloc] init];
    sub.translatesAutoresizingMaskIntoConstraints = NO;
    sub.text = @"Key có hiệu lực 24 giờ tính từ lúc bấm Xác nhận";
    sub.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    sub.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    sub.textAlignment = NSTextAlignmentCenter;
    sub.numberOfLines = 2;

    self.countdownLabel = [[UILabel alloc] init];
    self.countdownLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.countdownLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightBold];
    self.countdownLabel.textColor = [UIColor colorWithRed:1.0 green:0.45 blue:0.45 alpha:1.0];
    self.countdownLabel.textAlignment = NSTextAlignmentCenter;
    self.countdownLabel.text = [NSString stringWithFormat:@"Tự thoát sau: %lds", (long)self.remainingSec];

    self.keyField = [[UITextField alloc] init];
    self.keyField.translatesAutoresizingMaskIntoConstraints = NO;
    self.keyField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    self.keyField.textColor = [UIColor whiteColor];
    self.keyField.attributedPlaceholder = [[NSAttributedString alloc]
        initWithString:@"Dán key hieugamer-XXXXXX vào đây..."
            attributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.55 alpha:1.0]}];
    self.keyField.layer.cornerRadius = 10;
    self.keyField.layer.borderWidth = 1.0;
    self.keyField.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.18].CGColor;
    self.keyField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 1)];
    self.keyField.leftViewMode = UITextFieldViewModeAlways;
    self.keyField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.keyField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.keyField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.keyField.delegate = self;

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.statusLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    self.statusLabel.textColor = [UIColor colorWithRed:1.0 green:0.78 blue:0.35 alpha:1.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 2;

    UIButton *getKeyBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    getKeyBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [getKeyBtn setTitle:@"Lấy Key" forState:UIControlStateNormal];
    [getKeyBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    getKeyBtn.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    getKeyBtn.backgroundColor = [UIColor colorWithRed:0.18 green:0.24 blue:0.36 alpha:1.0];
    getKeyBtn.layer.cornerRadius = 10;
    [getKeyBtn addTarget:self action:@selector(onGetKey) forControlEvents:UIControlEventTouchUpInside];

    self.confirmButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.confirmButton.translatesAutoresizingMaskIntoConstraints = NO;
    [self.confirmButton setTitle:@"Xác nhận" forState:UIControlStateNormal];
    [self.confirmButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.confirmButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
    self.confirmButton.backgroundColor = [UIColor colorWithRed:0.12 green:0.58 blue:0.96 alpha:1.0];
    self.confirmButton.layer.cornerRadius = 10;
    [self.confirmButton addTarget:self action:@selector(onConfirm) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[getKeyBtn, self.confirmButton]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    row.spacing = 10;

    self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    self.spinner.color = [UIColor whiteColor];
    self.spinner.hidesWhenStopped = YES;

    [card addSubview:title];
    [card addSubview:sub];
    [card addSubview:self.countdownLabel];
    [card addSubview:self.keyField];
    [card addSubview:self.statusLabel];
    [card addSubview:row];
    [card addSubview:self.spinner];

    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [card.widthAnchor constraintEqualToConstant:315],

        [title.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [title.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [title.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],

        [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:6],
        [sub.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [sub.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],

        [self.countdownLabel.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:6],
        [self.countdownLabel.centerXAnchor constraintEqualToAnchor:card.centerXAnchor],

        [self.keyField.topAnchor constraintEqualToAnchor:self.countdownLabel.bottomAnchor constant:14],
        [self.keyField.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [self.keyField.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [self.keyField.heightAnchor constraintEqualToConstant:44],

        [self.statusLabel.topAnchor constraintEqualToAnchor:self.keyField.bottomAnchor constant:8],
        [self.statusLabel.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [self.statusLabel.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],

        [row.topAnchor constraintEqualToAnchor:self.statusLabel.bottomAnchor constant:12],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [row.heightAnchor constraintEqualToConstant:44],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20],

        [self.spinner.centerXAnchor constraintEqualToAnchor:self.confirmButton.centerXAnchor],
        [self.spinner.centerYAnchor constraintEqualToAnchor:self.confirmButton.centerYAnchor],
    ]];

    __weak typeof(self) weakSelf = self;
    self.exitTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
        __strong typeof(weakSelf) s = weakSelf;
        if (!s) { [timer invalidate]; return; }
        s.remainingSec -= 1;
        s.countdownLabel.text = [NSString stringWithFormat:@"Tự thoát sau: %lds", (long)MAX(0, s.remainingSec)];
        if (s.remainingSec <= 0) {
            [timer invalidate];
            _exit(0);
        }
    }];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self onConfirm];
    return YES;
}

- (void)onGetKey {
    NSURL *url = [NSURL URLWithString:kGetKeyURL];
    if (url) [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
}

- (void)onConfirm {
    if (self.verifying) return;
    NSString *key = [self.keyField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (key.length == 0) {
        self.statusLabel.text = @"Vui lòng nhập key trước khi xác nhận.";
        return;
    }

    NSURL *apiURL = [NSURL URLWithString:kVerifyAPIURL];
    self.verifying = YES;
    self.confirmButton.enabled = NO;
    [self.confirmButton setTitle:@"" forState:UIControlStateNormal];
    [self.spinner startAnimating];
    self.statusLabel.text = @"Đang kiểm tra key...";

    NSString *deviceId = [UIDevice currentDevice].identifierForVendor.UUIDString ?: @"UNKNOWN-IOS-DEVICE";
    NSString *bundleId = [NSBundle mainBundle].bundleIdentifier ?: @"com.hieugamer.ffhud";
    NSDictionary *body = @{@"key": key, @"deviceId": deviceId, @"bundleId": bundleId};

    NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:apiURL];
    req.HTTPMethod = @"POST";
    req.timeoutInterval = 15.0;
    [req setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
    req.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];

    __weak typeof(self) weakSelf = self;
    [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        (void)resp;
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) s = weakSelf;
            if (!s) return;
            s.verifying = NO;
            s.confirmButton.enabled = YES;
            [s.confirmButton setTitle:@"Xác nhận" forState:UIControlStateNormal];
            [s.spinner stopAnimating];

            if (err || !data) {
                s.statusLabel.text = @"Không thể kết nối máy chủ. Kiểm tra mạng!";
                return;
            }
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if (![json isKindOfClass:[NSDictionary class]]) {
                s.statusLabel.text = @"Phản hồi máy chủ không hợp lệ.";
                return;
            }
            if ([json[@"ok"] boolValue]) {
                double exp = [json[@"expiresAt"] doubleValue];
                if (exp <= 0) exp = [[NSDate date] timeIntervalSince1970] + 86400.0;
                NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
                [ud setObject:key forKey:kDefaultsKey];
                [ud setDouble:exp forKey:kDefaultsExpires];
                [ud synchronize];
                [s.exitTimer invalidate];
                if (s.onSuccess) s.onSuccess();
            } else {
                NSString *msg = [json[@"message"] isKindOfClass:[NSString class]] ? json[@"message"] : nil;
                s.statusLabel.text = msg.length ? msg : @"Key không đúng hoặc đã hết hạn.";
            }
        });
    }] resume];
}
@end

@interface KeyGateManager ()
@property (nonatomic, strong) UIWindow *gateWindow;
@property (nonatomic, strong) UIWindow *bannerWindow;
@end

@implementation KeyGateManager

+ (instancetype)shared {
    static KeyGateManager *inst = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ inst = [[KeyGateManager alloc] init]; });
    return inst;
}

- (BOOL)hasValidKey {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSString *k = [ud stringForKey:kDefaultsKey];
    double exp = [ud doubleForKey:kDefaultsExpires];
    return (k.length > 0 && exp > [[NSDate date] timeIntervalSince1970]);
}

- (NSString *)savedKey {
    return [[NSUserDefaults standardUserDefaults] stringForKey:kDefaultsKey] ?: @"Chưa kích hoạt";
}

- (NSString *)remainingTimeString {
    double rem = [[NSUserDefaults standardUserDefaults] doubleForKey:kDefaultsExpires] - [[NSDate date] timeIntervalSince1970];
    return FormatRemaining(rem);
}

- (void)clearSavedKey {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud removeObjectForKey:kDefaultsKey];
    [ud removeObjectForKey:kDefaultsExpires];
    [ud synchronize];
}

- (void)ensureUnlockedFromWindow:(UIWindow *)hostWindow onUnlocked:(void (^)(void))completion {
    if ([self hasValidKey]) {
        [self showRemainingBanner];
        if (completion) completion();
        return;
    }
    if (self.gateWindow) return;

    UIWindow *win = hostWindow.windowScene
        ? [[UIWindow alloc] initWithWindowScene:hostWindow.windowScene]
        : [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    win.windowLevel = UIWindowLevelAlert + 5;

    HGKeyGateModalVC *vc = [[HGKeyGateModalVC alloc] init];
    __weak typeof(self) weakSelf = self;
    vc.onSuccess = ^{
        weakSelf.gateWindow.hidden = YES;
        weakSelf.gateWindow = nil;
        [weakSelf showRemainingBanner];
        if (completion) completion();
    };
    win.rootViewController = vc;
    self.gateWindow = win;
    [win makeKeyAndVisible];
}

- (void)showRemainingBanner {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.bannerWindow) {
            self.bannerWindow.hidden = YES;
            self.bannerWindow = nil;
        }
        UIWindow *win = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        win.windowLevel = UIWindowLevelAlert + 2;
        win.backgroundColor = [UIColor clearColor];
        win.userInteractionEnabled = NO;

        UIViewController *vc = [[UIViewController alloc] init];
        vc.view.backgroundColor = [UIColor clearColor];
        vc.view.userInteractionEnabled = NO;

        UIView *pill = [[UIView alloc] init];
        pill.translatesAutoresizingMaskIntoConstraints = NO;
        pill.backgroundColor = [UIColor colorWithRed:0.08 green:0.11 blue:0.17 alpha:0.92];
        pill.layer.cornerRadius = 14;
        pill.layer.borderWidth = 1.0;
        pill.layer.borderColor = [UIColor colorWithRed:0.20 green:0.75 blue:1.0 alpha:0.7].CGColor;
        [vc.view addSubview:pill];

        UILabel *lbl = [[UILabel alloc] init];
        lbl.translatesAutoresizingMaskIntoConstraints = NO;
        lbl.text = [NSString stringWithFormat:@"Hiếu Gamer • Còn lại: %@ (3 ngón x3 mở menu)", [self remainingTimeString]];
        lbl.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightSemibold];
        lbl.textColor = [UIColor whiteColor];
        [pill addSubview:lbl];

        [NSLayoutConstraint activateConstraints:@[
            [pill.topAnchor constraintEqualToAnchor:vc.view.safeAreaLayoutGuide.topAnchor constant:10],
            [pill.centerXAnchor constraintEqualToAnchor:vc.view.centerXAnchor],
            [pill.heightAnchor constraintEqualToConstant:32],
            [lbl.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor constant:14],
            [lbl.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor constant:-14],
            [lbl.centerYAnchor constraintEqualToAnchor:pill.centerYAnchor],
        ]];

        win.rootViewController = vc;
        win.hidden = NO;
        self.bannerWindow = win;

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [UIView animateWithDuration:0.3 animations:^{
                self.bannerWindow.alpha = 0.0;
            } completion:^(BOOL finished) {
                (void)finished;
                self.bannerWindow.hidden = YES;
                self.bannerWindow = nil;
            }];
        });
    });
}
@end
