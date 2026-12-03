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
# CoreFoundation 必需：Tweak.m/MinisDiagnostics.m 用 CFNotificationCenterGetDarwinCenter（Foundation 不传递导出）
StatusBarCalendar_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore CoreFoundation

# ===== 设置面板 PreferenceBundle =====
# 显式链接 Preferences（chained fixups 下 dynamic_lookup 会被 dyld 拒载）
StatusBarCalendarPrefs_PRIVATE_FRAMEWORKS = Preferences
StatusBarCalendarPrefs_LDFLAGS = -F$(TARGET_PRIVATE_FRAMEWORK_PATH)

BUNDLE_NAME = StatusBarCalendarPrefs
StatusBarCalendarPrefs_FILES = Sources/RootListController.m Sources/MinisDiagnostics.m
StatusBarCalendarPrefs_INSTALL_PATH = /Library/PreferenceBundles
StatusBarCalendarPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation
StatusBarCalendarPrefs_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
