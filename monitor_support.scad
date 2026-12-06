// Supports for the bottom corners of a Samsung Odyssey G5 32" (G55C, curved 1000R)
// on a sagging arm.
// The G5 has a "wing" at each bottom corner that hangs below the bezel. Seen from the
// front it is a flat V: from the bezel it slopes down at about 14 deg to a short flat
// tip, then rises at about 6 deg out to the corner. Measured from Samsung's product
// photo, scaled to the 710.1 mm width of the 32":
//   tip 107-119 mm from the corner, 14.7 mm below the bezel bottom,
//   10.5 mm above the tip at the corner, 14.7 mm above the tip where it meets the bezel.
// The wing sits in a groove on top of the support. The groove floor has the same V as
// the wing, so the wing cannot slide either way along the monitor, and the groove walls
// hold it front to back. The groove also follows the monitor curve (radius curve_r,
// centre of the curve in front of the monitor, -Y).
// The left and right supports are mirror images: print one "right" and one "left".
// "right" is the one under the right corner seen from the front; the corner end is +X.
// The body tapers, wider at the bottom.
// Printed as modelled: flat side down, groove up.
// Print fit_test first: it is the top of the right support only, to check the wing fit.

include <BOSL2/std.scad>

part = "right"; // [right, left, fit_test]

rest_h = 60;        // desk to the lowest point of the wing (the tip)
base   = [110, 70]; // footprint, along the monitor x front to back
top    = [90, 28];  // top size, along the monitor x front to back
round1 = 6;         // vertical edges at the bottom
round2 = 3;         // vertical edges at the top

// monitor
curve_r = 1000; // curve radius, the "R" number of the monitor
wing_t  = 12;   // thickness of the wing, front to back
tip_w   = 12;   // flat bottom of the wing tip, along the monitor
inner_a = 14;   // slope of the wing towards the middle of the monitor, deg from horizontal
outer_a = 6;    // slope of the wing towards the corner, deg from horizontal

// groove
clearance    = 1;   // added to wing_t, total
groove_depth = 6;   // groove walls stick up this much above the groove floor
groove_y     = 0;   // groove centre from the block centre, + is towards the back
groove_ch    = 1.5; // 45 deg lead-in at the top of the groove

fit_test_h = 10; // fit_test is everything above the groove floor less this plus groove_depth

groove_w = wing_t + clearance;

// groove floor height along the monitor (x), the wing tip is at x = 0
function floor_z(x) =
    rest_h + (x >  tip_w / 2 ? (x - tip_w / 2) * tan(outer_a)
           : x < -tip_w / 2 ? (-x - tip_w / 2) * tan(inner_a)
           : 0);

// groove centre front to back, following the monitor curve
function arc_y(x) = groove_y - (curve_r - sqrt(curve_r * curve_r - x * x));

function lin(a, b, n) = [for (i = [0:n]) a + (b - a) * i / n];

height = floor_z(-top.x / 2) + groove_depth; // total height, at the inner end
xe     = top.x / 2 + 5;                      // groove runs past the top at both ends
xs     = concat(lin(-xe, -tip_w / 2, 20), lin(tip_w / 2, xe, 20)); // groove stations

// Cross section of the groove at one station, in (y, z), floor at z = 0.
module groove_section() {
    w = groove_w / 2;
    c = groove_ch + 0.5;
    polygon([
        [-w, 0], [w, 0],
        [w, groove_depth - groove_ch], [w + c, groove_depth + 0.5], [w + c, groove_depth + 20],
        [-w - c, groove_depth + 20], [-w - c, groove_depth + 0.5], [-w, groove_depth - groove_ch],
    ]);
}

module groove_station(x) {
    translate([x, arc_y(x), floor_z(x)])
        rotate([90, 0, 90]) linear_extrude(0.01, center=true) groove_section();
}

module groove() {
    for (i = [0:len(xs) - 2])
        hull() {
            groove_station(xs[i]);
            groove_station(xs[i + 1]);
        }
}

// Everything below the top of the groove walls, which follow the groove floor.
module top_profile() {
    x0 = base.x / 2 + 1;
    rotate([90, 0, 0])
        linear_extrude(base.y + 2, center=true)
            polygon([
                [-x0, 0], [x0, 0],
                [x0, floor_z(x0) + groove_depth],
                [tip_w / 2, rest_h + groove_depth],
                [-tip_w / 2, rest_h + groove_depth],
                [-x0, floor_z(-x0) + groove_depth],
            ]);
}

module support() {
    difference() {
        intersection() {
            prismoid(size1=base, size2=top, h=height, rounding1=round1, rounding2=round2, $fn=32);
            top_profile();
        }
        groove();
    }
}

if (part == "right") {
    support();
} else if (part == "left") {
    mirror([1, 0, 0]) support();
} else if (part == "fit_test") {
    z = rest_h + groove_depth - fit_test_h;
    down(z)
        intersection() {
            support();
            up(z) cuboid([base.x + 1, base.y + 1, height], anchor=BOTTOM);
        }
}
