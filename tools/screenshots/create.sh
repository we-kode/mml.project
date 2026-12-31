#!/bin/bash
# Creates the screenshots of the docs and the stores, see README.md.
set -euo pipefail
cd "$(dirname "$0")"
HERE=$PWD
WORK=$HERE/.work
REPOS=${REPOS:-$HERE/../../..}
REF=${REF:-origin/develop}
EDGE=${EDGE:-/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe}
SYMBOL_FONT=${SYMBOL_FONT:-/c/Windows/Fonts/seguisym.ttf}
IMG=$HERE/../../static/img
JOBS=${JOBS:-4}

# render <page with query or hash> <width,height> <file>
render() {
  mkdir -p "$(dirname "$3")"
  local profile
  profile=$(mktemp -d "$WORK/edge.XXXXXX")
  "$EDGE" --headless=new --disable-gpu --allow-file-access-from-files --hide-scrollbars --virtual-time-budget=4000 \
    --user-data-dir="$(cygpath -m "$profile")" --window-size="$2" --screenshot="$(cygpath -m "$3")" \
    "file:///$(cygpath -m "$WORK/art")/$1" >/dev/null 2>&1
  rm -rf "$profile" 2>/dev/null || true
  [ -s "$3" ] || { echo "Not created: $3" >&2; return 1; }
}

# checkout <folder> <repository>
checkout() {
  mkdir -p "$WORK/$1"
  git -C "$REPOS/$2" -c core.autocrlf=false archive "$REF" | tar -x -C "$WORK/$1"
  (cd "$WORK/$1" && patch -s -p1 < "$HERE/$1/patch.diff" && cp "$HERE/$1/shots_test.dart" test/ && flutter pub get >/dev/null)
}

setup() {
  rm -rf "$WORK"
  mkdir -p "$WORK"
  cp -r art "$WORK/"
  mkdir -p "$WORK/art/fonts"
  cp "$(dirname "$(command -v flutter)")"/cache/artifacts/material_fonts/Roboto-*.ttf "$WORK/art/fonts/"
  cp "$SYMBOL_FONT" "$WORK/art/fonts/symbols.ttf"
  for n in {0..11}; do render "covers.html#$n" 800,800 "$WORK/art/covers/c$n.png"; done
  render stage.html 1280,720 "$WORK/art/stage.png"
  checkout app mml.app
  checkout admin mml.administration-app
}

# shots <app|admin> <output folder>, further options as variables. The test ends the process itself, so its files are checked.
shots() {
  mkdir -p "$2"
  (cd "$WORK/$1" && OUT=$(cygpath -m "$2") flutter test --no-pub test/shots_test.dart > "$2/log.txt" 2>&1) || true
  [ -s "$2/${LAST:-playlists}.png" ] || { echo "Failed, see $2/log.txt" >&2; return 1; }
}

docs() {
  local t s dark n
  for t in light dark; do
    [ $t = dark ] && dark=1 s= || { dark=; s=_light; }
    DARK=$dark LAST=statistics shots admin "$WORK/raw-admin/$t"
    DARK=$dark LAST=live L=en SIZE=1080x2340@2.625 TOP=34 BOTTOM=18 shots app "$WORK/raw-docs/$t"
    for n in admins clients groups login records; do cp "$WORK/raw-admin/$t/$n.png" "$IMG/$n$s.png"; done
    cp "$WORK/raw-docs/$t/playlists.png" "$IMG/offline_playlists$s.png"
    ffmpeg -v error -y -i "$WORK/raw-admin/$t/records.png" -vf crop=1050:70:510:90 "$IMG/records_filters$s.png"
    render "hero.html#$t" 2000,1060 "$WORK/hero_$t.png"
    ffmpeg -v error -y -i "$WORK/hero_$t.png" -c:v libwebp -quality 88 "$IMG/hero_$t.webp"
    ffmpeg -v error -y -i "$WORK/raw-admin/$t/statistics.png" -c:v libwebp -quality 88 "$IMG/admin_statistics_$t.webp"
    for n in list text playlists live; do
      ffmpeg -v error -y -i "$WORK/raw-docs/$t/$n.png" -vf scale=720:-1 -c:v libwebp -quality 88 "$IMG/app_${n}_$t.webp"
    done
  done
}

# image <page query> <width,height> <file>, compressed without loss
image() {
  render "store.html?$1" "$2" "$3.tmp.png"
  ffmpeg -v error -y -i "$3.tmp.png" -pix_fmt rgb24 -compression_level 9 -pred mixed "$3"
  rm "$3.tmp.png"
}

# device <language> <device>
device() {
  local size kind names=(overview records player text offline light-dark) plain=(records:list player:player2 text:text offline:playlists dark:dark) i
  export L=$1 NOLIVE=1
  case $2 in
    android-phone) kind=android size=1080,1920; export SIZE=1080x2340@2.625 TOP=34 BOTTOM=18 ;;
    android-tablet) kind=tablet size=1440,2560; export SIZE=1600x2560@2 TOP=28 BOTTOM=18 ;;
    iphone) kind=iphone size=1320,2868; export IOS=1 SIZE=1320x2868@3 TOP=56 BOTTOM=26 ;;
    ipad) kind=ipad size=2064,2752; export IOS=1 SIZE=2064x2752@2.77 TOP=24 BOTTOM=18 ;;
  esac
  local raw=$WORK/raw/$1-$2 out=$STORE/$1/$2
  shots app "$raw"
  DARK=1 ONLY=list LAST=list shots app "$raw-dark"
  cp "$raw-dark/list.png" "$raw/dark.png"
  for i in "${!names[@]}"; do
    image "n=$i&l=$1&k=$kind&src=../raw/$1-$2" "$size" "$out/$((i + 1))-${names[$i]}.png"
  done
  [[ $2 == ip* ]] || return 0
  for i in "${!plain[@]}"; do
    image "n=1&l=$1&k=$kind&plain=${plain[$i]#*:}&src=../raw/$1-$2" "$size" "$out-plain/$((i + 1))-${plain[$i]%:*}.png"
  done
}

store() {
  export STORE
  STORE=$(realpath -m "${1:?folder for the store images is missing}")
  for l in ${LANGUAGES:-de en ru uk}; do
    for d in ${DEVICES:-android-phone android-tablet iphone ipad}; do echo "$l $d"; done
  done | xargs -P "$JOBS" -L 1 bash "$HERE/create.sh" device
}

case ${1:-} in
  setup | docs) "$1" ;;
  store | device) "$@" ;;
  *) echo "Usage: create.sh setup | docs | store <folder>" >&2; exit 1 ;;
esac
