// =====================================================================
//  DOG FOOD SPATULA  (v1)
// =====================================================================
//  Spatula to scoop wet dog food out of cans and pouches: a dished
//  scoop with a thin flat tip to scrape the bottom of the can, a flat
//  handle with raised text and a paw at the end with raised pads.
//
//  SHAPE  (X = length, paw at -X, scoop at +X; flat back on z = 0)
//    paw + handle are manico_h thick; a ramp brings the body up to
//    paletta_h under the scoop, where a dish is carved into the top.
//    The dish is open at the tip: the tip edge is fondo thick in the
//    middle, so it scrapes flat surfaces.
//    The text reads from the scoop to the paw (two lines, either can be
//    empty). Pads and text stand rilievo above the top surface.
//
//  TWO COLOURS
//    parte = 1 (body) and parte = 2 (pads + text) export the two pieces
//    in the same coordinates: load both in the slicer as one object
//    with two parts and give each its filament.
//
//  PRINT NOTES
//    - Flat back on the bed, no supports, no bridges.
//    - PETG (or PLA for a quick prototype). FDM layer lines trap food:
//      wash right after use; for daily food use print in a food-safe
//      filament and keep it out of the dishwasher if PLA.
//    - Fonts: OpenRSCAD only has Liberation Sans; in OpenSCAD any
//      installed font works (e.g. "Pacifico" for the script line).
//
//  STATUS: geometry checked (OpenRSCAD); not printed yet.
// =====================================================================

/* [Size] */
lunghezza   = 185;    // total length, paw to tip, mm
manico_w    = 17;     // handle width, mm
manico_h    = 4;      // handle and paw thickness, mm

/* [Scoop] */
paletta_l   = 60;     // scoop length, from the end of the handle to the tip, mm
paletta_w   = 38;     // scoop width at the tip, mm
paletta_h   = 6;      // scoop thickness at the rim, mm
punta_ang   = 12;     // [0:1:30] slant of the tip edge, degrees (0 = square)
punta_r     = 4;      // tip corner radius, mm
incavo_l    = 48;     // dish length from the tip, mm
fondo       = 1.6;    // dish floor at the tip = scraping edge thickness, mm
bordo       = 1.8;    // dish side wall thickness, mm

/* [Paw] */
zampa_d     = 32;     // palm diameter, mm
dita_d      = 13;     // toe diameter, mm

/* [Text] */
testo1      = "Buon";        // first line (empty = none)
testo2      = "APPETITO";    // second line (empty = none)
testo1_size = 6;             // first line font size, mm
testo2_size = 5.5;           // second line font size, mm
font1       = "Liberation Sans:style=Bold Italic";
font2       = "Liberation Sans:style=Bold";
testo_x     = 0;             // shift the text along the handle, mm (+ = towards the scoop)

/* [Decorations] */
rilievo     = 0.8;    // height of pads and text above the surface, mm (0 = none)
smusso      = 0.4;    // inset of the first layers against elephant's foot, mm (0 = none)

/* [Export] */
parte       = 0;      // [0:Tutto, 1:Corpo, 2:Decorazioni]

/* [Hidden] */
$fn = 64;
eps = 0.01;

zampa_x   = zampa_d / 2 + 7;                 // palm centre, from the paw end
dita_r    = zampa_d / 2 + 2;                 // toe centres distance from the palm centre
dita_ang  = [-68, -24, 24, 68];              // toe positions around the paw end, degrees
x_testa   = lunghezza - paletta_l;           // handle end = scoop start
rampa     = 14;                              // length of the thickness ramp, mm
incavo_d  = paletta_h - fondo;               // dish depth at the tip
// usable stretch of handle for the text
testo_da  = zampa_x + zampa_d / 2 + 3;
testo_a   = x_testa - rampa / 2 - 3;

assert(paletta_w >= manico_w, "paletta_w must be at least manico_w");
assert(paletta_h >= manico_h, "paletta_h must be at least manico_h");
assert(fondo > 0 && fondo < paletta_h, "fondo must be between 0 and paletta_h");
assert(incavo_l < paletta_l + rampa, "incavo_l reaches past the ramp: reduce it");
assert(testo_a > testo_da, "no room for the text: raise lunghezza or reduce paletta_l");

echo(str("spatula ", lunghezza, " x ", 2 * (dita_r * sin(max(dita_ang)) + dita_d / 2), " mm (paw), scoop ",
         paletta_w, " mm wide; text area ", testo_a - testo_da, " x ", manico_w, " mm"));

// ---------- 2D ----------
// k = inset: every outline is a union of hulls of circles shrunk by k.
// No offset(): on the paw outline it gives non-manifold extrusions in
// OpenRSCAD 0.14 for some sizes.
module zampa_2d(k = 0) {
    translate([zampa_x, 0]) circle(d = zampa_d - 2 * k);
    // each toe joined to the palm by a web: no deep notch between them
    for (a = dita_ang) hull() {
        translate([zampa_x - dita_r * cos(a), dita_r * sin(a)]) circle(d = dita_d - 2 * k);
        translate([zampa_x, 0]) circle(d = dita_d * 0.7 - 2 * k);
    }
}

module manico_2d(k = 0) {
    hull() {
        translate([zampa_x, 0]) circle(d = manico_w - 2 * k);
        translate([x_testa, 0]) circle(d = manico_w - 2 * k);
    }
}

// extra > 0 stretches the tip forward (used to open the dish at the tip)
module paletta_2d(k = 0, extra = 0) {
    hull() {
        translate([x_testa, 0]) circle(d = manico_w - 2 * k);
        for (s = [-1, 1]) {
            yc = s * (paletta_w / 2 - punta_r);
            // tip edge slanted: the +Y corner is the furthest
            xc = lunghezza - punta_r - (paletta_w / 2 - yc) * tan(punta_ang) / 2 + extra;
            translate([xc, yc]) circle(r = punta_r - k);
        }
    }
}

module sagoma_2d(k = 0) {
    zampa_2d(k);
    manico_2d(k);
    paletta_2d(k);
}

// ---------- 3D ----------
// thickness profile along X: manico_h, ramp, paletta_h
module profilo() {
    rotate([90, 0, 0]) linear_extrude(200, center = true)
        polygon([[-5, -1], [lunghezza + 10, -1], [lunghezza + 10, paletta_h],
                 [x_testa + rampa / 2, paletta_h], [x_testa - rampa / 2, manico_h],
                 [-5, manico_h]]);
}

module incavo() {
    intersection() {
        // side walls stay bordo thick, the tip stays open
        translate([0, 0, -1]) linear_extrude(paletta_h + 2)
            paletta_2d(k = bordo, extra = 2 * bordo + 1);
        // shallow ellipsoid: deepest at the tip, flat-ish across the width
        translate([lunghezza, 0, paletta_h])
            scale([incavo_l, paletta_w * 0.8, incavo_d]) sphere(r = 1, $fn = 128);
    }
}

module corpo() {
    difference() {
        intersection() {
            union() {
                translate([0, 0, smusso]) linear_extrude(paletta_h) sagoma_2d();
                if (smusso > 0)
                    linear_extrude(smusso + eps) sagoma_2d(k = smusso);
            }
            profilo();
        }
        incavo();
    }
}

module cuscinetti_2d() {
    // palm pad: rounded triangle, wide towards the handle
    hull() {
        for (s = [-1, 1]) translate([zampa_x + 2.5, s * 5]) circle(d = 8);
        translate([zampa_x - 5, 0]) circle(d = 5);
    }
    for (a = dita_ang)
        translate([zampa_x - (dita_r + 0.5) * cos(a), (dita_r + 0.5) * sin(a)])
            circle(d = dita_d * 0.58);
}

module testo_2d() {
    gap = 1.2;   // between the two lines
    h1  = testo1 == "" ? 0 : testo1_size;
    h2  = testo2 == "" ? 0 : testo2_size;
    // reads from the scoop to the paw: letters' top towards -Y
    translate([(testo_da + testo_a) / 2 + testo_x, 0]) rotate(180) {
        if (h1 > 0)
            translate([0, h2 > 0 ? gap / 2 : -h1 / 2])
                text(testo1, size = testo1_size, font = font1, halign = "center", valign = "bottom");
        if (h2 > 0)
            translate([0, h1 > 0 ? -gap / 2 : h2 / 2])
                text(testo2, size = testo2_size, font = font2, halign = "center", valign = "top");
    }
}

module decorazioni() {
    if (rilievo > 0)
        translate([0, 0, manico_h - eps]) linear_extrude(rilievo + eps) {
            cuscinetti_2d();
            // text longer than the handle is cut 1 mm from its edges
            intersection() {
                testo_2d();
                manico_2d(k = 1);
            }
        }
}

translate([-lunghezza / 2, 0, 0]) {
    if (parte != 2) color("limegreen") corpo();
    if (parte != 1) color("plum") decorazioni();
}
