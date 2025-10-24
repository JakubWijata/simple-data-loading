help:
	@echo "Available make commands:"
	@echo "make build-runner   # Run code generation (build_runner)"

build-runner:
	flutter pub run build_runner build --delete-conflicting-outputs

.DEFAULT_GOAL := help
