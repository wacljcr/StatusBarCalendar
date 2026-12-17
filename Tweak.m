#import "Calendar.h"
#import <objc/runtime.h>
@interface WSCCalendarWindow : UIWindow @end
@implementation WSCCalendarWindow @end
static void handleClock(UIEvent *event){
 if(popup||event.type!=UIEventTypeTouches)return;
 UITouch *t=nil;
 for(UITouch *x in event.allTouches)if(x.phase==UITouchPhaseBegan){t=x;break;}
 if(!t)return;
 UIWindow *w=t.window;
 if(!w||[w isKindOfClass:WSCCalendarWindow.class])return;
 CGPoint p=[t locationInView:w];CGFloat height=w.windowScene.statusBarManager.statusBarFrame.size.height;
 if(p.y<0||p.y>(height>0?height:47)+6||p.x<40||p.x>w.bounds.size.width*.38)return;
 UIWindowScene *scene=w.windowScene;
 dispatch_async(dispatch_get_main_queue(),^{
 if(popup||!reloadState())return;
 WSCCalendarWindow *win=scene?[[WSCCalendarWindow alloc]initWithWindowScene:scene]:[[WSCCalendarWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];
 win.frame=UIScreen.mainScreen.bounds;win.windowLevel=UIWindowLevelStatusBar+12;win.backgroundColor=UIColor.clearColor;win.rootViewController=[WSCPanel new];popup=win;win.hidden=NO;
 });
}
static void (*sendOriginal)(id,SEL,UIEvent*);
static void clockEvent(id receiver,SEL sel,UIEvent *event){
 @try{handleClock(event);}@catch(NSException *e){}
 sendOriginal(receiver,sel,event);
}
__attribute__((constructor)) static void initCalendar(void){
 dispatch_async(dispatch_get_main_queue(),^{
 static int token;notify_register_dispatch("com.wa1y.StatusBarCalendar.v30.changed",&token,dispatch_get_main_queue(),^(int t){reloadState();});
 reloadState();
 Method m=class_getInstanceMethod(UIApplication.class,@selector(sendEvent:));
 if(m)sendOriginal=(void(*)(id,SEL,UIEvent*))method_setImplementation(m,(IMP)clockEvent);
 });
}
