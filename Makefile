SWIFTLINT_CONFIG := .swiftlint.yml
SWIFT_SOURCE_DIR := Flux/code/Flux
XCODE_PROJECT := Flux/code/Flux.xcodeproj
XCODE_SCHEME := Flux

.PHONY: lint format format-check build build-ios build-tvos build-macos build-all test quality quality-all

lint:
	swiftlint lint --strict --config $(SWIFTLINT_CONFIG)

format:
	find $(SWIFT_SOURCE_DIR) -name "*.swift" -print0 | xargs -0 xcrun swift-format format --in-place

format-check:
	xcrun swift-format lint --recursive $(SWIFT_SOURCE_DIR)

build: build-ios

build-ios:
	xcodebuild \
		-project $(XCODE_PROJECT) \
		-scheme $(XCODE_SCHEME) \
		-configuration Debug \
		-destination 'generic/platform=iOS Simulator' \
		CODE_SIGNING_ALLOWED=NO \
		build

build-tvos:
	xcodebuild \
		-project $(XCODE_PROJECT) \
		-scheme $(XCODE_SCHEME) \
		-configuration Debug \
		-destination 'generic/platform=tvOS Simulator' \
		CODE_SIGNING_ALLOWED=NO \
		build

build-macos:
	xcodebuild \
		-project $(XCODE_PROJECT) \
		-scheme $(XCODE_SCHEME) \
		-configuration Debug \
		-destination 'platform=macOS' \
		CODE_SIGNING_ALLOWED=NO \
		build

build-all: build-ios build-tvos build-macos

test:
	xcodebuild \
		-project $(XCODE_PROJECT) \
		-scheme $(XCODE_SCHEME) \
		-configuration Debug \
		-destination 'platform=iOS Simulator,name=iPhone 16' \
		CODE_SIGNING_ALLOWED=NO \
		test

quality: lint format-check build test

quality-all: lint format-check build-all test
