# router-console task runner. One entry point for the commands in README.md and
# CONTRIBUTING.md. Run `make help` for the list.
#
# VM targets assume the shared dev VM from docs/dev-vm-recipe.md; see AGENTS.md
# rule 8 before touching anything labelled vm-boot.

BUILD_DIR ?= build
BUILD_TYPE ?= Release
JOBS ?= $(shell nproc 2>/dev/null || echo 4)
CMAKE ?= cmake
CTEST ?= ctest
CLANG_FORMAT ?= clang-format
CLANG_TIDY ?= clang-tidy

.DEFAULT_GOAL := help
.PHONY: help configure build rebuild test test-all vm test-vm-vboot format tidy \
        check clean distclean vm-up vm-down changelog

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

configure: ## Configure the build tree ($(BUILD_DIR), $(BUILD_TYPE))
	$(CMAKE) -S . -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) \
		-DCMAKE_EXPORT_COMPILE_COMMANDS=ON

build: configure ## Build the client
	$(CMAKE) --build $(BUILD_DIR) -j $(JOBS)

rebuild: ## Clean then build
	$(CMAKE) --build $(BUILD_DIR) --target clean
	$(CMAKE) --build $(BUILD_DIR) -j $(JOBS)

test: build ## Run the non-VM test suite (the safe default)
	$(CTEST) --test-dir $(BUILD_DIR) -LE vm-boot --output-on-failure

test-all: build ## Run every test incl. vm-boot (reboots the dev VM; owns it)
	$(CTEST) --test-dir $(BUILD_DIR) --output-on-failure

vm: ## Boot the dev VM (scripts/dev-vm.sh)
	scripts/dev-vm.sh

test-vm-vboot: build ## Run only the vm-boot label, in isolation (takes the VM)
	$(CTEST) --test-dir $(BUILD_DIR) -L vm-boot --output-on-failure

format: ## Format explicit FILES="a.cpp b.cpp" with .clang-format
	@test -n "$(FILES)" || { echo 'usage: make format FILES="src/foo.cpp"'; exit 1; }
	$(CLANG_FORMAT) -i -style=file $(FILES) && echo "formatted: $(FILES)"

tidy: ## Run clang-tidy over src/ (needs a configured $(BUILD_DIR))
	@test -f $(BUILD_DIR)/compile_commands.json || \
		{ echo "run 'make configure' first (needs compile_commands.json)"; exit 1; }
	$(CLANG_TIDY) -p $(BUILD_DIR) $$(git ls-files 'src/*.cpp')

check: ## Warnings-as-errors build + non-VM tests (the CI gate)
	$(CMAKE) -S . -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) -DRC_WERROR=ON
	$(CMAKE) --build $(BUILD_DIR) -j $(JOBS)
	$(CTEST) --test-dir $(BUILD_DIR) -LE vm-boot --output-on-failure

changelog: ## Regenerate CHANGELOG.md from history (needs git-cliff)
	git-cliff --config cliff.toml --output CHANGELOG.md

clean: ## Remove build artifacts
	$(CMAKE) --build $(BUILD_DIR) --target clean 2>/dev/null || true

distclean: ## Remove the build directory entirely
	rm -rf $(BUILD_DIR)

vm-up vm-down:
	@echo "VM lifecycle lives in scripts/dev-vm.sh; see docs/dev-vm-recipe.md"
