// StatusBarCalendar 设置面板 — 开关 + 复制诊断
// 不 import <Preferences/PSListController.h>（越狱私有框架，iphoneos SDK 无此头）。
// 用最小 stub 声明父类 + 只调用方法（运行时由设备 Preferences.framework 动态解析）。
// 不访问父类 _specifiers ivar（stub 偏移与真实类不同会崩），改用自己的 ivar 缓存。
#import <UIKit/UIKit.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.0"

// 越狱私有框架 Preferences 的最小声明（运行时由设备提供实现）
@interface PSListController : UIViewController
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name target:(id)target;
@end

@interface StatusBarCalendarRootListController : PSListController {
    NSArray *_scSpecs; // 自己的缓存 ivar，避免访问父类 _specifiers
}
- (void)copyDiagnostics;
@end

@implementation StatusBarCalendarRootListController

- (NSArray *)specifiers {
    if (_scSpecs == nil) {
        _scSpecs = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _scSpecs;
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
