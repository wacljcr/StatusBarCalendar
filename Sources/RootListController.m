// StatusBarCalendar 设置面板 — 开关 + 复制诊断
#import <Preferences/PSListController.h>
#import <UIKit/UIKit.h>
#import "MinisDiagnostics.h"

#define TWEAK_NAME @"StatusBarCalendar"
#define TWEAK_VERSION @"1.0.0"

@interface StatusBarCalendarRootListController : PSListController
@end

@implementation StatusBarCalendarRootListController

- (NSArray *)specifiers {
    if (_specifiers == nil) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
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
