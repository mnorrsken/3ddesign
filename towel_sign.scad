// Name sign for a towel hook: black plate with raised white text and border.
// The plate width follows the text.
// Print in two colours: either "base" and "letters" as two bodies in the slicer,
// or "sign" as one body with a filament change at z = base_t.

include <BOSL2/std.scad>

part = "sign"; // [sign, base, letters, assembled]

name      = "Martin";
font      = "SignPainter:style=HouseScript"; // script font that comes with macOS, close to Pacifico
text_size = 11;   // font size, the capital letter is about 0.7 of this
bold      = 0.25; // every stroke is made thicker by this much on each side
text_dy   = 0;    // move the text up (+) or down (-) on the plate

height    = 20;   // plate height
margin    = 5;    // from the text to the plate edge, left and right
rounding  = 1.5;  // plate corners
base_t    = 2;    // plate thickness
raise     = 0.8;  // how far text and border stand up from the plate
border_w  = 1;    // width of the border

$fn = 64;

module name_2d() {
    offset(r=bold)
        text(name, size=text_size, font=font, halign="center", valign="center");
}

// Rectangle as wide as the text plus the margins. OpenSCAD 2021.01 cannot
// measure text, so the text is stretched far up and down and then cut to height.
module plate_2d() {
    offset(r=rounding) offset(delta=-rounding)
        intersection() {
            square([10000, height], center=true);
            minkowski() {
                hull() name_2d();
                square([2 * margin, 1000], center=true);
            }
        }
}

module base() {
    linear_extrude(base_t) plate_2d();
}

module letters() {
    up(base_t) linear_extrude(raise) {
        intersection() {
            plate_2d();
            back(text_dy) name_2d();
        }
        difference() {
            plate_2d();
            offset(delta=-border_w) plate_2d();
        }
    }
}

if (part == "sign") {
    base();
    letters();
} else if (part == "base") {
    base();
} else if (part == "letters") {
    letters();
} else if (part == "assembled") {
    color("#222222") base();
    color("white") letters();
}
