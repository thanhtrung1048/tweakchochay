#import <UIKit/UIKit.h>

@interface ScreenPuppyWindow : UIWindow
@property (nonatomic, strong) UILabel *puppyLabel;
@property (nonatomic, assign) BOOL movingRight;
@property (nonatomic, assign) CGFloat stepPhase;
@end

@implementation ScreenPuppyWindow

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.windowLevel = UIWindowLevelAlert + 50;
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;

        self.puppyLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 0, 44, 44)];
        self.puppyLabel.text = @"🐕";
        self.puppyLabel.font = [UIFont systemFontOfSize:34];
        self.puppyLabel.textAlignment = NSTextAlignmentCenter;
        [self addSubview:self.puppyLabel];

        self.movingRight = YES;
        self.stepPhase = 0;
        [self updateDirectionTransform];

        [NSTimer scheduledTimerWithTimeInterval:0.04
                                         target:self
                                       selector:@selector(updatePuppyPosition)
                                       userInfo:nil
                                        repeats:YES];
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
    CGRect frame = self.puppyLabel.frame;
    CGFloat speed = 2.0;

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

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (!puppyWindow) {
            CGRect screenBounds = [UIScreen mainScreen].bounds;
            CGFloat barHeight = 56.0;
            CGRect windowFrame = CGRectMake(0, screenBounds.size.height - barHeight - 28.0, screenBounds.size.width, barHeight);

            if (@available(iOS 13.0, *)) {
                for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                    if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
                        puppyWindow = [[ScreenPuppyWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
                        puppyWindow.frame = windowFrame;
                        break;
                    }
                }
            }
            if (!puppyWindow) {
                puppyWindow = [[ScreenPuppyWindow alloc] initWithFrame:windowFrame];
            }
            puppyWindow.hidden = NO;
        }
    });
}

%end
