 for(NSDictionary *e in state[@"items"]){NSString *k=e[@"date"];BOOL pin=[e[@"id"] isEqual:state[@"pin"]];NSMutableArray *list=map[k];if(!list)map[k]=list=[NSMutableArray array];[list insertObject:e[@"name"] atIndex:pin?0:list.count];if([k compare:today]!=NSOrderedAscending&&(pin||(!pinned&&(!target||[k compare:target[@"date"]]==NSOrderedAscending)))){target=e;pinned=pin;}}
 for(int i=0;i<n;i++){
  NSDate *date=[c dateByAddingUnit:NSCalendarUnitDay value:i toDate:self.month options:0];NSString *k=[f stringFromDate:date];NSArray *names=map[k];BOOL t=[today isEqual:k];UIButton *b=[[UIButton alloc]initWithFrame:CGRectMake((i+start)%7*cw,52+(i+start)/7*44,cw,44)];[box addSubview:b];
  if(t||names.count){UIView *bg=[[UIView alloc]initWithFrame:CGRectMake((cw-23)/2,7,23,30)];bg.userInteractionEnabled=NO;bg.backgroundColor=t?UIColor.systemBlueColor:UIColor.systemOrangeColor;bg.layer.cornerRadius=6;[b addSubview:bg];}
  UILabel *day=label(b,CGRectMake(0,8,cw,15),@(i+1).stringValue,12);NSString *ln=lunar(date);UILabel *hint=label(b,CGRectMake(.3,23,cw-.6,12),names.firstObject?:ln,8);hint.textColor=UIColor.secondaryLabelColor;if(t||names.count){day.textColor=UIColor.whiteColor;hint.textColor=UIColor.whiteColor;}
  b.accessibilityLabel=[NSString stringWithFormat:@"%@ · %@ %@",k,ln,[names componentsJoinedByString:@"、"]?:@""];[b addTarget:self action:@selector(selectDay:) forControlEvents:UIControlEventTouchUpInside];}
 NSString *summary=@"暂无即将到来的日期";NSDate *end=target?[f dateFromString:target[@"date"]]:nil;if(end){NSInteger days=[c components:NSCalendarUnitDay fromDate:now toDate:end options:0].day;summary=[NSString stringWithFormat:@"%@ · %@",target[@"name"],days?[NSString stringWithFormat:@"还有 %ld 天",(long)days]:@"就是今天"];}
 label(box,CGRectMake(6,52+rows*44,w-12,22),summary,12).textColor=UIColor.systemOrangeColor;
 self.detail=label(box,CGRectMake(5,52+rows*44+22,w-10,25),[map[today] componentsJoinedByString:@"、"]?:@"轻点日期查看详情",10);self.detail.numberOfLines=2;
 CGFloat y=52+rows*44+23+25;
 // ---- 内存 ----
 if(hasMem){
  CGFloat pct=gUsed/gTotal;UIColor *tint=pct>.82?UIColor.systemRedColor:pct>.62?UIColor.systemOrangeColor:UIColor.systemGreenColor;
  leftLabel(box,CGRectMake(8,y,w-16,16),[NSString stringWithFormat:@"内存 %.1fG 已用 · 剩 %.1fG",gUsed,gTotal-gUsed],9.5,UIColor.secondaryLabelColor);
  UIView *bar=[[UIView alloc]initWithFrame:CGRectMake(8,y+19,w-16,4)];bar.backgroundColor=[UIColor.systemGray4Color colorWithAlphaComponent:.5];bar.layer.cornerRadius=2;[box addSubview:bar];
