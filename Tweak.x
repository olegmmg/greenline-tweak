#import <UIKit/UIKit.h>

@interface NonRotatingWindow : UIWindow
@end

@implementation NonRotatingWindow
- (BOOL)_shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)orientation {
    return NO;
}
+ (BOOL)_isSecure {
    return YES;
}
@end

static NonRotatingWindow *overlayWindow = nil;
static UIView *renderContainer = nil;
static NSTimer *burnInTimer = nil;

static BOOL isEnabled = YES;
static BOOL antiBurnIn = YES;
static BOOL wreckedLines = NO;
static BOOL wreckedSpots = NO;
static NSArray *customLines = nil;
static NSArray *customSpots = nil;
static NSInteger burnInStep = 0;

static NSString *const kPrefsPath = @"/var/jb/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist";
static NSString *const kPrefsNotification = @"com.olegmmg.greenlineprefs/ReloadPrefs";

static UIColor *ColorFromKey(NSString *key) {
    if ([key isEqualToString:@"pink"]) {
        return [UIColor colorWithRed:1.0 green:0.12 blue:0.78 alpha:1.0];
    } else if ([key isEqualToString:@"white"]) {
        return [UIColor colorWithRed:0.95 green:1.0 blue:0.98 alpha:1.0];
    } else if ([key isEqualToString:@"cyan"]) {
        return [UIColor colorWithRed:0.15 green:0.95 blue:1.0 alpha:1.0];
    }
    return [UIColor colorWithRed:0.12 green:1.0 blue:0.18 alpha:1.0];
}

static void AddOLEDLine(UIView *parent, CGFloat x, CGFloat y, CGFloat w, CGFloat h, UIColor *color) {
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(x, y, w, h)];
    line.backgroundColor = color;
    [parent addSubview:line];
}

static void AddRoundOLEDSpot(UIView *parent, CGPoint center, CGFloat rx, CGFloat ry) {
    CGRect ovalRect = CGRectMake(center.x - rx, center.y - ry, rx * 2.0, ry * 2.0);
    UIBezierPath *path = [UIBezierPath bezierPathWithOvalInRect:ovalRect];
    CAShapeLayer *spot = [CAShapeLayer layer];
    spot.path = path.CGPath;
    spot.fillColor = [UIColor blackColor].CGColor;
    [parent.layer addSublayer:spot];
}

static void RebuildAllLayers(void) {
    if (!overlayWindow || !renderContainer) return;

    overlayWindow.hidden = !isEnabled;
    if (!isEnabled) return;

    for (UIView *v in [renderContainer.subviews copy]) {
        [v removeFromSuperview];
    }
    for (CALayer *l in [renderContainer.layer.sublayers copy]) {
        [l removeFromSuperlayer];
    }

    UIColor *oledGreen = ColorFromKey(@"green");
    UIColor *oledBrightGreen = [UIColor colorWithRed:0.55 green:1.0 blue:0.58 alpha:1.0];
    UIColor *oledPink = ColorFromKey(@"pink");
    UIColor *oledWhite = ColorFromKey(@"white");

    if (wreckedLines) {
        AddOLEDLine(renderContainer, 18.0,  0, 1.0, 812.0, oledGreen);
        AddOLEDLine(renderContainer, 54.0,  0, 2.5, 812.0, oledPink);
        AddOLEDLine(renderContainer, 57.5,  0, 0.8, 812.0, oledWhite);
        AddOLEDLine(renderContainer, 112.0, 0, 1.2, 812.0, oledGreen);
        AddOLEDLine(renderContainer, 196.0, 0, 1.5, 812.0, oledPink);
        AddOLEDLine(renderContainer, 245.0, 0, 0.8, 812.0, oledGreen);

        AddOLEDLine(renderContainer, 298.0, 0, 1.2, 812.0, oledPink);
        AddOLEDLine(renderContainer, 303.0, 0, 2.0, 812.0, oledWhite);
        AddOLEDLine(renderContainer, 310.0, 0, 3.5, 812.0, oledGreen);
        AddOLEDLine(renderContainer, 315.5, 0, 1.5, 812.0, oledPink);
        AddOLEDLine(renderContainer, 322.0, 0, 4.5, 812.0, oledGreen);
        AddOLEDLine(renderContainer, 327.0, 0, 1.5, 812.0, oledBrightGreen);
        AddOLEDLine(renderContainer, 334.0, 0, 3.0, 812.0, oledPink);
        AddOLEDLine(renderContainer, 338.0, 0, 1.0, 812.0, oledWhite);
        AddOLEDLine(renderContainer, 351.0, 0, 2.2, 812.0, oledGreen);

        AddOLEDLine(renderContainer, 275.0, 518.0, 100.0, 1.5, oledGreen);
        AddOLEDLine(renderContainer, 300.0, 521.0, 75.0,  1.0, oledPink);
    }

    if (wreckedSpots) {
        AddRoundOLEDSpot(renderContainer, CGPointMake(365.0, 520.0), 34.0, 46.0);
        AddRoundOLEDSpot(renderContainer, CGPointMake(344.0, 536.0), 20.0, 24.0);
        AddRoundOLEDSpot(renderContainer, CGPointMake(370.0, 465.0), 16.0, 20.0);
        AddRoundOLEDSpot(renderContainer, CGPointMake(8.0,   620.0), 18.0, 24.0);
    }

    for (NSDictionary *line in customLines) {
        CGFloat x = [line[@"x"] floatValue];
        CGFloat w = [line[@"width"] floatValue];
        UIColor *col = ColorFromKey(line[@"color"]);
        AddOLEDLine(renderContainer, x, 0, w, 812.0, col);
    }

    for (NSDictionary *spot in customSpots) {
        CGFloat x = [spot[@"x"] floatValue];
        CGFloat y = [spot[@"y"] floatValue];
        CGFloat r = [spot[@"radius"] floatValue];
        AddRoundOLEDSpot(renderContainer, CGPointMake(x, y), r, r);
    }
}

static void UpdateBurnInOffset(void) {
    if (!renderContainer) return;
    CGFloat offset = 0.0;
    if (antiBurnIn) {
        if (burnInStep == 1) offset = 1.0;
        else if (burnInStep == 3) offset = -1.0;
    }
    renderContainer.frame = CGRectMake(offset, 0, 375.0, 812.0);
}

static void SetupBurnInTimer(void) {
    if (burnInTimer) {
        [burnInTimer invalidate];
        burnInTimer = nil;
    }
    if (antiBurnIn && isEnabled) {
        burnInTimer = [NSTimer scheduledTimerWithTimeInterval:30.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
            burnInStep = (burnInStep + 1) % 4;
            UpdateBurnInOffset();
        }];
    } else {
        burnInStep = 0;
        UpdateBurnInOffset();
    }
}

static void LoadPreferences(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    if (!prefs) {
        prefs = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist"];
    }

    isEnabled = prefs[@"enabled"] ? [prefs[@"enabled"] boolValue] : YES;
    antiBurnIn = prefs[@"antiBurnIn"] ? [prefs[@"antiBurnIn"] boolValue] : YES;
    wreckedLines = prefs[@"wreckedLines"] ? [prefs[@"wreckedLines"] boolValue] : NO;
    wreckedSpots = prefs[@"wreckedSpots"] ? [prefs[@"wreckedSpots"] boolValue] : NO;
    customLines = prefs[@"customLines"] ?: [NSArray array];
    customSpots = prefs[@"customSpots"] ?: [NSArray array];

    if (!wreckedLines && !wreckedSpots && customLines.count == 0 && customSpots.count == 0) {
        customLines = @[@{@"color": @"green", @"x": @310, @"width": @3.5}];
    }

    RebuildAllLayers();
    SetupBurnInTimer();
}

static void PreferencesChangedCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        LoadPreferences();
    });
}

static void SetupGreenLineOverlay(void) {
    if (overlayWindow) return;

    UIWindowScene *targetScene = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            targetScene = (UIWindowScene *)scene;
            if (scene.activationState == UISceneActivationStateForegroundActive) {
                break;
            }
        }
    }

    CGRect bounds = CGRectMake(0, 0, 375, 812);

    if (targetScene) {
        overlayWindow = [[NonRotatingWindow alloc] initWithWindowScene:targetScene];
        overlayWindow.frame = bounds;
    } else {
        overlayWindow = [[NonRotatingWindow alloc] initWithFrame:bounds];
    }

    overlayWindow.windowLevel = 2000;
    overlayWindow.userInteractionEnabled = NO;
    overlayWindow.backgroundColor = [UIColor clearColor];
    overlayWindow.clipsToBounds = YES;

    UITextField *secureField = [[UITextField alloc] initWithFrame:bounds];
    secureField.secureTextEntry = YES;
    secureField.userInteractionEnabled = NO;

    UIView *secureContainer = nil;
    for (UIView *subview in secureField.subviews) {
        NSString *cls = NSStringFromClass([subview class]);
        if ([cls containsString:@"CanvasView"] || [cls containsString:@"TextLayout"]) {
            secureContainer = subview;
            break;
        }
    }
    if (!secureContainer) {
        secureContainer = secureField.subviews.firstObject ?: secureField;
    }
    secureContainer.frame = bounds;
    secureContainer.userInteractionEnabled = NO;

    renderContainer = [[UIView alloc] initWithFrame:bounds];
    renderContainer.userInteractionEnabled = NO;
    [secureContainer addSubview:renderContainer];

    [overlayWindow addSubview:secureContainer];

    LoadPreferences();
}

%ctor {
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        PreferencesChangedCallback,
        (__bridge CFStringRef)kPrefsNotification,
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        SetupGreenLineOverlay();
    });
}

