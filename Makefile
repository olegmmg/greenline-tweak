export THEOS_PACKAGE_SCHEME = rootless
export ARCHS = arm64
export TARGET = iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = GreenLineOverlay

GreenLineOverlay_FILES = Tweak.x
GreenLineOverlay_CFLAGS = -fobjc-arc
GreenLineOverlay_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += greenlineprefs
include $(THEOS_MAKE_PATH)/aggregate.mk
