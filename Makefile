SDK := $(shell xcrun --sdk iphoneos --show-sdk-path)
CXX := xcrun --sdk iphoneos clang++
APP_NAME := HieuGamerFF
BUILD_DIR := build
APP_BUNDLE := $(BUILD_DIR)/Payload/$(APP_NAME).app
IPA_OUT := $(APP_NAME).ipa

SRCS := src/main.mm \
        src/AppDelegate.mm \
        src/RootViewController.mm \
        src/KeyGateManager.mm \
        src/HieuGamerMenuOverlay.mm \
        src/DSClient.mm \
        src/PiPHUDManager.mm

CXXFLAGS := -arch arm64 -isysroot $(SDK) -miphoneos-version-min=15.0 \
            -std=gnu++20 -fobjc-arc -O2 -Wall -Wextra -Isrc

LDFLAGS := -framework UIKit -framework Foundation -framework AVKit \
           -framework AVFoundation -framework CoreMedia -framework CoreVideo \
           -framework CoreGraphics -framework QuartzCore

all: $(IPA_OUT)

$(IPA_OUT): $(SRCS) Info.plist
	rm -rf $(BUILD_DIR) $(IPA_OUT)
	mkdir -p $(APP_BUNDLE)
	$(CXX) $(CXXFLAGS) -o $(APP_BUNDLE)/$(APP_NAME) $(SRCS) $(LDFLAGS)
	cp Info.plist $(APP_BUNDLE)/Info.plist
	codesign --force --sign - --timestamp=none $(APP_BUNDLE) || true
	cd $(BUILD_DIR) && zip -qr ../$(IPA_OUT) Payload

clean:
	rm -rf $(BUILD_DIR) $(IPA_OUT)
