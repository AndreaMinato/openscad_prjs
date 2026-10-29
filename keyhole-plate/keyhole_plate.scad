// =====================================================================
//  KEYHOLE PLATE  (v1)
// =====================================================================
//  Keyhole hanger screwed onto the back of wooden pieces, no glue. The
//  head of a screw fixed in the wall goes through the round hole, the
//  piece is lowered and the head slides behind the slot, so it cannot
//  come out.
//
//  SHAPE
//    Flat plate with the keyhole and two countersunk holes. Under it a
//    centering ring fits a shallow Forstner hole: the hole is the pocket
//    where the screw head slides. The plate stays on the wood surface,
//    so the piece is piastra_h mm off the wall (or recess the plate).
//    The slot is ABOVE the entry hole: lowering the piece moves the screw
//    up into the slot. The arrow engraved on the face points up.
//
//  HOW TO USE
//    1. Drill a Forstner hole forstner_d wide, as deep as the echo says.
//    2. Fit the ring in the hole (arrow up), drill pilots, fix with two
//       countersunk screws (viti_d). In end grain they hold less: fine
//       for light pieces, use the glued keyhole-cup for heavier ones.
//    3. Leave the wall screw out so that the head underside is within
//       the range printed in the console (echo). Hang, lower.
//
//  OPTIONS
//    dente > 0 narrows the slot by dente per side before a round seat at
//    the locked position: the shank clicks past it and a bump from below
//    does not lift the piece off. 0.1-0.2 mm; 0 = plain slot.
//
//  PRINT NOTES
//    - Printed face down as exported, no supports.
//    - PLA or PETG. vista = 1 is only a section preview, do not export it.
//
//  STATUS: geometry checked (OpenRSCAD); not printed yet.
// =====================================================================

/* [Screw in the wall] */
testa_d     = 8;      // screw head diameter, mm
testa_h     = 3;      // screw head height, mm
gambo_d     = 4;      // screw shank diameter, mm
gioco       = 0.4;    // clearance per side around head and shank, mm

/* [Keyhole] */
corsa       = 6;      // travel from the entry hole to the locked position, mm
dente       = 0;      // [0:0.05:0.4] slot narrowing per side before the seat, mm (0 = none)

/* [Plate] */
piastra_l   = 44;     // plate length, mm
piastra_w   = 20;     // plate width, mm
piastra_h   = 2.5;    // plate thickness, mm

/* [Fixing screws] */
viti_d      = 3;      // countersunk screw diameter, mm
viti_testa  = 6;      // countersunk screw head diameter, mm
interasse   = 34;     // distance between the two screws, mm

/* [Forstner hole] */
forstner_d  = 20;     // Forstner bit diameter, mm
anello_h    = 3;      // centering ring height, mm
anello_gioco = 0.2;   // ring clearance per side in the hole, mm

/* [Preview] */
vista       = 0;      // [0:Pezzo da stampare, 1:Sezione montato]

/* [Hidden] */
$fn = 64;
eps = 0.01;

ingresso_d = testa_d + 2 * gioco;
asola_w    = gambo_d + 2 * gioco;
y_ingresso = -corsa / 2;
y_blocco   =  corsa / 2;
anello_d   = forstner_d - 2 * anello_gioco;
// the head needs testa_h + gioco below the plate; 1 mm extra for depth tolerance
foro_h     = anello_h + testa_h + 1;

assert(corsa + ingresso_d <= anello_d - 2,
       "pocket breaks through the ring: reduce corsa or testa_d, or raise forstner_d");
assert(interasse / 2 - viti_testa / 2 >= forstner_d / 2 + 1,
       "fixing screws over the Forstner hole: raise interasse");
echo(str("Forstner Ø", forstner_d, " x ", foro_h, " mm deep; ",
         "screw head underside ", piastra_h + gioco, "-",
         piastra_h + foro_h - testa_h, " mm from the wall"));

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
// built with the face against the wall at z = 0, plate towards -z
module plate() {
    difference() {
        union() {
            translate([0, 0, -piastra_h]) linear_extrude(piastra_h)
                hull() for (s = [-1, 1])
                    translate([0, s * (piastra_l - piastra_w) / 2]) circle(d = piastra_w);
            translate([0, 0, -piastra_h - anello_h]) cylinder(d = anello_d, h = anello_h + eps);
        }
        translate([0, 0, -piastra_h - eps]) linear_extrude(piastra_h + 2 * eps) keyhole_2d();
        translate([0, 0, -piastra_h - anello_h - eps]) linear_extrude(anello_h + eps) tasca_2d();
        // countersunk holes, head on the face side
        for (s = [-1, 1]) translate([0, s * interasse / 2, 0]) {
            translate([0, 0, -piastra_h - eps]) cylinder(d = viti_d + 0.4, h = piastra_h + 2 * eps);
            translate([0, 0, -(viti_testa - viti_d) / 2])
                cylinder(d1 = viti_d + 0.4, d2 = viti_testa + 0.4, h = (viti_testa - viti_d) / 2 + eps);
        }
        // "up" arrow
        translate([ingresso_d / 2 + 2.2, 0, -0.4])
            linear_extrude(0.4 + eps) polygon([[-1.2, -1.5], [1.2, -1.5], [0, 1.5]]);
    }
}

// ---------- preview: hanging, cut in half ----------
module vite() {
    translate([0, y_blocco, 0]) {
        translate([0, 0, -piastra_h - gioco - testa_h]) cylinder(d = testa_d, h = testa_h);
        translate([0, 0, -piastra_h - gioco]) cylinder(d = gambo_d, h = piastra_h + gioco + 6);
    }
}

module legno() {
    difference() {
        translate([-25, -30, -piastra_h - 18]) cube([50, 60, 18]);
        translate([0, 0, -piastra_h - foro_h]) cylinder(d = forstner_d, h = foro_h + eps);
    }
}

if (vista == 0) {
    // print orientation: face on the bed
    mirror([0, 0, 1]) plate();
} else {
    // Y up, wall behind
    rotate([90, 0, 0]) difference() {
        union() {
            color("orange") plate();
            color("silver") vite();
            color("burlywood") legno();
            color("lightgray") translate([-25, -30, 0.3]) cube([50, 60, 4]);
        }
        translate([-60, -60, -60]) cube([60, 120, 120]);
    }
}
