.PHONY: setup generate test clean build lint

# Install dependencies and generate project
setup:
	@echo "Installing XcodeGen..."
	@which xcodegen > /dev/null 2>&1 || brew install xcodegen
	@echo "Generating Xcode project..."
	@xcodegen generate
	@echo "Setup complete. Open CodeSnap.xcodeproj"

# Generate Xcode project from project.yml
generate:
	@xcodegen generate
	@echo "Project generated successfully."

# Run unit tests
test:
	@xcodebuild test \
		-project CodeSnap.xcodeproj \
		-scheme CodeSnap \
		-destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' \
		-resultBundlePath TestResults \
		| xcpretty || true

# Clean build artifacts
clean:
	@xcodebuild clean -project CodeSnap.xcodeproj -scheme CodeSnap || true
	@rm -rf build/ DerivedData/ TestResults/
	@echo "Cleaned build artifacts."

# Build the project
build:
	@xcodebuild build \
		-project CodeSnap.xcodeproj \
		-scheme CodeSnap \
		-destination 'platform=iOS Simulator,name=iPhone 17 Pro,OS=latest' \
		| xcpretty

# Open project in Xcode
open:
	@open CodeSnap.xcodeproj
