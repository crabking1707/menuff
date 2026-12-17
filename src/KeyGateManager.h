#pragma once
#import <UIKit/UIKit.h>

@interface KeyGateManager : NSObject
+ (instancetype)shared;
- (BOOL)hasValidKey;
- (NSString *)savedKey;
- (NSString *)remainingTimeString;
- (void)clearSavedKey;
- (void)ensureUnlockedFromWindow:(UIWindow *)hostWindow onUnlocked:(void (^)(void))completion;
- (void)showRemainingBanner;
@end
