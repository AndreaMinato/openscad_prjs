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
//    The scoop is asymmetric, made to get food out of the bottom of a
//    can: the -Y side runs straight on from the handle (it scrapes the
//    can wall), the +Y side flares out in a concave curve, and the tip
//    is slanted (punta_ang) so the straight side's corner, nearly sharp
//    (punta_r_dritto), reaches into the corner between wall and bottom.
//    The dish is deepest along the tip and open on the tip, whose edge
//    is fondo thick, so it scrapes. The straight side keeps a low lip
//    (bordo_dritto thick at the tip, sloping into the floor over
//    scivolo_dritto). On the curved side a full rim (bordo) slopes
//    gently into the floor (scivolo_lati wide). Both slopes have an S
//    profile: no edge at the rim nor where they meet the floor.
//    The top outer edges are rounded (fillet) all around, ramp included.
//    The paw is traced from the photo of the original spatula: the handle
//    flares into the palm, the toes are merged into it, and the outline
//    is a chain of tangent arcs (see zampa_pts). Everything scales with
//    zampa_w.
//    The text reads from the scoop to the paw (two lines, either can be
//    empty). Pads and text stand rilievo above the top surface.
//
//  TWO COLOURS
//    parte = 1 (body) and parte = 2 (pads + text) export the two pieces
//    in the same coordinates: load both in the slicer as one object
//    with two parts and give each its filament.
//      ./export.sh dog-food-spatula/variants/bicolore.txt
//    writes both (corpo.stl, decorazioni.stl) in export/bicolore/.
//
//  PRINT NOTES
//    - Flat back on the bed, no supports, no bridges. The bottom edge
//      is chamfered (chamfer) against elephant's foot, except the scoop
//      tip and straight side, which stay square so the scraping edges
//      keep fondo (the chamfer fades out along the straight side).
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
paletta_l   = 60;     // scoop length, from the end of the handle to the furthest tip corner, mm
paletta_w   = 34;     // scoop width at the tip, from the straight side to the curved side, mm
paletta_h   = 6;      // scoop thickness at the rim, mm
punta_ang   = 33;     // [5:1:45] slant of the tip edge, degrees (the straight side's corner is the furthest)
punta_r     = 4;      // tip corner radius on the curved side, mm
punta_r_dritto = 1;   // tip corner radius on the straight side (into the corner of the can), mm
incavo_l    = 42;     // dish length, measured back from the tip edge, mm
fondo       = 0.7;    // dish floor along the tip = scraping edge thickness, mm
bordo       = 1.8;    // dish rim width along the curved side, mm
scivolo_lati = 9;     // [0:0.5:14] width of the gentle slope from the curved rim down to the dish floor, mm (0 = vertical wall)
bordo_dritto = 2.5;   // [0.5:0.1:6] thickness of the straight side's edge at the tip, mm (fondo = open like the tip, paletta_h = full rim)
scivolo_dritto = 5;   // [0.5:0.5:10] width of the slope from the straight side's edge down to the dish floor, mm

/* [Paw] */
zampa_w     = 30;     // paw width across the outer toes, mm (the original is 1.8 times the handle)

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

x_testa   = lunghezza - paletta_l;           // handle end = scoop start
rampa     = 14;                              // length of the thickness ramp, mm
incavo_d  = paletta_h - fondo;               // dish depth at the tip
x0        = x_testa - rampa / 2;             // ramp start (top at manico_h)
x1        = x_testa + rampa / 2;             // ramp end (top at paletta_h)
hw0       = manico_w / 2;                    // straight side at y = -hw0
y_B       = paletta_w - hw0;                 // curved side at full width
x_B       = lunghezza - paletta_w * tan(punta_ang);   // tip edge meets the full width
x_inizio  = x1;                              // scoop outline starts at the end of the ramp
x_incavo  = lunghezza - incavo_l / cos(punta_ang);    // dish start along the straight side
// Paw outline, traced from the photo: circles in units of zampa_w, x from
// the paw end, y >= 0 (the other half is mirrored).
spalla    = [0.7987, 0.0463] * zampa_w;      // palm shoulder, where the handle flares into
spalla_r  = 0.3419 * zampa_w;
dito_e    = [0.4725, 0.2615] * zampa_w;      // outer toe
dito_e_r  = 0.2385 * zampa_w;
dito_i    = [0.1884, 0.1428] * zampa_w;      // inner toe
dito_i_r  = 0.1884 * zampa_w;
svaso_r   = 0.3274 * zampa_w;                // concave flare between handle and palm
x_manico  = spalla.x + sqrt(max(0, pow(svaso_r + spalla_r, 2)
                                   - pow(manico_w / 2 + svaso_r - spalla.y, 2)));  // paw end, handle start
// X bands with a planar top: [from, to, height at from, height at to].
// Short bands over the scoop: each piece is the hull of its band, so the
// concave curved side is followed chord by chord.
passo     = 3;
n_fasce   = ceil((lunghezza - x1) / passo);
bande     = concat([[x_manico, x0, manico_h, manico_h], [x0, x1, manico_h, paletta_h]],
                   [for (i = [0 : n_fasce - 1])
                       [x1 + i * passo, i == n_fasce - 1 ? lunghezza + 20 : x1 + (i + 1) * passo,
                        paletta_h, paletta_h]]);
// usable stretch of handle for the text
testo_da  = x_manico + 3;
testo_a   = x_testa - rampa / 2 - 3;

assert(paletta_w >= manico_w, "paletta_w must be at least manico_w");
assert(x_B > x1 + 10, "the tip slant eats the scoop: reduce punta_ang or paletta_w, or raise paletta_l");
assert(x_incavo > x1, "the dish reaches the ramp: reduce incavo_l");
assert(paletta_h >= manico_h, "paletta_h must be at least manico_h");
assert(fondo > 0 && fondo < paletta_h, "fondo must be between 0 and paletta_h");
assert(bordo + scivolo_lati <= paletta_w - 4, "scivolo_lati too wide for paletta_w");
assert(bordo_dritto >= fondo && bordo_dritto <= paletta_h, "bordo_dritto must be between fondo and paletta_h");
assert(chamfer + fillet <= manico_h, "chamfer + fillet must fit in manico_h");
assert(manico_w / 2 < spalla.y + spalla_r, "zampa_w must be at least 1.3 times manico_w");
assert(x_manico < x0, "the paw reaches the ramp: raise lunghezza");
assert(testo_a > testo_da, "no room for the text: raise lunghezza or reduce paletta_l");

echo(str("spatula ", lunghezza, " x ", zampa_w, " mm (paw), scoop ",
         paletta_w, " mm wide; text area ", testo_a - testo_da, " x ", manico_w, " mm"));

// ---------- 2D ----------
// k = inset. Every outline is computed, without offset(): on the paw it
// gave non-manifold extrusions in OpenRSCAD 0.14 for some sizes.

// full width up to the end of the ramp: the scoop starts there, so no
// scoop piece goes through the ramp's sheared slices (in the viewer's
// WASM engine a sheared hull of the scoop could come out inside-out)
module manico_2d(k = 0) {
    hull() {
        translate([x_manico, k - hw0]) square([1, manico_w - 2 * k]);
        translate([x1, 0]) circle(d = manico_w - 2 * k);
    }
}

// Chains of tangent arcs: convex circles joined by concave arcs of radius
// R. An inset by k keeps the centres: convex radii shrink by k, concave
// ones grow by k, so it is exact and has the same number of points.
// Centre of the concave arc touching circles (A, ra) and (B, rb) from outside:
function valle(A, ra, B, rb, R) =
    let(D = norm(B - A), u = (B - A) / D, t = (pow(ra + R, 2) - pow(rb + R, 2) + D * D) / (2 * D))
    A + t * u + sqrt(pow(ra + R, 2) - t * t) * [u.y, -u.x];
// arc around C from the direction of P to that of Q, without its first point
function tratto(C, r, P, Q, n = 16) =
    let(a = atan2(P.y - C.y, P.x - C.x), d0 = atan2(Q.y - C.y, Q.x - C.x) - a,
        d = d0 > 180 ? d0 - 360 : d0 < -180 ? d0 + 360 : d0)
    [for (i = [1 : n]) C + r * [cos(a + d * i / n), sin(a + d * i / n)]];
// half outline (y >= 0) plus its mirror image; the last point is on the axis
function specchia(pts) = concat(pts, [for (i = [len(pts) - 2 : -1 : 0]) [pts[i].x, -pts[i].y]]);

// paw, counter-clockwise from the handle
function zampa_pts(k) =
    let(R1 = 0.0805 * zampa_w, R2 = 0.0484 * zampa_w, R3 = 0.0245 * zampa_w,   // valleys
        S  = [x_manico, manico_w / 2 + svaso_r],
        V1 = valle(spalla, spalla_r, dito_e, dito_e_r, R1),
        V2 = valle(dito_e, dito_e_r, dito_i, dito_i_r, R2),
        V3 = [dito_i.x - sqrt(pow(dito_i_r + R3, 2) - pow(dito_i.y, 2)), 0])
    specchia(concat([[x_manico, manico_w / 2 - k]],
        tratto(S, svaso_r + k, [S.x, 0], spalla),
        tratto(spalla, spalla_r - k, S, V1),
        tratto(V1, R1 + k, spalla, dito_e),
        tratto(dito_e, dito_e_r - k, V1, V2),
        tratto(V2, R2 + k, dito_e, dito_i),
        tratto(dito_i, dito_i_r - k, V2, V3),
        tratto(V3, R3 + k, dito_i, V3 + [1, 0])));

// palm pad: two lobes towards the handle, one towards the toes
function palmo_pts() =
    let(A = [0.7557, 0.1677] * zampa_w, ra = 0.1071 * zampa_w,
        B = [0.5684, 0] * zampa_w, rb = 0.1099 * zampa_w,
        Rl = 0.4313 * zampa_w, Rt = 0.2928 * zampa_w,
        L = valle(A, ra, B, rb, Rl),
        T = [A.x + sqrt(pow(ra + Rt, 2) - pow(A.y, 2)), 0])
    specchia(concat([[T.x - Rt, 0]],
        tratto(T, Rt, T - [1, 0], A),
        tratto(A, ra, T, L),
        tratto(L, Rl, A, B),
        tratto(B, rb, L, B - [1, 0])));

function smooth(t) = let(u = min(max(t, 0), 1)) u * u * (3 - 2 * u);
function unit(v) = v / norm(v);

// curved side: tangent to the handle at the end of the ramp, full width at x_B
function curva_t(x) = min(max((x - x1) / (x_B - x1), 0), 1);
function lato_curvo(x) = hw0 + (y_B - hw0) * pow(curva_t(x), 2);
function lato_curvo_d(x) = 2 * (y_B - hw0) * curva_t(x) / (x_B - x1);
function lato_curvo_k(x, k) = lato_curvo(x) - k * sqrt(1 + pow(lato_curvo_d(x), 2));
// tip edge, from the straight side's corner (x = lunghezza) backwards
function y_punta(x) = -hw0 + (lunghezza - x) / tan(punta_ang);
// straight side inset: the chamfer (sotto) fades out over 10 mm after
// the handle, as the dish starts thinning that edge
function k_dritto(x, k, sotto) = sotto ? k * (1 - smooth((x - x1) / 10)) : k;

// x where the inset curved side meets the tip edge
function x_spigolo(k, lo = x1, hi = lunghezza, n = 40) =
    let(m = (lo + hi) / 2)
    n == 0 ? m : lato_curvo_k(m, k) > y_punta(m) ? x_spigolo(k, lo, m, n - 1)
                                                 : x_spigolo(k, m, hi, n - 1);

// arc of radius r rounding corner P; d1, d2 = unit directions of the two
// edges away from P; from the d1 side to the d2 side
function arco(P, d1, d2, r, n = 12) =
    let(phi = acos(d1 * d2) / 2, C = P + r / sin(phi) * unit(d1 + d2),
        T1 = P + r / tan(phi) * d1, T2 = P + r / tan(phi) * d2,
        a1 = atan2(T1.y - C.y, T1.x - C.x), a2 = atan2(T2.y - C.y, T2.x - C.x),
        da = let(d = a2 - a1) d > 180 ? d - 360 : d < -180 ? d + 360 : d)
    [for (i = [0 : n]) C + r * [cos(a1 + da * i / n), sin(a1 + da * i / n)]];

// scoop outline, counter-clockwise: straight side, corner A, tip edge,
// corner B, curved side. The tip edge is never inset (no chamfer or
// fillet on the scraping edge).
function paletta_pts(k, sotto) =
    let(sa = sin(punta_ang), ca = cos(punta_ang),
        kA = k_dritto(lunghezza, k, sotto),
        A = [lunghezza - kA * tan(punta_ang), -hw0 + kA],
        arcoA = arco(A, [-1, 0], [-sa, ca], punta_r_dritto),
        xb = x_spigolo(k), B = [xb, y_punta(xb)],
        arcoB = arco(B, [sa, -ca], unit([-1, -lato_curvo_d(xb)]), punta_r),
        xa_fine = arcoA[0].x, xb_fine = arcoB[len(arcoB) - 1].x)
    concat([for (i = [0 : 15]) let(x = x_inizio + (xa_fine - x_inizio) * i / 16)
                [x, -hw0 + k_dritto(x, k, sotto)]],
           arcoA, arcoB,
           [for (i = [1 : 48]) let(x = xb_fine - (xb_fine - x_inizio) * i / 48)
                [x, lato_curvo_k(x, k)]]);

// the rest of the body as 2D pieces: handle, scoop
module pezzo_2d(i, k = 0, sotto = false) {
    if (i == 0) manico_2d(k);
    else polygon(paletta_pts(k, sotto));
}

module fetta_2d(i, b, k, sotto = false) {
    intersection() {
        pezzo_2d(i, k, sotto);
        translate([bande[b][0], -100]) square([bande[b][1] - bande[b][0], 200]);
    }
}

// piece i inside band b: hull of its slices. Bottom: chamfer; top:
// quarter-round fillet, the slices sheared to follow the band's top plane
module pezzo_3d(i, b) {
    xa = bande[b][0];
    sl = (bande[b][3] - bande[b][2]) / (bande[b][1] - xa);   // top slope
    hull() {
        linear_extrude(eps) fetta_2d(i, b, chamfer, sotto = true);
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
// The paw is one polyhedron: rings of the same outline at growing heights
// (chamfer, side, quarter-round fillet), closed by two fans of triangles.
module zampa() {
    anelli = concat(chamfer > 0 ? [[0, chamfer]] : [[0, 0]],
                    chamfer > 0 && chamfer + fillet < manico_h ? [[chamfer, 0]] : [],
                    fillet > 0 ? [for (a = [0 : 15 : 90]) [manico_h - fillet + fillet * sin(a), fillet * (1 - cos(a))]]
                               : [[manico_h, 0]]);
    m = len(anelli);
    n = len(zampa_pts(0));
    centro = [0.45 * zampa_w, 0];            // sees the whole outline
    v = function(j, i) j * n + i % n;
    polyhedron(concat([for (q = anelli, p = zampa_pts(q[1])) [p.x, p.y, q[0]]],
                      [[centro.x, 0, 0], [centro.x, 0, manico_h]]), concat(
        [for (j = [0 : m - 2], i = [0 : n - 1], f = [[v(j, i), v(j + 1, i), v(j + 1, i + 1)],
                                                     [v(j, i), v(j + 1, i + 1), v(j, i + 1)]]) f],
        [for (i = [0 : n - 1]) [m * n, v(0, i), v(0, i + 1)]],
        [for (i = [0 : n - 1]) [m * n + 1, v(m - 1, i + 1), v(m - 1, i)]]));
}

// The dish is a depth map turned into one polyhedron (no hull: in the
// viewer's WASM engine hulls of thin slices can come out inside-out and
// the boolean silently fails). Depth = an elliptic falloff behind the
// tip edge (deepest along the tip, incavo_l long) times an S ramp
// (smoothstep) over scivolo_lati from the curved rim, and scaled down
// near the straight side so its edge keeps bordo_dritto. Open on the tip.
function d_punta(x, y) = cos(punta_ang) * (lunghezza - x) + sin(punta_ang) * (-hw0 - y);
function bordo_curvo(x) = lato_curvo(min(x, x_B)) - bordo;
function profondita(x, y) =
    let(d = max(d_punta(x, y), 0), e = 1 - pow(d / incavo_l, 2), lato = bordo_curvo(x) - y,
        // depth fraction kept at the straight edge (1 = open)
        c0 = (paletta_h - bordo_dritto) / incavo_d)
    // the last 4 mm of the entrance eased in: the ellipse starts vertical
    incavo_d * sqrt(max(e, 0)) * smooth((incavo_l - d) / 4)
             * (scivolo_lati > 0 ? smooth(lato / scivolo_lati) : 1)
             * (1 - (1 - c0) * (1 - smooth((y + hw0) / scivolo_dritto)));

module incavo() {
    nx = 90; ny = 49;
    xs = [for (i = [0 : nx - 1]) x0 + (lunghezza + 2 - x0) * i / (nx - 1)];
    // bottom surface (slightly above the top where the depth is 0, so
    // the cutter never shares a face with the body), then the lid;
    // from 1 mm outside the straight side to the curved rim
    fondo_pts = [for (x = xs) let(y0 = -hw0 - 1, y1 = bordo_curvo(x))
                 for (j = [0 : ny - 1]) let(y = y0 + (y1 - y0) * j / (ny - 1))
                     [x, y, paletta_h + 0.01 - profondita(x, y)]];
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
        // (explicit union: with lazy-union the for would be intersected)
        union() {
            zampa();
            // handle and scoop, cut in X bands
            for (i = [0, 1], b = [0 : len(bande) - 1])
                if (i == 0 ? bande[b][0] < x1 + hw0 : bande[b][1] > x_inizio)
                    pezzo_3d(i, b);
        }
        incavo();
    }
}

module cuscinetti_2d() {
    polygon(palmo_pts());
    // toe pads: ovals leaning 5 degrees towards the handle's axis
    for (s = [-1, 1], d = [[0.4713, 0.3517, 0.1147, 0.0804], [0.2196, 0.1457, 0.1241, 0.0925]] * zampa_w)
        translate([d[0], s * d[1]]) rotate(-s * 5) scale([d[2], d[3]]) circle(r = 1);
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
