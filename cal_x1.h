#import <UIKit/UIKit.h>
#import <notify.h>
#import <mach/mach.h>
#import <sys/sysctl.h>
#define ROOT @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar/"
static NSDictionary *state;
static UIWindow *popup;
#define UIROOT @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar/"
static NSInteger uiSaveSerial;
static void saveUIScale(CGFloat scale){
 uiSaveSerial++;
 NSInteger serial=uiSaveSerial;
 CGFloat value=isfinite(scale)?MAX(0.70,MIN(1.50,scale)):1.0;
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(0.35*NSEC_PER_SEC)),dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
  if(serial!=uiSaveSerial)return;
  @autoreleasepool{
   [[NSFileManager defaultManager] createDirectoryAtPath:UIROOT withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:nil];
   NSDictionary *d=@{@"scale":@(value)};
   [d writeToFile:[UIROOT stringByAppendingPathComponent:@"ui.plist"] atomically:YES];
  }
 });
}
static CGFloat loadUIScale(void){
 NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:[UIROOT stringByAppendingPathComponent:@"ui.plist"]];
 id raw=d[@"scale"];
 if(![raw isKindOfClass:NSNumber.class])return 1.0;
 double v=[raw doubleValue];
 if(!isfinite(v))return 1.0;
 return (CGFloat)MAX(0.70,MIN(1.50,v));
}
static void closePanel(void){popup.hidden=YES;popup=nil;}
static BOOL reloadState(void){
 NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:ROOT @"state.plist"];
 if(!d||![d[@"enabled"] isKindOfClass:NSNumber.class]){state=@{@"revision":@"default",@"enabled":@YES,@"items":@[],@"todos":@[]};return YES;}
 if(![d[@"revision"] isKindOfClass:NSString.class]||![d[@"enabled"] isKindOfClass:NSNumber.class]||![d[@"items"] isKindOfClass:NSArray.class]){closePanel();state=nil;return NO;}
 for(id x in d[@"items"])if(![x isKindOfClass:NSDictionary.class]||![x[@"date"] isKindOfClass:NSString.class]||![x[@"name"] isKindOfClass:NSString.class]){closePanel();state=nil;return NO;}
 if(![state isEqual:d])closePanel();state=d;
 NSDictionary *ack=@{@"revision":d[@"revision"],@"enabled":d[@"enabled"],@"count":@([d[@"items"] count])};
 if(![ack isEqual:[NSDictionary dictionaryWithContentsOfFile:ROOT @"receipt.plist"]])[ack writeToFile:ROOT @"receipt.plist" atomically:YES];
 return [d[@"enabled"] boolValue];
}
static UILabel *label(UIView *v,CGRect r,NSString *s,CGFloat z){UILabel *l=[[UILabel alloc]initWithFrame:r];l.text=s;l.textAlignment=NSTextAlignmentCenter;l.font=[UIFont systemFontOfSize:z weight:UIFontWeightMedium];l.minimumScaleFactor=.62;l.adjustsFontSizeToFitWidth=YES;[v addSubview:l];return l;}
