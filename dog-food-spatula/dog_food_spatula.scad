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
//    middle, so it scrapes flat surfaces. The sides slope gently into
//    the floor (scivolo_lati wide, S profile: no edge at the rim nor
//    where it meets the floor).
//    The top outer edges are rounded (fillet) all around, ramp included.
//    The text reads from the scoop to the paw (two lines, either can be
//    empty). Pads and text stand rilievo above the top surface.
//
//  TWO COLOURS
//    parte = 1 (body) and parte = 2 (pads + text) export the two pieces
//    in the same coordinates: load both in the slicer as one object
//    with two parts and give each its filament.
//
//  PRINT NOTES
//    - Flat back on the bed, no supports, no bridges. The bottom edge
//      is chamfered (chamfer) against elephant's foot, except the scoop
//      tip, which stays square so the scraping edge keeps fondo.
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
fondo       = 0.7;    // dish floor at the tip = scraping edge thickness, mm
bordo       = 1.8;    // dish rim width on top of the side walls, mm
scivolo_lati = 9;     // [0:0.5:14] width of the gentle slope from the rim down to the dish floor, on each side, mm (0 = vertical walls)

/* [Paw] */
zampa_d     = 32;     // palm diameter, mm
dita_d      = 13;     // toe diameter, mm

/* [Text] */
testo1      = "LA TRIBÙ";      // first line (empty = none)
testo2      = "DI SAMMY ODV";  // second line (empty = none)
testo1_size = 5;             // first line font size, mm
testo2_size = 5;             // second line font size, mm
font1       = "Liberation Sans:style=Bold Italic";
font2       = "Liberation Sans:style=Bold";
testo_x     = 0;             // shift the text along the handle, mm (+ = towards the scoop)

/* [Decorations] */
rilievo     = 0.24;   // height of pads and text above the surface, mm (0 = none)
chamfer     = 0.6;    // [0:0.1:1.5] 45 degree chamfer along the bottom edge (not the scoop tip), mm (0 = none)
fillet      = 1.5;    // [0:0.25:2.5] rounding of the top outer edges, for the grip, mm (0 = none)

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
// x of the tip corner centre on side s: the tip edge is slanted, +Y furthest
function xc_punta(s) = lunghezza - punta_r - (paletta_w / 2 - s * (paletta_w / 2 - punta_r)) * tan(punta_ang) / 2;
x0        = x_testa - rampa / 2;             // ramp start (top at manico_h)
x1        = x_testa + rampa / 2;             // ramp end (top at paletta_h)
// X bands with a planar top: [from, to, height at from, height at to]
bande     = [[-20, x0, manico_h, manico_h], [x0, x1, manico_h, paletta_h],
             [x1, lunghezza + 20, paletta_h, paletta_h]];
// usable stretch of handle for the text
testo_da  = zampa_x + zampa_d / 2 + 3;
testo_a   = x_testa - rampa / 2 - 3;

assert(paletta_w >= manico_w, "paletta_w must be at least manico_w");
assert(paletta_h >= manico_h, "paletta_h must be at least manico_h");
assert(fondo > 0 && fondo < paletta_h, "fondo must be between 0 and paletta_h");
assert(incavo_l < paletta_l + rampa, "incavo_l reaches past the ramp: reduce it");
assert(bordo + scivolo_lati <= paletta_w / 2 - 1, "scivolo_lati too wide for paletta_w");
assert(chamfer + fillet <= manico_h, "chamfer + fillet must fit in manico_h");
assert(fillet < punta_r && chamfer < punta_r, "fillet and chamfer must be smaller than punta_r");
assert(zampa_x + zampa_d / 2 < x0, "the paw reaches the ramp: raise lunghezza");
assert(testo_a > testo_da, "no room for the text: raise lunghezza or reduce paletta_l");

echo(str("spatula ", lunghezza, " x ", 2 * (dita_r * sin(max(dita_ang)) + dita_d / 2), " mm (paw), scoop ",
         paletta_w, " mm wide; text area ", testo_a - testo_da, " x ", manico_w, " mm"));

// ---------- 2D ----------
// k = inset: every outline is a union of hulls of circles shrunk by k.
// No offset(): on the paw outline it gives non-manifold extrusions in
// OpenRSCAD 0.14 for some sizes.

module manico_2d(k = 0) {
    hull() {
        translate([zampa_x, 0]) circle(d = manico_w - 2 * k);
        translate([x_testa, 0]) circle(d = manico_w - 2 * k);
    }
}

// extra > 0 moves the tip corners forward (keeps the tip edge un-inset)
module paletta_2d(k = 0, extra = 0) {
    hull() {
        translate([x_testa, 0]) circle(d = manico_w - 2 * k);
        for (s = [-1, 1])
            translate([xc_punta(s) + extra, s * (paletta_w / 2 - punta_r)]) circle(r = punta_r - k);
    }
}

// the outline as convex pieces: palm, toes, handle, scoop
n_pezzi = len(dita_ang) + 3;
module pezzo_2d(i, k = 0) {
    if (i == 0)
        translate([zampa_x, 0]) circle(d = zampa_d - 2 * k);
    else if (i <= len(dita_ang))
        // toe joined to the palm by a web: no deep notch between them
        hull() {
            a = dita_ang[i - 1];
            translate([zampa_x - dita_r * cos(a), dita_r * sin(a)]) circle(d = dita_d - 2 * k);
            translate([zampa_x, 0]) circle(d = dita_d * 0.7 - 2 * k);
        }
    else if (i == len(dita_ang) + 1)
        manico_2d(k);
    else
        // the tip is never inset: no chamfer or fillet on the scraping edge
        paletta_2d(k, extra = k);
}

module fetta_2d(i, b, k) {
    intersection() {
        pezzo_2d(i, k);
        translate([bande[b][0], -100]) square([bande[b][1] - bande[b][0], 200]);
    }
}

// piece i inside band b: hull of its slices. Bottom: chamfer; top:
// quarter-round fillet, the slices sheared to follow the band's top plane
module pezzo_3d(i, b) {
    xa = bande[b][0];
    sl = (bande[b][3] - bande[b][2]) / (bande[b][1] - xa);   // top slope
    hull() {
        linear_extrude(eps) fetta_2d(i, b, chamfer);
        translate([0, 0, chamfer]) linear_extrude(eps) fetta_2d(i, b, 0);
        for (a = [0 : 15 : 90]) {
            dz = -fillet + fillet * sin(a) - eps;
            multmatrix([[1, 0, 0, 0], [0, 1, 0, 0],
                        [sl, 0, 1, bande[b][2] - sl * xa + dz], [0, 0, 0, 1]])
                linear_extrude(eps) fetta_2d(i, b, fillet * (1 - cos(a)));
        }
    }
}

// ---------- 3D ----------
// The dish is a depth map turned into one polyhedron (no hull: in the
// viewer's WASM engine hulls of thin slices can come out inside-out and
// the boolean silently fails). Depth = the ellipsoid (deepest at the
// tip) times an S ramp (smoothstep) over scivolo_lati from each rim:
// flat where it leaves the rim, blending into the floor with no edge.
function smooth(t) = let(u = min(max(t, 0), 1)) u * u * (3 - 2 * u);
// outer half width of the scoop on side s (+1 / -1) at x
function semilarghezza(x, s) =
    let(xa = x_testa, xb = xc_punta(s), ya = manico_w / 2, yb = paletta_w / 2)
    x <= xa ? ya : x >= xb ? yb : ya + (yb - ya) * (x - xa) / (xb - xa);
function profondita(x, y, hw) =
    let(e = 1 - pow((x - lunghezza) / incavo_l, 2) - pow(y / (paletta_w * 0.8), 2),
        lato = hw - abs(y))
    incavo_d * sqrt(max(e, 0)) * (scivolo_lati > 0 ? smooth(lato / scivolo_lati) : 1);

module incavo() {
    nx = 72; ny = 49;
    xs = [for (i = [0 : nx - 1]) lunghezza - incavo_l + (incavo_l + 2) * i / (nx - 1)];
    // bottom surface (slightly above the top where the depth is 0, so
    // the cutter never shares a face with the body), then the lid
    fondo_pts = [for (x = xs) let(hp = semilarghezza(x, 1) - bordo, hn = semilarghezza(x, -1) - bordo)
                 for (j = [0 : ny - 1]) let(y = -hn + (hp + hn) * j / (ny - 1))
                     [x, y, paletta_h + 0.01 - profondita(x, y, y >= 0 ? hp : hn)]];
    tetto_pts = [for (q = fondo_pts) [q[0], q[1], paletta_h + 1]];
    n = nx * ny;
    b = function(i, j) i * ny + j;
    t = function(i, j) n + i * ny + j;
    polyhedron(concat(fondo_pts, tetto_pts), concat(
        [for (i = [0 : nx - 2], j = [0 : ny - 2], f = [[b(i, j), b(i + 1, j), b(i + 1, j + 1)],
                                                       [b(i, j), b(i + 1, j + 1), b(i, j + 1)]]) f],
        [for (i = [0 : nx - 2], j = [0 : ny - 2]) [t(i, j), t(i, j + 1), t(i + 1, j + 1), t(i + 1, j)]],
        [for (i = [0 : nx - 2]) [b(i, 0), t(i, 0), t(i + 1, 0), b(i + 1, 0)]],
        [for (i = [0 : nx - 2]) [b(i, ny - 1), b(i + 1, ny - 1), t(i + 1, ny - 1), t(i, ny - 1)]],
        [for (j = [0 : ny - 2]) [b(0, j), b(0, j + 1), t(0, j + 1), t(0, j)]],
        [for (j = [0 : ny - 2]) [b(nx - 1, j), t(nx - 1, j), t(nx - 1, j + 1), b(nx - 1, j + 1)]]));
}

module corpo() {
    difference() {
        // convex pieces cut in X bands; the paw only lives in the first.
        // (explicit union: with lazy-union the for would be intersected)
        union() for (i = [0 : n_pezzi - 1], b = [0 : len(bande) - 1])
            if (b == 0 || i > len(dita_ang)) pezzo_3d(i, b);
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
            // text wider than the flat top of the handle is cut where the fillet starts
            intersection() {
                testo_2d();
                manico_2d(k = fillet);
            }
        }
}

translate([-lunghezza / 2, 0, 0]) {
    if (parte != 2) color("limegreen") corpo();
    if (parte != 1) color("plum") decorazioni();
}
