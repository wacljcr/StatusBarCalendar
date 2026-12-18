#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <sys/mount.h>

#define SC_DIR @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar"
static UIWindow *scWindow;

static NSTimeInterval scLastTap;

static CGPoint scLastPoint;

static NSMutableArray *scWeather;

