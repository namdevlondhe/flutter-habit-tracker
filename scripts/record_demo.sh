#!/usr/bin/env bash
# Records docs/demo.gif on the Medium Phone emulator (1080 x 2400, API 37).
#
# Before running:
#   - build and install the app:  flutter build apk --release &&
#       adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-release.apk
#   - add the "Today's habits" widget to the top left of the home screen.
#
# The taps use fixed coordinates for that screen size. The app's data is
# cleared and the sample history loaded, so the run is the same every time.
set -euo pipefail

SERIAL=${SERIAL:-emulator-5554}
ADB=(adb -s "$SERIAL")
PKG=dev.namdev.habits
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

tap() { "${ADB[@]}" shell input tap "$1" "$2"; sleep "${3:-0.8}"; }
swipe_up() { "${ADB[@]}" shell input swipe 540 1800 540 900 450; sleep "${1:-1.2}"; }

echo "Resetting the app"
"${ADB[@]}" shell pm clear "$PKG" >/dev/null
"${ADB[@]}" shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
"${ADB[@]}" shell appops set "$PKG" SCHEDULE_EXACT_ALARM allow
"${ADB[@]}" shell input keyevent HOME
"${ADB[@]}" shell am start -n "$PKG/.MainActivity" >/dev/null
sleep 4
tap 540 1520 3 # Try with sample data

echo "Recording"
"${ADB[@]}" shell screenrecord --bit-rate 8000000 --time-limit 120 /sdcard/habits-demo.mp4 &
sleep 1.5

# Today: count water, log minutes, tick a habit.
for _ in 1 2 3 4; do tap 943 814 0.45; done
sleep 0.5
tap 943 1255 1.1; tap 713 1833 0.7; tap 540 2232 1.2 # Read: +30 min
tap 943 1475 1.1; tap 713 1833 0.7; tap 540 2232 1.2 # Move: +30 min
tap 943 1696 1.5                                     # In bed by 11

# A habit's history.
tap 400 1034 2.2 # Meditate
swipe_up 1.8
"${ADB[@]}" shell input keyevent BACK
sleep 1

# Insights over 90 days.
tap 405 2230 1.8
tap 811 273 1.8
swipe_up 1.8

# The interval timer.
tap 675 2230 1.5
tap 285 861 1.5
tap 540 1680 12 # Start: warm-up, then work
tap 207 2127 1.2 # Stop
tap 522 1321 1   # Discard
tap 135 2230 1.2 # Back to Today: 4 of 5 done

# The home-screen widget finishes the day; the app celebrates.
"${ADB[@]}" shell input keyevent HOME
sleep 2.2
tap 400 560 2    # Drink water: 8 / 8
tap 143 450 4.5  # Open the app

"${ADB[@]}" shell pkill -INT screenrecord || true
sleep 2
"${ADB[@]}" pull /sdcard/habits-demo.mp4 "$TMP/demo.mp4" >/dev/null
"${ADB[@]}" shell rm /sdcard/habits-demo.mp4

echo "Converting"
mkdir -p "$ROOT/docs"
ffmpeg -loglevel error -y -i "$TMP/demo.mp4" \
  -vf "setpts=0.85*PTS,fps=10,scale=360:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
  "$ROOT/docs/demo.gif"
ls -la "$ROOT/docs/demo.gif"
