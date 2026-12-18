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
static BOOL busy=NO;
static UIWindowScene *foregroundScene(void){
 for(UIScene *s in UIApplication.sharedApplication.connectedScenes){
  if([s isKindOfClass:UIWindowScene.class]&&s.activationState==UISceneActivationStateForegroundActive)return (UIWindowScene*)s;
 }
 for(UIScene *s in UIApplication.sharedApplication.connectedScenes)if([s isKindOfClass:UIWindowScene.class])return (UIWindowScene*)s;
 return nil;
}
static void handleClock(UIEvent *event,const char *src){
 if(busy||popup||event.type!=UIEventTypeTouches)return;
 UITouch *t=nil;
 for(UITouch *x in event.allTouches)if(x.phase==UITouchPhaseBegan){t=x;break;}
 if(!t)return;
 CGPoint p=[t locationInView:nil];
 CGFloat sw=UIScreen.mainScreen.bounds.size.width,sh=UIScreen.mainScreen.bounds.size.height;
 if(p.y<0||p.y>sh*.10||p.x<0||p.x>sw*.46)return;
 busy=YES;
 UIWindowScene *scene=foregroundScene();
 if(!scene)scene=t.window.windowScene;
 dispatch_async(dispatch_get_main_queue(),^{
 busy=NO;
 if(popup)return;
 if(!reloadState()){wlog(@"tap: reloadState=NO");return;}
 WSCCalendarWindow *win=scene?[[WSCCalendarWindow alloc]initWithWindowScene:scene]:[[WSCCalendarWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
 win.frame=UIScreen.mainScreen.bounds;win.windowLevel=UIWindowLevelStatusBar+12;win.backgroundColor=UIColor.clearColor;
 WSCPanel *vc=[WSCPanel new];win.rootViewController=vc;popup=win;
 win.hidden=NO;
 wlog([NSString stringWithFormat:@"panel via %s scene=%@ lvl=%.0f",src,scene?@"yes":@"NO",win.windowLevel]);
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(0.35*NSEC_PER_SEC)),dispatch_get_main_queue(),^{
  wlog([NSString stringWithFormat:@"view %.0fx%.0f sub=%lu winFrame=%@ hidden=%d alpha=%.2f",
        vc.view.bounds.size.width,vc.view.bounds.size.height,(unsigned long)vc.view.subviews.count,
        NSStringFromCGRect(win.frame),(int)win.hidden,win.alpha]);
 });
 });
}
static void (*appOrig)(id,SEL,UIEvent*);
static void (*winOrig)(id,SEL,UIEvent*);
static void appEvent(id receiver,SEL sel,UIEvent *event){
 @try{handleClock(event,"app");}@catch(NSException *e){wlog([@"app exception: " stringByAppendingString:e.reason?:@"?"]);}
 if(appOrig)appOrig(receiver,sel,event);
}
static void winEvent(id receiver,SEL sel,UIEvent *event){
 @try{handleClock(event,"win");}@catch(NSException *e){wlog([@"win exception: " stringByAppendingString:e.reason?:@"?"]);}
 if(winOrig)winOrig(receiver,sel,event);
}
__attribute__((constructor)) static void initCalendar(void){
 dispatch_async(dispatch_get_main_queue(),^{
 wlog(@"injected 1.0.33");
 static int token;notify_register_dispatch("com.wa1y.StatusBarCalendar.v30.changed",&token,dispatch_get_main_queue(),^(int t){reloadState();});
 BOOL on=reloadState();
 Method m=class_getInstanceMethod(UIApplication.class,@selector(sendEvent:));
 if(m)appOrig=(void(*)(id,SEL,UIEvent*))method_setImplementation(m,(IMP)appEvent);
 Method m2=class_getInstanceMethod(UIWindow.class,@selector(sendEvent:));
 if(m2)winOrig=(void(*)(id,SEL,UIEvent*))method_setImplementation(m2,(IMP)winEvent);
 Method m3=class_getInstanceMethod(UIApplication.class,NSSelectorFromString(@"_sendEvent:"));
 if(m3)method_setImplementation(m3,(IMP)appEvent);
 wlog([NSString stringWithFormat:@"hook app=%d win=%d priv=%d, enabled=%d, screen=%.0fx%.0f",m!=nil,m2!=nil,m3!=nil,(int)on,UIScreen.mainScreen.bounds.size.width,UIScreen.mainScreen.bounds.size.height]);
 });
}
