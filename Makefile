# ============ StatusBarCalendar Makefile：rootless tweak + 设置面板 ============
# 照 wacljcr/FloatingURL Makefile（已在你设备上验证可用）。
# 坑G：SDK 14.5（theos/sdks）——新 Xcode SDK 无私有框架 tbd，链不了 Preferences。
# 坑F：arm64e 设备上「设置」进程跑 arm64e，纯 arm64 的 bundle 加载报
#      「已损坏或丢失必要的资源」（dyld: incompatible architecture (have 'arm64', need 'arm64e')）
TARGET := iphone:clang:14.5:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

# ===== Tweak 本体（运行时 method swizzling，无 logos，不依赖 MobileSubstrate）=====
TWEAK_NAME = StatusBarCalendar
StatusBarCalendar_FILES = Sources/Tweak.m Sources/MinisDiagnostics.m
StatusBarCalendar_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w
StatusBarCalendar_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore

# ===== 设置面板 PreferenceBundle =====
# 坑E：必须显式链接 Preferences（chained fixups 下 dynamic_lookup 会被 dyld 拒载）
StatusBarCalendarPrefs_PRIVATE_FRAMEWORKS = Preferences
# 坑E：theos 只发 -framework 不发搜索路径，必须手动补 -F
StatusBarCalendarPrefs_LDFLAGS = -F$(TARGET_PRIVATE_FRAMEWORK_PATH)

BUNDLE_NAME = StatusBarCalendarPrefs
StatusBarCalendarPrefs_FILES = Sources/RootListController.m Sources/MinisDiagnostics.m
StatusBarCalendarPrefs_INSTALL_PATH = /Library/PreferenceBundles
StatusBarCalendarPrefs_INFO_PLIST_PATH = layout/Library/PreferenceBundles/StatusBarCalendarPrefs.bundle/Info.plist
StatusBarCalendarPrefs_FRAMEWORKS = UIKit Foundation
StatusBarCalendarPrefs_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
