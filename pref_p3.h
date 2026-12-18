-(void)check{NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:ACK];BOOL ok=[d[@"revision"] isEqual:_revision]&&[d[@"enabled"] isEqual:@(_enabled)]&&[d[@"count"] isEqual:@(_events.count)];self.status=ok?@"弹窗已确认本次配置":@"尚未收到确认，请刷新或重新载入桌面";[self.tableView reloadData];}
-(void)toggle:(UISwitch*)s{self.enabled=s.on;[self save];}
-(NSInteger)numberOfSectionsInTableView:(UITableView*)t{return 4;}
-(NSInteger)tableView:(UITableView*)t numberOfRowsInSection:(NSInteger)s{return s==0?1:s==1?_events.count+1:s==2?_todos.count+1:2;}
-(NSString*)tableView:(UITableView*)t titleForHeaderInSection:(NSInteger)s{return @[@"日历",@"特别日子",@"待办",@"同步与诊断"][s];}
-(NSString*)tableView:(UITableView*)t titleForFooterInSection:(NSInteger)s{return s==0?_status:s==1?@"轻点编辑，左滑删除。优先日期过后自动选择最近的日期。":s==2?@"点按圆圈标记完成，点按整行编辑，左滑删除。今日与近期待办显示在日历面板下方。":[NSString stringWithFormat:@"状态栏日历 %@",VER];}
-(UITableViewCell*)tableView:(UITableView*)t cellForRowAtIndexPath:(NSIndexPath*)i{
 UITableViewCell *c=[[UITableViewCell alloc]initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
 if(!i.section){c.textLabel.text=@"点按时间显示日历";UISwitch *s=[UISwitch new];s.on=_enabled;[s addTarget:self action:@selector(toggle:) forControlEvents:UIControlEventValueChanged];c.accessoryView=s;}
 else if(i.section==1&&i.row<_events.count){NSDictionary *x=_events[i.row];c.textLabel.text=x[@"name"];c.detailTextLabel.text=x[@"date"];c.accessoryType=[_pin isEqual:x[@"id"]]?UITableViewCellAccessoryCheckmark:UITableViewCellAccessoryDisclosureIndicator;}
 else if(i.section==2&&i.row<_todos.count){NSDictionary *x=_todos[i.row];BOOL d=[x[@"done"] boolValue];c.textLabel.text=x[@"title"];c.detailTextLabel.text=x[@"date"];c.textLabel.textColor=d?UIColor.secondaryLabelColor:UIColor.labelColor;UIButton *ck=[UIButton buttonWithType:UIButtonTypeSystem];ck.frame=CGRectMake(0,0,34,34);ck.tag=i.row;[ck setImage:[UIImage systemImageNamed:d?@"checkmark.circle.fill":@"circle"] forState:UIControlStateNormal];ck.tintColor=d?UIColor.systemGreenColor:UIColor.tertiaryLabelColor;[ck addTarget:self action:@selector(checkTapped:) forControlEvents:UIControlEventTouchUpInside];c.accessoryView=ck;}
 else{c.textLabel.text=i.section==1?@"＋ 添加特别日子":i.section==2?@"＋ 添加待办":i.row?@"复制诊断日记（含触发日志）":@"重新同步";c.textLabel.textColor=UIColor.systemBlueColor;}
 return c;}
-(BOOL)tableView:(UITableView*)t canEditRowAtIndexPath:(NSIndexPath*)i{return (i.section==1&&i.row<_events.count)||(i.section==2&&i.row<_todos.count);}
-(void)tableView:(UITableView*)t commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath*)i{if(style!=UITableViewCellEditingStyleDelete)return;if(i.section==1&&i.row<_events.count){if([_pin isEqual:_events[i.row][@"id"]])self.pin=@"";[_events removeObjectAtIndex:i.row];}else if(i.section==2&&i.row<_todos.count){[_todos removeObjectAtIndex:i.row];}[self save];}
-(void)presentEdit:(NSString*)title title0:(NSString*)n date0:(NSString*)d pin:(BOOL)p pinOn:(BOOL)on handler:(WSCEditDone)h{
 WSCEditVC *v=[WSCEditVC new];v.title=title;v.title0=n;v.date0=d;v.pinEnabled=p;v.pinOn=on;v.done=h;
 UINavigationController *nav=[[UINavigationController alloc]initWithRootViewController:v];
 nav.modalPresentationStyle=UIModalPresentationFormSheet;
 [self presentViewController:nav animated:YES completion:nil];
}
-(void)tableView:(UITableView*)t didSelectRowAtIndexPath:(NSIndexPath*)i{
 [t deselectRowAtIndexPath:i animated:YES];
 if(i.section==3){if(!i.row){[self save];return;}struct utsname u;uname(&u);
  NSString *lg=[[NSString alloc]initWithContentsOfFile:[DIR stringByAppendingPathComponent:@"tweak.log"] encoding:NSUTF8StringEncoding error:nil];
  UIPasteboard.generalPasteboard.string=[NSString stringWithFormat:@"状态栏日历 %@\n%s iOS %@ RootHide %@\n%@\n--- tweak.log ---\n%@\n--- history ---\n%@",VER,u.machine,UIDevice.currentDevice.systemVersion,@"arm64e",lg?:@"(无日志：dylib 未注入)",_status,[_history componentsJoinedByString:@"\n"]];
  [t cellForRowAtIndexPath:i].textLabel.text=@"诊断已复制";return;}
 if(!i.section)return;
 if(i.section==1){
  NSInteger j=i.row;NSDictionary *e=j<_events.count?_events[j]:nil;NSString *key=e[@"id"]?:NSUUID.UUID.UUIDString;
  [self presentEdit:@"特别日子" title0:e[@"name"] date0:e[@"date"] pin:YES pinOn:([self.pin isEqual:e[@"id"]]) handler:^(NSString *n,NSString *d,BOOL p){
   if(j<self.events.count)self.events[j]=@{@"name":n,@"date":d,@"id":key};else[self.events addObject:[@{@"name":n,@"date":d,@"id":key} mutableCopy]];if(p)self.pin=key;else if([self.pin isEqual:key])self.pin=@"";[self save];[self dismissViewControllerAnimated:YES completion:nil];}];
  return;}
 NSInteger j=i.row;NSDictionary *e=j<_todos.count?_todos[j]:nil;NSString *key=e[@"id"]?:NSUUID.UUID.UUIDString;
 [self presentEdit:@"待办" title0:e[@"title"] date0:e[@"date"] pin:NO pinOn:NO handler:^(NSString *n,NSString *d,BOOL p){
  if(j<_todos.count){NSMutableDictionary *x=[NSMutableDictionary dictionaryWithDictionary:self.todos[j]];x[@"title"]=n;x[@"date"]=d;[self.todos replaceObjectAtIndex:j withObject:x];}
  else[self.todos addObject:[@{@"title":n,@"date":d,@"done":@NO,@"id":key} mutableCopy]];
  [self save];[self dismissViewControllerAnimated:YES completion:nil];}];
}
-(void)tableView:(UITableView*)t didDeselectRowAtIndexPath:(NSIndexPath *)i{}
-(void)toggleDone:(NSIndexPath*)i{if(i.row>=_todos.count)return;NSMutableDictionary *x=[NSMutableDictionary dictionaryWithDictionary:_todos[i.row]];x[@"done"]=@(![x[@"done"] boolValue]);[_todos replaceObjectAtIndex:i.row withObject:x];[self save];}
-(void)checkTapped:(UIButton*)b{[self toggleDone:[NSIndexPath indexPathForRow:b.tag inSection:2]];}
@end
