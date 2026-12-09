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

    // Скрытый слой iOS для защиты от скриншотов и записи экрана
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

    // Оригинальная OLED-линия: резкие края без неона, толщина 3.5 pt (~10.5 физических пикселей)
    UIView *greenLine = [[UIView alloc] initWithFrame:CGRectMake(310.0, 0, 3.5, 812.0)];
    greenLine.backgroundColor = [UIColor colorWithRed:0.12 green:1.0 blue:0.18 alpha:1.0];

    [secureContainer addSubview:greenLine];
    [overlayWindow addSubview:secureContainer];

    overlayWindow.hidden = NO;
}

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        SetupGreenLineOverlay();
    });
}
