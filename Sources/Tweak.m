// StatusBarCalendar — 点击状态栏时间区域弹出日历浮层
// v1.0.6：长按备注改自绘输入面板（SpringBoard 的 UIWindow 无 rootViewController，
//         presentViewController 弹不出来 → 自己画输入 UI 加到 window）；农历初一显示农历月名；
//         阳历/农历间距加大；日历行数自适应（不留大片空白）。
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>
#import <objc/runtime.h>
#import "MinisDiagnostics.h"

#define PREF_DOMAIN "com.wa1y.StatusBarCalendar"
#define PREF_KEY_ENABLED "enabled"

@class SCalWindow;
static SCalWindow *scCurrentWin = nil;

// ============ 农历 / 备注 辅助 ============

static NSCalendar *scChineseCalendar(void) {
    static NSCalendar *cn = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ cn = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierChinese]; });
    return cn;
}

static NSString *scLunarMonthName(NSDate *date) {
    NSDateComponents *c = [scChineseCalendar() components:NSCalendarUnitMonth fromDate:date];
    NSInteger m = c.month;
    NSArray *arr = @[@"正月",@"二月",@"三月",@"四月",@"五月",@"六月",
                     @"七月",@"八月",@"九月",@"十月",@"冬月",@"腊月"];
    if (m >= 1 && m <= 12) return arr[m - 1];
    return @"";
}

static NSString *scLunarDayText(NSDate *date) {
    NSDateComponents *c = [scChineseCalendar() components:NSCalendarUnitDay fromDate:date];
    NSInteger d = c.day;
    NSArray *arr = @[@"初一",@"初二",@"初三",@"初四",@"初五",@"初六",@"初七",@"初八",@"初九",@"初十",
                     @"十一",@"十二",@"十三",@"十四",@"十五",@"十六",@"十七",@"十八",@"十九",@"二十",
                     @"廿一",@"廿二",@"廿三",@"廿四",@"廿五",@"廿六",@"廿七",@"廿八",@"廿九",@"三十"];
    if (d >= 1 && d <= 30) return arr[d - 1];
    return @"";
}

static NSString *scLunarCellText(NSDate *date) {
    NSDateComponents *c = [scChineseCalendar() components:NSCalendarUnitDay fromDate:date];
    if (c.day == 1) return scLunarMonthName(date);
    return scLunarDayText(date);
}

static NSString *scNoteKey(NSDate *date) {
    static NSDateFormatter *fmt = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ fmt = [NSDateFormatter new]; fmt.dateFormat = @"yyyy-MM-dd"; });
    return [@"note_" stringByAppendingString:[fmt stringFromDate:date]];
}
static NSString *scNoteForDate(NSDate *date) {
    return [[[NSUserDefaults alloc] initWithSuiteName:@PREF_DOMAIN] stringForKey:scNoteKey(date)];
}
static void scSaveNote(NSDate *date, NSString *text) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:@PREF_DOMAIN];
    if (text.length) [d setObject:text forKey:scNoteKey(date)];
    else [d removeObjectForKey:scNoteKey(date)];
    [d synchronize];
}

@interface SCalOverlayView : UIView <UIGestureRecognizerDelegate>
- (instancetype)initWithCenterPoint:(CGPoint)pt;
@end

@interface SCalOverlayView ()
@property (nonatomic, strong) NSDate *displayMonth;
@property (nonatomic, strong) UILabel *monthLabel;
@property (nonatomic, strong) UIButton *prevBtn, *nextBtn, *todayBtn;
@property (nonatomic, strong) NSMutableArray<UIButton *> *dayButtons;
@property (nonatomic, strong) NSMutableArray<UILabel *> *lunarLabels;
@property (nonatomic, strong) NSDate *today;
@property (nonatomic, weak) UIWindow *ownerWindow;
@end

@implementation SCalOverlayView

- (NSCalendar *)cal {
    NSCalendar *c = [NSCalendar currentCalendar];
    c.firstWeekday = 1;
    return c;
}

- (NSDate *)dateForGridIndex:(NSInteger)idx {
    NSCalendar *cal = [self cal];
    NSDateComponents *mc = [cal components:NSCalendarUnitYear|NSCalendarUnitMonth fromDate:self.displayMonth];
    NSDateComponents *first = [cal components:NSCalendarUnitWeekday fromDate:self.displayMonth];
    NSInteger firstIdx = first.weekday - 1;
    NSInteger dayNum = idx - firstIdx + 1;
    NSRange days = [cal rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitMonth forDate:self.displayMonth];
    if (dayNum < 1 || dayNum > days.length) return nil;
    mc.day = dayNum;
    return [cal dateFromComponents:mc];
}

- (instancetype)initWithCenterPoint:(CGPoint)pt {
    CGFloat w = 340;
    self = [super initWithFrame:CGRectMake(0, 0, w, 400)];
    if (self) {
        self.layer.cornerRadius = 16;
        self.clipsToBounds = YES;
        self.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
            return tc.userInterfaceStyle == UIUserInterfaceStyleDark
                ? [UIColor colorWithRed:0.11 green:0.11 blue:0.13 alpha:1.0]
                : [UIColor whiteColor];
        }];

        self.today = [NSDate date];
        self.displayMonth = self.today;
        self.dayButtons = [NSMutableArray array];
        self.lunarLabels = [NSMutableArray array];

        self.monthLabel = [UILabel new];
        self.monthLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
        self.monthLabel.textAlignment = NSTextAlignmentCenter;
        self.monthLabel.frame = CGRectMake(44, 10, 170, 26);
        [self addSubview:self.monthLabel];

        self.prevBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        [self.prevBtn setTitle:@"‹" forState:UIControlStateNormal];
        self.prevBtn.titleLabel.font = [UIFont systemFontOfSize:24 weight:UIFontWeightMedium];
        self.prevBtn.frame = CGRectMake(6, 4, 34, 34);
        [self.prevBtn addTarget:self action:@selector(prevMonth) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:self.prevBtn];

        self.nextBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        [self.nextBtn setTitle:@"›" forState:UIControlStateNormal];
        self.nextBtn.titleLabel.font = [UIFont systemFontOfSize:24 weight:UIFontWeightMedium];
        self.nextBtn.frame = CGRectMake(218, 4, 34, 34);
        [self.nextBtn addTarget:self action:@selector(nextMonth) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:self.nextBtn];

        self.todayBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        [self.todayBtn setTitle:@"今天" forState:UIControlStateNormal];
        self.todayBtn.titleLabel.font = [UIFont systemFontOfSize:13];
        self.todayBtn.frame = CGRectMake(262, 8, 70, 26);
        [self.todayBtn addTarget:self action:@selector(goToday) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:self.todayBtn];

        NSArray *wks = @[@"日", @"一", @"二", @"三", @"四", @"五", @"六"];
        CGFloat colW = w / 7.0;
        for (int i = 0; i < 7; i++) {
            UILabel *l = [UILabel new];
            l.text = wks[i];
            l.font = [UIFont systemFontOfSize:12];
            l.textAlignment = NSTextAlignmentCenter;
            l.frame = CGRectMake(i * colW, 46, colW, 18);
            l.textColor = [UIColor secondaryLabelColor];
            [self addSubview:l];
        }

        CGFloat gridTop = 70, rowH = 56;
        for (int i = 0; i < 42; i++) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
            b.titleLabel.font = [UIFont systemFontOfSize:16];
            b.frame = CGRectMake((i % 7) * colW, gridTop + (i / 7) * rowH, colW, rowH);
            [self addSubview:b];
            [self.dayButtons addObject:b];

            UILabel *lunar = [UILabel new];
            lunar.font = [UIFont systemFontOfSize:9];
            lunar.textAlignment = NSTextAlignmentCenter;
            lunar.textColor = [UIColor tertiaryLabelColor];
            lunar.frame = CGRectMake(0, 30, colW, 16);
            [b addSubview:lunar];
            [self.lunarLabels addObject:lunar];
        }

        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc]
            initWithTarget:self action:@selector(longPressDay:)];
        lp.delegate = (id<UIGestureRecognizerDelegate>)self;
        lp.minimumPressDuration = 0.4;
        [self addGestureRecognizer:lp];

        [self refreshForDate:self.displayMonth];
    }
    return self;
}

- (void)refreshForDate:(NSDate *)date {
    NSCalendar *cal = [self cal];
    NSDateComponents *mc = [cal components:NSCalendarUnitYear|NSCalendarUnitMonth fromDate:date];
    self.displayMonth = [cal dateFromComponents:mc];

    static NSDateFormatter *fmt;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ fmt = [NSDateFormatter new]; });
    fmt.dateFormat = @"yyyy年 M月";
    self.monthLabel.text = [fmt stringFromDate:self.displayMonth];

    NSRange days = [cal rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitMonth forDate:self.displayMonth];
    NSInteger numOfDays = days.length;
    NSDateComponents *first = [cal components:NSCalendarUnitWeekday fromDate:self.displayMonth];
    NSInteger firstWeekdayIdx = first.weekday - 1;

    NSDateComponents *tc = [cal components:NSCalendarUnitYear|NSCalendarUnitMonth|NSCalendarUnitDay fromDate:self.today];

    for (int i = 0; i < 42; i++) {
        UIButton *b = self.dayButtons[i];
        UILabel *lunar = self.lunarLabels[i];
        NSInteger dayNum = i - (NSInteger)firstWeekdayIdx + 1;
        if (dayNum >= 1 && dayNum <= numOfDays) {
            [b setTitle:[NSString stringWithFormat:@"%ld", (long)dayNum] forState:UIControlStateNormal];
            b.hidden = NO;

            BOOL isToday = (tc.year == mc.year && tc.month == mc.month && tc.day == dayNum);
            NSDate *cellDate = [self dateForGridIndex:i];
            NSString *note = cellDate ? scNoteForDate(cellDate) : nil;
            NSString *lunarText = cellDate ? scLunarCellText(cellDate) : @"";

            if (isToday) {
                b.backgroundColor = [UIColor systemBlueColor];
                [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                b.titleLabel.font = [UIFont boldSystemFontOfSize:16];
                lunar.textColor = [UIColor colorWithWhite:1 alpha:0.9];
                b.layer.cornerRadius = 12;
            } else {
                b.backgroundColor = [UIColor clearColor];
                [b setTitleColor:[UIColor labelColor] forState:UIControlStateNormal];
                b.titleLabel.font = [UIFont systemFontOfSize:16];
                lunar.textColor = [UIColor tertiaryLabelColor];
                b.layer.cornerRadius = 12;
            }
            if (note.length) {
                NSString *shortNote = note.length > 3 ? [note substringToIndex:3] : note;
                lunar.text = [NSString stringWithFormat:@"📌%@", shortNote];
                lunar.textColor = [UIColor systemOrangeColor];
            } else {
                lunar.text = lunarText;
            }
        } else {
            [b setTitle:@"" forState:UIControlStateNormal];
            b.backgroundColor = [UIColor clearColor];
            b.hidden = YES;
            lunar.text = @"";
        }
    }
}

- (void)prevMonth {
    NSDateComponents *d = [NSDateComponents new]; d.month = -1;
    self.displayMonth = [[self cal] dateByAddingComponents:d toDate:self.displayMonth options:0];
    [self refreshForDate:self.displayMonth];
}
- (void)nextMonth {
    NSDateComponents *d = [NSDateComponents new]; d.month = 1;
    self.displayMonth = [[self cal] dateByAddingComponents:d toDate:self.displayMonth options:0];
    [self refreshForDate:self.displayMonth];
}
- (void)goToday {
    self.displayMonth = self.today;
    [self refreshForDate:self.displayMonth];
}

- (void)showNoteEditorForDate:(NSDate *)date {
    UIWindow *w = self.ownerWindow ?: self.window;
    if (!w) return;

    NSString *exist = scNoteForDate(date);
    BOOL dark = (UITraitCollection.currentTraitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    UIColor *bg = dark ? [UIColor colorWithRed:0.16 green:0.16 blue:0.18 alpha:1] : [UIColor whiteColor];
    UIColor *panelBg = dark ? [UIColor colorWithRed:0.22 green:0.22 blue:0.25 alpha:1] : [UIColor colorWithRed:0.95 green:0.95 blue:0.96 alpha:1];

    UIView *mask = [[UIView alloc] initWithFrame:w.bounds];
    mask.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
    mask.tag = 777;

    UIView *panel = [[UIView alloc] init];
    panel.backgroundColor = bg;
    panel.layer.cornerRadius = 14;

    UILabel *title = [UILabel new];
    title.text = @"标注这一天";
    title.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];

    UITextField *tf = [UITextField new];
    tf.text = exist;
    tf.placeholder = @"输入备注（如：生日 / 纪念日）";
    tf.font = [UIFont systemFontOfSize:15];
    tf.backgroundColor = panelBg;
    tf.layer.cornerRadius = 8;
    tf.leftView = [[UIView alloc] initWithFrame:CGRectMake(0,0,10,1)];
    tf.leftViewMode = UITextFieldViewModeAlways;

    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancel setTitle:@"取消" forState:UIControlStateNormal];

    UIButton *save = [UIButton buttonWithType:UIButtonTypeSystem];
    [save setTitle:@"保存" forState:UIControlStateNormal];
    save.titleLabel.font = [UIFont boldSystemFontOfSize:15];

    [mask addSubview:panel];
    [panel addSubview:title];
    [panel addSubview:tf];
    [panel addSubview:cancel];
    [panel addSubview:save];

    [w addSubview:mask];
    mask.translatesAutoresizingMaskIntoConstraints = NO;
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    tf.translatesAutoresizingMaskIntoConstraints = NO;
    cancel.translatesAutoresizingMaskIntoConstraints = NO;
    save.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [mask.topAnchor constraintEqualToAnchor:w.topAnchor],
        [mask.leadingAnchor constraintEqualToAnchor:w.leadingAnchor],
        [mask.trailingAnchor constraintEqualToAnchor:w.trailingAnchor],
        [mask.bottomAnchor constraintEqualToAnchor:w.bottomAnchor],
        [panel.centerXAnchor constraintEqualToAnchor:mask.centerXAnchor],
        [panel.centerYAnchor constraintEqualToAnchor:mask.centerYAnchor],
        [panel.widthAnchor constraintEqualToConstant:300],
        [panel.heightAnchor constraintEqualToConstant:150],
        [title.topAnchor constraintEqualToAnchor:panel.topAnchor constant:16],
        [title.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:16],
        [tf.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:12],
        [tf.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:16],
        [tf.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-16],
        [tf.heightAnchor constraintEqualToConstant:38],
        [cancel.topAnchor constraintEqualToAnchor:tf.bottomAnchor constant:14],
        [cancel.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:16],
        [save.topAnchor constraintEqualToAnchor:tf.bottomAnchor constant:14],
        [save.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-16],
    ]];

    objc_setAssociatedObject(save, "tf", tf, OBJC_ASSOCIATION_RETAIN);
    objc_setAssociatedObject(save, "date", date, OBJC_ASSOCIATION_RETAIN);
    objc_setAssociatedObject(save, "mask", mask, OBJC_ASSOCIATION_RETAIN);
    [save addTarget:self action:@selector(saveNoteEdit:) forControlEvents:UIControlEventTouchUpInside];
    objc_setAssociatedObject(cancel, "mask", mask, OBJC_ASSOCIATION_RETAIN);
}

- (void)saveNoteEdit:(UIButton *)sender {
    UITextField *tf = objc_getAssociatedObject(sender, "tf");
    NSDate *date = objc_getAssociatedObject(sender, "date");
    UIView *mask = objc_getAssociatedObject(sender, "mask");
    scSaveNote(date, tf.text);
    [mask removeFromSuperview];
    [self refreshForDate:self.displayMonth];
}
- (void)cancelNoteEdit:(UIButton *)sender {
    UIView *mask = objc_getAssociatedObject(sender, "mask");
    [mask removeFromSuperview];
}

- (void)longPressDay:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    CGPoint loc = [g locationInView:self];
    CGFloat colW = self.bounds.size.width / 7.0;
    NSInteger col = (NSInteger)(loc.x / colW);
    NSInteger row = (NSInteger)((loc.y - 70) / 56);
    if (row < 0 || row > 5 || col < 0 || col > 6) return;
    NSInteger idx = row * 7 + col;
    if (idx < 0 || idx >= 42) return;
    NSDate *date = [self dateForGridIndex:idx];
    if (!date) return;
    [self showNoteEditorForDate:date];
}

- (void)dismiss {
    UIWindow *w = self.ownerWindow;
    [UIView animateWithDuration:0.15 animations:^{ w.alpha = 0; }
        completion:^(BOOL done){ [w setHidden:YES]; [w removeFromSuperview]; scCurrentWin = nil; }];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)touch {
    UIView *v = touch.view;
    while (v && v != self) {
        if ([v isKindOfClass:[UIButton class]]) return NO;
        v = v.superview;
    }
    return YES;
}
// ===== 动态行数：按当月实际需要的行数返回高度 =====
- (CGFloat)heightForCurrentMonth {
    NSCalendar *cal = [self cal];
    NSDateComponents *first = [cal components:NSCalendarUnitWeekday fromDate:self.displayMonth];
    NSInteger firstIdx = first.weekday - 1;
    NSRange days = [cal rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitMonth forDate:self.displayMonth];
    NSInteger rows = (firstIdx + days.length + 6) / 7;
    if (rows < 5) rows = 5;
    if (rows > 6) rows = 6;
    return 70 + rows * 56 + 6;
}
@end

@interface SCalWindow : UIWindow
@end
@implementation SCalWindow
@end

static BOOL scEnabled = YES;

static void scLoadPrefs(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:@PREF_DOMAIN];
    if ([d objectForKey:@PREF_KEY_ENABLED] != nil) scEnabled = [d boolForKey:@PREF_KEY_ENABLED];
    else scEnabled = YES;
}

static void scShowCalendarAtPoint(CGPoint pt) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (scCurrentWin) return;

        UIWindowScene *scene = nil;
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
            if (s.activationState == UISceneActivationStateForegroundActive &&
                [s isKindOfClass:[UIWindowScene class]]) { scene = (UIWindowScene *)s; break; }
        }
        if (!scene) { [MinisDiagnostics log:@"no active scene"]; return; }

        SCalWindow *win = [[SCalWindow alloc] initWithWindowScene:scene];
        win.windowLevel = UIWindowLevelStatusBar + 100;
        win.frame = scene.coordinateSpace.bounds;
        win.backgroundColor = [UIColor colorWithWhite:0 alpha:0.25];
        win.userInteractionEnabled = YES;

        SCalOverlayView *ov = [[SCalOverlayView alloc] initWithCenterPoint:pt];
        ov.ownerWindow = win;
        ov.translatesAutoresizingMaskIntoConstraints = NO;
        [win addSubview:ov];
        [NSLayoutConstraint activateConstraints:@[
            [ov.topAnchor constraintEqualToAnchor:win.topAnchor constant:54],
            [ov.leadingAnchor constraintEqualToAnchor:win.leadingAnchor constant:8],
            [ov.widthAnchor constraintEqualToConstant:340],
            [ov.heightAnchor constraintEqualToConstant:[ov heightForCurrentMonth]],
        ]];

        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
            initWithTarget:ov action:@selector(dismiss)];
        tap.delegate = (id<UIGestureRecognizerDelegate>)ov;
        [win addGestureRecognizer:tap];

        scCurrentWin = win;
        win.hidden = NO;
        win.alpha = 0;
        [win makeKeyAndVisible];
        [UIView animateWithDuration:0.18 animations:^{ win.alpha = 1; }];
        [MinisDiagnostics log:@"calendar shown, h=%f", ov.bounds.size.height];
    });
}

static BOOL scIsTimeAreaTap(CGPoint loc, UIWindow *win) {
    CGFloat sbH = win.windowScene.statusBarManager.statusBarFrame.size.height;
    if (sbH <= 0) sbH = 47;
    CGFloat w = win.bounds.size.width;
    return (loc.y <= sbH + 6) && (loc.x >= 40) && (loc.x <= w * 0.38);
}

static void (*orig_app_sendEvent)(id, SEL, UIEvent *);

static void sc_app_sendEvent(id self, SEL _cmd, UIEvent *event) {
    scLoadPrefs();
    @try {
        if (scEnabled && !scCurrentWin && event.type == UIEventTypeTouches) {
            UITouch *t = [event allTouches].anyObject;
            if (t && t.phase == UITouchPhaseBegan) {
                UIWindow *win = t.window;
                if (win && ![win isKindOfClass:[SCalWindow class]]) {
                    CGPoint loc = [t locationInView:win];
                    if (scIsTimeAreaTap(loc, win)) scShowCalendarAtPoint(loc);
                }
            }
        }
    } @catch (NSException *e) {
        [MinisDiagnostics log:@"app sendEvent err: %@", e.description];
    }
    orig_app_sendEvent(self, _cmd, event);
}

static void (*orig_sendEvent)(id, SEL, UIEvent *);

static void sc_sendEvent(id self, SEL _cmd, UIEvent *event) {
    scLoadPrefs();
    @try {
        if (scEnabled && !scCurrentWin && event.type == UIEventTypeTouches) {
            UITouch *t = [event allTouches].anyObject;
            if (t && t.phase == UITouchPhaseBegan) {
                UIWindow *win = (UIWindow *)self;
                if ([win isKindOfClass:[SCalWindow class]]) {
                    orig_sendEvent(self, _cmd, event);
                    return;
                }
                CGPoint loc = [t locationInView:win];
                if (scIsTimeAreaTap(loc, win)) scShowCalendarAtPoint(loc);
            }
        }
    } @catch (NSException *e) {
        [MinisDiagnostics log:@"sendEvent err: %@", e.description];
    }
    orig_sendEvent(self, _cmd, event);
}

__attribute__((constructor)) static void scInit(void) {
    @autoreleasepool {
        scLoadPrefs();
        Method am = class_getInstanceMethod([UIApplication class], @selector(sendEvent:));
        if (am) {
            orig_app_sendEvent = (void (*)(id, SEL, UIEvent *))method_getImplementation(am);
            method_setImplementation(am, (IMP)sc_app_sendEvent);
        }
        Method m = class_getInstanceMethod([UIWindow class], @selector(sendEvent:));
        if (m) {
            orig_sendEvent = (void (*)(id, SEL, UIEvent *))method_getImplementation(m);
            method_setImplementation(m, (IMP)sc_sendEvent);
        }
        [MinisDiagnostics log:@"StatusBarCalendar loaded, enabled=%d", scEnabled];
    }
}
