export PATH := $(CURDIR)/.tools:$(PATH)
PYTHON ?= python3
.PHONY: bootstrap test demo acceptance verify release assemble
bootstrap:
	$(PYTHON) tools/bootstrap.py

test:
	.tools/luau-compile --null src tests
	$(PYTHON) tools/check.py

demo:
	.tools/lune run tools/voyage.luau

acceptance: test
	$(PYTHON) tools/evidence.py capture build

verify:
	$(PYTHON) tools/evidence.py verify build

assemble:
	$(PYTHON) tools/assemble.py "$(CLASSIC)" "$(OUTPUT)"

release: acceptance verify
	$(PYTHON) tools/package.py
