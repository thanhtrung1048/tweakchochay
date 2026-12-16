#import <UIKit/UIKit.h>
#import <dlfcn.h>

// Khai báo hàm jbroot từ libroot của Roothide
static NSString *getJBRootPath(NSString *path) {
    static NSString *(*jbroot_ptr)(NSString *) = NULL;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        void *handle = dlopen("/usr/lib/libroot.dylib", RTLD_LAZY);
        if (!handle) {
            // Fallback cho môi trường Roothide mới
            handle = dlopen("@rpath/libroot.dylib", RTLD_LAZY);
        }
        if (handle) {
            jbroot_ptr = dlsym(handle, "jbroot");
        }
    });
    if (jbroot_ptr) {
        return jbroot_ptr(path);
    }
    return path;
}

@interface ScreenDogView : UIImageView
@property (nonatomic, assign) CGFloat direction;
@property (nonatomic, strong) NSTimer *moveTimer;
- (void)startRunning;
@end

@implementation ScreenDogView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO; // Cho phép bấm xuyên qua con chó vào icon bên dưới
        self.contentMode = UIViewContentModeScaleAspectFit;
        self.direction = 1.0; // 1.0 = chạy sang phải, -1.0 = chạy sang trái

        NSString *img1Path = getJBRootPath(@"/Library/Application Support/ScreenDog/dog_1.png");
        NSString *img2Path = getJBRootPath(@"/Library/Application Support/ScreenDog/dog_2.png");

        UIImage *img1 = [UIImage imageWithContentsOfFile:img1Path];
        UIImage *img2 = [UIImage imageWithContentsOfFile:img2Path];

        if (img1 && img2) {
            self.animationImages = @[img1, img2];
            self.animationDuration = 0.25;
            [self startAnimating];
        } else if (img1) {
            self.image = img1;
        }
    }
    return self;
}

- (void)startRunning {
    if (self.moveTimer) return;
    self.moveTimer = [NSTimer scheduledTimerWithTimeInterval:0.03 target:self selector:@selector(updatePosition) userInfo:nil repeats:YES];
}

- (void)updatePosition {
    if (!self.superview) return;
    CGFloat screenWidth = self.superview.bounds.size.width;
    CGRect frame = self.frame;
    frame.origin.x += (2.0 * self.direction);

    // Chạm mép phải -> quay đầu sang trái
    if (frame.origin.x + frame.size.width >= screenWidth) {
        frame.origin.x = screenWidth - frame.size.width;
        self.direction = -1.0;
        self.transform = CGAffineTransformMakeScale(-1.0, 1.0);
    }
    // Chạm mép trái -> quay đầu sang phải
    else if (frame.origin.x <= 0) {
        frame.origin.x = 0;
        self.direction = 1.0;
        self.transform = CGAffineTransformIdentity;
    }

    self.frame = frame;
}

@end

static ScreenDogView *dogView = nil;

%hook SpringBoard

- (void)applicationDidFinishLaunching:(id)application {
    %orig;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *keyWindow = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive && [scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                for (UIWindow *window in windowScene.windows) {
                    if (window.isKeyWindow) {
                        keyWindow = window;
                        break;
                    }
                }
            }
        }

        if (keyWindow && !dogView) {
            CGFloat screenHeight = keyWindow.bounds.size.height;
            // Đặt vị trí chạy ngay phía trên thanh Dock (cách đáy ~115pt)
            dogView = [[ScreenDogView alloc] initWithFrame:CGRectMake(20, screenHeight - 115, 50, 50)];
            [keyWindow addSubview:dogView];
            [dogView startRunning];
        }
    });
}

%end
