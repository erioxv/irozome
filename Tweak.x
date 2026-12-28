// Irozome: colors, rounded font and dark mode for apps in LiveContainer
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString *const kColorKey = @"irozome.color";

// name, red, green, blue, screen wash strength
typedef struct { __unsafe_unretained NSString *name; CGFloat r, g, b, wash; } Shade;
static const Shade kShades[] = {
    {@"fuji \u85e4",   0.64, 0.46, 1.00, 0.14},
    {@"sakura \u685c", 1.00, 0.55, 0.72, 0.14},
    {@"matcha \u62b9\u8336", 0.55, 0.76, 0.42, 0.14},
    {@"sora \u7a7a",   0.38, 0.66, 1.00, 0.14},
    {@"momiji \u7d05\u8449", 0.95, 0.30, 0.28, 0.13},
    {@"mikan \u871c\u67d1",  1.00, 0.58, 0.20, 0.12},
    {@"yuzu \u67da\u5b50",   0.98, 0.82, 0.25, 0.10},
    {@"mizu \u6c34",   0.30, 0.85, 0.82, 0.12},
    {@"kuro \u9ed2",   0.82, 0.82, 0.86, 0.00},
};
static const NSInteger kShadeCount = sizeof(kShades) / sizeof(kShades[0]);

static Shade Current(void) {
    NSInteger i = [[NSUserDefaults standardUserDefaults] integerForKey:kColorKey];
    return kShades[(i >= 0 ? i : 0) % kShadeCount];
}

static UIColor *Accent(void) {
    Shade s = Current();
    return [UIColor colorWithRed:s.r green:s.g blue:s.b alpha:1];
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
    wash.backgroundColor = [Accent() colorWithAlphaComponent:Current().wash];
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

// Shows the color's name for a moment after switching
static void Toast(UIWindow *window) {
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 180, 40)];
    label.text = Current().name;
    label.textAlignment = NSTextAlignmentCenter;
    label.textColor = Accent();
    label.backgroundColor = [UIColor colorWithWhite:0 alpha:0.75];
    label.font = [UIFont boldSystemFontOfSize:17];
    label.layer.cornerRadius = 20;
    label.layer.masksToBounds = YES;
    label.layer.zPosition = 1000001;
    label.center = CGPointMake(CGRectGetMidX(window.bounds), window.safeAreaInsets.top + 30);
    [window addSubview:label];
    [UIView animateWithDuration:0.4 delay:1.0 options:0 animations:^{ label.alpha = 0; }
                     completion:^(BOOL done) { [label removeFromSuperview]; }];
}

@interface IrozomeHandler : NSObject
@end

@implementation IrozomeHandler
+ (void)cycle:(UILongPressGestureRecognizer *)press {
    if (press.state != UIGestureRecognizerStateBegan) return;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setInteger:([defaults integerForKey:kColorKey] + 1) % kShadeCount forKey:kColorKey];
    UIWindow *window = (UIWindow *)press.view;
    Paint(window);
    for (UIWindow *other in window.windowScene.windows) Paint(other);
    Toast(window);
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
            [[UILongPressGestureRecognizer alloc] initWithTarget:[IrozomeHandler class] action:@selector(cycle:)];
        press.numberOfTouchesRequired = 3;
        press.minimumPressDuration = 0.6;
        press.cancelsTouchesInView = NO;
        [window addGestureRecognizer:press];
        objc_setAssociatedObject(window, &added, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }];
}
