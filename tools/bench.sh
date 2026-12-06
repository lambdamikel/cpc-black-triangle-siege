#!/bin/bash
# bench.sh MARKS -- time between marker addresses (prof.lua), e.g. "a=SYM,b=SYM"
H=$(dirname "$(realpath "$0")")
. "$H/config.sh"
SYM=$H/../build/siege.sym
M=""
for kv in ${1//,/ }; do n=${kv%%=*}; s=${kv#*=}; a=$(awk -v n="${s^^}" '$2==n{n2=split($1,x,":"); print x[n2]}' "$SYM"); b=$(python3 -c "import sys; d=open('$H/../build/siege.raw','rb').read(); print('%X' % d[int('$a',16)-0x200])"); M="$M$n=$a:$b,"; done
S_MARKS="$M" S_OUT="${2:-$H/../build/bench.txt}" mame_headless cpc464 -exp ddi1 -flop "$H/../dsk/siege.dsk" -autoboot_script "$H/prof.lua" >/dev/null 2>&1
cat "${2:-$H/../build/bench.txt}"
