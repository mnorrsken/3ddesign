#!/bin/sh
# Render the towel sign STLs for a name.
# Usage: ./towel_sign.sh <name>
# Writes stl/towel_sign_<name>_{sign,base,letters}.stl
# and stl/towel_sign_<name>.3mf for multi colour printing in Bambu Studio.
set -eu

if [ $# -ne 1 ] || [ -z "$1" ]; then
    echo "usage: $0 <name>" >&2
    exit 1
fi

OPENSCAD=/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD
cd "$(dirname "$0")"
mkdir -p stl

name=$1
escaped=$(printf '%s' "$name" | sed 's/\\/\\\\/g; s/"/\\"/g')
file=$(printf '%s' "$name" | tr -c 'A-Za-z0-9_-' '_')

for p in sign base letters; do
    out="stl/towel_sign_${file}_$p.stl"
    log=$("$OPENSCAD" -D "name=\"$escaped\"" -D "part=\"$p\"" -o "$out" towel_sign.scad 2>&1) || {
        echo "$log" >&2
        exit 1
    }
    if echo "$log" | grep -E 'WARNING|ERROR' >&2; then
        exit 1
    fi
    echo "$out"
done

# one object with two parts for Bambu Studio: base = filament 1, letters = filament 2
out="stl/towel_sign_${file}.3mf"
./stl_to_3mf.py "$out" "stl/towel_sign_${file}_base.stl" "stl/towel_sign_${file}_letters.stl"
echo "$out"
