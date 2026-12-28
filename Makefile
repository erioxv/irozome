TARGET := iphone:clang:latest:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = Irozome
Irozome_FILES = Tweak.x
Irozome_CFLAGS = -fobjc-arc
Irozome_FRAMEWORKS = UIKit
Irozome_LOGOSFLAGS = -c generator=internal

include $(THEOS_MAKE_PATH)/library.mk
