#!/bin/bash
# Memasang APK rilis di emulator, membukanya, mengetuk beberapa tab, lalu memastikan tidak macet.
set -e
P=id.sinergigarut.sinergi_garut; O=build/emulator; mkdir -p $O
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb logcat -c
foto() { adb exec-out screencap -p > "$O/$1.png"; }
buka() { adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null; sleep 12; }
S=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); L=${S%x*}; T=${S#*x}; Y=$((T * 945 / 1000))
buka; foto 1_beranda
adb shell input tap $((L * 3 / 8)) $Y; sleep 3; foto 2_jelajah
adb shell input tap $((L / 2)) $((T * 45 / 100)); sleep 3; foto 3_detail
adb shell input keyevent BACK; sleep 2
adb shell input tap $((L * 7 / 8)) $Y; sleep 3; foto 4_akun
adb shell am force-stop $P; buka; foto 5_dibuka_lagi
adb shell pidof $P
if adb logcat -d | grep -E "FATAL EXCEPTION|E flutter"; then echo "Ada galat"; exit 1; fi
echo "Aplikasi berjalan tanpa galat"
