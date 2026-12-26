#!/usr/bin/env bash
# GHA emulator judge spike: negative control -> install -> launch -> shot -> tap -> shot -> logcat
set -u
PKG="com.zgrzgr.zhenchaxiang"
OUT="emu-out"; mkdir -p "$OUT"
T0=$(date +%s)
ts() { echo "[t+$(( $(date +%s) - T0 ))s] $*"; }

ts "boot done, devices:"; adb devices
adb shell getprop ro.build.version.release; adb shell getprop ro.product.cpu.abi

# Negative control: screenshot BEFORE installing the game (desktop expected)
adb exec-out screencap -p > "$OUT/shot0-negative.png" || true
ts "negative shot taken"

APK=$(find . -name '*.apk' | head -1)
echo "APK=$APK size=$(stat -c%s "$APK")"
ts "install start"
adb install -r "$APK" | tee "$OUT/install.log"
ts "install done rc=${PIPESTATUS[0]}"

adb logcat -c || true
ts "launch"
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 | tee "$OUT/launch.log"
sleep 45
PID=$(adb shell pidof "$PKG" || true); echo "pid=$PID" | tee "$OUT/pid.txt"
adb exec-out screencap -p > "$OUT/shot1-title.png" || true
ts "shot1 taken"

# Tap roughly center-lower (Title menu area in landscape; coords in device px)
SIZE=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | head -1); echo "wm size=$SIZE"
W=${SIZE%x*}; H=${SIZE#*x}
adb shell input tap $((W/2)) $((H*3/5)) || true
ts "tap sent at $((W/2)),$((H*3/5))"
sleep 20
PID2=$(adb shell pidof "$PKG" || true); echo "pid_after_tap=$PID2" | tee -a "$OUT/pid.txt"
adb exec-out screencap -p > "$OUT/shot2-after-tap.png" || true
ts "shot2 taken"

adb logcat -d > "$OUT/logcat.txt" || true
grep -iE "zhen|unity|FLESH|click|tap|AndroidRuntime|FATAL" "$OUT/logcat.txt" | tail -50 > "$OUT/logcat-key.txt" || true
python3 .github/scripts/pixel-stats.py "$OUT"/shot*.png | tee "$OUT/pixel-stats.txt"
ts "judge script done"
ls -la "$OUT"
