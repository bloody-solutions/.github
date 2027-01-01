# Run from the parent of three disposable checkouts named engine, shared and project.
SHELL := /bin/bash
export BLOOD_CPU := generic
PRESET := $(PROJECT).press
THEME := shared/press
PRESS := engine/build/bloody-press
.PHONY: site prepare check

site: check
	$(PRESS) build project
	test -s project/_site/index.html
	test -s project/_site/theme.css
	chmod -R u+rwX,go+rX project/_site

check: prepare
	$(MAKE) -C engine -j3 check

prepare:
	cp $(THEME)/*.blood engine/
	@if [[ ! -e project/bloody.press && ! -L project/bloody.press ]]; then \
		if [[ -f "$(THEME)/$(PRESET)" ]]; then \
			cp "$(THEME)/$(PRESET)" project/bloody.press; \
		else \
			cp "engine/presets/$(PRESET)" project/bloody.press; \
		fi; \
	fi
