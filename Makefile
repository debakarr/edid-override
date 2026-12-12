CC = clang
CFLAGS ?= -O2 -fobjc-arc -Wall -Wextra -Wno-deprecated-declarations
FRAMEWORKS = -framework Foundation -framework AppKit -framework IOKit -framework CoreGraphics \
	-framework ServiceManagement
SRC = src/main.m
BIN = edid-override
APP = build/EDID Override.app

all: $(BIN)

$(BIN): $(SRC)
	$(CC) $(CFLAGS) -o $@ $(SRC) $(FRAMEWORKS)

app: $(BIN) src/Info.plist assets/AppIcon.icns
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp src/Info.plist "$(APP)/Contents/Info.plist"
	cp assets/AppIcon.icns "$(APP)/Contents/Resources/AppIcon.icns"
	cp $(BIN) "$(APP)/Contents/MacOS/$(BIN)"
	codesign --force --sign - "$(APP)"

# Regenerate the app icon and the README copy from assets/make-icon.m.
icon:
	mkdir -p build/AppIcon.iconset
	$(CC) -fobjc-arc -o build/make-icon assets/make-icon.m -framework AppKit
	build/make-icon build/icon-1024.png
	for s in 16 32 128 256 512; do \
		sips -z $$s $$s build/icon-1024.png --out build/AppIcon.iconset/icon_$${s}x$${s}.png >/dev/null; \
		sips -z $$((s * 2)) $$((s * 2)) build/icon-1024.png \
			--out build/AppIcon.iconset/icon_$${s}x$${s}@2x.png >/dev/null; \
	done
	iconutil -c icns build/AppIcon.iconset -o assets/AppIcon.icns
	sips -z 256 256 build/icon-1024.png --out docs/images/icon.png >/dev/null

clean:
	rm -f $(BIN)
	rm -rf build

install: $(BIN)
	install -d $(HOME)/.local/bin
	install -m 0755 $(BIN) $(HOME)/.local/bin/$(BIN)

install-app: app
	rm -rf "$(HOME)/Applications/EDID Override.app"
	install -d $(HOME)/Applications
	cp -R "$(APP)" "$(HOME)/Applications/"

.PHONY: all app icon clean install install-app
