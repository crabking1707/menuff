#pragma once
#import <UIKit/UIKit.h>

@interface HieuGamerMenuOverlay : NSObject
+ (instancetype)shared;
- (void)installGestureOnWindow:(UIWindow *)hostWindow;
- (void)toggleMenu;
- (void)showMenu;
- (void)hideMenu;
- (BOOL)isMenuVisible;
@end
