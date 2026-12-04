// Cover for the hole of an electric outlet in the ceiling.
// A round plate covers the hole. A ring of springy fingers pushes into the
// hole and holds the cover by friction, no screws.
// If it sits too loose or too tight, change bump.

include <BOSL2/std.scad>

part = "cover"; // [cover]

hole_d   = 80;  // hole in the ceiling
cover_d  = 100; // plate
plate_t  = 2;
chamfer  = 1;   // edge of the visible face

// fingers
fingers   = 8;
finger_h  = 15;  // how far they reach into the hole
finger_t  = 1.6;
gap       = 8;   // slot between two fingers
clr       = 1;   // finger ring is this much smaller than the hole (diameter)
bump      = 1;   // the tips stick out this much (radius), this is what grips
bump_h    = 5;   // height of the bump part at the tip
lead      = 2;   // tip is angled in over this height, to find the hole
root      = 1.5; // fillet at the finger root, inside

$fn = 128;

r_o = (hole_d - clr) / 2;
r_i = r_o - finger_t;

module finger_ring() {
    h = finger_h;
    rotate_extrude()
        polygon([
            [r_i - root, 0],
            [r_o, 0],
            [r_o, h - bump_h],
            [r_o + bump, h - bump_h + bump],
            [r_o + bump, h - lead],
            [r_o, h],
            [r_i, h],
            [r_i, root],
        ]);
}

module cover() {
    // visible face down on the bed
    cyl(d=cover_d, h=plate_t, chamfer1=chamfer, anchor=BOTTOM);
    up(plate_t - 0.01)
        difference() {
            finger_ring();
            zrot_copies(n=fingers)
                cuboid([hole_d, gap, finger_h + 1], anchor=BOTTOM + LEFT);
        }
}

if (part == "cover") cover();
