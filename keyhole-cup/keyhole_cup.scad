// =====================================================================
//  KEYHOLE CUP  (v1)
// =====================================================================
//  Keyhole hanger to glue into the back of wooden pieces (pictures, wood
//  slices, small shelves). The head of a screw fixed in the wall goes
//  through the round hole, the piece is lowered and the head slides
//  behind the slot, so it cannot come out.
//
//  SHAPE
//    A cup that fills a Forstner hole: face plate with the keyhole, a
//    pocket behind it where the screw head slides, closed bottom so the
//    glue does not get into the pocket. Optional flange (flangia_h > 0):
//    it rests on the wood, sets the depth by itself and hides the edge
//    of the hole, but leaves the piece flangia_h mm off the wall.
//    The slot is ABOVE the entry hole: lowering the piece moves the screw
//    up into the slot. The arrow engraved on the face points up.
//
//  HOW TO USE
//    1. Drill a Forstner hole corpo_d wide, corpo_h deep (corpo_h -
//       flangia_h with the flange). Mind the arrow: up = slot.
//    2. Glue the cup flush (CA, epoxy, polyurethane glue).
//    3. Leave the wall screw out so that the head underside is within
//       the range printed in the console (echo). Hang, lower.
//
//  OPTIONS
//    dente > 0 narrows the slot by dente per side before a round seat at
//    the locked position: the shank clicks past it and a bump from below
//    does not lift the piece off. 0.1-0.2 mm; 0 = plain slot.
//
//  PRINT NOTES
//    - Printed face down as exported: no supports, the closed bottom
//      bridges the pocket.
//    - PLA or PETG. vista = 1 is only a section preview, do not export it.
//
//  STATUS: geometry checked (OpenRSCAD); not printed yet.
// =====================================================================

/* [Screw] */
testa_d     = 8;      // screw head diameter, mm
testa_h     = 3;      // screw head height, mm
gambo_d     = 4;      // screw shank diameter, mm
gioco       = 0.4;    // clearance per side around head and shank, mm

/* [Keyhole] */
corsa       = 6;      // travel from the entry hole to the locked position, mm
piastrina   = 2;      // face plate thickness over the pocket, mm
dente       = 0;      // [0:0.05:0.4] slot narrowing per side before the seat, mm (0 = none)

/* [Cup] */
corpo_d     = 20;     // body diameter = Forstner bit, mm
corpo_h     = 10;     // total height, flange included, mm
fondo       = 1.2;    // closed bottom thickness, mm (0 = open bottom)
gole        = true;   // glue grooves around the body

/* [Flange] */
flangia_d   = 26;     // flange diameter, mm
flangia_h   = 0;      // flange thickness, mm (0 = no flange, flush cup)

/* [Preview] */
vista       = 0;      // [0:Pezzo da stampare, 1:Sezione montato]

/* [Hidden] */
$fn = 64;
eps = 0.01;

ingresso_d = testa_d + 2 * gioco;
asola_w    = gambo_d + 2 * gioco;
y_ingresso = -corsa / 2;
y_blocco   =  corsa / 2;
tasca_h    = corpo_h - fondo - piastrina;

assert(corsa + ingresso_d <= corpo_d - 2,
       "pocket breaks through the wall: reduce corsa or testa_d, or raise corpo_d");
assert(tasca_h >= testa_h + 2 * gioco,
       "pocket too shallow for the screw head: raise corpo_h");
echo(str("Forstner Ø", corpo_d, " x ", corpo_h - flangia_h, " mm deep; ",
         "screw head underside ", piastrina + gioco, "-",
         piastrina + tasca_h - testa_h, " mm from the wall"));

// ---------- 2D ----------
module keyhole_2d() {
    translate([0, y_ingresso]) circle(d = ingresso_d);
    hull() {
        translate([0, y_ingresso]) circle(d = asola_w - 2 * dente);
        translate([0, y_blocco])   circle(d = asola_w - 2 * dente);
    }
    translate([0, y_blocco]) circle(d = asola_w);
}

module tasca_2d() {
    hull() {
        translate([0, y_ingresso]) circle(d = ingresso_d);
        translate([0, y_blocco])   circle(d = ingresso_d);
    }
}

// ---------- 3D ----------
// built with the face against the wall at z = 0, body towards -z
module cup() {
    difference() {
        union() {
            translate([0, 0, -corpo_h]) cylinder(d = corpo_d, h = corpo_h);
            if (flangia_h > 0)
                translate([0, 0, -flangia_h])
                    cylinder(d1 = flangia_d, d2 = flangia_d - 2 * flangia_h, h = flangia_h);
        }
        translate([0, 0, -piastrina - eps]) linear_extrude(piastrina + 2 * eps) keyhole_2d();
        translate([0, 0, -corpo_h + fondo - (fondo == 0 ? eps : 0)])
            linear_extrude(tasca_h + eps) tasca_2d();
        if (gole)
            for (z = [flangia_h + 2.5 : 3 : corpo_h - 1.5])
                translate([0, 0, -z]) rotate_extrude() translate([corpo_d / 2, 0]) circle(d = 1);
        // "up" arrow
        translate([ingresso_d / 2 + 2.2, 0, -0.4])
            linear_extrude(0.4 + eps) polygon([[-1.2, -1.5], [1.2, -1.5], [0, 1.5]]);
    }
}

// ---------- preview: hanging, cut in half ----------
module vite() {
    translate([0, y_blocco, 0]) {
        translate([0, 0, -piastrina - gioco - testa_h]) cylinder(d = testa_d, h = testa_h);
        translate([0, 0, -piastrina - gioco]) cylinder(d = gambo_d, h = piastrina + gioco + 6);
    }
}

module legno() {
    difference() {
        translate([-25, -22, -flangia_h - 18]) cube([50, 44, 18]);
        translate([0, 0, -corpo_h]) cylinder(d = corpo_d, h = corpo_h + eps);
    }
}

if (vista == 0) {
    // print orientation: face on the bed
    mirror([0, 0, 1]) cup();
} else {
    // Y up, wall behind
    rotate([90, 0, 0]) difference() {
        union() {
            color("orange") cup();
            color("silver") vite();
            color("burlywood") legno();
            color("lightgray") translate([-25, -22, 0.3]) cube([50, 44, 4]);
        }
        translate([-60, -60, -60]) cube([60, 120, 120]);
    }
}
