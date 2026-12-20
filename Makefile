PROJECT := SampleAppiOS.xcodeproj
SCHEME := SampleAppiOS
DESTINATION ?= platform=iOS Simulator,name=iPhone 17
FORMAT_PATHS := App SampleAppiOSTests SampleAppiOSUITests
ifneq ($(wildcard Packages),)
FORMAT_PATHS += Packages
endif

.PHONY: build test lint format

build:
	set -o pipefail; xcodebuild -project $(PROJECT) -scheme $(SCHEME) \
		-destination '$(DESTINATION)' build | xcbeautify

test:
	set -o pipefail; xcodebuild -project $(PROJECT) -scheme $(SCHEME) \
		-destination '$(DESTINATION)' test | xcbeautify
	set -o pipefail; cd Packages/SampleAppiOSModules && \
		xcodebuild -scheme SampleAppiOSModules-Package \
		-destination '$(DESTINATION)' test | xcbeautify

lint:
	swiftlint lint --strict
	swift format lint --recursive $(FORMAT_PATHS)

format:
	swift format --in-place --recursive $(FORMAT_PATHS)
