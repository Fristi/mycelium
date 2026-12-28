#!/usr/bin/env bash
# Usage: ./render.sh [all|stl|png|check]     extra OpenSCAD flags via SCAD_ARGS,
# for example SCAD_ARGS="-D gap=28" OUT=out/deep ./render.sh stl
set -uo pipefail
cd "$(dirname "$0")"
export OUT=${OUT:-out}; mode=${1:-all}
read -ra ARGS <<<"${SCAD_ARGS:-}"
command -v openscad >/dev/null || { echo "openscad not found (nix shell nixpkgs#openscad-unstable)"; exit 2; }
mkdir -p "$OUT"; fails=$(mktemp); export fails

run() { # kind name [camera] [extra flags]
  local kind=$1 n=$2 log bad=0; shift 2
  case $kind in
    stl) log=$(openscad --backend=Manifold -o "$OUT/$n.stl" -D "part=\"$n\"" "$@" hub.scad 2>&1) || bad=1 ;;
    png) local cam=$1; shift
         log=$(openscad --backend=Manifold --render --imgsize=1000,1000 --autocenter --viewall \
           --camera="0,0,0,$cam,0" -o "$OUT/$n.png" -D "view=\"$n\"" "$@" assembly.scad 2>&1) || bad=1 ;;
    check) log=$(openscad --backend=Manifold -o "$OUT/chk_$n.stl" -D "check=\"$n\"" "$@" assembly.scad 2>&1)
         if grep -q "top level object is empty" <<<"$log"; then rm -f "$OUT/chk_$n.stl"; else bad=1; fi ;;
  esac
  grep -qE "WARNING|ERROR|NotManifold" <<<"$log" && bad=1
  if [[ $bad == 1 ]]; then echo "FAIL $kind $n"; tail -5 <<<"$log"; echo "$n" >>"$fails"; else echo "ok   $kind $n"; fi
  return 0
}
export -f run
{
  [[ $mode == all || $mode == stl ]] && printf 'stl %s\n' shell back clips coupon
  [[ $mode == all || $mode == check ]] && printf 'check %s\n' pi_shell pi_shell_slide pi_back pi_lcd \
    lcd_shell lcd_shell_slide lcd_clips clips_shell back_shell plugs_shell
  [[ $mode == all || $mode == png ]] && printf 'png %s\n' "front 35,0,25" "back 145,0,25" "exploded 65,0,30" "section 90,0,90"
} | xargs -P "${JOBS:-4}" -I{} bash -c 'run {} "$@"' _ ${ARGS[@]+"${ARGS[@]}"}
n=$(wc -l <"$fails"); rm -f "$fails"
echo "failures: $n"; [[ $n -eq 0 ]]
