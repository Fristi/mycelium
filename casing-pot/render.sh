#!/usr/bin/env bash
# Usage: ./render.sh [all|stl|png|check]     extra OpenSCAD flags via SCAD_ARGS,
# for example SCAD_ARGS="-D pot_h=200" OUT=out/tall ./render.sh stl
set -uo pipefail
cd "$(dirname "$0")"
OUT=${OUT:-out}; JOBS=${JOBS:-6}; mode=${1:-all}
read -ra ARGS <<<"${SCAD_ARGS:-}"
command -v openscad >/dev/null || { echo "openscad not found (nix shell nixpkgs#openscad-unstable)"; exit 2; }
mkdir -p "$OUT"
export OUT; fails=$(mktemp); export fails

run() { # name, then openscad args
  local n=$1 log; shift
  if ! log=$(openscad --backend=Manifold "$@" 2>&1) || grep -qE "WARNING|ERROR|NotManifold" <<<"$log"; then
    echo "FAIL $n"; grep -E "WARNING|ERROR|rror|empty|GL" <<<"$log" | head -5; echo "$n" >>"$fails"
  else echo "ok   $n"; grep "ECHO" <<<"$log"; fi
  return 0
}
stl() { run "$2" -o "$OUT/$2.stl" -D "part=\"$2\"" "${@:3}" "$1.scad"; }
png() { run "$1.png" --render --imgsize=1000,1000 --autocenter --viewall --camera="0,0,0,$2,0" -o "$OUT/$1.png" -D "view=\"$1\"" "${@:3}" assembly.scad; }
chk() { # check name, slide distance: the intersection must be empty
  local log vol=ok
  log=$(openscad --backend=Manifold -o "$OUT/chk_$1_$2.stl" -D "check=\"$1\"" -D "s=$2" "${@:3}" checks.scad 2>&1)
  if grep -qE "WARNING|ERROR" <<<"$log" || ! grep -q "top level object is empty" <<<"$log"; then
    vol=FAIL; echo "check $1 s=$2" >>"$fails"
    grep -E "WARNING|ERROR|Facets" <<<"$log" | head -3
  else rm -f "$OUT/chk_$1_$2.stl"; fi
  echo "$vol check $1 s=$2"
}
export -f run stl png chk
pool() { xargs -P "$JOBS" -I{} bash -c '{} "$@"' _ ${ARGS[@]+"${ARGS[@]}"}; }

jobs_stl() {
  for p in tank cap bracket stem float strainer; do echo "stl tank $p"; done
  for p in pot gutter probe_clip probe_cover; do echo "stl pot $p"; done
  for p in column sled hood cradle skirt; do echo "stl electronics $p"; done
  echo "run fit_coupon -o $OUT/fit_coupon.stl fit_coupon.scad"
}
jobs_png() { echo "png full 65,0,30"; echo "png back 65,0,150"; echo "png exploded 70,0,125"; echo "png section 90,0,90"; }
jobs_chk() {
  while read -r c rest; do for s in $rest; do echo "chk $c $s"; done; done <<L
pot_tank 0 3 8 14
cap 0 4 12
inserts_tank 0 10 40
float 0 10 25 999
column_pot 0 5 40 100
skirt_tank 0 40
sled_column 0 5 20 60
hood_column 0 2 5 20
hood_sled 0
hood_pot 0
sled_pcb 0
cradle_column 0 20 80
cradle_pump 0
skirt_column 0 5 15
gutter_pot 0 5 20
probe_pot 0 5 20
probe_clip 0 5 25
leak 0
L
}
[[ $mode == all || $mode == stl ]]   && jobs_stl | pool
[[ $mode == all || $mode == check ]] && jobs_chk | pool
[[ $mode == all || $mode == png ]]   && jobs_png | pool
n=$(wc -l <"$fails"); rm -f "$fails"
echo "failures: $n"; [[ $n -eq 0 ]]
