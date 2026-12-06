// Adapter from the M22x1 male thread of a tap spout (the aerator thread) to a
// Gardena quick-connect male plug.
// An O-ring in the floor of the threaded hole seals against the end of the spout,
// the same way the washer in an aerator does. The Gardena plug has its own O-ring
// in the groove behind the nose, like the original (Gardena 5303, 9 mm).
// Printed standing on the Gardena tip, threaded hole up. All overhangs are 45 deg, except the
// small step that keeps the Gardena O-ring in its groove.
// Print fit_test first: it is the threaded top only, to check the thread and the spout O-ring.
//
// Gardena profile: not an official drawing. Taken from open OpenSCAD models
// (ctrmint/3D-Printing-SCAD, eldoberino/openscad-projects, UBaer21/UB.scad),
// which agree within ~0.4 mm.

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

part = "adapter"; // [adapter, fit_test]

// tap thread
thread_d = 22;   // M22x1, the spout measures 21.5 over the crests
pitch    = 1;
thread_l = 4.5;  // depth of the threaded hole. Less than the 5 mm thread on the spout,
                 // so the spout end reaches the O-ring before a shoulder stops it
slop     = 0.11;  // BOSL2 $slop, the thread gets 4 * slop extra on the diameter
entry_ch = 0.8;  // chamfer at the thread entry

// O-ring in the floor, face seal against the spout end
oring_id = 17;
oring_cs = 2;    // cross section
groove_depth = 0.75 * oring_cs; // O-ring sticks out 25 % of its thickness
groove_w     = 1.3 * oring_cs;
groove_od    = oring_id + 2 * oring_cs; // O-ring lies against the outer wall, pressure pushes it there

// Gardena male plug, from the tip
tip_ch    = 1.2;  // 45 deg lead-in at the tip
nose_d    = 15.8;
nose_l    = 3.15;
ring_d    = 11.6; // O-ring groove behind the nose, root diameter
ring_w    = 3.2;  // root width
ring_step = 0.8;  // the side towards the body starts with a flat step this high (radial),
                  // so the O-ring does not ride up; then 45 deg for printing
land_d    = 15.6;
collar_d  = 17;
collar_z  = 9.35; // start of the full collar diameter
collar_l  = 2;
neck_d    = 14;
neck_end  = 20;   // the coupling's latch fingers sit on the neck, behind the collar
base_d    = 20;   // short round base after the neck, like the original
base_l    = 3;
bore_d    = 8;    // waterway, 8 instead of 9 leaves 1.8 mm wall under the O-ring groove

// body
hex_af = 28;      // across flats, for a wrench. Wall at the flats: (hex_af - thread_d) / 2

fit_floor = 1;    // solid under the O-ring groove in the fit test

$fn = 96;

eps = 0.01;
hex_r   = hex_af / 2 / cos(30);                 // corner radius
base_end = neck_end + (base_d - neck_d) / 2 + base_l;
floor_z = base_end + (hex_af - base_d) / 2 + 1; // the 45 deg cone has reached the flats
top_z   = floor_z + thread_l;

module gardena_plug() {
    nose_r  = nose_d / 2;
    ring_r  = ring_d / 2;
    land_r  = land_d / 2;
    coll_r  = collar_d / 2;
    neck_r  = neck_d / 2;
    assert(nose_l + ring_w + (land_r - ring_r - ring_step) <= collar_z - (coll_r - land_r), "O-ring groove runs into the collar");
    rotate_extrude()
        polygon([
            [0, 0],
            [nose_r - tip_ch, 0],
            [nose_r, tip_ch],
            [nose_r, nose_l],
            [ring_r, nose_l],
            [ring_r, nose_l + ring_w],
            [ring_r + ring_step, nose_l + ring_w],
            [land_r, nose_l + ring_w + (land_r - ring_r - ring_step)],
            [land_r, collar_z - (coll_r - land_r)],
            [coll_r, collar_z],
            [coll_r, collar_z + collar_l],
            [neck_r, collar_z + collar_l],
            [neck_r, neck_end + eps],
            [0, neck_end + eps],
        ]);
}

// round base after the neck, then the hex body: 45 deg cones, 45 deg chamfer at the top
module body() {
    neck_r = neck_d / 2;
    base_r = base_d / 2;
    intersection() {
        up(neck_end) linear_extrude(top_z - neck_end) hexagon(id=hex_af);
        rotate_extrude()
            polygon([
                [0, neck_end],
                [neck_r, neck_end],
                [base_r, neck_end + base_r - neck_r],
                [base_r, base_end],
                [hex_r, base_end + hex_r - base_r],
                [hex_r, top_z - (hex_r - hex_af / 2)],
                [hex_af / 2, top_z],
                [0, top_z],
            ]);
    }
}

module adapter() {
    difference() {
        union() {
            gardena_plug();
            body();
        }
        // waterway
        down(1) cyl(d=bore_d, h=floor_z + 2, anchor=BOTTOM);
        // thread, open at the top
        up(floor_z)
            threaded_rod(d=thread_d, l=thread_l + 1, pitch=pitch, internal=true,
                         blunt_start=false, $slop=slop, anchor=BOTTOM);
        // entry chamfer
        up(top_z - entry_ch)
            cyl(d1=thread_d, d2=thread_d + 2 * entry_ch + 0.2, h=entry_ch + eps, anchor=BOTTOM);
        // O-ring groove
        up(floor_z - groove_depth)
            tube(od=groove_od, id=groove_od - 2 * groove_w, h=groove_depth + eps, anchor=BOTTOM);
    }
}

module fit_test() {
    z0 = floor_z - groove_depth - fit_floor;
    down(z0)
        intersection() {
            adapter();
            up(z0) cyl(d=2 * hex_r + 1, h=top_z - z0 + 1, anchor=BOTTOM);
        }
}

if (part == "adapter") adapter();
else if (part == "fit_test") fit_test();
