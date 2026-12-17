// Independent interoperability shim; no WALegacy source or executable included.
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <CoreGraphics/CoreGraphics.h>
#import <math.h>

static const char *kMissingSelector =
    "_selectedTabBarItemImageWithTintColor:metrics:style:forScreenScale:";

// The crash records identify the selector but not its complete private ABI.
// On arm64 the first explicit object argument is in x2. Accept remaining
// arguments variadically and deliberately never read them. UIKit calls this
// selector directly; the guessed type metadata is not for NSInvocation use.
static UIImage *WATintedFallback(UIImage *source, SEL command, UIColor *tint, ...) {
    (void)command;
    if (!source || ![source isKindOfClass:[UIImage class]]) return source;
    if (![tint isKindOfClass:[UIColor class]]) return source;
    CGSize size = source.size;
    CGFloat scale = source.scale;
    if (!isfinite(size.width) || !isfinite(size.height) ||
        size.width <= 0 || size.height <= 0 ||
        size.width > 256 || size.height > 256) return source;
    if (!isfinite(scale) || scale <= 0 || scale > 4) scale = 1;
    UIImage *result = nil;
    BOOL started = NO;
    @try {
        UIGraphicsBeginImageContextWithOptions(size, NO, scale);
        started = YES;
        CGContextRef ctx = UIGraphicsGetCurrentContext();
        if (ctx) {
            CGRect bounds = (CGRect){CGPointZero, size};
            [source drawInRect:bounds];
            CGContextSetBlendMode(ctx, kCGBlendModeSourceIn);
            [tint setFill];
            CGContextFillRect(ctx, bounds);
            result = UIGraphicsGetImageFromCurrentImageContext();
        }
    } @catch (NSException *exception) {
        NSLog(@"[WATabFix] fallback rendering failed: %@", exception.name);
    } @finally {
        if (started) UIGraphicsEndImageContext();
    }
    return result ? [result imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] : source;
}

static void WATabLog(NSString *state) {
    NSLog(@"[WATabFix] %@", state);
    // Optional local diagnostic marker. This writes no account data.
    @try {
        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString *dir = paths.firstObject;
        if (dir.length) {
            [[NSFileManager defaultManager] createDirectoryAtPath:dir
                                    withIntermediateDirectories:YES attributes:nil error:NULL];
            NSString *path = [dir stringByAppendingPathComponent:@"watabfix-status.txt"];
            [state writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:NULL];
        }
    } @catch (NSException *exception) {
        NSLog(@"[WATabFix] status marker unavailable: %@", exception.name);
    }
}

__attribute__((constructor))
static void WATabFixInstall(void) {
    @autoreleasepool {
        // Defense in depth: package filter plus a process-level bundle check.
        if (![[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.andylabs.walegacy"]) return;
        if ([UIDevice currentDevice].systemVersion.integerValue != 12) {
            WATabLog(@"Skipped: intended only for iOS 12.x.");
            return;
        }
        Class imageClass = [UIImage class];
        SEL selector = sel_registerName(kMissingSelector);
        if (class_getInstanceMethod(imageClass, selector)) {
            WATabLog(@"Skipped: existing UIKit implementation preserved.");
            return;
        }
        BOOL installed = class_addMethod(imageClass, selector, (IMP)WATintedFallback, "@@:@qqd");
        WATabLog(installed ? @"Installed selected-tab-image fallback (R1)." :
                            @"Failed to install selected-tab-image fallback.");
    }
}
