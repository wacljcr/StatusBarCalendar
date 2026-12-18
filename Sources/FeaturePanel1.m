#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <sys/mount.h>

#define SC_DIR @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar"
static UIWindow *scWindow;
static NSTimeInterval scLastTap;
static CGPoint scLastPoint;
static NSMutableArray *scWeather;

static NSDictionary *scUI(void){NSString *p=[SC_DIR stringByAppendingPathComponent:@"ui.plist"];return [NSDictionary dictionaryWithContentsOfFile:p]?:@{};}
static void scSaveUI(CGPoint c,CGFloat scale){NSMutableDictionary *d=[scUI mutableCopy];d[@"cx"]=@(c.x);d[@"cy"]=@(c.y);d[@"scale"]=@(MAX(.70,MIN(1.50,scale)));[[NSFileManager defaultManager]createDirectoryAtPath:SC_DIR withIntermediateDirectories:YES attributes:nil error:nil];[d writeToFile:[SC_DIR stringByAppendingPathComponent:@"ui.plist"] atomically:YES];}
static NSString *scEmoji(NSString *s){s=[s uppercaseString];if([s containsString:@"SNOW"]||[s containsString:@"ICE"])return @"❄️";if([s containsString:@"RAIN"]||[s containsString:@"SHOWER"])return @"🌧️";if([s containsString:@"CLOUD"])return @"☁️";return @"☀️";}
static UIColor *scRainColor(NSInteger n){return n==0?UIColor.whiteColor:n==1?UIColor.systemBlueColor:n==2?UIColor.systemRedColor:UIColor.systemOrangeColor;}
static void scFetchWeather(void);
