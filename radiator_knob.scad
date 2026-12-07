// Manual knob (elementvred) for a radiator valve with an M30x1.5 head thread
// (the common thermostat-head thread: Heimeier, MMA, Oventrop and others).
//
// Two parts:
//   base: screws hand-tight onto the valve thread, has an outer M40x2 thread.
//   knob: screws onto the base; the post inside pushes the valve pin.
// Clockwise closes the valve. The same turn also tightens the base on the valve.
// Print fit_test first: it is the bottom of the base only, to check the valve thread.
//
// z = 0 is the shoulder behind the valve thread, +z points out from the valve.
// Parts are modelled in print orientation: base collar down, knob top down.

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

part = "assembled"; // [base, knob, fit_test, assembled]
open = 1;           // assembled view only: 0 = fully closed, 1 = fully open

// valve
valve_d     = 30;   // M30x1.5, measures 29.7 over the crests
valve_pitch = 1.5;
valve_l     = 6;    // length of the thread on the valve
valve_slop  = 0.11; // BOSL2 $slop, the thread gets 4 * slop extra on the diameter
entry_ch    = 0.8;  // chamfer at the thread entry
pin_z       = 20;   // tip of the pin, free, from the shoulder
pin_stroke  = 3;    // pin travel from open to closed
bore_d      = 28;   // clearance for the valve insert above the thread

// pusher travel
over_close = 1.5;   // can push this much further than pin_stroke
open_gap   = 1.5;   // clear of the pin when fully open
post_d     = 10;
post_ch    = 1;     // chamfer at the tip, flat tip is post_d - 2 * post_ch

// base
collar_h    = 8;    // grip ring outside the knob
collar_d    = 46;
collar_grips = 12;
screw_d     = 40;   // M40x2 between base and knob
screw_pitch = 2;    // 2 mm per turn
knob_slop   = 0.15; // printed on printed, a bit looser than the valve thread
min_engage  = 8;    // thread overlap when fully open (4 turns)
skirt_gap   = 1.5;  // knob to collar, fully closed
top_gap     = 1;    // base top to inside of the knob, fully closed

// knob
knob_d     = 52;
knob_grips = 18;
grip_d     = 6;     // grip scallops, 2 mm deep
top_t      = 3;
knob_ch    = 1.5;

$fn = 96;
eps = 0.01;

tip_closed = pin_z - pin_stroke - over_close;
tip_open   = pin_z + open_gap;
travel     = tip_open - tip_closed;
base_top   = collar_h + skirt_gap + travel + min_engage;
skirt_l    = base_top + top_gap - collar_h - skirt_gap; // inside depth of the knob
post_l     = base_top + top_gap - tip_closed;
knob_h     = skirt_l + top_t;

echo(str("travel ", travel, " mm = ", travel / screw_pitch, " turns, base ", base_top,
         " mm, knob ", knob_h, " mm"));

module grips(d, n, h) {
    for (i = [0 : n - 1])
        zrot(i * 360 / n) right(d / 2 + grip_d / 6) down(eps)
            cyl(d=grip_d, h=h + 2 * eps, anchor=BOTTOM, $fn=32);
}

module base() {
    difference() {
        union() {
            difference() {
                cyl(d=collar_d, h=collar_h, chamfer=1, anchor=BOTTOM);
                grips(collar_d, collar_grips, collar_h);
            }
            up(collar_h - eps)
                threaded_rod(d=screw_d, l=base_top - collar_h + eps, pitch=screw_pitch,
                             bevel1=false, bevel2=true, anchor=BOTTOM);
        }
        // valve thread
        down(eps)
            threaded_rod(d=valve_d, l=valve_l + 1, pitch=valve_pitch, internal=true,
                         blunt_start=false, $slop=valve_slop, anchor=BOTTOM);
        down(eps)
            cyl(d1=valve_d + 2 * entry_ch + 0.2, d2=valve_d, h=entry_ch, anchor=BOTTOM);
        down(1) cyl(d=bore_d, h=base_top + 2, anchor=BOTTOM);
    }
}

// knob with z = 0 at the bottom of the skirt, top up (assembly orientation)
module knob_up() {
    difference() {
        cyl(d=knob_d, h=knob_h, chamfer1=1, chamfer2=knob_ch, anchor=BOTTOM);
        grips(knob_d, knob_grips, knob_h);
        down(eps)
            threaded_rod(d=screw_d, l=skirt_l + eps, pitch=screw_pitch, internal=true,
                         blunt_start=false, $slop=knob_slop, anchor=BOTTOM);
        down(eps)
            cyl(d1=screw_d + 2 * entry_ch + 0.2, d2=screw_d, h=entry_ch, anchor=BOTTOM);
    }
    up(skirt_l - post_l)
        cyl(d=post_d, h=post_l + eps, chamfer1=post_ch, anchor=BOTTOM);
}

module knob() {
    up(knob_h) xrot(180) knob_up();
}

module fit_test() {
    intersection() {
        base();
        cyl(d=collar_d + 1, h=valve_l + 1.5, anchor=BOTTOM);
    }
}

module assembled() {
    tip = open ? tip_open : tip_closed;
    base();
    up(tip + post_l - skirt_l) zrot(-360 * (tip - tip_closed) / screw_pitch) knob_up();
    // valve, for reference only
    %union() {
        down(5) cyl(d=valve_d, h=valve_l + 5, anchor=BOTTOM);
        cyl(d=4, h=open ? pin_z : pin_z - pin_stroke, anchor=BOTTOM);
    }
}

if (part == "base") base();
else if (part == "knob") knob();
else if (part == "fit_test") fit_test();
else if (part == "assembled") assembled();
