#import "Calendar.h"
#import <objc/runtime.h>
@interface WSCCalendarWindow : UIWindow @end
@implementation WSCCalendarWindow @end
static void wlog(NSString *m){
 @try{
  NSString *d=@"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar";
  [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  NSString *p=[d stringByAppendingPathComponent:@"tweak.log"];
  NSString *line=[NSString stringWithFormat:@"%@ %@\n",[NSDate date],m];
  NSData *old=[NSData dataWithContentsOfFile:p];
  NSMutableData *buf=[NSMutableData dataWithData:old?:[NSData data]];
  if(buf.length>8192)buf=[NSMutableData data];
  [buf appendData:[line dataUsingEncoding:NSUTF8StringEncoding]];
  [buf writeToFile:p atomically:YES];
 }@catch(id e){}
}
static void handleClock(UIEvent *event){
 if(popup||event.type!=UIEventTypeTouches)return;
 UITouch *t=nil;
 for(UITouch *x in event.allTouches)if(x.phase==UITouchPhaseBegan){t=x;break;}
 if(!t)return;
 CGPoint p=[t locationInView:nil];
 static int seen=0;
 if(seen<12){seen++;wlog([NSString stringWithFormat:@"touch #%d x=%.0f y=%.0f",seen,p.x,p.y]);}
 CGFloat w=UIScreen.mainScreen.bounds.size.width;
 CGFloat top=UIScreen.mainScreen.bounds.size.height*.10;
 if(p.y<0||p.y>top||p.x<0||p.x>w*.46)return;
 UIWindowScene *scene=t.window.windowScene;
 dispatch_async(dispatch_get_main_queue(),^{
 if(popup)return;
 if(!reloadState()){wlog(@"tap: reloadState=NO (disabled or invalid)");return;}
 WSCCalendarWindow *win=scene?[[WSCCalendarWindow alloc]initWithWindowScene:scene]:[[WSCCalendarWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
 win.frame=UIScreen.mainScreen.bounds;win.windowLevel=UIWindowLevelStatusBar+12;win.backgroundColor=UIColor.clearColor;win.rootViewController=[WSCPanel new];popup=win;win.hidden=NO;
 wlog([NSString stringWithFormat:@"tap: panel shown x=%.0f y=%.0f",p.x,p.y]);
 });
}
static void (*sendOriginal)(id,SEL,UIEvent*);
static void clockEvent(id receiver,SEL sel,UIEvent *event){
 @try{handleClock(event);}@catch(NSException *e){wlog([@"exception: " stringByAppendingString:e.reason?:@"?"]);}
 sendOriginal(receiver,sel,event);
}
__attribute__((constructor)) static void initCalendar(void){
 dispatch_async(dispatch_get_main_queue(),^{
 wlog(@"injected 1.0.31");
 static int token;notify_register_dispatch("com.wa1y.StatusBarCalendar.v30.changed",&token,dispatch_get_main_queue(),^(int t){reloadState();});
 BOOL on=reloadState();
 Method m=class_getInstanceMethod(UIApplication.class,@selector(sendEvent:));
 if(m)sendOriginal=(void(*)(id,SEL,UIEvent*))method_setImplementation(m,(IMP)clockEvent);
 wlog([NSString stringWithFormat:@"hook %@, enabled=%d, screen=%.0fx%.0f",m?@"ok":@"missing",(int)on,UIScreen.mainScreen.bounds.size.width,UIScreen.mainScreen.bounds.size.height]);
 });
}
