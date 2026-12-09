ARCHS = arm64
TARGET = iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = GreenLinePrefs

GreenLinePrefs_FILES = GLPListController.m
GreenLinePrefs_FRAMEWORKS = UIKit
GreenLinePrefs_PRIVATE_FRAMEWORKS = Preferences
GreenLinePrefs_INSTALL_PATH = /Library/PreferenceBundles
GreenLinePrefs_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/bundle.mk
