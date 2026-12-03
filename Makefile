# ============ StatusBarCalendar Makefile: rootless tweak + settings pane ============
# Mirrors the verified wacljcr/FloatingURL Makefile structure.
TARGET := iphone:clang:14.5:14.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = StatusBarCalendar
StatusBarCalendar_FILES = Sources/Tweak.m Sources/MinisDiagnostics.m
StatusBarCalendar_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w
StatusBarCalendar_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore

# Preferences is a private framework; link it explicitly (no dynamic_lookup).
StatusBarCalendarPrefs_PRIVATE_FRAMEWORKS = Preferences
StatusBarCalendarPrefs_LDFLAGS = -F$(TARGET_PRIVATE_FRAMEWORK_PATH)

BUNDLE_NAME = StatusBarCalendarPrefs
StatusBarCalendarPrefs_FILES = Sources/RootListController.m Sources/MinisDiagnostics.m
StatusBarCalendarPrefs_INSTALL_PATH = /Library/PreferenceBundles
StatusBarCalendarPrefs_FRAMEWORKS = UIKit Foundation
StatusBarCalendarPrefs_CFLAGS = -fobjc-arc -fobjc-exceptions -Wno-deprecated-declarations -w

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
