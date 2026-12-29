#!/bin/bash
# TV 0.9.18 check on an Android 9 emulator with 1 GB RAM (256 MB app heap), run by tv-check.yml.
# Without an approved account the app stops at the sign-in / access screen, so this checks start-up, memory,
# the remote keys there, Home button and return, and 10 cold starts. No crash and the app alive at every step.
set -u
PKG=com.example.streamnest.tv
APK=$(ls StreamNest/app/build/outputs/apk/tv/debug/*.apk | head -1)
R=report.txt; : > $R
say() { echo "$*" | tee -a $R; }
alive() { adb shell pidof $PKG | tr -d '\r'; }
crashes() { adb logcat -d -b crash 2>/dev/null | grep -c "Process: $PKG" ; }
say "device: $(adb shell getprop ro.build.version.release | tr -d '\r') · API $(adb shell getprop ro.build.version.sdk | tr -d '\r') · $(adb shell cat /proc/meminfo | head -1 | tr -s ' ')"
say "heap limit: $(adb shell getprop dalvik.vm.heapgrowthlimit | tr -d '\r') / $(adb shell getprop dalvik.vm.heapsize | tr -d '\r') · low-RAM flag $(adb shell getprop ro.config.low_ram | tr -d '\r')"
adb install -r "$APK" >/dev/null && say "installed $(basename $APK)" || { say "FAIL install"; exit 1; }
adb logcat -c; adb logcat -b crash -c
FAIL=0
start() { adb shell am start -W -n $PKG/com.example.streamnest.MainActivity | grep -E "TotalTime|WaitTime" | tr -d '\r' | tr '\n' ' '; }
say "cold start: $(start)"
sleep 30
[ -n "$(alive)" ] && say "alive after 30 s (pid $(alive))" || { say "FAIL not running after 30 s"; FAIL=1; }
say "memory: $(adb shell dumpsys meminfo $PKG | grep -E 'TOTAL( PSS)?:|Java Heap:|Native Heap:' | tr -s ' ' | tr -d '\r' | tr '\n' ' ')"
# Remote keys on the first screen (up/down/left/right/OK/back), as a viewer would.
for k in 20 20 22 22 21 19 23 4 20 22 23 4; do adb shell input keyevent $k; sleep 1; done
sleep 3; [ -n "$(alive)" ] && say "alive after remote keys" || { say "FAIL gone after remote keys"; FAIL=1; }
# Home button, 20 s away, then back to the app.
adb shell input keyevent 3; sleep 20
say "after Home: $( [ -n "$(alive)" ] && echo "still in memory" || echo "closed by Android (allowed)")"
say "return: $(start)"; sleep 8
[ -n "$(alive)" ] && say "alive after return" || { say "FAIL gone after return"; FAIL=1; }
# 10 cold starts in a row (open and close).
for i in $(seq 1 10); do adb shell am force-stop $PKG; sleep 1; t=$(start); sleep 6; [ -n "$(alive)" ] || { say "FAIL start $i"; FAIL=1; }; echo "start $i: $t" >> $R; done
say "10 cold starts done"
say "first screen: $(adb shell dumpsys activity activities | grep -m1 -E 'mResumedActivity|ResumedActivity' | tr -s ' ' | tr -d '\r')"
say "memory end: $(adb shell dumpsys meminfo $PKG | grep -E 'TOTAL( PSS)?:|Java Heap:' | tr -s ' ' | tr -d '\r' | tr '\n' ' ')"
N=$(crashes); say "crashes in the crash log: $N"
[ "$N" = "0" ] || { FAIL=1; adb logcat -d -b crash | grep -A25 "Process: $PKG" | head -60 >> $R; }
adb logcat -d | grep -E "ANR in $PKG|FATAL EXCEPTION|OutOfMemoryError" | head -20 >> $R
grep -q "ANR in $PKG" $R && { say "FAIL ANR"; FAIL=1; }
say "RESULT: $([ $FAIL = 0 ] && echo PASS || echo FAIL)"
cat $R
msg=$(head -70 $R | sed 's/%/%25/g' | awk 'BEGIN{ORS="%0A"}{print}')
if [ $FAIL = 0 ]; then echo "::notice title=TV check Android 9 1GB::$msg"; else echo "::error title=TV check Android 9 1GB::$msg"; fi
exit $FAIL
