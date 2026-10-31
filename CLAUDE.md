# 3ddesign

OpenSCAD models for 3D printing.

## Tools

- OpenSCAD 2021.01 is installed locally and is not on PATH. Use the full path:
  `/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD`
- BOSL2 is in the user library folder `~/Documents/OpenSCAD/libraries/BOSL2`
  (a git clone, update with `git -C ~/Documents/OpenSCAD/libraries/BOSL2 pull`).
  Use it in models with `include <BOSL2/std.scad>` (plus `BOSL2/screws.scad` etc. as needed).
  Do not vendor BOSL2 into this repo.

## Models

- One `.scad` file per model in the repo root, all sizes as parameters at the top.
- Each model has a `part` variable (e.g. `"box"`, `"lid"`, `"assembled"`, `"print"`)
  so single parts can be rendered from the command line.
- Single parts are modelled in print orientation (flat side down, no supports needed).

## Export STL

After every change to a model, re-export the STL of each printable part to `stl/<part>.stl`:

```sh
OPENSCAD=/Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD
for p in box lid; do $OPENSCAD -D "part=\"$p\"" -o stl/$p.stl box.scad; done
```

Check the output: no `WARNING`/`ERROR` lines, and `Simple: yes`.

## Checking geometry

To check hole sizes, export a cut through the model as SVG and read the coordinates
(PNG renders of 2D cuts are hard to frame):

```openscad
use <box.scad>
projection(cut=true) translate([0,0,-25]) rotate([90,0,0]) box();
```

Render it with `-o section.svg`, in a scratch folder outside the repo.
