 }else if(g.state==UIGestureRecognizerStateEnded||g.state==UIGestureRecognizerStateCancelled){
  saveUIScale(self.panelScale);
 }
}
}
-(void)selectDay:(UIButton*)b{self.detail.text=b.accessibilityLabel;}
-(void)move:(UIButton*)b{NSCalendar *c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierGregorian];self.month=b.tag?[c dateByAddingUnit:NSCalendarUnitMonth value:b.tag toDate:self.month options:0]:nil;[self paint];}
-(void)viewDidLoad{
 [super viewDidLoad];
 self.panelScale=loadUIScale();
 [self paint];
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
 // ---- 待办统计 ----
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
