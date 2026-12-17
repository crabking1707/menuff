#import "PiPHUDManager.h"
#import <AVKit/AVKit.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#include "MenuConfig.h"
#include "DSClient.h"

@interface PiPHUDManager () <AVPictureInPictureControllerDelegate, AVPictureInPictureSampleBufferPlaybackDelegate>
@property (nonatomic, strong) UIView *pipContainerView;
@property (nonatomic, strong) AVSampleBufferDisplayLayer *displayLayer;
@property (nonatomic, strong) AVPictureInPictureController *pipController;
@property (nonatomic, strong) CADisplayLink *displayLink;
@property (nonatomic, assign) BOOL active;
@property (nonatomic, assign) NSInteger frameIndex;
@end

@implementation PiPHUDManager

+ (instancetype)shared {
    static PiPHUDManager *inst = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ inst = [[PiPHUDManager alloc] init]; });
    return inst;
}

- (void)configureAudioSession {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    NSError *err = nil;
    [session setCategory:AVAudioSessionCategoryPlayback
             withOptions:AVAudioSessionCategoryOptionMixWithOthers
                   error:&err];
    [session setActive:YES error:&err];
}

- (void)attachHostView:(UIView *)hostView {
    if (!hostView || self.pipController) return;
    [self configureAudioSession];

    // Tạo một view nhỏ gần như trong suốt trong hostView để neo AVSampleBufferDisplayLayer
    self.pipContainerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 2, 2)];
    self.pipContainerView.alpha = 0.01;
    self.pipContainerView.userInteractionEnabled = NO;
    [hostView addSubview:self.pipContainerView];

    self.displayLayer = [[AVSampleBufferDisplayLayer alloc] init];
    self.displayLayer.frame = CGRectMake(0, 0, 320, 140);
    self.displayLayer.videoGravity = AVLayerVideoGravityResizeAspect;
    [self.pipContainerView.layer addSublayer:self.displayLayer];

    if ([AVPictureInPictureController isPictureInPictureSupported]) {
        AVPictureInPictureControllerContentSource *source =
            [[AVPictureInPictureControllerContentSource alloc] initWithSampleBufferDisplayLayer:self.displayLayer
                                                                               playbackDelegate:self];
        self.pipController = [[AVPictureInPictureController alloc] initWithContentSource:source];
        self.pipController.delegate = self;
        self.pipController.canStartPictureInPictureAutomaticallyFromInline = YES;
        if ([self.pipController respondsToSelector:@selector(setRequiresLinearPlayback:)]) {
            self.pipController.requiresLinearPlayback = YES;
        }
    }
}

- (BOOL)isPiPActive {
    return self.active || self.pipController.isPictureInPictureActive;
}

- (void)startPiPHUD {
    if (!self.pipController) return;
    [self configureAudioSession];
    [self startRenderLoop];
    [self renderOneFrame];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (!self.pipController.isPictureInPictureActive) {
            [self.pipController startPictureInPicture];
        }
    });
    self.active = YES;
    HieuGamer::SharedMenuState().pipHudActive = true;
}

- (void)stopPiPHUD {
    if (self.pipController.isPictureInPictureActive) {
        [self.pipController stopPictureInPicture];
    }
    [self stopRenderLoop];
    self.active = NO;
    HieuGamer::SharedMenuState().pipHudActive = false;
}

- (void)startRenderLoop {
    if (self.displayLink) return;
    self.displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(onTick)];
    self.displayLink.preferredFramesPerSecond = 15;
    [self.displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)stopRenderLoop {
    [self.displayLink invalidate];
    self.displayLink = nil;
}

- (void)onTick {
    [self renderOneFrame];
}

- (void)renderOneFrame {
    if (!self.displayLayer) return;
    if (self.displayLayer.status == AVQueuedSampleBufferRenderingStatusFailed) {
        [self.displayLayer flush];
    }

    const int width = 420;
    const int height = 180;

    CVPixelBufferRef pxBuf = NULL;
    NSDictionary *attrs = @{
        (id)kCVPixelBufferCGImageCompatibilityKey: @YES,
        (id)kCVPixelBufferCGBitmapContextCompatibilityKey: @YES,
        (id)kCVPixelBufferIOSurfacePropertiesKey: @{}
    };
    CVReturn status = CVPixelBufferCreate(kCFAllocatorDefault, width, height,
                                          kCVPixelFormatType_32BGRA,
                                          (__bridge CFDictionaryRef)attrs, &pxBuf);
    if (status != kCVReturnSuccess || !pxBuf) return;

    CVPixelBufferLockBaseAddress(pxBuf, 0);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(
        CVPixelBufferGetBaseAddress(pxBuf),
        width, height, 8,
        CVPixelBufferGetBytesPerRow(pxBuf),
        cs,
        kCGBitmapByteOrder32Little | kCGImageAlphaPremultipliedFirst
    );

    if (ctx) {
        // Đảo trục Y để dùng UIKit / NSString drawAtPoint thuận chiều
        CGContextTranslateCTM(ctx, 0, height);
        CGContextScaleCTM(ctx, 1.0, -1.0);

        UIGraphicsPushContext(ctx);

        // Nền tối HUD
        [[UIColor colorWithRed:0.05 green:0.08 blue:0.13 alpha:1.0] setFill];
        UIRectFill(CGRectMake(0, 0, width, height));

        // Viền xanh cyan
        UIBezierPath *border = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(4, 4, width - 8, height - 8) cornerRadius:14];
        [[UIColor colorWithRed:0.18 green:0.75 blue:1.0 alpha:0.9] setStroke];
        border.lineWidth = 2.5;
        [border stroke];

        // Tiêu đề tác giả
        NSDictionary *titleAttr = @{
            NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightBlack],
            NSForegroundColorAttributeName: [UIColor colorWithRed:0.35 green:0.86 blue:1.0 alpha:1.0]
        };
        [@"HIẾU GAMER • HUD NỔI (PiP)" drawAtPoint:CGPointMake(18, 16) withAttributes:titleAttr];

        // Trạng thái DS & các tính năng đang bật
        auto &st = HieuGamer::SharedMenuState();
        NSString *dsTxt = HieuGamer::DSClient::Shared().statusText();
        NSString *line1 = [NSString stringWithFormat:@"DS: %@", dsTxt];
        NSString *line2 = [NSString stringWithFormat:@"Aim: %@ | Touch: %@ | FOV: %.0f°",
                           st.aimSilent ? @"ON" : @"OFF",
                           st.aimTouch ? @"ON" : @"OFF",
                           st.aimbotFov];
        NSString *line3 = [NSString stringWithFormat:@"ESP 3D: %@ | Box: %@ | Line: %@ | Xương: %@",
                           st.enableEsp3D ? @"ON" : @"OFF",
                           st.drawBox ? @"ON" : @"OFF",
                           st.drawLine ? @"ON" : @"OFF",
                           st.drawSkeleton ? @"ON" : @"OFF"];
        NSString *line4 = [NSString stringWithFormat:@"Đổi Súng: %@ | Bom Keo: %@ | Offset: %@",
                           st.fastWeaponSwap ? @"ON" : @"OFF",
                           st.infiniteGlooWall ? @"ON" : @"OFF",
                           HieuGamer::SharedOffsets().hasCoreOffsets() ? @"OK" : @"Chưa gán"];

        NSDictionary *bodyAttr = @{
            NSFontAttributeName: [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightSemibold],
            NSForegroundColorAttributeName: [UIColor whiteColor]
        };
        [line1 drawAtPoint:CGPointMake(18, 50) withAttributes:bodyAttr];
        [line2 drawAtPoint:CGPointMake(18, 76) withAttributes:bodyAttr];
        [line3 drawAtPoint:CGPointMake(18, 102) withAttributes:bodyAttr];
        [line4 drawAtPoint:CGPointMake(18, 128) withAttributes:bodyAttr];

        // Chấm nhịp tim để xác nhận HUD đang vẽ sống
        self.frameIndex++;
        UIColor *dotColor = (self.frameIndex % 15 < 8)
            ? [UIColor colorWithRed:0.25 green:0.95 blue:0.55 alpha:1.0]
            : [UIColor colorWithRed:0.15 green:0.55 blue:0.35 alpha:1.0];
        [dotColor setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(width - 28, 20, 12, 12)] fill];

        UIGraphicsPopContext();
        CGContextRelease(ctx);
    }
    CGColorSpaceRelease(cs);
    CVPixelBufferUnlockBaseAddress(pxBuf, 0);

    CMVideoFormatDescriptionRef fmt = NULL;
    CMVideoFormatDescriptionCreateForImageBuffer(kCFAllocatorDefault, pxBuf, &fmt);
    if (fmt) {
        CMSampleTimingInfo timing{};
        timing.duration = CMTimeMake(1, 15);
        timing.presentationTimeStamp = CMClockGetTime(CMClockGetHostTimeClock());
        timing.decodeTimeStamp = kCMTimeInvalid;

        CMSampleBufferRef sb = NULL;
        CMSampleBufferCreateReadyWithImageBuffer(kCFAllocatorDefault, pxBuf, fmt, &timing, &sb);
        if (sb) {
            CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(sb, true);
            if (attachments && CFArrayGetCount(attachments) > 0) {
                CFMutableDictionaryRef dict = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(attachments, 0);
                CFDictionarySetValue(dict, kCMSampleAttachmentKey_DisplayImmediately, kCFBooleanTrue);
            }
            [self.displayLayer enqueueSampleBuffer:sb];
            CFRelease(sb);
        }
        CFRelease(fmt);
    }
    CVPixelBufferRelease(pxBuf);
}

#pragma mark - AVPictureInPictureSampleBufferPlaybackDelegate

- (void)pictureInPictureController:(AVPictureInPictureController *)pictureInPictureController setPlaying:(BOOL)playing {
    (void)pictureInPictureController;
    (void)playing;
}

- (CMTimeRange)pictureInPictureControllerTimeRangeForPlayback:(AVPictureInPictureController *)pictureInPictureController {
    (void)pictureInPictureController;
    return CMTimeRangeMake(kCMTimeZero, CMTimeMake(3600 * 24, 1));
}

- (BOOL)pictureInPictureControllerIsPlaybackPaused:(AVPictureInPictureController *)pictureInPictureController {
    (void)pictureInPictureController;
    return NO;
}

- (void)pictureInPictureController:(AVPictureInPictureController *)pictureInPictureController didTransitionToRenderSize:(CMVideoDimensions)newRenderSize {
    (void)pictureInPictureController;
    (void)newRenderSize;
}

- (void)pictureInPictureController:(AVPictureInPictureController *)pictureInPictureController skipByInterval:(CMTime)skipInterval completionHandler:(void (^)(void))completionHandler {
    (void)pictureInPictureController;
    (void)skipInterval;
    if (completionHandler) completionHandler();
}

#pragma mark - AVPictureInPictureControllerDelegate

- (void)pictureInPictureControllerDidStopPictureInPicture:(AVPictureInPictureController *)pictureInPictureController {
    (void)pictureInPictureController;
    [self stopRenderLoop];
    self.active = NO;
    HieuGamer::SharedMenuState().pipHudActive = false;
}

@end
