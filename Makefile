CC       := gcc
CFLAGS   := -std=c99 -Wall -Wextra -pedantic -O2
XXD      := xxd -i
LDFLAGS  := -lraylib -lm

RAW_SPRITES := $(wildcard assets/raw/*.png)
GEN_HEADERS := $(patsubst assets/raw/%.png,assets/gen/%.h,$(RAW_SPRITES))

.PHONY: all assets doc-check build clean

all: doc-check assets build

assets: $(GEN_HEADERS)

assets/gen/%.h: assets/raw/%.png
	@mkdir -p assets/gen
	$(XXD) $< > $@

doc-check:
	@test -f FLOW/KATANA_ALIEN_PLANET.md || { echo "[FAIL] Missing FLOW/KATANA_ALIEN_PLANET.md" >&2; exit 1; }
	@test -f LEGAL/SPEC_LOG.md || { echo "[FAIL] Missing LEGAL/SPEC_LOG.md" >&2; exit 1; }
	@echo "[OK] FLOW and LEGAL docs verified."

build: build/ronin_katana

build/ronin_katana: src/main.c $(GEN_HEADERS)
	@mkdir -p build
	$(CC) $(CFLAGS) src/main.c $(LDFLAGS) -o $@

clean:
	rm -rf build assets/gen

.PHONY: copilot-patch
copilot-patch: doc-check
	@git status --short
	@git diff --stat
