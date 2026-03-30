.PHONY: build run install clean

BUNDLE_ID = com.user.VoiceInput
APP_NAME = VoiceInput
BUILD_DIR = .build/release
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
INSTALL_DIR = ~/Applications

build:
	swift build -c release 2>&1

run: build
	$(APP_BUNDLE)/Contents/MacOS/$(APP_NAME)

install: build
	@mkdir -p "$(INSTALL_DIR)"
	@rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"
	@cp -r "$(APP_BUNDLE)" "$(INSTALL_DIR)/"
	@codesign --force --deep --sign - "$(INSTALL_DIR)/$(APP_NAME).app"
	@echo "✓ Installed to $(INSTALL_DIR)/$(APP_NAME).app"

clean:
	swift package clean
	rm -rf .build
