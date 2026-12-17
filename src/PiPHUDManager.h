#pragma once
#import <UIKit/UIKit.h>

// Cửa sổ HUD nổi Picture-in-Picture (hoạt động trên iOS 15–18.7.1 không cần Jailbreak)
@interface PiPHUDManager : NSObject
+ (instancetype)shared;
- (void)attachHostView:(UIView *)hostView;
- (BOOL)isPiPActive;
- (void)startPiPHUD;
- (void)stopPiPHUD;
@end
