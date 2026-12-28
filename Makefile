TARGET := iphone:clang:latest:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = Unstock
Unstock_FILES = Tweak.x
Unstock_CFLAGS = -fobjc-arc
Unstock_FRAMEWORKS = UIKit
Unstock_LOGOSFLAGS = -c generator=internal

include $(THEOS_MAKE_PATH)/library.mk
