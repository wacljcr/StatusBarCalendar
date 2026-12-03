// StatusBarCalendar 设置面板 — 开关 + 复制诊断
// v1.0.2：彻底绕过 loadSpecifiersFromPlistName（在 PreferenceLoader 动态加载下
// bundleForClass 定位不到 bundle，返回 nil → 面板空白）。
// 改用 PSSpecifier 动态构建 specifiers，不依赖 plist 加载。
// 关键：本子类【绝不声明任何 ivar】（stub 父类与真实 PSListController 布局不一致，
// 声明 ivar 会偏移错位）；setPreferenceValue/preferenceValueForSpecifier 不实现，
// 由运行时真实 PSListController 提供。
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.2"
#define PREF_DOMAIN @"com.wa1y.StatusBarCalendar"

// 真实 Preferences.framework 的最小声明（运行时提供实现）
@interface PSListController : UIViewController
- (void)setPreferenceValue:(id)value specifier:(id)specifier;
- (id)preferenceValueForSpecifier:(id)specifier;
@end

// PSSpecifier 最小声明（真实类，类方法经 objc_msgSend 运行时解析）
@interface PSSpecifier : NSObject
+ (id)groupSpecifier;
+ (id)preferenceSpecifierNamed:(NSString *)name target:(id)target
                           set:(SEL)set get:(SEL)get detail:(Class)detail
                           cell:(Class)cell edit:(Class)edit;
- (void)setProperty:(id)value forKey:(NSString *)key;
@end

@interface StatusBarCalendarRootListController : PSListController
- (void)copyDiagnostics;
@end

@implementation StatusBarCalendarRootListController

- (NSArray *)specifiers {
    Class PSSpec = objc_getClass("PSSpecifier");
    Class PSSwitchCell = objc_getClass("PSSwitchCell");
    Class PSButtonCell = objc_getClass("PSButtonCell");
    if (!PSSpec) { [MinisDiagnostics log:@"PSSpecifier class missing"]; return @[]; }
    if (!PSSwitchCell) PSSwitchCell = [UITableViewCell class];
    if (!PSButtonCell) PSButtonCell = [UITableViewCell class];

    NSMutableArray *specs = [NSMutableArray array];

    // 组1：说明
    id g1 = [PSSpec groupSpecifier];
    [g1 setProperty:@"点击状态栏左侧时间区域弹出日历浮层。设置保存在 com.wa1y.StatusBarCalendar。" forKey:@"footerText"];
    [specs addObject:g1];

    // 启用开关
    id sw = [PSSpec preferenceSpecifierNamed:@"enabled" target:self
        set:@selector(setPreferenceValue:specifier:)
        get:@selector(preferenceValueForSpecifier:)
        detail:nil cell:PSSwitchCell edit:nil];
    [sw setProperty:PREF_DOMAIN forKey:@"defaults"];
    [sw setProperty:@"enabled" forKey:@"key"];
    [sw setProperty:@(YES) forKey:@"default"];
    [sw setProperty:@"启用" forKey:@"label"];
    [specs addObject:sw];

    // 组2
    id g2 = [PSSpec groupSpecifier];
    [g2 setProperty:@"如遇不生效或异常，点下方复制诊断日志发给大模型。" forKey:@"footerText"];
    [specs addObject:g2];

    // 复制诊断按钮
    id btn = [PSSpec preferenceSpecifierNamed:@"copyDiagnostics" target:self
        set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
    [btn setProperty:@"复制诊断日志" forKey:@"label"];
    [btn setProperty:@"copyDiagnostics" forKey:@"action"];
    [specs addObject:btn];

    [MinisDiagnostics log:@"specifiers built dynamically, count=%lu", (unsigned long)specs.count];
    return specs;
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
