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

app: $(BIN) src/Info.plist
	rm -rf "$(APP)"
	mkdir -p "$(APP)/Contents/MacOS"
	cp src/Info.plist "$(APP)/Contents/Info.plist"
	cp $(BIN) "$(APP)/Contents/MacOS/$(BIN)"
	codesign --force --sign - "$(APP)"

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

.PHONY: all app clean install install-app
