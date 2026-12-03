// StatusBarCalendar 设置面板 — 开关 + 复制诊断
// v1.0.2：彻底绕过 loadSpecifiersFromPlistName（在 PreferenceLoader 动态加载下
// bundleForClass 定位不到 bundle，返回 nil → 面板空白）。
// 改用 PSSpecifier 动态构建 specifiers。PSSpecifier 方法经 objc_msgSend + sel_registerName
// 调用，避免编译期 "multiple methods named setProperty:forKey:" 冲突。
// 关键：本子类【绝不声明任何 ivar】（stub 父类与真实 PSListController 布局不一致，
// 声明 ivar 会偏移错位）；setPreferenceValue/preferenceValueForSpecifier 不实现，
// 由运行时真实 PSListController 提供。
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.2"
#define PREF_DOMAIN @"com.wa1y.StatusBarCalendar"

// 真实 Preferences.framework 的最小声明（运行时提供实现）
@interface PSListController : UIViewController
- (void)setPreferenceValue:(id)value specifier:(id)specifier;
- (id)preferenceValueForSpecifier:(id)specifier;
@end

@interface StatusBarCalendarRootListController : PSListController
- (void)copyDiagnostics;
@end

// ---- objc_msgSend 封装（PSSpecifier 真实类，避免编译期声明冲突）----
static id SC_send0(id target, const char *sel) {
    return ((id(*)(id, SEL))objc_msgSend)(target, sel_registerName(sel));
}
static void SC_setProperty(id obj, id value, NSString *key) {
    ((void(*)(id, SEL, id, id))objc_msgSend)(obj, sel_registerName("setProperty:forKey:"), value, key);
}
static id SC_makeSpec(NSString *name, id target, SEL set, SEL get, Class cell) {
    Class PSSpec = objc_getClass("PSSpecifier");
    return ((id(*)(id, SEL, id, id, SEL, SEL, Class, Class, Class))objc_msgSend)(
        PSSpec, sel_registerName("preferenceSpecifierNamed:target:set:get:detail:cell:edit:"),
        name, target, set, get, (Class)nil, cell, (Class)nil);
}

@implementation StatusBarCalendarRootListController

- (NSArray *)specifiers {
    Class PSSwitchCell = objc_getClass("PSSwitchCell");
    Class PSButtonCell = objc_getClass("PSButtonCell");
    if (!PSSwitchCell) PSSwitchCell = [UITableViewCell class];
    if (!PSButtonCell) PSButtonCell = [UITableViewCell class];

    NSMutableArray *specs = [NSMutableArray array];

    // 组1：说明
    id g1 = SC_send0(objc_getClass("PSSpecifier"), "groupSpecifier");
    SC_setProperty(g1, @"点击状态栏左侧时间区域弹出日历浮层。设置保存在 com.wa1y.StatusBarCalendar。", @"footerText");
    [specs addObject:g1];

    // 启用开关
    id sw = SC_makeSpec(@"enabled", self, @selector(setPreferenceValue:specifier:), @selector(preferenceValueForSpecifier:), PSSwitchCell);
    SC_setProperty(sw, PREF_DOMAIN, @"defaults");
    SC_setProperty(sw, @"enabled", @"key");
    SC_setProperty(sw, @(YES), @"default");
    SC_setProperty(sw, @"启用", @"label");
    [specs addObject:sw];

    // 组2
    id g2 = SC_send0(objc_getClass("PSSpecifier"), "groupSpecifier");
    SC_setProperty(g2, @"如遇不生效或异常，点下方复制诊断日志发给大模型。", @"footerText");
    [specs addObject:g2];

    // 复制诊断按钮
    id btn = SC_makeSpec(@"copyDiagnostics", self, (SEL)nil, (SEL)nil, PSButtonCell);
    SC_setProperty(btn, @"复制诊断日志", @"label");
    SC_setProperty(btn, @"copyDiagnostics", @"action");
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
