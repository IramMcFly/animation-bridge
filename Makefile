.PHONY: build universal test install uninstall clean

SDK_PATH := $(shell xcrun --show-sdk-path)
SOURCES := Sources/Installer.swift Sources/main.swift

build:
	mkdir -p build
	swiftc -O -parse-as-library $(SOURCES) -o build/animation-bridge

universal:
	mkdir -p build
	swiftc -O -parse-as-library -target arm64-apple-macosx13.0 -sdk "$(SDK_PATH)" $(SOURCES) -o build/animation-bridge-arm64
	swiftc -O -parse-as-library -target x86_64-apple-macosx13.0 -sdk "$(SDK_PATH)" $(SOURCES) -o build/animation-bridge-x86_64
	lipo -create build/animation-bridge-arm64 build/animation-bridge-x86_64 -output build/animation-bridge
	rm -f build/animation-bridge-arm64 build/animation-bridge-x86_64

test: build
	bash Tests/run_tests.sh ./build/animation-bridge

install: build
	./build/animation-bridge bridge install

uninstall: build
	./build/animation-bridge bridge uninstall

clean:
	rm -rf build dist
