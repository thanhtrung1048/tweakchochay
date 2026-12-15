#import <UIKit/UIKit.h>

@interface ScreenPuppyWindow : UIWindow
@property (nonatomic, strong) UILabel *puppyLabel;
@property (nonatomic, assign) BOOL movingRight;
@property (nonatomic, assign) CGFloat stepPhase;
@property (nonatomic, strong) NSTimer *moveTimer;
@end

@implementation ScreenPuppyWindow

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.windowLevel = 100000.0;
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
        self.clipsToBounds = NO;

        UIViewController *vc = [[UIViewController alloc] init];
        vc.view.backgroundColor = [UIColor clearColor];
        vc.view.userInteractionEnabled = NO;
        self.rootViewController = vc;

        self.puppyLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 6, 48, 44)];
        self.puppyLabel.text = @"🐕";
        self.puppyLabel.font = [UIFont systemFontOfSize:34];
        self.puppyLabel.textAlignment = NSTextAlignmentCenter;
        self.puppyLabel.userInteractionEnabled = NO;
        [vc.view addSubview:self.puppyLabel];

        self.movingRight = YES;
        self.stepPhase = 0;
        [self updateDirectionTransform];

        self.moveTimer = [NSTimer scheduledTimerWithTimeInterval:0.04
                                                        target:self
                                                      selector:@selector(updatePuppyPosition)
                                                      userInfo:nil
                                                       repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:self.moveTimer forMode:NSRunLoopCommonModes];
    }
    return self;
}

- (void)updateDirectionTransform {
    if (self.movingRight) {
        self.puppyLabel.transform = CGAffineTransformMakeScale(-1.0, 1.0);
    } else {
        self.puppyLabel.transform = CGAffineTransformIdentity;
    }
}

- (void)updatePuppyPosition {
    CGFloat screenWidth = self.bounds.size.width;
    if (screenWidth <= 0) {
        screenWidth = [UIScreen mainScreen].bounds.size.width;
    }
    CGRect frame = self.puppyLabel.frame;
    CGFloat speed = 2.5;

    if (self.movingRight) {
        frame.origin.x += speed;
        if (frame.origin.x + frame.size.width >= screenWidth - 8) {
            self.movingRight = NO;
            [self updateDirectionTransform];
        }
    } else {
        frame.origin.x -= speed;
        if (frame.origin.x <= 8) {
            self.movingRight = YES;
            [self updateDirectionTransform];
        }
    }

    self.stepPhase += 0.35;
    frame.origin.y = 6.0 + sin(self.stepPhase) * 4.0;
    self.puppyLabel.frame = frame;
}

@end

static ScreenPuppyWindow *puppyWindow = nil;

static void spawnPuppyIfNeeded(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        CGRect screenBounds = [UIScreen mainScreen].bounds;
        if (screenBounds.size.width <= 0 || screenBounds.size.height <= 0) {
            return;
        }
        CGFloat barHeight = 56.0;
        CGRect windowFrame = CGRectMake(0, screenBounds.size.height - barHeight - 28.0, screenBounds.size.width, barHeight);

        if (!puppyWindow) {
            if (@available(iOS 13.0, *)) {
                for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                    if ([scene isKindOfClass:[UIWindowScene class]]) {
                        puppyWindow = [[ScreenPuppyWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                        break;
                    }
                }
            }
            if (!puppyWindow) {
                puppyWindow = [[ScreenPuppyWindow alloc] initWithFrame:windowFrame];
            }
        }

        puppyWindow.frame = windowFrame;
        puppyWindow.hidden = NO;
    });
}

%ctor {
    spawnPuppyIfNeeded();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        spawnPuppyIfNeeded();
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        spawnPuppyIfNeeded();
    });
}
