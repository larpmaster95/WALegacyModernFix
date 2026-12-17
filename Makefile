ARCHS = arm64
TARGET = iphone:clang:latest:12.0
INSTALL_TARGET_PROCESSES = WALegacy

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = WATabFix
WATabFix_FILES = TabFix.m
WATabFix_FRAMEWORKS = Foundation UIKit CoreGraphics
WATabFix_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
