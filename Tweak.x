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

    // Находим активную сцену экрана для iOS 16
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

    overlayWindow.windowLevel = 2000; // Поверх всех системных окон и статус-бара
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

    // Зелёная OLED-полоса от верха до низа (x = 310, толщина = 2.5 pt)
    UIView *greenLine = [[UIView alloc] initWithFrame:CGRectMake(310.0, 0, 2.5, 812.0)];
    greenLine.backgroundColor = [UIColor colorWithRed:0.1 green:1.0 blue:0.2 alpha:1.0];
    greenLine.layer.shadowColor = [UIColor greenColor].CGColor;
    greenLine.layer.shadowOffset = CGSizeZero;
    greenLine.layer.shadowRadius = 4.0;
    greenLine.layer.shadowOpacity = 1.0;

    [secureContainer addSubview:greenLine];
    [overlayWindow addSubview:secureContainer];

    // Обязательно делаем окно видимым без перехвата фокуса
    overlayWindow.hidden = NO;
}

%ctor {
    // Запускаем через 3 секунды после старта SpringBoard (работает и при респринге)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        SetupGreenLineOverlay();
    });
}
