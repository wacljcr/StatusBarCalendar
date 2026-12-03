// StatusBarCalendar 设置面板 — 开关 + 复制诊断
// 不 import <Preferences/PSListController.h>（越狱私有框架，iphoneos SDK 无此头）。
// 用最小 stub 声明父类 + 只调用方法（运行时由设备 Preferences.framework 动态解析）。
//
// ⚠️ 关键：本子类【绝不声明任何 ivar】。
// 原因：stub 父类 PSListController 在编译期被当成"继承 UIViewController、无额外 ivar"，
// 编译器据此计算子类 ivar 偏移；但运行时真实 PSListController（Preferences.framework）
// 有大量 ivar，布局完全不同。若子类声明 ivar（如旧版 _scSpecs），编译期偏移 ≠ 运行时偏移，
// 访问 ivar 会读到父类内存区的垃圾值，导致面板空白/异常（v1.0.0 实测面板空白即此根因）。
// 因此 specifiers 不缓存，每次直接调用父类方法返回（面板重载频率极低，无性能影响）。
#import <UIKit/UIKit.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.1"

// 越狱私有框架 Preferences 的最小声明（运行时由设备提供实现）
@interface PSListController : UIViewController
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
@end

@interface StatusBarCalendarRootListController : PSListController
- (void)copyDiagnostics;
@end

@implementation StatusBarCalendarRootListController

- (NSArray *)specifiers {
    // 无 ivar 缓存：避免编译期/运行时父类布局不一致导致的偏移错误（见文件头注释）
    return [self loadSpecifiersFromPlistName:@"Root" target:self];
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
