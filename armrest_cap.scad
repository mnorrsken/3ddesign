// Hard cap glued over the worn front end of a chair armrest pad.
// The cap covers the top and wraps down the sides and the front end.
// The patch is only the torn left front corner, cut out of the cap.
// Print the fit_test ring first and tune width until it slides snugly over
// the armrest, then print the cap.

include <BOSL2/std.scad>
include <BOSL2/rounding.scad>

part = "patch"; // [patch, cap, fit_test, assembled]

// armrest pad
width   = 113; // across at the widest point, measured square to the straight right side
edge_r  = 10;  // rounding of the pad's top edge
squeeze = 2;   // the straight right side is moved in by this much at the back of the cap
squeeze_from = 35; // distance behind the tip where that starts, so the front curve keeps its shape

// cap
cap_len = 80;  // from the front tip backwards
depth   = 20;  // how far the cap reaches down the sides, from the pad top
top_t   = 1;   // thickness of the top
wall    = 1.2; // thickness of the skirt
clr     = 0.3; // gap for glue
edge_t  = 0.6; // back edge of the top is chamfered down to this
taper   = 2;   // the skirt leans this much inwards at the open rim, so the cap grips the pad
taper_h = depth / 3; // height of the leaning part, from the open rim

// patch: the cap is cut along a straight line between these two points and the
// left front corner is kept. Seen from above, x from the middle, y from the tip.
cut_a = [-3, -7];   // near the front edge
cut_b = [-52, -54]; // near the left side

test_h  = 4;   // height of the fit test ring

$fn = 64;

// Pad outline traced from the photo, seen from above with the front end pointing
// to +y and the tip at y = 0. The left side sticks out more than the right.
// In photo millimetres (trace_w wide); traced to 100 mm behind the tip, behind
// that the sides are continued straight. The torn left corner is not traced
// (the loose skin sticks out), a smooth curve joins the intact edge on both sides.
trace_w = 103.9;
trace = [
    [-38.2, -149.6], [-39.5, -141.7], [-40.8, -133.8], [-42.1, -125.9], [-43.4, -118.0], [-44.8, -110.1],
    [-46.1, -102.2], [-47.4, -94.0], [-48.5, -85.9], [-49.5, -77.7], [-50.5, -69.5], [-51.1, -61.4],
    [-51.2, -59.3], [-51.3, -57.3], [-51.4, -55.3], [-51.5, -53.2], [-51.6, -51.2], [-51.7, -49.1],
    [-51.8, -46.9], [-51.9, -44.7], [-51.9, -42.5], [-51.9, -40.3], [-51.9, -38.2], [-51.9, -36.0],
    [-51.8, -33.8], [-51.7, -31.6], [-51.5, -29.4], [-51.2, -27.1], [-50.9, -24.9], [-50.5, -22.6],
    [-49.9, -20.3], [-49.3, -18.1], [-48.6, -15.9], [-47.6, -13.8], [-46.5, -11.8], [-45.1, -9.8],
    [-43.5, -8.0], [-41.8, -6.4], [-40.0, -5.0], [-38.1, -3.9], [-36.2, -3.0], [-34.2, -2.2],
    [-32.0, -1.6], [-29.8, -1.0], [-27.5, -0.6], [-25.1, -0.3], [-22.8, -0.1], [-20.6, 0.0],
    [-18.3, -0.0], [-15.9, -0.2], [-13.6, -0.4], [-11.3, -0.6], [-8.9, -0.8], [-6.6, -1.0],
    [-4.2, -1.2], [-1.9, -1.5], [0.4, -1.8], [2.8, -2.1], [5.1, -2.5], [7.4, -2.8],
    [9.8, -3.2], [12.1, -3.7], [14.4, -4.2], [16.7, -4.7], [19.0, -5.2], [21.2, -5.9],
    [23.3, -6.5], [25.3, -7.2], [27.3, -7.9], [29.2, -8.7], [31.1, -9.6], [33.0, -10.5],
    [34.8, -11.6], [36.6, -12.7], [38.3, -13.9], [39.9, -15.2], [41.4, -16.6], [42.9, -18.0],
    [44.3, -19.5], [45.5, -21.1], [46.7, -22.8], [47.7, -24.6], [48.6, -26.5], [49.3, -28.5],
    [49.9, -30.5], [50.4, -32.5], [50.7, -34.5], [51.0, -36.6], [51.2, -38.8], [51.3, -41.1],
    [51.4, -43.5], [51.5, -45.8], [51.6, -48.2], [51.7, -50.5], [51.7, -52.8], [51.8, -55.0],
    [51.8, -57.2], [51.9, -59.2], [51.9, -67.4], [51.9, -75.4], [51.9, -83.6], [51.9, -91.9],
    [51.9, -100.0], [51.9, -108.4], [51.9, -116.5], [51.9, -124.5], [51.9, -132.6], [51.9, -140.6],
    [51.9, -148.6], [51.9, -149.6]
];

// the right side moved in: nothing at squeeze_from, growing evenly to squeeze at cap_len
function squeezed(path) = [for (p = path) p.x > 0
    ? [p.x - squeeze * constrain((-p.y - squeeze_from) / (cap_len - squeeze_from), 0, 1), p.y]
    : p];

function outline(grow=0) = offset(squeezed(scale(width / trace_w, trace)), delta=grow, closed=true);

r_in  = edge_r + clr;
r_out = r_in + wall;
cap_h = top_t + depth;

// cap in print orientation: top face on the bed, open side up.
// Mirrored left to right, since it is turned over to print.
module cap() {
    c = top_t - edge_t;
    xflip() difference() {
        offset_sweep(outline(clr + wall), height=cap_h, bottom=os_teardrop(r=r_out),
            top=os_chamfer(height=taper_h, width=taper));
        up(top_t)
            offset_sweep(outline(clr), height=depth, bottom=os_circle(r=r_in),
                top=os_chamfer(height=taper_h, width=taper));
        up(cap_h - 0.01) linear_extrude(1) polygon(outline(clr - taper));
        // cut off straight at the back
        translate([-width, -cap_len - 200, -1]) cube([2 * width, 200, cap_h + 2]);
        // 45° chamfer on the back edge of the top, so the arm does not catch on it
        translate([-width, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * width)
            polygon([[-cap_len + c + 1, -1], [-cap_len - 1, -1], [-cap_len - 1, c + 1]]);
    }
}

// the torn corner only, same shape as the cap
module patch() {
    c = top_t - edge_t;
    d = cut_b - cut_a;
    xflip() difference() {
        intersection() {
            xflip() cap();
            down(1) linear_extrude(cap_h + 2)
                polygon([[cut_a.x, 20], cut_a, cut_b, [-width, cut_b.y], [-width, 20]]);
        }
        // 45° chamfer on the cut edge of the top, so the arm does not catch on it
        translate(cut_a) zrot(atan2(d.y, d.x)) rotate([90, 0, 90]) linear_extrude(norm(d))
            polygon([[-c - 1, -1], [1, -1], [1, c + 1]]);
    }
}

// a ring out of the cap's skirt, just under the leaning rim, for checking the outline against the armrest.
// Not mirrored: put it on the armrest the same way up as it lies on the bed.
module fit_test() {
    z = cap_h - taper_h - test_h;
    xflip() down(z) intersection() {
        cap();
        up(z) translate([-width, -cap_len - 10, 0]) cube([2 * width, cap_len + 20, test_h]);
    }
}

if (part == "patch") patch();
else if (part == "cap") cap();
else if (part == "fit_test") fit_test();
else if (part == "assembled") {
    // pad top at z=0
    color("dimgray") down(depth) offset_sweep(outline(), height=depth, top=os_circle(r=edge_r));
    up(top_t + clr) yrot(180) patch();
}
