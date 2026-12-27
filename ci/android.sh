#!/bin/bash
# Cabview on Android, in the emulator (CI's android job): installed and
# started with a photo, as "Open with" opens one, then closed (Escape, as
# the phone's Back is), which is when it says what it showed; what it says (its test hook, CABVIEW_PRINT) and its screen
# (as text, by Cabby's tests/android/look.py) shown in the log, and
# checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabview
APK=cabview.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
# (a busy emulator's "... isn't responding" dialogs, which take the taps: not shown)
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
# (-g: its permissions given, as a person would when it asks to see photos)
adb install -r -g "$APK" || exit 1
sleep 15
START=(-n "$PKG/org.cabby.app.CabbyActivity" -e CABVIEW_PRINT 1)
# (a file to open, as "Open with" gives one: put in Downloads, found in
# Android's list of files, and lent to the app as a content:// address)
adb push "tests/pictures/beach 2.jpg" /sdcard/Download/beach2.jpg
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/beach2.jpg >/dev/null 2>&1
sleep 5
ID=""
for i in $(seq 10); do
	ID=$(adb shell content query --uri content://media/external/file --projection _id --where "_display_name=\'beach2.jpg\'" \
		| sed -n 's/.*_id=\([0-9]*\).*/\1/p' | head -1)
	[ -n "$ID" ] && break
	sleep 2
done
echo "(beach2.jpg in Android's list of files: ${ID:-not found})"
[ -n "$ID" ] && START+=(-a android.intent.action.VIEW -t image/jpeg -d "content://media/external/file/$ID" --grant-read-uri-permission)
for try in 1 2; do
	adb logcat -c
	adb shell am start -W "${START[@]}"
	sleep 2
	pid=$(adb shell pidof "$PKG" | tr -d '\r')
	sleep 13
	adb shell pidof "$PKG" >/dev/null && break
	echo "(not running: started again; it was process ${pid:-none})"
	[ -n "$pid" ] && adb logcat -d --pid="$pid" | grep -v glBind | tail -60
	# (what Cabby said, and any crash: by tag, as the process may be gone)
	adb logcat -d -s cabby:V AndroidRuntime:E DEBUG:V libc:V SDL:V | tail -40
	adb logcat -d -b crash | tail -40
	adb shell am force-stop "$PKG"
done
adb exec-out screencap -p > shots/android.png
echo "--- Cabview on the screen"
python3 "$LOOK" shots/android.png || true
running=0
adb shell pidof "$PKG" >/dev/null && running=1
adb shell input keyevent KEYCODE_ESCAPE
sleep 6
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG| F DEBUG" shots/android-logcat.txt | grep -v "glBind\|uiautomator" | tail -40
fail=0
[ $running = 1 ] && echo "ok: Cabview ran" || { echo "MISSING: Cabview wasn't running"; fail=1; }
for want in "files: 1" "at: 1 beach2.jpg" "shown: [0-9]+x[0-9]+"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
