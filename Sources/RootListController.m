// StatusBarCalendar 设置面板 — v1.0.3
// 根因（v1.0.0-1.0.2 全部失败）：
//   1) 子类 ivar 偏移错位（stub 父类 vs 真实 PSListController 布局不一致）→ 面板空白
//   2) loadSpecifiersFromPlistName 在 PreferenceLoader 动态加载下返回 nil → 面板空白
//   3) PSSpecifier 动态构建：设备真实 PSSpecifier 无 groupSpecifier 类方法
//      （roothide Preferences.framework 结构不同）→ unrecognized selector → 崩溃
// 本次彻底不依赖 Preferences.framework 的任何类（PSSpecifier/PSListController 方法）：
//   - 继承 PSListController 仅为兼容 PreferenceLoader 的 push 流程（isController）
//   - specifiers 返回空数组（绝不触发 PSListController/PSSpecifier 逻辑）
//   - viewDidLoad 完全自绘（UITableView + UISwitch + 按钮），仅用 UIKit + NSUserDefaults
// 绝不声明任何子类 ivar（stub 父类布局不匹配，ivar 偏移会错位）。
#import <UIKit/UIKit.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.3"
#define PREF_DOMAIN @"com.wa1y.StatusBarCalendar"

// 真实 Preferences.framework 的最小声明（仅用于编译期继承，不做任何方法调用依赖）
@interface PSListController : UIViewController
@end

@interface StatusBarCalendarRootListController : PSListController
@end

@implementation StatusBarCalendarRootListController {
    // 注意：Objective-C 不允许在 @implementation 块内声明 ivar（用 @interface 或关联对象）
}

// 关键：返回空，绝不触发 PSListController 的 specifier 加载逻辑
- (NSArray *)specifiers {
    return @[];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"状态栏日历";
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];

    UITableView *table = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStyleGrouped];
    table.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    table.dataSource = self;
    table.delegate = self;
    [self.view addSubview:table];

    // 开关
    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = [[[NSUserDefaults alloc] initWithSuiteName:PREF_DOMAIN] boolForKey:@"enabled"];
    [sw addTarget:self action:@selector(toggled:) forControlEvents:UIControlEventValueChanged];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:sw];
    [MinisDiagnostics log:@"panel viewDidLoad, enabled=%d", sw.on];
}

- (void)toggled:(UISwitch *)sw {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:PREF_DOMAIN];
    [d setBool:sw.on forKey:@"enabled"];
    [d synchronize];
    [MinisDiagnostics log:@"enabled set to %d", sw.on];
}

// ---- 简单列表：一段说明 + 一段按钮 ----
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)section { return 1; }

- (UIView *)tableView:(UITableView *)tv viewForFooterInSection:(NSInteger)section {
    UILabel *l = [[UILabel alloc] init];
    l.numberOfLines = 0;
    l.font = [UIFont systemFontOfSize:12];
    l.textColor = [UIColor secondaryLabelColor];
    l.text = section == 0
        ? @"启用后，点击主屏幕状态栏左侧时间区域弹出日历浮层。\n设置保存在 com.wa1y.StatusBarCalendar。"
        : @"如遇不生效或异常，点下方按钮复制诊断日志，粘贴给大模型。";
    return l;
}
- (CGFloat)tableView:(UITableView *)tv heightForFooterInSection:(NSInteger)section { return 60; }

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    if (ip.section == 0) {
        UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"info"];
        if (!c) c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"info"];
        c.textLabel.text = @"启用日历浮层（右上角开关）";
        c.textLabel.font = [UIFont systemFontOfSize:15];
        c.selectionStyle = UITableViewCellSelectionStyleNone;
        return c;
    } else {
        UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"btn"];
        if (!c) c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"btn"];
        c.textLabel.text = @"复制诊断日志";
        c.textLabel.textColor = [UIColor systemBlueColor];
        c.textLabel.textAlignment = NSTextAlignmentCenter;
        return c;
    }
}

- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
    [tv deselectRowAtIndexPath:ip animated:YES];
    if (ip.section == 1) [self copyDiagnostics];
}

- (void)copyDiagnostics {
    NSString *report = [MinisDiagnostics collectReportForTweak:TWEAK_NAME version:TWEAK_VERSION];
    [UIPasteboard generalPasteboard].string = report;
    [MinisDiagnostics log:@"diagnostics copied to pasteboard"];

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"已复制诊断"
                                                                   message:@"诊断报告已复制，可直接粘贴给大模型。"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    UIActivityViewController *share = [[UIActivityViewController alloc]
        initWithActivityItems:@[[MinisDiagnostics writeReportToDisk:report tweakName:TWEAK_NAME]]
        applicationActivities:nil];
    share.popoverPresentationController.sourceView = self.view;
    [alert addAction:[UIAlertAction actionWithTitle:@"分享…" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [self presentViewController:share animated:YES completion:nil];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
@end
