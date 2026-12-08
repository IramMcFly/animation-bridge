.PHONY: build test install uninstall clean

build:
	mkdir -p build
	swiftc -O -parse-as-library Sources/Installer.swift Sources/main.swift -o build/animation-bridge

test: build
	bash Tests/run_tests.sh ./build/animation-bridge

install: build
	./build/animation-bridge bridge install

uninstall: build
	./build/animation-bridge bridge uninstall

clean:
	rm -rf build
