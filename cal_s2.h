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
@property CGFloat panelScale;
@end
@implementation WSCPanel
-(UIInterfaceOrientationMask)supportedInterfaceOrientations{return UIInterfaceOrientationMaskPortrait;}
-(void)outside{closePanel();}
-(void)closeTapped{closePanel();}
-(void)pinched:(UIPinchGestureRecognizer*)g{
 if(g.state==UIGestureRecognizerStateBegan||g.state==UIGestureRecognizerStateChanged){
  self.panelScale=MAX(0.70,MIN(1.50,self.panelScale*g.scale));
  g.scale=1.0;
  self.panelBox.transform=CGAffineTransformMakeScale(self.panelScale,self.panelScale);
  saveUIScale(self.panelScale);
 }else if(g.state==UIGestureRecognizerStateEnded||g.state==UIGestureRecognizerStateCancelled){
  saveUIScale(self.panelScale);
 }
}
