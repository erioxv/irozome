// unstock: accent color, rounded font and dark mode for apps in LiveContainer
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString *const kColorKey = @"unstock.color";

static UIColor *Accent(void) {
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:kColorKey] % 3) {
        case 1:  return [UIColor colorWithRed:1.00 green:0.55 blue:0.72 alpha:1];  // sakura pink
        case 2:  return [UIColor colorWithRed:0.55 green:0.76 blue:0.42 alpha:1];  // matcha green
        default: return [UIColor colorWithRed:0.64 green:0.46 blue:1.00 alpha:1];  // sunset purple
    }
}

static UIFont *Rounded(UIFont *font) {
    static __thread BOOL busy;
    if (!font || busy) return font;
    busy = YES;
    UIFontDescriptor *d = [font.fontDescriptor fontDescriptorWithDesign:UIFontDescriptorSystemDesignRounded];
    UIFont *result = d ? [UIFont fontWithDescriptor:d size:font.pointSize] : font;
    busy = NO;
    return result;
}

// A light see-through color layer, for apps that ignore the accent color
static void Wash(UIWindow *window) {
    static char washKey;
    if (window.windowLevel > UIWindowLevelNormal) return;
    UIView *wash = objc_getAssociatedObject(window, &washKey);
    if (!wash) {
        wash = [[UIView alloc] initWithFrame:window.bounds];
        wash.userInteractionEnabled = NO;
        wash.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        wash.layer.zPosition = 1000000;
        [window addSubview:wash];
        objc_setAssociatedObject(window, &washKey, wash, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    wash.backgroundColor = [Accent() colorWithAlphaComponent:0.14];
}

static void Paint(UIWindow *window) {
    Wash(window);
    window.rootViewController.view.tintColor = Accent();
    window.tintColor = Accent();
    window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    [UISwitch appearance].onTintColor = Accent();
    [UITabBar appearance].tintColor = Accent();
    [UINavigationBar appearance].tintColor = Accent();
}

@interface UnstockHandler : NSObject
@end

@implementation UnstockHandler
+ (void)cycle:(UILongPressGestureRecognizer *)press {
    if (press.state != UIGestureRecognizerStateBegan) return;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:([defaults integerForKey:kColorKey] + 1) % 3 forKey:kColorKey];
    Paint((UIWindow *)press.view);
    [[[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium] impactOccurred];
}
@end

%hook UIColor
+ (UIColor *)systemBlueColor { return Accent(); }
%end

%hook UIFont
+ (UIFont *)systemFontOfSize:(CGFloat)size { return Rounded(%orig); }
+ (UIFont *)systemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight { return Rounded(%orig); }
+ (UIFont *)boldSystemFontOfSize:(CGFloat)size { return Rounded(%orig); }
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style { return Rounded(%orig); }
%end

%ctor {
    %init;
    [[NSNotificationCenter defaultCenter] addObserverForName:UIWindowDidBecomeVisibleNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        UIWindow *window = note.object;
        Paint(window);
        static char added;
        if (objc_getAssociatedObject(window, &added)) return;
        UILongPressGestureRecognizer *press =
            [[UILongPressGestureRecognizer alloc] initWithTarget:[UnstockHandler class] action:@selector(cycle:)];
        press.numberOfTouchesRequired = 3;
        press.minimumPressDuration = 0.6;
        press.cancelsTouchesInView = NO;
        [window addGestureRecognizer:press];
        objc_setAssociatedObject(window, &added, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }];
}
