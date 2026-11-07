#!/bin/bash
# Opens the real MediaNamer.app with the test files, records the screen,
# clicks Match > Autodetect (found by OCR) and saves screenshots to out/.
set -x
APP="$PWD/app/MediaNamer.app/Contents/MacOS/MediaNamer"
M="$RUNNER_TEMP/Downloads/movies"; T="$RUNNER_TEMP/Downloads/tv"
mkdir -p out
brew install cliclick displayplacer >/dev/null 2>&1 || true
swiftc -O promo/ocr.swift -o ocr 2>&1 | tail -3
swiftc -O promo/click.swift -o clk 2>&1 | tail -3

displayplacer list | head -40
id=$(displayplacer list | awk '/Persistent screen id:/{print $4; exit}')
for mode in "1920x1080" "1680x1050" "1440x900" "1280x800"; do
  displayplacer "id:$id res:$mode scaling:off origin:(0,0) degree:0" && break
done
sleep 3
system_profiler SPDisplaysDataType | grep -i resolution

"$APP" "$M"/* "$T"/* > out/gui.log 2>&1 &

for i in $(seq 1 60); do
  n=$(osascript -e 'tell application "System Events" to count windows of process "MediaNamer"' 2>/dev/null)
  [ "${n:-0}" -gt 0 ] && break
  sleep 1
done
sleep 4
read W H < <(osascript -e 'tell application "Finder" to get bounds of window of desktop' | awk -F', ' '{print $3, $4}')
echo "screen $W x $H"
WW=$(( W * 86 / 100 )); WH=$(( H * 80 / 100 ))
osascript -e 'tell application "System Events" to tell process "MediaNamer" to set frontmost to true' || true
osascript -e "tell application \"System Events\" to tell process \"MediaNamer\" to set position of window 1 to {$(( (W-WW)/2 )), $(( 40 + (H-40-WH)/2 ))}" || true
osascript -e "tell application \"System Events\" to tell process \"MediaNamer\" to set size of window 1 to {$WW, $WH}" || true
sleep 2

shot() { screencapture -x "out/$1.png"; }
press() {
  # $1 x $2 y: try cliclick, then CGEvent
  cliclick -w 100 m:$1,$2 c:$1,$2 && return 0
  ./clk $1 $2
}
popup_open() { r=$(./ocr "out/$1.png" "Autodetect"); echo "check $r"; [ "${r%% *}" = "HIT" ]; }

screencapture -v -V 95 -x out/rec.mov > out/rec.log 2>&1 &
REC=$!
sleep 3
shot 01-loaded
r=$(./ocr out/01-loaded.png "Match"); echo "OCR Match: $r"; set -- $r
if [ "$1" = "HIT" ]; then
  MX=$2; MY=$3
  press $MX $MY; sleep 2; shot 02-popup
  if ! popup_open 02-popup; then
    ./clk $MX $MY right; sleep 2; shot 02-popup
  fi
  if ! popup_open 02-popup; then
    osascript -e "tell application \"System Events\" to tell process \"MediaNamer\" to click at {$MX, $MY}"; sleep 2; shot 02-popup
  fi
  r=$(./ocr out/02-popup.png "Autodetect"); echo "OCR Autodetect: $r"; set -- $r
  if [ "$1" = "HIT" ]; then
    sleep 1; press $2 $3
  fi
fi
# macOS asks to allow local network access on first fetch: click Allow
for i in $(seq 1 12); do
  sleep 2; shot allow-check
  r=$(./ocr out/allow-check.png "allow" exact); echo "OCR Allow: $r"; set -- $r
  if [ "$1" = "HIT" ]; then press $2 $3; break; fi
done
# GUI asks which "breaking bad" is meant. OCR can't read the list, so detect the
# dialog by its title and click its Select button (fixed spot for this window layout).
clicks=0
for i in $(seq 1 20); do
  sleep 2; shot sel-check
  r=$(./ocr out/sel-check.png "best match"); r2=$(./ocr out/sel-check.png "thervd"); r3=$(./ocr out/sel-check.png "thetvdb")
  echo "DLG: ${r%% *} ${r2%% *} ${r3%% *}"
  if [ "${r%% *}" = "HIT" ] || [ "${r2%% *}" = "HIT" ] || [ "${r3%% *}" = "HIT" ]; then
    sleep 2; press 708 778; clicks=$((clicks+1)); sleep 3
  elif [ $clicks -gt 0 ]; then break
  fi
  [ $clicks -ge 4 ] && break
done
for i in $(seq 1 8); do sleep 2.5; shot "03-match-$(printf %02d $i)"; done
wait $REC; cat out/rec.log
ls -la out
tail -40 out/gui.log
