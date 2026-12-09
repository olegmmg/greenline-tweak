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
static UIView *greenLine = nil;
static NSTimer *burnInTimer = nil;

static BOOL isEnabled = YES;
static CGFloat baseLineX = 310.0;
static CGFloat lineWidth = 3.5;
static BOOL antiBurnIn = YES;
static NSInteger burnInStep = 0;

static NSString *const kPrefsPath = @"/var/jb/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist";
static NSString *const kPrefsNotification = @"com.olegmmg.greenlineprefs/ReloadPrefs";

static void UpdateLineLayout(void) {
    if (!overlayWindow || !greenLine) return;

    overlayWindow.hidden = !isEnabled;
    if (!isEnabled) return;

    CGFloat offset = 0.0;
    if (antiBurnIn) {
        // Сдвиг: 0 -> +1.0 pt -> 0 -> -1.0 pt (защита субпикселей OLED)
        if (burnInStep == 1) offset = 1.0;
        else if (burnInStep == 3) offset = -1.0;
    }

    CGFloat finalX = baseLineX + offset;
    if (finalX < 0) finalX = 0;
    if (finalX > 375.0 - lineWidth) finalX = 375.0 - lineWidth;

    greenLine.frame = CGRectMake(finalX, 0, lineWidth, 812.0);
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
        // Fallback для rootful, если вдруг понадобится
        prefs = [NSDictionary dictionaryWithContentsOfFile:@"/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist"];
    }

    isEnabled = prefs[@"enabled"] ? [prefs[@"enabled"] boolValue] : YES;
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

    greenLine = [[UIView alloc] initWithFrame:CGRectMake(baseLineX, 0, lineWidth, 812.0)];
    greenLine.backgroundColor = [UIColor colorWithRed:0.12 green:1.0 blue:0.18 alpha:1.0];

    [secureContainer addSubview:greenLine];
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
