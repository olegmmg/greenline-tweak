#import <UIKit/UIKit.h>

@interface NonRotatingWindow : UIWindow
@end

@implementation NonRotatingWindow
- (BOOL)_shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)orientation {
    return NO;
}
@end

static NonRotatingWindow *overlayWindow = nil;

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        // Жёсткий размер экрана iPhone X без поворота
        CGRect bounds = CGRectMake(0, 0, 375, 812);
        
        overlayWindow = [[NonRotatingWindow alloc] initWithFrame:bounds];
        overlayWindow.windowLevel = UIWindowLevelAlert + 1000;
        overlayWindow.userInteractionEnabled = NO;
        overlayWindow.backgroundColor = [UIColor clearColor];
        
        // Защищённый слой iOS (вырезается на скриншотах и записях экрана)
        UITextField *secureField = [[UITextField alloc] initWithFrame:bounds];
        secureField.secureTextEntry = YES;
        secureField.userInteractionEnabled = NO;
        
        UIView *secureContainer = nil;
        for (UIView *subview in secureField.subviews) {
            if ([NSStringFromClass([subview class]) containsString:@"CanvasView"] || 
                [NSStringFromClass([subview class]) containsString:@"TextLayout"]) {
                secureContainer = subview;
                break;
            }
        }
        if (!secureContainer) {
            secureContainer = secureField.subviews.firstObject ?: secureField;
        }
        secureContainer.frame = bounds;
        
        // Параметры зелёной полосы:
        // x = 310 (ближе к правому краю; центр экрана = 187, левый край = 40)
        // width = 2.0 (толщина в поинтах; на OLED iPhone X это ровно 6 пикселей)
        CGFloat lineX = 310.0;
        CGFloat lineWidth = 2.0;
        
        UIView *greenLine = [[UIView alloc] initWithFrame:CGRectMake(lineX, 0, lineWidth, 812)];
        // Яркий кислотно-зелёный OLED цвет
        greenLine.backgroundColor = [UIColor colorWithRed:0.15 green:1.0 blue:0.25 alpha:1.0];
        
        // Лёгкое зелёное свечение по краям, как у битой OLED-матрицы
        greenLine.layer.shadowColor = [UIColor greenColor].CGColor;
        greenLine.layer.shadowOffset = CGSizeZero;
        greenLine.layer.shadowRadius = 3.0;
        greenLine.layer.shadowOpacity = 0.9;
        
        [secureContainer addSubview:greenLine];
        [overlayWindow addSubview:secureContainer];
        overlayWindow.hidden = NO;
    });
}

%end
