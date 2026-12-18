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
 dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(0.35*NSEC_PER_SEC)),dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
  if(serial!=uiSaveSerial)return;
  NSDictionary *d=@{@"scale":@(scale)};
  NSString *p=[UIROOT stringByAppendingPathComponent:@"ui.plist"];
  [d writeToFile:p atomically:YES];
 });
}
static CGFloat loadUIScale(void){
 NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:[UIROOT stringByAppendingPathComponent:@"ui.plist"]];
 NSNumber *n=d[@"scale"];
 CGFloat v=n?MAX(0.70,MIN(1.50,n.doubleValue)):1.0;
 return isfinite(v)?v:1.0;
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
static UILabel *leftLabel(UIView *v,CGRect r,NSString *s,CGFloat z,UIColor *c){UILabel *l=[[UILabel alloc]initWithFrame:r];l.text=s;l.textAlignment=NSTextAlignmentLeft;l.font=[UIFont systemFontOfSize:z weight:UIFontWeightRegular];l.textColor=c;l.lineBreakMode=NSLineBreakByTruncatingTail;[v addSubview:l];return l;}
static NSString *lunar(NSDate *date){
 static NSCalendar *c;static NSArray *a;static dispatch_once_t once;dispatch_once(&once,^{c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierChinese];a=[@"初一 初二 初三 初四 初五 初六 初七 初八 初九 初十 十一 十二 十三 十四 十五 十六 十七 十八 十九 二十 廿一 廿二 廿三 廿四 廿五 廿六 廿七 廿八 廿九 三十" componentsSeparatedByString:@" "];});
 NSDateComponents *p=[c components:NSCalendarUnitMonth|NSCalendarUnitDay fromDate:date];if(p.day==1){NSString *m=[@"正二三四五六七八九十冬腊" substringWithRange:NSMakeRange(p.month-1,1)];return [NSString stringWithFormat:@"%@%@月",p.isLeapMonth?@"闰":@"",m];}return a[p.day-1];
}
static double gTotal,gUsed;
static void readMemory(void){
 gTotal=0;gUsed=0;
 uint64_t total=0;size_t sz=sizeof(total);
 if(sysctlbyname("hw.memsize",&total,&sz,NULL,0)!=0||!total)return;
 mach_port_t host=mach_host_self();
 vm_statistics64_data_t vm;mach_msg_type_number_t cnt=HOST_VM_INFO64_COUNT;
 if(host_statistics64(host,HOST_VM_INFO64,(host_info64_t)&vm,&cnt)!=KERN_SUCCESS){mach_port_deallocate(mach_task_self(),host);return;}
 mach_port_deallocate(mach_task_self(),host);
 uint64_t page=(uint64_t)vm_kernel_page_size;if(!page)page=16384;
 uint64_t avail=(uint64_t)(vm.free_count+vm.speculative_count+vm.purgeable_count)*page;
 if(avail>total)avail=total;
 gTotal=(double)total/1073741824.0;gUsed=(double)(total-avail)/1073741824.0;
}
@interface WSCPanel:UIViewController
@property(strong) NSDate *month;
@property(strong) UILabel *detail;
@property(weak) UIView *panelBox;
