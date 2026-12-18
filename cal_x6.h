  UIView *fg=[[UIView alloc]initWithFrame:CGRectMake(0,0,MAX(4,(w-16)*pct),4)];fg.backgroundColor=tint;fg.layer.cornerRadius=2;[bar addSubview:fg];
  y+=memH;
 }
 // ---- 待办 ----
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
