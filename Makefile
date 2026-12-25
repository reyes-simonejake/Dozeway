SIMULATOR ?= iPhone 17
XCODEBUILD = xcodebuild -project Dozeway.xcodeproj -scheme Dozeway \
	-destination 'platform=iOS Simulator,name=$(SIMULATOR)' -derivedDataPath DerivedData

.PHONY: project open build test lint

project:
	xcodegen generate

open: project
	open Dozeway.xcodeproj

build: project
	$(XCODEBUILD) build

test: project
	$(XCODEBUILD) test

lint:
	swiftlint lint --strict Dozeway DozewayTests
