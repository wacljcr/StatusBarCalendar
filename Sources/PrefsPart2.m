-(void)okTapped{NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";NSString *n=[self.field.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];if(!n.length){self.field.placeholder=@"请填写名称";self.field.text=n;return;}if(self.done)self.done(n,[f stringFromDate:self.picker.date],((UISwitch*)[self.view viewWithTag:9001]).on);}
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
