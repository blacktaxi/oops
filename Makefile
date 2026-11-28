# Newest release rockspec (version-sorted, so 0.2.1-1 beats 0.2-1 and 0.10 beats 0.9).
# The scm rockspec is only for installing dev dependencies, so it's excluded.
# Override with `make <target> ROCKSPEC=...`.
ROCKSPEC ?= $(shell ls oops-*.rockspec | grep -v -- '-scm-' | sort -V | tail -n 1)
# Release version from the rockspec name: oops-0.2.1-1.rockspec -> 0.2.1
VERSION ?= $(shell echo '$(ROCKSPEC)' | sed -E 's/^oops-(.+)-[0-9]+\.rockspec$$/\1/')
SRC := src
TESTS := tests
LOVE_EXAMPLES := examples/love2d
COVERAGE_THRESHOLD := 100

.PHONY: all
all: lint test check-coverage check-examples

.PHONY: deps
deps:
	@echo "📦 Installing development dependencies..."
	luarocks install --only-deps oops-scm-1.rockspec

.PHONY: test
test:
	@echo "🔍 Running tests with coverage..."
	@LUA_PATH="./src/?.lua;;" busted --coverage $(TESTS)

.PHONY: check-coverage
check-coverage:
	@echo "📊 Checking coverage threshold..."
	@if [ ! -f luacov.stats.out ]; then \
		echo "❌ No coverage data found. Run 'make test' first."; \
		exit 1; \
	fi
	@luacov > /dev/null
	@lua scripts/check_coverage.lua $(COVERAGE_THRESHOLD)

.PHONY: build-test
build-test:
	@echo "🏗️ Building and installing the local library..."
	luarocks make $(ROCKSPEC)
	@echo "🧪 Running tests with coverage on the installed library..."
	busted --coverage $(TESTS)
	@echo "📊 Checking coverage threshold..."
	@luacov > /dev/null
	@lua scripts/check_coverage.lua $(COVERAGE_THRESHOLD)

.PHONY: check-examples
check-examples: check-love-examples
	@echo "📦 Running example scripts..."
	@set -e; \
	for file in examples/*.lua; do \
	  echo "▶️  Running $$file..."; \
	  LUA_PATH="./src/?.lua;;" lua $$file > /dev/null; \
	done
	@echo "✅ All examples ran successfully."

# The LÖVE examples need a graphical runtime and a window, so they cannot be
# executed here. Syntax-check them instead, so they at least don't silently rot.
# Uses loadfile (compile without running) rather than `luac -p`, because
# LuaJIT doesn't ship a luac binary.
.PHONY: check-love-examples
check-love-examples:
	@echo "🎮 Syntax-checking LÖVE examples..."
	@set -e; \
	for file in $$(find $(LOVE_EXAMPLES) -name '*.lua'); do \
	  echo "▶️  Checking $$file..."; \
	  lua -e "assert(loadfile('$$file'))"; \
	done
	@echo "✅ All LÖVE examples are syntactically valid."

.PHONY: format
format:
	@echo "🎨 Formatting with stylua..."
	stylua $(SRC) $(TESTS)

.PHONY: lint
lint:
	@echo "Checking rockspecs..."
	luarocks lint $(ROCKSPEC)
	luarocks lint oops-scm-1.rockspec
	@echo "🧼 Linting with luacheck..."
	luacheck $(SRC) $(TESTS)

.PHONY: perf
perf:
	@echo "🚀 Running performance test..."
	@cd perftest && LUA_PATH="../src/?.lua;;" lua all.lua

# Fail before running any checks if the API key is missing. An empty
# --api-key would also overwrite the key saved in ~/.luarocks/upload_config.lua.
ifneq ($(filter publish,$(MAKECMDGOALS)),)
ifeq ($(strip $(LUAROCKS_API_KEY)),)
$(error LUAROCKS_API_KEY is required for publish, e.g. `make publish LUAROCKS_API_KEY=...`)
endif
endif

.PHONY: check-changelog
check-changelog:
	@lua scripts/release_notes.lua $(VERSION) > /dev/null
	@echo "📝 CHANGELOG.md has a section for $(VERSION)."

# Print the CHANGELOG.md section for VERSION, e.g. for a GitHub release:
#   gh release create v$(VERSION) --notes "$$(make -s release-notes)"
.PHONY: release-notes
release-notes:
	@lua scripts/release_notes.lua $(VERSION)

.PHONY: publish
publish: check-changelog lint test check-examples build-test
	@echo "📦 Validating and uploading $(ROCKSPEC)..."
	@luarocks lint $(ROCKSPEC)
	@luarocks upload $(ROCKSPEC) --api-key=$(LUAROCKS_API_KEY)

.PHONY: clean
clean:
	@echo "🧹 Cleaning up..."
	find . -name "*.luac" -delete
	rm -f luacov.*.out
