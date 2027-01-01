#!/bin/bash
# T3 check (branch tv-surf-t3): drives StreamX TV on the emulator with remote keys, takes screenshots and saves the
# app's own activity log (run by tv-t3-check.yml). Based on T1's today/tools/shots.sh; adds "hold" and "actlog".
# Plan lines:  start · adbroot · push <file> <device path> · shell <cmd>
#              start · key <up|down|left|right|ok|back|menu|code> [times] [pause s] · wait <s> · shot <name> [dump]
#              text <letters> · recstart · recstop <name> · # comment
set -u
PLAN=${1:-t3/check/plan.txt}
PKG=com.example.streamnest.tv
OUT=out; mkdir -p $OUT
LOG=$OUT/run.txt; : > $LOG
say() { echo "$(date +%T) $*" | tee -a $LOG; }
APK=$(ls StreamNest/app/build/outputs/apk/tv/debug/*.apk | head -1)
say "device: Android $(adb shell getprop ro.build.version.release | tr -d '\r') · $(adb shell wm size | tr -d '\r') · $(adb shell wm density | tr -d '\r') · $(adb shell cat /proc/meminfo | head -1 | tr -s ' ')"
adb install -r "$APK" >/dev/null && say "installed $(basename "$APK")" || { say "FAIL install"; exit 1; }
adb logcat -c; adb logcat -b crash -c
code() { case $1 in up) echo 19;; down) echo 20;; left) echo 21;; right) echo 22;; ok) echo 23;; back) echo 4;; menu) echo 82;; *) echo $1;; esac; }
N=0
while IFS= read -r -u 3 line || [ -n "$line" ]; do
  line=${line%%#*}; set -- $line; [ $# -eq 0 ] && continue
  case $1 in
    start) adb shell am start -W -n $PKG/com.example.streamnest.MainActivity >/dev/null; say "started";;
    key) c=$(code $2); n=${3:-1}; p=${4:-0.8}; for i in $(seq 1 $n); do adb shell input keyevent $c; sleep $p; done; say "key $2 x$n";;
    wait) sleep $2;;
    hold) c=$(code $2); adb shell input keyevent --longpress $c; say "hold $2";;
    holdfor) # holdfor <right|left|up|down|ok> <seconds>: a real held key (Android repeats it), through the emulator's keyboard
      case $2 in right) lk=106;; left) lk=105;; up) lk=103;; down) lk=108;; ok) lk=353;; esac
      dev=$(adb shell getevent -pl 2>/dev/null | tr -d '\r' | awk '/add device/{d=$4} /KEY_RIGHT /{print d; exit}')
      if [ -n "$dev" ]; then adb shell "sendevent $dev 1 $lk 1; sendevent $dev 0 0 0; sleep $3; sendevent $dev 1 $lk 0; sendevent $dev 0 0 0"; say "held $2 for $3 s ($dev)"
      else c=$(code $2); adb shell input keyevent --longpress $c; say "held $2: no keyboard device, one long press instead"; fi;;
    tap2) # two OK presses 120 ms apart (adb's own key command takes about a second each)
      dev=$(adb shell getevent -pl 2>/dev/null | tr -d '\r' | awk '/add device/{d=$4} /KEY_RIGHT /{print d; exit}')
      adb shell "sendevent $dev 1 353 1; sendevent $dev 0 0 0; sendevent $dev 1 353 0; sendevent $dev 0 0 0; sleep 0.12; sendevent $dev 1 353 1; sendevent $dev 0 0 0; sendevent $dev 1 353 0; sendevent $dev 0 0 0"; say "double OK ($dev)";;
    mem) say "mem $2: $(adb shell dumpsys meminfo $PKG | tr -d '\r' | grep -E '^ +(Native Heap|Graphics|TOTAL)' | tr -s ' ' | tr '\n' '|')";;
    actlog) timeout 30 adb shell "run-as $PKG sh -c 'cat files/actlog/*.log'" > $OUT/actlog.txt 2>&1; say "activity log saved ($(wc -l < $OUT/actlog.txt) lines)";;
    shell) shift; say "shell: $(adb shell "$*" 2>&1 | tr -d '\r' | tr '\n' ' ' | cut -c1-200)";;
    adbroot) say "root: $(adb root 2>&1 | tr -d '\r')"; sleep 3; adb wait-for-device;;
    push) adb push "$2" "$3" >/dev/null 2>&1 && say "pushed $2" || say "push FAILED $2";;
    text) shift; adb shell input text "$(echo "$*" | sed 's/ /%s/g')"; say "text $*";;
    shot) N=$((N+1)); adb exec-out screencap -p > $OUT/$2.png; s=$(stat -c %s $OUT/$2.png 2>/dev/null || echo 0)
          if [ "${3:-}" = dump ]; then timeout 25 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 && adb pull /sdcard/ui.xml $OUT/$2.xml >/dev/null 2>&1; fi
          [ -n "$(adb shell pidof $PKG | tr -d '\r')" ] && a=alive || a=GONE
          say "shot $2 ($s bytes, app $a)";;
    recstart) adb shell screenrecord --size 1920x1080 --bit-rate 8000000 --time-limit 170 /sdcard/rec.mp4 & REC=$!; sleep 1; say "recording";;
    recstop) adb shell pkill -INT screenrecord; sleep 3; wait ${REC:-0} 2>/dev/null; adb pull /sdcard/rec.mp4 $OUT/$2.mp4 >/dev/null 2>&1; say "recording saved $2.mp4";;
    *) say "unknown: $line";;
  esac
done 3< "$PLAN"
adb logcat -d -b crash > $OUT/crash.txt 2>/dev/null || true
adb logcat -d | grep -iE "$PKG|AndroidRuntime|ActivityManager: (ANR|Process)" | tail -400 > $OUT/logcat-tail.txt || true
say "crashes: $(grep -c "Process: $PKG" $OUT/crash.txt)"
timeout 30 adb shell "run-as $PKG sh -c 'cat files/actlog/*.log'" > $OUT/actlog-end.txt 2>&1 || true
say "done, $N shots"
exit 0
