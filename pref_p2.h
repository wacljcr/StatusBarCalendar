}
-(void)okTapped{
 NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";
 NSString *n=[self.field.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
 if(!n.length){self.field.placeholder=@"请填写名称";self.field.text=n;return;}
 if(self.done)self.done(n,[f stringFromDate:self.picker.date],((UISwitch*)[self.view viewWithTag:9001]).on);
}
-(void)noTapped{[self dismissViewControllerAnimated:YES completion:nil];}
@end
@interface WSCSettings:UITableViewController
@property(strong) NSMutableArray *events,*todos;
@property(copy) NSString *pin,*revision,*status;
@property BOOL enabled;
@property(strong) NSMutableArray *history;
@property(strong) id specifier;
@end
@implementation WSCSettings
-(id)initForContentSize:(CGSize)s{return [self initWithStyle:UITableViewStyleInsetGrouped];}
// PSListController 推子页时会发这些消息，缺一个就 doesNotRecognizeSelector 闪退
-(void)setSpecifier:(id)s{_specifier=s;}
-(void)setRootController:(id)c{}
-(id)rootController{return nil;}
-(void)setParentController:(id)c{}
-(id)parentController{return nil;}
-(void)setPreferenceValue:(id)v specifier:(id)s{}
-(id)readPreferenceValue:(id)s{return nil;}
-(void)viewWillAppear:(BOOL)a{[super viewWillAppear:a];[self.tableView reloadData];}
-(NSArray*)specifiers{return @[];}
-(void)reloadSpecifiers{[self.tableView reloadData];}
-(void)viewDidLoad{
 [super viewDidLoad]; self.title=@"状态栏日历"; self.history=[NSMutableArray array];
 NSDictionary *s=[NSDictionary dictionaryWithContentsOfFile:FILE1];if(!s)s=[[[NSUserDefaults alloc]initWithSuiteName:@"com.wa1y.StatusBarCalendar"] dictionaryForKey:@"sc27State"];
 self.events=[NSMutableArray array];self.todos=[NSMutableArray array];self.pin=@"";self.enabled=YES;
 if([s[@"items"] isKindOfClass:NSArray.class]){for(id e in s[@"items"])if([e isKindOfClass:NSDictionary.class]&&[e[@"date"] isKindOfClass:NSString.class]&&[e[@"name"] isKindOfClass:NSString.class]){NSMutableDictionary *x=[e mutableCopy];if(![x[@"id"] isKindOfClass:NSString.class])x[@"id"]=NSUUID.UUID.UUIDString;[_events addObject:x];}if([s[@"pin"] isKindOfClass:NSString.class])self.pin=s[@"pin"];if([s[@"enabled"] isKindOfClass:NSNumber.class])self.enabled=[s[@"enabled"] boolValue];}
 if([s[@"todos"] isKindOfClass:NSArray.class]){for(id e in s[@"todos"])if([e isKindOfClass:NSDictionary.class]&&[e[@"date"] isKindOfClass:NSString.class]&&[e[@"title"] isKindOfClass:NSString.class]){NSMutableDictionary *x=[e mutableCopy];if(![x[@"id"] isKindOfClass:NSString.class])x[@"id"]=NSUUID.UUID.UUIDString;if(![x[@"done"] isKindOfClass:NSNumber.class])x[@"done"]=@NO;[_todos addObject:x];}}
 [self save];}
-(void)save{
 self.revision=NSUUID.UUID.UUIDString;NSError *err=nil;
 BOOL ok=[[NSFileManager defaultManager] createDirectoryAtPath:DIR withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:&err]&&[@{@"revision":_revision,@"pin":_pin,@"enabled":@(_enabled),@"items":_events,@"todos":_todos} writeToURL:[NSURL fileURLWithPath:FILE1] error:&err];
 self.status=ok?@"等待弹窗确认":[NSString stringWithFormat:@"保存失败（%ld），请重试",(long)err.code];
 [_history addObject:[NSString stringWithFormat:@"%@ save=%d ev=%lu td=%lu",NSDate.date,ok,(unsigned long)_events.count,(unsigned long)_todos.count]];if(_history.count>8)[_history removeObjectAtIndex:0];
 [self.tableView reloadData];if(!ok)return;notify_post("com.wa1y.StatusBarCalendar.v30.changed");
 NSString *r=self.revision;dispatch_after(dispatch_time(DISPATCH_TIME_NOW,NSEC_PER_SEC),dispatch_get_main_queue(),^{if([r isEqual:self.revision])[self check];});}
