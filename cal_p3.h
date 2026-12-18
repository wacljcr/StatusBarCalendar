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
 UIView *box=[[UIView alloc]initWithFrame:CGRectMake(8,54,w,h)];box.layer.cornerRadius=15;box.backgroundColor=UIColor.secondarySystemBackgroundColor;box.layer.shadowOpacity=.22;box.layer.shadowRadius=12;box.layer.shadowOffset=CGSizeMake(0,4);box.userInteractionEnabled=YES;self.panelBox=box;box.transform=CGAffineTransformMakeScale(self.panelScale,self.panelScale);[self.view addSubview:box];
 UIPinchGestureRecognizer *pinch=[[UIPinchGestureRecognizer alloc]initWithTarget:self action:@selector(pinched:)];[box addGestureRecognizer:pinch];
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w-34,3,30,30);close.accessibilityLabel=@"关闭日历";[close setTitle:@"×" forState:UIControlStateNormal];close.titleLabel.font=[UIFont systemFontOfSize:27 weight:UIFontWeightRegular];[close addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];[box addSubview:close];
 label(box,CGRectMake(25,4,w-92,30),[[f stringFromDate:self.month] substringToIndex:7],14);
 for(int i=0;i<3;i++){UIButton *b=[UIButton buttonWithType:UIButtonTypeSystem];b.frame=CGRectMake(i==0?2:w-84+(i-1)*28,2,28,34);[b setTitle:@[@"‹",@"◎",@"›"][i] forState:UIControlStateNormal];b.tag=i==0?-1:i==1?0:1;b.titleLabel.font=[UIFont systemFontOfSize:i==2?12:22];[b addTarget:self action:@selector(move:) forControlEvents:UIControlEventTouchUpInside];[box addSubview:b];}
 for(int i=0;i<7;i++)label(box,CGRectMake(cw*i,36,cw,16),[@"一二三四五六日" substringWithRange:NSMakeRange(i,1)],10).textColor=i>4?UIColor.systemOrangeColor:UIColor.secondaryLabelColor;
 NSMutableDictionary *map=[NSMutableDictionary dictionary];NSDictionary *target=nil;BOOL pinned=NO;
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
 if(hasMem){
  CGFloat pct=gUsed/gTotal;UIColor *tint=pct>.82?UIColor.systemRedColor:pct>.62?UIColor.systemOrangeColor:UIColor.systemGreenColor;
  leftLabel(box,CGRectMake(8,y,w-16,16),[NSString stringWithFormat:@"内存 %.1fG 已用 · 剩 %.1fG",gUsed,gTotal-gUsed],9.5,UIColor.secondaryLabelColor);
  UIView *bar=[[UIView alloc]initWithFrame:CGRectMake(8,y+19,w-16,4)];bar.backgroundColor=[UIColor.systemGray4Color colorWithAlphaComponent:.5];bar.layer.cornerRadius=2;[box addSubview:bar];
  UIView *fg=[[UIView alloc]initWithFrame:CGRectMake(0,0,MAX(4,(w-16)*pct),4)];fg.backgroundColor=tint;fg.layer.cornerRadius=2;[bar addSubview:fg];
  y+=memH;
 }
 leftLabel(box,CGRectMake(8,y,w-16,14),[NSString stringWithFormat:@"今日待办 %lu 项 · 近期 %lu 项",(unsigned long)todayTodos.count,(unsigned long)upcoming.count],9,UIColor.secondaryLabelColor);
 y+=16;
 if(!anyTodo){
  leftLabel(box,CGRectMake(8,y,w-16,14),@"暂无待办，可在设置面板添加",9,UIColor.tertiaryLabelColor);
 }else{
  NSInteger shown=0;
  for(NSDictionary *t in todayTodos){
   if(shown++>=tShow)break;
   UILabel *l=leftLabel(box,CGRectMake(10,y,w-20,13),[NSString stringWithFormat:@"● %@",t[@"title"]],9.5,UIColor.labelColor);
   l.font=[UIFont systemFontOfSize:9.5 weight:UIFontWeightMedium];
   y+=14;
  }
  for(NSDictionary *t in upcoming){
   if(uShow<=0)break;uShow--;
   NSString *dd=(NSString*)t[@"date"];
   leftLabel(box,CGRectMake(10,y,w-20,13),[NSString stringWithFormat:@"%@  %@",(dd.length>7?[dd substringFromIndex:5]:dd),(NSString*)t[@"title"]],9,UIColor.secondaryLabelColor);
   y+=14;
  }
 }
}
@end
