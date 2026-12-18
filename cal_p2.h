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
 }else if(g.state==UIGestureRecognizerStateEnded||g.state==UIGestureRecognizerStateCancelled){
  saveUIScale(self.panelScale);
 }
}
-(void)selectDay:(UIButton*)b{self.detail.text=b.accessibilityLabel;}
-(void)move:(UIButton*)b{NSCalendar *c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierGregorian];self.month=b.tag?[c dateByAddingUnit:NSCalendarUnitMonth value:b.tag toDate:self.month options:0]:nil;[self paint];}
-(void)viewDidLoad{
 [super viewDidLoad];
 self.panelScale=1.0;
 [self paint];
 dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
  CGFloat saved=loadUIScale();
  dispatch_async(dispatch_get_main_queue(),^{
   if(fabs(saved-self.panelScale)<0.001)return;
   self.panelScale=saved;
   [self paint];
  });
 });
}
-(NSArray*)todosOf:(NSString*)day done:(BOOL)done{
 NSMutableArray *r=[NSMutableArray array];
 NSArray *list=state[@"todos"];
 if(![list isKindOfClass:NSArray.class])return r;
 for(id t in list){
  if(![t isKindOfClass:NSDictionary.class])continue;
  NSString *d=t[@"date"],*s=t[@"title"];BOOL f=[t[@"done"] boolValue];
  if(![d isKindOfClass:NSString.class]||![s isKindOfClass:NSString.class]||!s.length)continue;
  if(f!=done)continue;
  if(day?[d isEqual:day]:NO)[r addObject:t];
 }
 return r;
}
-(void)paint{
 for(UIView *v in self.view.subviews)[v removeFromSuperview];
 UIButton *out=[[UIButton alloc]initWithFrame:self.view.bounds];out.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;[out addTarget:self action:@selector(outside) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:out];
 NSCalendar *c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierGregorian];NSDate *now=[c startOfDayForDate:NSDate.date];NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.calendar=c;f.dateFormat=@"yyyy-MM-dd";NSString *today=[f stringFromDate:now];
 self.month=[c dateFromComponents:[c components:NSCalendarUnitYear|NSCalendarUnitMonth fromDate:self.month?:now]];
 NSInteger start=([c component:NSCalendarUnitWeekday fromDate:self.month]+5)%7,n=[c rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitMonth forDate:self.month].length;
 CGFloat w=MIN(232,UIScreen.mainScreen.bounds.size.width*.64),cw=w/7;
 NSArray *todayTodos=[self todosOf:today done:NO];
 NSMutableArray *upcoming=[NSMutableArray array];
 NSArray *all=state[@"todos"];
 if([all isKindOfClass:NSArray.class]){
  for(id t in all){
   if(![t isKindOfClass:NSDictionary.class])continue;
   NSString *d=t[@"date"],*s=t[@"title"];
   if(![d isKindOfClass:NSString.class]||![s isKindOfClass:NSString.class]||!s.length||[t[@"done"] boolValue])continue;
   if([d compare:today]==NSOrderedDescending)[upcoming addObject:t];
  }
  [upcoming sortUsingComparator:^NSComparisonResult(NSDictionary *a,NSDictionary *b){return [a[@"date"] compare:b[@"date"]];}];
 }
 NSInteger tShow=MIN((NSInteger)todayTodos.count,3),uShow=MIN((NSInteger)upcoming.count,3);
 readMemory();
 BOOL hasMem=gTotal>0;
 CGFloat memH=hasMem?34:0;
 CGFloat todoH=0;BOOL anyTodo=(todayTodos.count||upcoming.count);
 if(anyTodo)todoH=18+(tShow?14+tShow*14:0)+(uShow?14+uShow*14:0);
 else todoH=18;
 NSInteger rows=(start+n+6)/7;
 CGFloat h=MIN(52+rows*44+23+25+memH+todoH+10,UIScreen.mainScreen.bounds.size.height-64);
