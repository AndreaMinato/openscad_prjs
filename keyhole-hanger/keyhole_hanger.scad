// =====================================================================
//  KEYHOLE HANGER  (v3)
// =====================================================================
//  Keyhole hanger for the back of wooden pieces (pictures, wood slices,
//  small shelves). The head of a screw fixed in the wall goes through
//  the round hole, the piece is lowered and the head slides behind the
//  slot, so it cannot come out.
//
//  SHAPE
//    A cup that fills a Forstner hole, stacked from the face:
//      piastrina (face plate with the keyhole) + tasca_h (pocket where
//      the screw head slides) + fondo (closed bottom) = height.
//    Optional flange (flangia_h > 0) resting on the wood: it is the wide
//    rim of the face, so it overlaps the face plate instead of adding to
//    the height. Glued or screwed (fissaggio).
//    With an open bottom (fondo = 0) the wood hole is the pocket, as deep
//    as you drill it: a shallow body becomes a plate.
//    The slot is ABOVE the entry hole: lowering the piece moves the screw
//    up into the slot. The arrow engraved on the face points up.
//
//  RECIPES (only the values that change)
//    flush cup, glued      defaults
//    top hat, glued        flangia_h=1.5
//    flush cup, screwed    fissaggio=1 fondo=0 tasca_h=8 gole=false
//                          (screws through the body into the hole floor,
//                           like makerworld.com/models/997699)
//    plate, screwed        fissaggio=1 tasca_h=3.5 fondo=0 flangia_h=2.5
//                          flangia_d=50 interasse=36 gole=false
//                          (3 mm centering ring in the hole)
//    flat plate, screwed   as above with piastrina=2.5 tasca_h=0 (no ring:
//                          any hole smaller than the plate, centred by eye)
//
//  HOW TO USE
//    1. Drill the Forstner hole as the console says (echo). Mind the
//       arrow: up = slot.
//    2. Glue it (CA, epoxy, PU glue) or fix it with two countersunk
//       screws (viti_d, long enough to bite 6+ mm into the wood). In end
//       grain (wood slices) screws hold less: fine for light pieces.
//    3. Leave the wall screw out so that the head underside is within
//       the range printed in the console. Hang, lower.
//
//  OPTIONS
//    dente > 0 narrows the slot by dente per side before a round seat at
//    the locked position: the shank clicks past it and a bump from below
//    does not lift the piece off. 0.1-0.2 mm; 0 = plain slot.
//
//  PRINT NOTES
//    - Printed face down as exported, no supports. A closed bottom
//      bridges the pocket; fondo = 0 has no bridges at all.
//    - PLA or PETG. vista = 1 is only a section preview, do not export it.
//
//  STATUS: geometry checked (OpenRSCAD); not printed yet.
// =====================================================================

/* [Screw in the wall] */
testa_d     = 8;      // screw head diameter, mm (must pass through ingresso_d)
testa_h     = 3;      // screw head height, mm
gambo_d     = 4;      // screw shank diameter, mm
gioco       = 0.5;    // clearance per side around shank and head, mm

/* [Keyhole] */
ingresso_d  = 13;     // entry hole diameter = pocket width, mm (larger = easier to hang blind)
corsa       = 12;     // travel from the entry hole to the locked position, mm
piastrina   = 2;      // face plate thickness over the pocket, mm
dente       = 0;      // [0:0.05:0.4] slot narrowing per side before the seat, mm (0 = none)

/* [Body] */
corpo_d     = 30;     // body diameter = Forstner bit, mm
tasca_h     = 6.8;    // pocket height where the screw head slides, mm (height = piastrina + tasca_h + fondo)
fondo       = 1.2;    // closed bottom thickness, mm (0 = open, the wood hole is the pocket)
gole        = true;   // glue grooves around the body
smusso      = 0.5;    // chamfer on the outer edges of face and back, mm (0 = none)

/* [Flange] */
flangia_d   = 36;     // flange diameter, mm
flangia_h   = 0;      // flange thickness, mm, overlaps the face plate (0 = no flange, flush)

/* [Fixing] */
fissaggio   = 0;      // [0:Colla, 1:Viti]
viti_d      = 3.5;    // countersunk screw diameter, mm
viti_testa  = 7;      // countersunk screw head diameter, mm
interasse   = 20;     // distance between the two screws, mm (wider than corpo_d = in the flange)

/* [Preview] */
vista       = 0;      // [0:Pezzo da stampare, 1:Sezione montato]

/* [Hidden] */
$fn = 64;
eps = 0.01;

asola_w    = gambo_d + 2 * gioco;
y_ingresso = -corsa / 2;
y_blocco   =  corsa / 2;
// stacked from the face: piastrina, pocket, bottom; the flange overlaps from the face
corpo_h    = max(piastrina + tasca_h + fondo, flangia_h);   // total height
incasso    = corpo_h - flangia_h;                           // body depth in the wood
// open bottom: the hole only has to be deep enough for the screw head
foro_min   = fondo == 0 ? max(incasso, piastrina + testa_h + 2 * gioco - flangia_h) : incasso;
tasca_tot  = corpo_h - piastrina - fondo;   // room for the head in a closed body
vite_foro  = viti_d + 0.4;
svasatura  = (viti_testa - viti_d) / 2;                 // countersink depth
in_flangia = interasse / 2 - vite_foro / 2 >= corpo_d / 2;

assert(testa_d + 2 * gioco <= ingresso_d, "screw head does not pass through ingresso_d");
assert(corsa + ingresso_d <= corpo_d - 2,
       "pocket breaks through the wall: reduce corsa or ingresso_d, or raise corpo_d");
assert(fondo == 0 || tasca_tot >= testa_h + 2 * gioco,
       "pocket too shallow for the screw head: raise tasca_h, or fondo = 0");
if (fissaggio == 1) {
    assert(interasse / 2 - vite_foro / 2 >= ingresso_d / 2 + 1,
           "fixing screws cut into the pocket: raise interasse");
    assert(in_flangia ? interasse / 2 + viti_testa / 2 <= flangia_d / 2 - flangia_h - 0.5
                        && svasatura < flangia_h
                      : interasse / 2 + viti_testa / 2 <= corpo_d / 2 - 0.5,
           in_flangia ? "fixing screws off the flange: raise flangia_d / flangia_h"
                      : "fixing screws break the rim: reduce interasse or viti_testa");
}
if (fondo == 0)
    echo(str("height ", corpo_h, " mm; Forstner Ø", corpo_d, " at least ", foro_min,
             " mm deep (deeper = more room for the wall screw); ",
             "screw head underside >= ", piastrina, " mm from the wall"));
else
    echo(str("height ", corpo_h, " mm; Forstner Ø", corpo_d, " x ", foro_min, " mm deep; ",
             "screw head underside ", piastrina, "-", piastrina + tasca_tot - testa_h,
             " mm from the wall"));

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
module hanger() {
    difference() {
        union() {
            translate([0, 0, -corpo_h]) cylinder(d = corpo_d, h = corpo_h);
            if (flangia_h > 0)
                translate([0, 0, -flangia_h])
                    cylinder(d1 = flangia_d, d2 = flangia_d - 2 * flangia_h, h = flangia_h);
        }
        translate([0, 0, -piastrina - eps]) linear_extrude(piastrina + 2 * eps) keyhole_2d();
        translate([0, 0, -corpo_h + fondo - eps])
            linear_extrude(corpo_h - fondo - piastrina + eps) tasca_2d();
        if (gole && incasso >= 4)
            for (z = [flangia_h + 2.5 : 3 : corpo_h - 1.5])
                translate([0, 0, -z]) rotate_extrude() translate([corpo_d / 2, 0]) circle(d = 1);
        // face edge chamfer against elephant's foot (the flange is already chamfered)
        if (smusso > 0 && flangia_h == 0)
            rotate_extrude() polygon([[corpo_d / 2 - smusso - eps, eps], [corpo_d / 2 + eps, eps],
                                      [corpo_d / 2 + eps, -smusso - eps]]);
        // back edge: the body's, or the flange's when there is no body below it
        if (smusso > 0) {
            r_retro = incasso > 0 ? corpo_d / 2 : flangia_d / 2;
            translate([0, 0, -corpo_h])
                rotate_extrude() polygon([[r_retro - smusso - eps, -eps], [r_retro + eps, -eps],
                                          [r_retro + eps, smusso + eps]]);
        }
        if (fissaggio == 1)
            for (s = [-1, 1]) translate([s * interasse / 2, 0, 0]) {
                translate([0, 0, -corpo_h - eps]) cylinder(d = vite_foro, h = corpo_h + 2 * eps);
                translate([0, 0, -svasatura])
                    cylinder(d1 = vite_foro, d2 = viti_testa + 0.4, h = svasatura + eps);
            }
        // "up" arrow, above the slot
        translate([0, y_blocco + asola_w / 2 + 1, -0.4])
            linear_extrude(0.4 + eps) polygon([[-1.2, 0], [1.2, 0], [0, 3]]);
    }
}

// ---------- preview: hanging, cut in half ----------
module vite() {
    translate([0, y_blocco, 0]) {
        translate([0, 0, -piastrina - gioco - testa_h]) cylinder(d = testa_d, h = testa_h);
        translate([0, 0, -piastrina - gioco]) cylinder(d = gambo_d, h = piastrina + gioco + 6);
    }
}

lato = max(corpo_d, flangia_d) + 14;

module legno() {
    // open bottom: drawn 3 mm deeper than the minimum
    foro_h = foro_min + (fondo == 0 ? 3 : 0);
    difference() {
        translate([-lato / 2, -lato / 2, -flangia_h - 18]) cube([lato, lato, 18]);
        translate([0, 0, -flangia_h - foro_h]) cylinder(d = corpo_d, h = foro_h + eps);
    }
}

if (vista == 0) {
    // print orientation: face on the bed
    mirror([0, 0, 1]) hanger();
} else {
    // Y up, wall behind
    rotate([90, 0, 0]) difference() {
        union() {
            color("orange") hanger();
            color("silver") vite();
            color("burlywood") legno();
            color("lightgray") translate([-lato / 2, -lato / 2, 0.3]) cube([lato, lato, 4]);
        }
        translate([-60, -60, -60]) cube([60, 120, 120]);
    }
}
