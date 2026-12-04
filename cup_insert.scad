// Insert that makes a Kia EV6 (2024) front cup holder narrower.
// Housing: a sleeve that fills the original holder. The car's spring tabs click
// into a groove that runs all the way around the outside, so the sleeve can be
// put in at any angle. No floor: the cup stands on the original holder floor.
// Blades: three bowed leaf springs that run from the bottom to the top of the
// housing. The bottom end of a blade is pushed down into a pocket at the floor
// and a barb snaps into a window in the wall. The top end is free and slides up
// the wall when the blade is pressed flat.
// The blade is printed on its side, so the layers run along the spring.
// Print the fit_test first (sleeve only) and tune the holder sizes.

part = "assembled"; // [housing, blade, assembled, fit_test]

// original cup holder
holder_d_top    = 80; // inside diameter at the height of the sleeve top
holder_d_bottom = 78; // inside diameter at the floor
h               = 60; // height of the sleeve, at most the depth of the holder
tab_z           = 35; // floor to the middle of the car's spring tabs
tab_h           = 16; // height of the spring tabs

// sleeve
clr      = 0.3; // gap between sleeve and holder, per side
wall     = 2.2; // wall thickness at the floor
groove_d = 1.2; // depth of the groove the spring tabs click into
groove_x = 2;   // the groove is this much higher than the tabs, top and bottom
foot_ch  = 1.5; // chamfer on the bottom outer edge, to slide past the tabs

// blades
bottle_d = 58;  // diameter of the 33cl bottle
preload  = 3;   // each blade is pushed out this much by the bottle
n_blades = 3;
blade_t  = 1.0; // thickness of the springy part
blade_w  = 12;  // width of the blade
tip_pre  = 1;   // the free top end is bent this much against the wall when clicked in
tip_gap  = 2;   // from the blade tip to the sleeve top

// pocket and click at the bottom of each blade
tongue_t = 1.2; // thickness of the blade end that goes into the pocket
barb_h   = 0.8; // how far the barb sticks out
barb_len = 3.5; // length of the barb's ramp
strap_t  = 1.2; // wall of the pocket
strap_h  = 10;  // height of the pocket
fit      = 0.2; // gap around the blade in the pocket
win_z    = 2.5; // floor to the bottom of the window
win_h    = 5;   // height of the window

$fn = 128;

ri     = holder_d_bottom / 2 - clr - wall; // inside radius of the sleeve
grip_r = bottle_d / 2 - preload;           // free opening between the blades
slot_w = blade_w + 2 * fit;                // width of pocket and window
rc     = sqrt(ri * ri - slot_w * slot_w / 4); // axis to the flat back of the blade
gap    = tongue_t + barb_h + fit;          // depth of the pocket, wall to strap

function ro(z) = (holder_d_bottom + (holder_d_top - holder_d_bottom) * z / h) / 2 - clr;

module sleeve() {
    g0 = tab_z - tab_h / 2 - groove_x;
    g1 = tab_z + tab_h / 2 + groove_x;
    rotate_extrude() polygon([
        [ri, 0], [ro(0) - foot_ch, 0], [ro(foot_ch), foot_ch],
        [ro(g0 - groove_d), g0 - groove_d], [ro(g0) - groove_d, g0],
        [ro(g1) - groove_d, g1], [ro(g1 + groove_d), g1 + groove_d],
        [ro(h), h], [ri, h],
    ]);
}

module pocket() {
    linear_extrude(strap_h) intersection() {
        circle(ri + 0.5);
        difference() {
            translate([rc - gap - strap_t, -slot_w / 2 - strap_t])
                square([ri, slot_w + 2 * strap_t]);
            // the back of the pocket is flat, so the barb catches over its full width
            translate([rc - gap, -slot_w / 2]) square([gap, slot_w]);
        }
    }
}

module housing() {
    difference() {
        union() {
            sleeve();
            for (i = [0 : n_blades - 1]) rotate(i * 360 / n_blades) pocket();
        }
        for (i = [0 : n_blades - 1]) rotate(i * 360 / n_blades)
            translate([ri - 1, -slot_w / 2, win_z]) cube([wall + 4, slot_w, win_h]);
    }
}

// Side view of a blade: x goes from the wall towards the middle of the holder,
// y goes up from the floor.
module blade_2d() {
    za = strap_h + 2;                       // the bow starts here
    a  = [tongue_t / 2, za];
    b  = [blade_t / 2 - tip_pre, h - tip_gap];
    // height of the bow, so the clicked in blade reaches grip_r
    s  = rc - grip_r - blade_t / 2 - (a[0] + blade_t / 2) / 2;
    d  = b - a;
    c  = norm(d);
    n  = [d[1], -d[0]] / c;
    r  = (c * c / 4 + s * s) / (2 * s);
    m  = (a + b) / 2 - n * (r - s);
    half  = asin(c / 2 / r);
    a0    = atan2(n[1], n[0]);
    steps = 48;
    function p(i) = m + r * [cos(a0 - half + 2 * half * i / steps), sin(a0 - half + 2 * half * i / steps)];

    // tongue, with the stop that sits on top of the pocket
    translate([0, 0.5]) square([tongue_t, za - 0.5]);
    translate([0, strap_h]) square([gap + strap_t, 3]);
    // barb that snaps into the window
    polygon([[0.01, win_z + win_h - 0.3], [-barb_h, win_z + win_h - 0.3],
             [0.01, win_z + win_h - 0.3 - barb_len]]);
    // bow
    for (i = [0 : steps - 1]) hull() {
        translate(p(i)) circle(d = blade_t, $fn = 16);
        translate(p(i + 1)) circle(d = blade_t, $fn = 16);
    }
    // round tip that slides on the wall
    translate(b + [1 - blade_t / 2, 0]) circle(d = 2, $fn = 24);
}

module blade() {
    linear_extrude(blade_w) blade_2d();
}

module blade_in_place() {
    translate([rc, blade_w / 2, 0]) mirror([1, 0, 0]) rotate([90, 0, 0]) blade();
}

if (part == "housing") housing();
else if (part == "blade") blade();
else if (part == "fit_test") sleeve();
else {
    housing();
    for (i = [0 : n_blades - 1]) rotate(i * 360 / n_blades) color("orange") blade_in_place();
}
