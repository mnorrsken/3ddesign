// Pedallåda – fack under pedalen + kopplingsutrymme bakom
// part = "box" | "lid" | "both" | "assembled"
part = "both";

// Pedal
ped_w   = 61.5;
ped_l   = 100;
ped_h   = 40;      // max höjd (ej nedtrampad)
clr     = 0.6;     // spel runt pedalen

// Låda
wall    = 2.4;
rear_t  = 4;       // bakvägg
floor_t = 3;       // golv under pedalen
rim_h   = 5;       // kant runt pedalen
comp_l  = 62;      // invändig längd kopplingsutrymme (>= 60)
comp_h  = ped_h;   // invändig höjd

// Hål för pedalkabeln i mellanväggen (rundad överkant)
hole_w  = 8;
hole_h  = 15;
slot_x  = 0;

// Utgående kablar i bakväggen, klämda av locket
cab_d    = 8;
cab_dx   = 15;     // avstånd från mitten till varje kabel
squeeze  = 0.5;    // hur mycket locket trycker ner kabeln
clamp_t   = 4;    // tjocklek klämma (vagga + lockplatta)
clamp_gap = 0.5;  // spalt mellan lockplatta och vagga
clamp_clr = 0.3;  // sidospel lockplatta

// M3 insatser + lock
ins_d   = 4.0;
ins_dep = 7;
boss    = 9;
lid_t   = 3;
scr_d   = 3.4;
lip_h   = 2;
lip_w   = 1.2;
lip_clr = 0.3;

$fn = 48;

pw = ped_w + 2*clr;
pl = ped_l + 2*clr;
W  = pw + 2*wall;
y0 = wall + pl + wall;              // utrymmets insida, start
L  = y0 + comp_l + rear_t;
H  = floor_t + comp_h;
zc = floor_t + cab_d/2;   // kablar i botten
bx = [wall + boss/2, W - wall - boss/2];
by = [y0 + boss/2, y0 + comp_l - boss/2];
cx = [W/2 - cab_dx, W/2 + cab_dx];
cy = y0 + comp_l - boss - 0.5 - clamp_t;   // klämmans start (framför bakre klackarna)

module box() {
  difference() {
    union() {
      cube([W, y0, floor_t + rim_h]);
      translate([0, wall + pl, 0]) cube([W, L - wall - pl, H]);
    }
    translate([wall, wall, floor_t]) cube([pw, pl, rim_h + 1]);
    translate([wall, y0, floor_t]) cube([pw, comp_l, H]);
    translate([W/2 + slot_x, wall + pl - 1, 0]) rotate([-90,0,0]) mirror([0,1,0]) linear_extrude(wall + 2) {
      translate([-hole_w/2, floor_t]) square([hole_w, hole_h - hole_w/2]);
      translate([0, floor_t + hole_h - hole_w/2]) circle(d = hole_w);
    }
    // kabelhål i bakväggen
    for (x = cx) translate([x, L + 1, zc]) rotate([90,0,0]) cylinder(d = cab_d, h = rear_t + 2);
  }
  // kabelvagga på golvet (undre halvan av klämman)
  difference() {
    translate([wall, cy, floor_t]) cube([pw, clamp_t, zc - floor_t]);
    for (x = cx) translate([x, cy - 1, zc]) rotate([-90,0,0]) cylinder(d = cab_d, h = clamp_t + 2);
  }
  for (x = bx, y = by) difference() {
    translate([x - boss/2, y - boss/2, floor_t]) cube([boss, boss, comp_h]);
    translate([x, y, H - ins_dep]) cylinder(d = ins_d, h = ins_dep + 1);
  }
}

// Locket modellerat i monterat läge (i lådans koordinater)
module lid_installed() {
  difference() {
    union() {
      translate([0, y0 - wall, H]) cube([W, L - (y0 - wall), lid_t]);
      // centreringsläpp
      ix = wall + lip_clr; iy = y0 + lip_clr;
      iw = pw - 2*lip_clr; il = comp_l - 2*lip_clr;
      translate([0, 0, H - lip_h]) difference() {
        translate([ix, iy, 0]) cube([iw, il, lip_h]);
        translate([ix + lip_w, iy + lip_w, -1]) cube([iw - 2*lip_w, il - 2*lip_w, lip_h + 2]);
        for (x = bx, y = by) translate([x - boss/2 - lip_clr, y - boss/2 - lip_clr, -1])
          cube([boss + 2*lip_clr, boss + 2*lip_clr, lip_h + 2]);
      }
      // klämplatta i full bredd (övre halvan)
      difference() {
        translate([wall + clamp_clr, cy, zc + clamp_gap]) cube([pw - 2*clamp_clr, clamp_t, H - zc - clamp_gap + 0.01]);
        for (x = cx) translate([x, cy - 1, zc - squeeze]) rotate([-90,0,0]) cylinder(d = cab_d, h = clamp_t + 2);
      }
    }
    for (x = bx, y = by) translate([x, y, H - lip_h - 1]) cylinder(d = scr_d, h = lid_t + lip_h + 2);
  }
}

// Utskriftsläge: platta mot bädden
module lid() {
  translate([0, L, H + lid_t]) rotate([180, 0, 0]) translate([0, 0, 0]) lid_installed();
}

if (part == "box" || part == "both" || part == "assembled") box();
if (part == "assembled") color("orange") lid_installed();
if (part == "lid") lid();
if (part == "both") translate([W + 10, 0, 0]) lid();
