# Cabview: a photo viewer, in Cabby, in cabbar's look.
#
#   make             cabview, compiled
#   make check       type- and ownership-check it, and its style
#   make test        its window run by a script, with no screen, on the
#                    pictures in tests/pictures
#   sudo make install     into $(PREFIX)/bin, with its .desktop file (so
#                    "Open with" offers it)
#   make default     Cabview made what opens pictures, for you (xdg-mime)
#   sudo make uninstall   takes it out again
#   make apk         cabview.apk, an Android app (offered in "Open with" for
#                    pictures; Cabby's android/README.md says what that needs)
#
# Needs Cabby 1.123.1 or newer (a picture handed over opened at once).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)
TYPES   := $(shell sed -n 's/^MimeType=//p' cabview.desktop | tr ';' ' ')

all: cabview

cabview: $(SOURCES)
	$(CABBY) -c src/cabview.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabview.cby --android --app-name Cabview --app-id org.cabby.cabview --app-opens "image/*" -o cabview.apk

check:
	$(CABBY) --check src/cabview.cby
	$(CABBY) --style src/cabview.cby

test: cabview
	tests/run.sh ./cabview

# Cabview as a Mac app (Cabview.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
Cabview.app: cabview data/cabview.svg
	$(CABBY_MAC_APP) Cabview ./cabview data/cabview.svg --files "To open and save your files there."

install: cabview
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/bin/cabview)
	install -m755 cabview $(DESTDIR)$(PREFIX)/bin/cabview
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/applications/cabview.desktop)
	install -m644 cabview.desktop $(DESTDIR)$(PREFIX)/share/applications/cabview.desktop
	mkdir -p $(dir $(DESTDIR)$(PREFIX)/share/cabby/settings/cabview.settings)
	install -m644 data/cabview.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabview.settings
	-update-desktop-database -q $(DESTDIR)$(PREFIX)/share/applications 2>/dev/null
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: Cabview.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) Cabview.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/Cabview.app && \
		cp -R Cabview.app $(DESTDIR)$(APPLICATIONS)/Cabview.app && \
		echo "Cabview is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No Cabview.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

default:
	xdg-mime default cabview.desktop $(TYPES)

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/Cabview.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabview $(DESTDIR)$(PREFIX)/share/applications/cabview.desktop
	rm -f $(DESTDIR)$(PREFIX)/share/cabby/settings/cabview.settings

clean:
	rm -f cabview
	rm -rf Cabview.app

.PHONY: all apk check test install default uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabview apk: $(CABBY_BUILT)
