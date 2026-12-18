#import <UIKit/UIKit.h>
#import <notify.h>
#import <sys/utsname.h>
#define DIR @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar"
#define FILE1 DIR @"/state.plist"
#define ACK DIR @"/receipt.plist"
#define VER @"1.0.30"
typedef void(^WSCEditDone)(NSString *title,NSString *day,BOOL pin);
@interface WSCEditVC:UIViewController
@property(copy) WSCEditDone done;
@property(strong) NSString *title0,*date0;
@property BOOL pinEnabled,pinOn;
@property(strong) UITextField *field;
@property(strong) UIDatePicker *picker;
@end
@implementation WSCEditVC
-(void)viewDidLoad{
 [super viewDidLoad];
 self.view.backgroundColor=UIColor.systemBackgroundColor;
 UIView *card=[UIView new];card.translatesAutoresizingMaskIntoConstraints=NO;card.backgroundColor=UIColor.secondarySystemBackgroundColor;card.layer.cornerRadius=14;[self.view addSubview:card];
 UILabel *t=[UILabel new];t.text=self.title;t.font=[UIFont boldSystemFontOfSize:17];t.textAlignment=NSTextAlignmentCenter;t.translatesAutoresizingMaskIntoConstraints=NO;[card addSubview:t];
 self.field=[UITextField new];self.field.placeholder=@"名称";self.field.text=self.title0;self.field.borderStyle=UITextBorderStyleRoundedRect;self.field.font=[UIFont systemFontOfSize:16];self.field.translatesAutoresizingMaskIntoConstraints=NO;[card addSubview:self.field];
 self.picker=[UIDatePicker new];self.picker.datePickerMode=UIDatePickerModeDate;self.picker.preferredDatePickerStyle=UIDatePickerStyleWheels;self.picker.translatesAutoresizingMaskIntoConstraints=NO;
 NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";
 NSDate *d=self.date0?[f dateFromString:self.date0]:[NSDate date];self.picker.date=d?:[NSDate date];[card addSubview:self.picker];
 UISwitch *sw=nil;
 if(self.pinEnabled){UILabel *pl=[UILabel new];pl.text=@"优先显示倒计时";pl.font=[UIFont systemFontOfSize:14];pl.translatesAutoresizingMaskIntoConstraints=NO;[card addSubview:pl];sw=[UISwitch new];sw.on=self.pinOn;sw.translatesAutoresizingMaskIntoConstraints=NO;[card addSubview:sw];
  sw.tag=9001;
  [card addConstraint:[NSLayoutConstraint constraintWithItem:pl attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:t attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
  [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-16-[pl]-8-[sw]-16-|" options:NSLayoutFormatAlignAllCenterY metrics:nil views:@{@"pl":pl,@"sw":sw}]];}
 UIButton *ok=[UIButton buttonWithType:UIButtonTypeSystem];[ok setTitle:@"保存" forState:UIControlStateNormal];ok.titleLabel.font=[UIFont boldSystemFontOfSize:16];ok.translatesAutoresizingMaskIntoConstraints=NO;[ok addTarget:self action:@selector(okTapped) forControlEvents:UIControlEventTouchUpInside];[card addSubview:ok];
 UIButton *no=[UIButton buttonWithType:UIButtonTypeSystem];[no setTitle:@"取消" forState:UIControlStateNormal];no.titleLabel.font=[UIFont systemFontOfSize:16];no.translatesAutoresizingMaskIntoConstraints=NO;[no addTarget:self action:@selector(noTapped) forControlEvents:UIControlEventTouchUpInside];[card addSubview:no];
 NSDictionary *v=@{@"t":t,@"f":self.field,@"p":self.picker,@"ok":ok,@"no":no};
 [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-14-[t(24)]-10-[f(36)]-4-[p]-6-[ok(40)]-2-|" options:0 metrics:nil views:v]];
 [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-16-[t]-16-|" options:0 metrics:nil views:v]];
 [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-16-[f]-16-|" options:0 metrics:nil views:v]];
 [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-[p]-|" options:0 metrics:nil views:v]];
 [card addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-16-[ok]-8-[no(70)]-16-|" options:0 metrics:nil views:v]];
 [card addConstraint:[NSLayoutConstraint constraintWithItem:no attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:ok attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
 if(sw)[card addConstraint:[NSLayoutConstraint constraintWithItem:ok attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:sw attribute:NSLayoutAttributeBottom multiplier:1 constant:8]];
 NSDictionary *cv=@{@"c":card};
 [self.view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|-20-[c]-20-|" options:0 metrics:nil views:cv]];
 [self.view addConstraint:[NSLayoutConstraint constraintWithItem:card attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:self.view attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
