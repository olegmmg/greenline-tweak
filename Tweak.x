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
        CGRect bounds = CGRectMake(0, 0, 375, 812); // Жёсткий размер iPhone X без поворота
        
        overlayWindow = [[NonRotatingWindow alloc] initWithFrame:bounds];
        overlayWindow.windowLevel = UIWindowLevelAlert + 1000;
        overlayWindow.userInteractionEnabled = NO;
        overlayWindow.backgroundColor = [UIColor clearColor];
        
        // Защищённый слой iOS — вырезается на скриншотах и записях экрана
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
        
        UIImage *img = [UIImage imageWithContentsOfFile:@"/var/mobile/Documents/line.png"];
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:bounds];
        imageView.image = img;
        imageView.contentMode = UIViewContentModeScaleToFill;
        
        [secureContainer addSubview:imageView];
        [overlayWindow addSubview:secureContainer];
        overlayWindow.hidden = NO;
    });
}

%end
