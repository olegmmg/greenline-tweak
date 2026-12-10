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
static UIView *mainGreenLine = nil;
static UIView *wreckedContainer = nil;
static NSTimer *burnInTimer = nil;

static BOOL isEnabled = YES;
static BOOL wreckedMode = YES;
static CGFloat baseLineX = 310.0;
static CGFloat lineWidth = 3.5;
static BOOL antiBurnIn = YES;
static NSInteger burnInStep = 0;

static NSString *const kPrefsPath = @"/var/jb/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist";
static NSString *const kPrefsNotification = @"com.olegmmg.greenlineprefs/ReloadPrefs";

static void UpdateLineLayout(void) {
    if (!overlayWindow || !mainGreenLine) return;

    overlayWindow.hidden = !isEnabled;
    if (!isEnabled) return;

    CGFloat offset = 0.0;
    if (antiBurnIn) {
        if (burnInStep == 1) offset = 1.0;
        else if (burnInStep == 3) offset = -1.0;
    }

    CGFloat finalX = baseLineX + offset;
    if (finalX < 0) finalX = 0;
    if (finalX > 375.0 - lineWidth) finalX = 375.0 - lineWidth;

    mainGreenLine.frame = CGRectMake(finalX, 0, lineWidth, 812.0);

    if (wreckedContainer) {
        wreckedContainer.hidden = !wreckedMode;
        wreckedContainer.frame = CGRectMake(offset, 0, 375.0, 812.0);
    }
}

static void SetupBurnInTimer(void) {
    if (burnInTimer) {
        [burnInTimer invalidate];
        burnInTimer = nil;
    }
    if (antiBurnIn && isEnabled) {
        burnInTimer = [NSTimer scheduledTimerWithTimeInterval:30.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
            burnInStep = (burnInStep + 1) % 4;
            UpdateLineLayout();
        }];
    } else {
        burnInStep = 0;
    }
}

static void LoadPreferences(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    if (!prefs) {
        prefs = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist"];
    }

    isEnabled = prefs[@"enabled"] ? [prefs[@"enabled"] boolValue] : YES;
    wreckedMode = prefs[@"wreckedMode"] ? [prefs[@"wreckedMode"] boolValue] : YES;
    baseLineX = prefs[@"lineX"] ? [prefs[@"lineX"] floatValue] : 310.0;
    lineWidth = prefs[@"lineWidth"] ? [prefs[@"lineWidth"] floatValue] : 3.5;
    antiBurnIn = prefs[@"antiBurnIn"] ? [prefs[@"antiBurnIn"] boolValue] : YES;

    UpdateLineLayout();
    SetupBurnInTimer();
}

static void PreferencesChangedCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        LoadPreferences();
    });
}

static void AddOLEDLine(UIView *parent, CGFloat x, CGFloat y, CGFloat w, CGFloat h, UIColor *color) {
    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(x, y, w, h)];
    line.backgroundColor = color;
    [parent addSubview:line];
}

static void AddOLEDInkBlob(UIView *parent, CGPoint center, CGFloat rx, CGFloat ry) {
    // Неровная клякса вытекших пикселей OLED
    UIBezierPath *path = [UIBezierPath bezierPath];
    NSInteger points = 16;
    CGFloat offsets[] = {1.0, 0.82, 1.12, 0.9, 1.18, 0.78, 1.05, 0.95, 1.15, 0.85, 1.08, 0.76, 1.14, 0.92, 1.04, 0.88};
    for (NSInteger i = 0; i < points; i++) {
        CGFloat angle = (2.0 * M_PI * i) / points;
        CGFloat rScale = offsets[i % 16];
        CGFloat px = center.x + cos(angle) * rx * rScale;
        CGFloat py = center.y + sin(angle) * ry * rScale;
        if (i == 0) [path moveToPoint:CGPointMake(px, py)];
        else [path addLineToPoint:CGPointMake(px, py)];
    }
    [path closePath];

    CAShapeLayer *blob = [CAShapeLayer layer];
    blob.path = path.CGPath;
    blob.fillColor = [UIColor blackColor].CGColor;
    [parent.layer addSublayer:blob];
}

static void BuildWreckedEffects(UIView *container) {
    UIColor *oledGreen = [UIColor colorWithRed:0.12 green:1.0 blue:0.18 alpha:1.0];
    UIColor *oledBrightGreen = [UIColor colorWithRed:0.55 green:1.0 blue:0.58 alpha:1.0];
    UIColor *oledPink = [UIColor colorWithRed:1.0 green:0.12 blue:0.78 alpha:1.0];
    UIColor *oledWhite = [UIColor colorWithRed:0.95 green:1.0 blue:0.98 alpha:1.0];

    // Пучок битых вертикальных линий по всему экрану
    AddOLEDLine(container, 18.0,  0, 1.0, 812.0, oledGreen);
    AddOLEDLine(container, 54.0,  0, 2.5, 812.0, oledPink);
    AddOLEDLine(container, 57.5,  0, 0.8, 812.0, oledWhite);
    AddOLEDLine(container, 112.0, 0, 1.2, 812.0, oledGreen);
    AddOLEDLine(container, 196.0, 0, 1.5, 812.0, oledPink);
    AddOLEDLine(container, 245.0, 0, 0.8, 812.0, oledGreen);
    
    // Основной пучок в районе точки удара справа (X: 295–355)
    AddOLEDLine(container, 298.0, 0, 1.2, 812.0, oledPink);
    AddOLEDLine(container, 303.0, 0, 2.0, 812.0, oledWhite);
    AddOLEDLine(container, 315.5, 0, 1.5, 812.0, oledPink);
    AddOLEDLine(container, 322.0, 0, 4.5, 812.0, oledGreen);
    AddOLEDLine(container, 327.0, 0, 1.5, 812.0, oledBrightGreen);
    AddOLEDLine(container, 334.0, 0, 3.0, 812.0, oledPink);
    AddOLEDLine(container, 338.0, 0, 1.0, 812.0, oledWhite);
    AddOLEDLine(container, 351.0, 0, 2.2, 812.0, oledGreen);

    // Горизонтальная трещина-полоса из места удара
    AddOLEDLine(container, 260.0, 518.0, 115.0, 1.5, oledGreen);
    AddOLEDLine(container, 290.0, 521.0, 85.0,  1.0, oledPink);

    // Чёрные пятна вытекшей матрицы (точка удара справа снизу + подтёк у выреза сверху)
    AddOLEDInkBlob(container, CGPointMake(362.0, 520.0), 42.0, 68.0);
    AddOLEDInkBlob(container, CGPointMake(332.0, 535.0), 22.0, 34.0);
    AddOLEDInkBlob(container, CGPointMake(368.0, 445.0), 18.0, 28.0);
    AddOLEDInkBlob(container, CGPointMake(78.0,  34.0),  26.0, 20.0);
    AddOLEDInkBlob(container, CGPointMake(52.0,  46.0),  14.0, 12.0);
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

    wreckedContainer = [[UIView alloc] initWithFrame:bounds];
    wreckedContainer.userInteractionEnabled = NO;
    BuildWreckedEffects(wreckedContainer);
    [secureContainer addSubview:wreckedContainer];

    mainGreenLine = [[UIView alloc] initWithFrame:CGRectMake(baseLineX, 0, lineWidth, 812.0)];
    mainGreenLine.backgroundColor = [UIColor colorWithRed:0.12 green:1.0 blue:0.18 alpha:1.0];
    [secureContainer addSubview:mainGreenLine];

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
