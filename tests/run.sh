#!/bin/sh
# Cabview's tests, with no screen: its window, run by a script (keys,
# clicks, the wheel), on the pictures in tests/pictures: a photo the camera
# turned (its EXIF: the camera, the exposure, when it was taken), a PNG
# bigger than the window, a BMP smaller, and a file that's named as a
# picture but isn't. What it ends up showing is printed (CABVIEW_PRINT).
#
#   tests/run.sh ./cabview [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"

VIEW=${1:-./cabview}
case $VIEW in /*) ;; *) VIEW=$PWD/$VIEW ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
PICS=$HERE/pictures
export LANG=C.UTF-8 CABVIEW_PRINT=1
unset CABPATCH_SOCKET
fail() { echo "FAIL: $*"; echo "--- it said"; echo "$Out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
run() {
	Out=$(CABBY_GUI_SCRIPT="pause 400; wait 300; $2 pause 300; wait 10; close" "$VIEW" "$1" 2>&1) || fail "it ran: $Out"
	case $Out in *panic*) fail "it stopped" ;; esac
}
has() { printf '%s\n' "$Out" | grep -qF -- "$1" || fail "$2"; }

# a photo: the others in its folder with it, turned as the camera said, its details
run "$PICS/beach 2.jpg" "$(shot rest) point 1 600 400; wait 50; $(shot moved) key i; wait 50; $(shot details)"
has "files: 4" "the pictures in its folder: four"
has "at: 1 beach 2.jpg" "beach 2 first (before beach 10, as people sort them)"
has "shown: 240x320" "turned the right way up, as the camera said (stored 320 x 240)"
has "read: 240x320" "read by a worker, the right way up"
has "camera: Google Pixel 8" "the camera"
has "exposure: f/1.8 · 1/120 s · ISO 200" "the exposure"
has "taken: Sat 7 Nov 2026, 7:42 pm" "when it was taken"
has "details: true" "I: the details"
ok "a photo: its folder's others, turned as the camera said, and its details (I)"

# the keys: the next, its own size, turned, fitted again; the end, the start
run "$PICS/beach 2.jpg" "key right; key 1; wait 50; $(shot own-size)"
has "at: 2 beach 10.png" "Right: the next"
has "zoom: 100%" "1: its own size"
run "$PICS/beach 10.png" "key r;"
has "turn: 90" "R: turned right"
has "shown: 1200x1600" "turned, tall"
run "$PICS/beach 2.jpg" "key right; key right; wait 50; $(shot not-a-picture)"
has "at: 3 notes.jpg" "the file named as a picture"
has "shown: none" "one that isn't a picture: nothing shown (and no panic)"
run "$PICS/beach 2.jpg" "key end;"
has "at: 4 small.bmp" "End: the last"
run "$PICS/beach 2.jpg" "key left;"
has "at: 4 small.bmp" "Left from the first: round to the last"
ok "the keys: Right, Left (round the ends), End, 1 (its own size), R (turned)"

# fingers: a swipe to the left, the next; two pinched apart, zoomed
# in, and a finger then moves it about
run "$PICS/beach 2.jpg" "pan 1 -50 0; pan 1 -50 2; pan 1 -40 0;"
has "at: 2 beach 10.png" "a swipe to the left: the next"
run "$PICS/beach 10.png" "pinch 1 600 400 2.0; pinch 1 600 400 1.5; pan 1 100 50; wait 50; $(shot pinched)"
case $Out in *"zoom: fit"*) fail "a pinch zoomed in" ;; esac
ok "fingers: a swipe to the next, a pinch zooms"

# zoomed with the wheel, then 0; the arrows move it about, zoomed
run "$PICS/beach 10.png" "wheel 1 600 400 3; wait 50; $(shot wheel)"
case $Out in *"zoom: fit"*) fail "the wheel zoomed in" ;; esac
run "$PICS/beach 10.png" "wheel 1 600 400 3; key 0;"
has "zoom: fit" "0: fitted again"
run "$PICS/beach 10.png" "key 1; key right; key right;"
has "at: 2 beach 10.png" "zoomed: Right moves about it, not to the next"
ok "zoomed with the wheel, 0 fits it again, and the arrows move about it zoomed"

# the tools with the keys (Tab: the way back, on, then the tools; Enter
# presses one), and with the mouse: the next one's button
run "$PICS/beach 2.jpg" "key tab; key tab; wait 50; $(shot tab) key enter; wait 50;"
has "at: 2 beach 10.png" "Tab, Tab (the next one's button), Enter"
run "$PICS/beach 2.jpg" "point 1 600 400; wait 50; press 1 1160 400; wait 50;"
has "at: 2 beach 10.png" "the next one's button clicked"
ok "Tab moves through the tools, Enter presses one; and a click"

# a folder; and a slideshow
run "$PICS" "key s; wait 4200;"
has "at: 2 beach 10.png" "a folder, from its first; S: the slideshow on to the next after 4 seconds"
has "slides: true" "the slideshow on"
ok "a folder, and a slideshow"

# a big photo: read the size of the screen, and its whole size once it's
# shown at it (1: its own size)
BIG=$(mktemp -d)
trap 'rm -rf "$BIG"' EXIT
cat >"$BIG/make.cby" <<'MAKE'
use images
int main {
	images.picture P = images.new 4800, 3200
	P.fill_with "#c85a5a"
	P.set_color "#f9e27a"
	P.fill_rectangle 1200, 800, 2400, 1600
	P.save "big.jpg"
	return 0
}
MAKE
(cd "$BIG" && cabby make.cby) || fail "a big photo made, to test with"
run "$BIG/big.jpg" ""
has "shown: 4800x3200" "the big photo's own size known"
has "read: 2400x1600" "the big photo read the size of the screen (a half), not whole"
run "$BIG/big.jpg" "key 1; pause 1500;"
has "zoom: 100%" "its own size"
has "read: 4800x3200" "zoomed to its own size: read whole"
ok "a big photo: read the size of the screen, and whole once it's zoomed into"

# on a phone: read the size of its screen (390 by 844 here), not a
# computer's 1920 by 1200, so it shows at once
Out=$(CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="pause 400; wait 300; pause 300; wait 10; close" "$VIEW" "$BIG/big.jpg" 2>&1) || fail "it ran on a phone: $Out"
has "read: 600x400" "on a phone, read as big as its screen (an eighth), not a computer's"
ok "on a phone: read the size of its screen"

# handed over by another app on a phone: the one opened first, those
# beside it copied in after it, and found as they come
FILL=$BIG/cache/opened/o-1
mkdir -p "$FILL"
cp "$PICS/beach 2.jpg" "$FILL/"
(sleep 1; cp "$PICS/beach 10.png" "$PICS/small.bmp" "$FILL/") &
run "$FILL/beach 2.jpg" "pause 1500; wait 800;"
wait
has "files: 3" "those beside it, copied in after it opened, found"
has "at: 1 beach 2.jpg" "still the one opened"
ok "pictures handed over: those beside the first found as they're copied in"

# a network drive's folder, on demand (as CabRider fetches them): its
# photos named in .coming, only the one opened here; it lists them all, says
# which it wants (.wanted: the one shown and those round it), and shows one
# once it's come (a fetcher here: those wanted copied in, others taken away)
NET=$BIG/net-folder
SRC=$BIG/net-source
mkdir -p "$NET" "$SRC"
cp "$PICS/beach 2.jpg" "$PICS/beach 10.png" "$PICS/small.bmp" "$SRC/"
cp "$PICS/beach 2.jpg" "$NET/"
printf 'beach 2.jpg\nbeach 10.png\nsmall.bmp\n' >"$NET/.coming"
(for i in $(seq 1 40); do
	if [ -f "$NET/.wanted" ]; then
		while read -r N; do [ -f "$NET/$N" ] || cp "$SRC/$N" "$NET/$N"; done <"$NET/.wanted"
		for F in "$NET"/*; do grep -qxF "$(basename "$F")" "$NET/.wanted" || rm -f "$F"; done
	fi
	sleep 0.1
done) &
run "$NET/beach 2.jpg" "pause 1200; wait 600; key right; wait 50; pause 1200; wait 600;"
wait
has "files: 3" "on demand: all three listed, from its .coming"
has "at: 2 beach 10.png" "on demand: the next, come and shown"
has "wanted beach 10.png, small.bmp, beach 2.jpg" "on demand: the one shown wanted first, then those round it"
has "shown: 1600x1200" "on demand: the next shown, once it's come"
ok "a network drive's folder on demand: all listed, those wanted said, each shown as it comes"

# a swipe: a finger drawn left, the next; and a quick second one counts
# too (the first's fling doesn't swallow it)
run "$PICS/beach 2.jpg" "swipe 600 400 -300 0; wait 150; swipe 600 400 -300 0; wait 300;"
has "at: 3 " "two quick swipes left: two on"
ok "swipes: a finger drawn left, the next; a quick second one too"

# the name and the tools: shown when the mouse moves, gone when it's still
run "$PICS/small.bmp" "point 1 600 400; wait 1000;"
has "controls: true" "the tools and the name shown, the mouse just moved"
run "$PICS/small.bmp" "point 1 600 400; wait 3000;"
has "controls: false" "the tools and the name gone, the mouse still for 2.5 seconds"
ok "the name and the tools only when the mouse moves"
echo "all passed"
