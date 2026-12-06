#!/bin/bash
# build.sh -- tables, line chains, city, assemble, cover and loader, AMSDOS headers, disc image dsk/siege.dsk
set -e
cd "$(dirname "$0")/.."
. tools/config.sh
mkdir -p build dsk
python3 -I tools/mktables.py src/tables.inc
python3 -I tools/mklines.py src/lines.inc
python3 -I tools/mkcity.py src/city.inc build/city.png
rm -f build/siege.raw
( cd src && "$RASM" siege.asm -ob ../build/siege.raw -s -sz -sq -os ../build/siege.sym 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -v -E '^(Pre-processing|Assembling|Write|$)' || true )
[ -f build/siege.raw ] || { echo "build: assembly failed" >&2; exit 1; }
python3 -I tools/amsdos.py build/siege.raw SIEGE.GAM build/SIEGE.GAM 0200 0200
# the loader and its cover picture
python3 -I tools/mkcover.py build/cover.scr src/cover.inc build/cover.png
rm -f build/loader.raw
( cd src && "$RASM" loader.asm -ob ../build/loader.raw 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -v -E '^(Pre-processing|Assembling|Write|$)' || true )
[ -f build/loader.raw ] || { echo "build: loader assembly failed" >&2; exit 1; }
python3 -I tools/amsdos.py build/loader.raw SIEGE.BIN build/SIEGE.BIN 9000 9000
python3 -I tools/amsdos.py build/cover.scr SIEGE.SCR build/SIEGE.SCR C000 C000
rm -f build/siege.dsk
"$IDSK" build/siege.dsk -n >/dev/null
for f in SIEGE.BIN SIEGE.SCR SIEGE.GAM; do "$IDSK" build/siege.dsk -i build/$f >/dev/null 2>&1 || { echo "build: iDSK failed on $f" >&2; exit 1; }; done
cp build/siege.dsk dsk/siege.dsk
echo "  dsk/siege.dsk ready"
