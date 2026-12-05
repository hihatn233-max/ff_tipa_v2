export ARCHS = arm64 arm64e
export TARGET = iphone:clang:latest:15.0
export THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ffesp
ffesp_FILES = Tweak.xm ff_game.cpp FFOverlay.mm ff_bypass.mm
ffesp_CFLAGS = -fobjc-arc -std=c++17 -Wall
ffesp_FRAMEWORKS = UIKit Foundation QuartzCore
ffesp_LDFLAGS = -undefined dynamic_lookup
ffesp_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

INSTALL_TARGET_PROCESSES = FreeFire

after-install::
	install.exec "killall -9 FreeFire" || true
