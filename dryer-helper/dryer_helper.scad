// =====================================================================
//  DRYER HELPER  (v2)
// =====================================================================
//  Anti-tangle plate for bed sheets in the washer / dryer.
//  Each sheet corner goes through the slots of one corner of the plate,
//  the middle of the sheet through the central cross: the sheet becomes
//  an open "parachute" instead of rolling into a wet burrito.
//
//  CHANGES FROM v1 (Onshape "dryer helper")
//    - slots per corner configurable (default 2 instead of 3): fewer
//      fabric layers squeezed together, the anchors dry better
//    - 1 mm chamfer on slot and cross edges: less wear on the fabric
//    - optional open slots (asole_aperte = true): side entry, quick hook-up
//    - 4 mm plate (v1 ~7 mm)
//
//  HOW TO USE
//    Thread each corner through the slots (over-under like a belt
//    buckle), push the middle of the sheet into the cross, load as usual.
//    variants/ab_test.txt exports the two versions to compare.
//
//  PRINT NOTES
//    - Print flat, no supports.
//    - PETG or ASA. NOT PLA: it softens at dryer temperatures.
//    - TPU works too: raise spessore_piastra to 5-6 mm.
//
//  STATUS: geometry checked (watertight, OpenRSCAD); not printed yet.
// =====================================================================

/* [Plate] */
lato              = 100;   // plate side in mm
angolo_lati       = 170;   // [150:1:180] angle of the concave sides (180 = straight)
spessore_piastra  = 4;     // plate thickness, mm
raggio_angoli     = 5;     // outer corner radius, mm

/* [Slots] */
n_asole           = 2;     // [1:1:4] slots per corner (v1 = 3)
larghezza_asola   = 5;     // slot width, mm
passo_asole       = 9;     // distance between slot axes, mm
dist_asola_est    = 52;    // distance of the outermost slot from the centre, mm
lungh_max_asola   = 38;    // max slot length, mm
margine_bordo     = 9;     // min material between slot end and plate edge, mm
smusso            = 1;     // chamfer on slot, cross and outer edges, mm

/* [Open slots] */
asole_aperte      = false; // each slot gets a side entry towards the edge
larghezza_gola    = 2.2;   // width of the side entry, mm

/* [Centre cross] */
croce_lungh       = 26;    // total length of each cross arm, mm
croce_larg        = 5.5;   // cross arm width, mm

/* [Hidden] */
$fn = 48;

// ------------------------------------------------------------
a       = lato / 2;
rientro = a * tan((180 - angolo_lati) / 2);
eps     = 0.01;

// distanze dal centro delle asole, dall'esterno verso l'interno
function dist_asola(i) = dist_asola_est - i * passo_asole;
// lunghezza asola: limitata dalla corda della piastra a quella distanza
function lungh_asola(r) =
    min(lungh_max_asola, 2 * (a * sqrt(2) - r - margine_bordo));

// ---------- 2D ----------
// contorno con raccordi calcolati a mano: offset(r) sui lati a 170°
// genera vertici quasi coincidenti e geometria non chiusa
function _unit(v) = v / norm(v);
function punti_angolo(R, n = 8) =
    let(P = [a, a],
        v_in  = _unit([a - rientro, 0] - P),   // verso il punto medio precedente
        v_out = _unit([0, a - rientro] - P),   // verso il punto medio successivo
        th = acos(v_in * v_out),
        t  = R / tan(th / 2),
        C  = P + (R / sin(th / 2)) * _unit(v_in + v_out),
        T1 = P + t * v_in, T2 = P + t * v_out,
        a1 = atan2(T1[1] - C[1], T1[0] - C[0]),
        a2 = atan2(T2[1] - C[1], T2[0] - C[0]),
        a2b = a2 < a1 ? a2 + 360 : a2)
    [for (j = [0 : n]) let(an = a1 + (a2b - a1) * j / n) C + R * [cos(an), sin(an)]];
function _rot(p, ang) = [p[0] * cos(ang) - p[1] * sin(ang), p[0] * sin(ang) + p[1] * cos(ang)];
function punti_contorno(R) = [
    for (k = [0:3]) each concat(
        [for (p = punti_angolo(R)) _rot(p, 90 * k)],
        [_rot([0, a - rientro], 90 * k)])
];
module contorno(ins = 0) {
    // ins = rientro uniforme approssimato (per lo smusso a gradini)
    s = (a - ins) / a;
    scale([s, s]) polygon(punti_contorno(raggio_angoli));
}

// piastra con bordo esterno smussato a gradini sottili
// (il contorno è concavo, quindi niente hull; a gradini da 0,25 mm
//  il risultato stampato è indistinguibile da uno smusso pieno)
passi_smusso = 4;
module piastra() {
    t = spessore_piastra;
    h = smusso / passi_smusso;
    translate([0, 0, smusso - eps]) linear_extrude(t - 2 * smusso + 2 * eps) contorno();
    for (j = [0 : passi_smusso - 1]) {
        ins = smusso - j * h;              // rientro del gradino
        translate([0, 0, j * h])                 linear_extrude(h + eps) contorno(ins);
        translate([0, 0, t - (j + 1) * h - eps]) linear_extrude(h + eps) contorno(ins);
    }
}

// ---------- 3D: tagli smussati ----------
// Un taglio smussato ha la forma di una clessidra: si allarga di "smusso"
// verso entrambe le facce. Non è convesso, quindi si costruisce come unione
// di tre hull: svasatura sotto, tratto dritto, svasatura sopra.
// I tagli sporgono 0,5 mm oltre le facce per non avere superfici coincidenti.

// asola (due semicerchi) di lunghezza l e larghezza w
module asola_smussata(l, w, t) {
    e = smusso + 0.5;
    module a_estremi() for (x = [-1, 1]) translate([x * (l - w) / 2, 0, 0]) children();
    hull() a_estremi() translate([0, 0, -0.5])
        cylinder(h = e, r1 = w / 2 + e, r2 = w / 2);
    hull() a_estremi() translate([0, 0, smusso - eps])
        cylinder(h = t - 2 * smusso + 2 * eps, r = w / 2);
    hull() a_estremi() translate([0, 0, t - smusso])
        cylinder(h = e, r1 = w / 2, r2 = w / 2 + e);
}

// fessura rettilinea (asole aperte): parte da x0 e prosegue per len
module fessura_smussata(x0, len, w, t) {
    e = smusso + 0.5;
    // sezione a trapezio estrusa lungo x
    module trapezio(z0, z1, w0, w1)
        hull() {
            translate([x0, -w0 / 2, z0]) cube([len, w0, eps]);
            translate([x0, -w1 / 2, z1 - eps]) cube([len, w1, eps]);
        }
    trapezio(-0.5, smusso, w + 2 * e, w);
    trapezio(smusso - eps, t - smusso + eps, w, w);
    trapezio(t - smusso, t + 0.5, w, w + 2 * e);
}

module tagli() {
    t = spessore_piastra;
    // asole
    for (k = [0:3]) rotate(45 + 90 * k)
        for (i = [0 : n_asole - 1]) {
            r = dist_asola(i);
            l = lungh_asola(r);
            translate([r, 0]) rotate(90) {
                asola_smussata(l, larghezza_asola, t);
                if (asole_aperte)
                    // fessura dall'estremità dell'asola fino oltre il bordo
                    fessura_smussata(l / 2 - larghezza_asola / 2, lato, larghezza_gola, t);
            }
        }
    // croce centrale
    asola_smussata(croce_lungh, croce_larg, t);
    rotate(90) asola_smussata(croce_lungh, croce_larg, t);
}

// ---------- assemblaggio ----------
difference() {
    piastra();
    tagli();
}
