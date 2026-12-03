# StatusBarCalendar Makefile — Theos rootless + roothide
TARGET := iphone:clang:14.5:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

# ===== Tweak 本体 =====
TWEAK_NAME = StatusBarCalendar
StatusBarCalendar_FILES = Sources/Tweak.m Sources/MinisDiagnostics.m
StatusBarCalendar_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w
# CoreFoundation：CFNotificationCenterGetDarwinCenter（跨进程偏好变化通知）
StatusBarCalendar_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore CoreFoundation
# 该符号在 14.5 tbd 非普通导出，允许链接期 undefined，运行时由 dyld 从真机 CoreFoundation 解析
StatusBarCalendar_OTHER_LDFLAGS = -Wl,-U,_CFNotificationCenterGetDarwinCenter

# ===== 设置面板 PreferenceBundle =====
StatusBarCalendarPrefs_PRIVATE_FRAMEWORKS = Preferences
StatusBarCalendarPrefs_LDFLAGS = -F$(TARGET_PRIVATE_FRAMEWORK_PATH)

BUNDLE_NAME = StatusBarCalendarPrefs
StatusBarCalendarPrefs_FILES = Sources/RootListController.m Sources/MinisDiagnostics.m
StatusBarCalendarPrefs_INSTALL_PATH = /Library/PreferenceBundles
StatusBarCalendarPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation
StatusBarCalendarPrefs_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
