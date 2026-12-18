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
#
# Needs Cabby 1.99.0 or newer (its settings: the settings library; a slideshow keeps the screen on; and libjpeg-turbo, for quick JPEGs).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)
TYPES   := $(shell sed -n 's/^MimeType=//p' cabview.desktop | tr ';' ' ')

all: cabview

cabview: $(SOURCES)
	$(CABBY) -c src/cabview.cby -o $@

check:
	$(CABBY) --check src/cabview.cby
	$(CABBY) --style src/cabview.cby

test: cabview
	tests/run.sh ./cabview

install: cabview
	install -Dm755 cabview $(DESTDIR)$(PREFIX)/bin/cabview
	install -Dm644 cabview.desktop $(DESTDIR)$(PREFIX)/share/applications/cabview.desktop
	install -Dm644 data/cabview.settings $(DESTDIR)$(PREFIX)/share/cabby/settings/cabview.settings
	-update-desktop-database -q $(DESTDIR)$(PREFIX)/share/applications 2>/dev/null

default:
	xdg-mime default cabview.desktop $(TYPES)

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabview $(DESTDIR)$(PREFIX)/share/applications/cabview.desktop
	rm -f $(DESTDIR)$(PREFIX)/share/cabby/settings/cabview.settings

clean:
	rm -f cabview

.PHONY: all check test install default uninstall clean
