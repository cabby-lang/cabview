# Cabview

A photo viewer written in [Cabby](https://github.com/cabby-lang/cabby), in
the look of [cabbar](https://github.com/cabby-lang/cabbar). By Thomas Paul
Whalan.

The picture fills the window. Nothing else is shown until the mouse moves:

- **Top left:** the picture's name, with where it is in its folder, its
  size in pixels and in the file (`beach 10.png · 2 of 4 · 1600 × 1200 ·
  11 KB`).
- **At the sides:** before and next.
- **Along the bottom:** zoom out, Fit (or the zoom, as a percentage), zoom
  in, turn left and right, copy, slideshow, details, full screen, and
  close.

They go again when the mouse has been still for 2.5 seconds. In full screen,
the name shows for a moment each time the picture changes.

**Details** (I) opens a card on the right with the name, the folder, the
size, the file's type and when it changed. Photos also show when they were
taken, the camera, and the exposure (from their EXIF). Two buttons copy the
path and show the folder in CabRider.

The other pictures in its folder come with it, in the order people sort
them (`beach 2` before `beach 10`). Photos are turned the right way up, as
the camera said.

It's quick: holding Right goes through a folder of big photos like a film.
Pictures are read by three workers on threads of their own, so the window
never waits for one. Each is read the size of the screen, and the graphics
card scales it; a picture's whole size is read only when you zoom into it.
The next eight the way you're going, and three the way you came, are read
ahead. JPEGs are read by libjpeg-turbo when it's installed (most Linux
systems have it: `libturbojpeg0` on Debian, `libjpeg-turbo` on Arch), at a
half or a quarter of their size as they're read; without it they're read
whole, more slowly.

## Keys

Everything can be done from the keyboard.

| Key | Does |
|---|---|
| Right, Left | the next picture, the one before (round the ends) |
| Space, Backspace, Page Down, Page Up | the same |
| Home, End | the first, the last |
| + or =, - | zoom in, out |
| 0 | fit it to the window |
| 1 | its own size (100%) |
| the arrows, zoomed | move about it |
| r, R or l | turn it right, left |
| Ctrl+C | copy it (with `wl-copy`; else its path) |
| s | the slideshow, on and off (a picture each 4 seconds) |
| i | the details |
| f or F11 | full screen |
| Ctrl+O | open a picture |
| Tab, Shift+Tab | go through the buttons along the bottom (they show, and stay) |
| Enter or Space | press the button Tab is on |
| Escape | steps back out: off the buttons, the details, the slideshow, full screen, then closes |
| q, Ctrl+W | close |

With the mouse: the wheel zooms, dragging moves about a zoomed picture, and
a double click goes between fit and 100%.

**Its settings** are kept in `~/.config/cabview/settings` and shown on
Cabsettings' Programs page too (`make install` puts its description in
`share/cabby/settings`): how long each picture shows in a slideshow (1 to
30 seconds), and what's behind a picture (the look's background, black,
grey or white). Read as it starts.

## Its look

It's drawn with the desktop's look (Cabby's, `~/.config/cabby/look`, which
Cabpatch writes): in Cabpatch's Cabby style, cards apart and round, the
desktop showing between them; in its minimal style, one window, square and
plain, though what floats over the picture (its name, the tools, the
details) keeps round corners, and nothing lights up for the keys (Cabpatch's
tile does that). A change to the look (in Cabsettings, or `cabpatch.look` in
config.cby) shows within a couple of seconds.

## Installing

Cabby 1.99.0 or newer needs to be installed first. Then:

```
make
sudo make install
make default
```

- `sudo make install` puts `cabview` in `/usr/local/bin`, and
  `cabview.desktop` in `/usr/local/share/applications`, so file browsers
  offer it under "Open with".
- `make default` makes it what opens pictures, for you (with `xdg-mime`).

`cabview PICTURE` shows that picture, `cabview FOLDER` the first in it.

### In Cabpatch

The name and the buttons are drawn by Cabview itself, so it doesn't need a
title bar. In your Cabpatch config:

```
cabpatch.rule "cabview", "borderless"
```

F (or F11) asks Cabpatch for full screen when Cabview runs in it.

### On Android

`make apk` makes `cabview.apk`: Cabview on a phone. It's offered in
"Open with" for pictures (from Files, Photos, a mail), opens the one it's
given and goes through the others beside it; the phone's Back closes it.
The first time, it asks to see the phone's photos: then a picture opened
from CabRider is shown in its own folder, and a swipe goes to the next one
there. (A picture another app hands over only as a copy is shown alone:
Cabby 1.120.0 keeps each opening's copy apart, so a swipe no longer shows
pictures opened before, from other folders.)
Two fingers pinch to zoom; one moves a zoomed photo about, or swipes to
the next (left) or the one before (right). A touch screen on a computer
does the same.
It needs Cabby 1.125.1 or newer (a network drive's photos from CabRider, as they come).
`android/README.md`). CI builds it and opens a photo with it in Android's
emulator.

## Tests

`make test` runs its window with no screen, by a script: keys, clicks and
the wheel, on the pictures in `tests/pictures`. Those are a photo the camera
turned (with its EXIF), a PNG bigger than the window, a BMP smaller, and a
file that's named as a picture but isn't.

## License

MIT, as `LICENSE` says.
