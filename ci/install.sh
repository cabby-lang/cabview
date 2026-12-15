#!/bin/sh
# What Cabview's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# a font, and Mesa's software OpenGL (its window is drawn with no screen).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 \
	ttf-dejavu mesa dbus glib2
