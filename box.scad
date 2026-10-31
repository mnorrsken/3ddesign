// Box with screw-on lid.
// Box: M3 heat-set inserts in the corner posts.
// Lid: counterbored M3 socket head cap screws (ISO 4762).
// Outer size is with the lid closed.

include <BOSL2/std.scad>
include <BOSL2/screws.scad>

part = "print"; // [print, box, lid, assembled]

size     = [60, 60, 50]; // outer, lid closed
wall     = 2;
floor_t  = 2;
lid_t    = 5;            // M3 head is 3 mm tall, leaves 2 mm under the head
rounding = 3;            // vertical outer edges

// screw position: distance from outer edge to screw center
screw_inset = 5;
post_d      = 8;

// heat-set insert hole (M3 x 5.7 insert, OD 4.6)
insert_d     = 4.0;
insert_depth = 6.5;

$fn = 64;

box_h = size.z - lid_t;

module screw_positions() {
    for (x = [-1, 1], y = [-1, 1])
        translate([x * (size.x / 2 - screw_inset), y * (size.y / 2 - screw_inset), 0])
            children();
}

module box() {
    difference() {
        union() {
            difference() {
                cuboid([size.x, size.y, box_h], rounding=rounding, edges="Z", anchor=BOTTOM);
                up(floor_t)
                    cuboid([size.x - 2 * wall, size.y - 2 * wall, box_h], rounding=rounding - wall, edges="Z", anchor=BOTTOM);
            }
            // corner posts, merged into the walls
            screw_positions()
                cyl(d=post_d, h=box_h, anchor=BOTTOM);
        }
        screw_positions()
            up(box_h - insert_depth)
                cyl(d=insert_d, h=insert_depth + 0.01, anchor=BOTTOM);
    }
}

module lid() {
    difference() {
        cuboid([size.x, size.y, lid_t], rounding=rounding, edges="Z", anchor=BOTTOM);
        screw_positions()
            up(lid_t + 0.01)
                screw_hole("M3", head="socket", counterbore=true, length=lid_t + 1, anchor=TOP);
    }
}

if (part == "box") box();
else if (part == "lid") lid();
else if (part == "assembled") {
    box();
    up(box_h) lid();
}
else { // print: lid top face up, so the counterbores need no bridging
    box();
    right(size.x + 10) lid();
}
