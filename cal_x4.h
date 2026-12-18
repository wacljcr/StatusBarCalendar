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
 UIButton *close=[UIButton buttonWithType:UIButtonTypeSystem];close.frame=CGRectMake(w-44,2,40,34);close.accessibilityLabel=@"关闭日历弹窗";[close setTitle:@"关闭" forState:UIControlStateNormal];close.titleLabel.font=[UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];[close addTarget:self action:@selector(closeTapped) forControlEvents:UIControlEventTouchUpInside];[box addSubview:close];
 label(box,CGRectMake(25,4,w-140,30),[[f stringFromDate:self.month] substringToIndex:7],14);
 for(int i=0;i<3;i++){UIButton *b=[UIButton buttonWithType:UIButtonTypeSystem];b.frame=CGRectMake(i==0?2:w-104+(i-1)*28,2,28,34);[b setTitle:@[@"‹",@"◎",@"›"][i] forState:UIControlStateNormal];b.tag=i==0?-1:i==1?0:1;b.titleLabel.font=[UIFont systemFontOfSize:i==2?12:22];[b addTarget:self action:@selector(move:) forControlEvents:UIControlEventTouchUpInside];[box addSubview:b];}
 for(int i=0;i<7;i++)label(box,CGRectMake(cw*i,36,cw,16),[@"一二三四五六日" substringWithRange:NSMakeRange(i,1)],10).textColor=i>4?UIColor.systemOrangeColor:UIColor.secondaryLabelColor;
 NSMutableDictionary *map=[NSMutableDictionary dictionary];NSDictionary *target=nil;BOOL pinned=NO;
