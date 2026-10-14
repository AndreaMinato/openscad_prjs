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
//    - optional conical studs (borchie = true); off by default, flat
//      contact with the plate does not slow drying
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
//    - Print flat, no supports (studs, if enabled, are 45 degree cones).
//    - PETG or ASA. NOT PLA: it softens at dryer temperatures.
//    - TPU works too: raise plate_t to 5-6 mm.
//
//  STATUS: geometry checked (watertight, OpenRSCAD); not printed yet.
// =====================================================================

/* [Plate] */
lato              = 100;   // plate side in mm
angolo_lati       = 170;   // [150:1:180] angle of the concave sides (180 = straight)
spessore_piastra  = 4;     // plate thickness without studs, mm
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

/* [Studs] */
borchie           = false; // studs that keep the fabric off the plate (off: flat contact is fine)
borchie_sotto     = true;  // studs on the bottom face too
borchia_h         = 1.5;   // stud height, mm
borchia_d         = 4;     // stud base diameter, mm
borchia_passo     = 8;     // stud grid pitch, mm
borchia_distanza  = 2.5;   // min clearance from slots and edges, mm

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

module asola2d(l, w) {
    hull() {
        translate([-(l - w) / 2, 0]) circle(d = w);
        translate([ (l - w) / 2, 0]) circle(d = w);
    }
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

module asole2d() {
    for (k = [0:3]) rotate(45 + 90 * k)
        for (i = [0 : n_asole - 1]) {
            r = dist_asola(i);
            l = lungh_asola(r);
            translate([r, 0]) rotate(90) asola2d(l, larghezza_asola);
        }
}

module croce2d() {
    asola2d(croce_lungh, croce_larg);
    rotate(90) asola2d(croce_lungh, croce_larg);
}

// ---------- 3D: tagli smussati ----------
// asola smussata come solido convesso: hull di due "rocchetti" alle estremità
// (coni a 45° sopra e sotto), sporge 0,5 mm oltre le facce
module rocchetto(w, t) {
    e = smusso + 0.5;
    translate([0, 0, -0.5])     cylinder(h = e, r1 = w / 2 + e, r2 = w / 2);
    translate([0, 0, t - smusso]) cylinder(h = e, r1 = w / 2, r2 = w / 2 + e);
}
module asola_smussata(l, w, t) {
    hull() {
        translate([-(l - w) / 2, 0]) rocchetto(w, t);
        translate([ (l - w) / 2, 0]) rocchetto(w, t);
    }
}
// fessura rettilinea smussata (per le asole aperte)
module fessura_smussata(x0, len, w, t) {
    e = smusso + 0.5;
    hull() {
        translate([x0, -w / 2 - e, -0.5]) cube([len, w + 2 * e, eps]);
        translate([x0, -w / 2, smusso]) cube([len, w, t - 2 * smusso]);
        translate([x0, -w / 2 - e, t + 0.5 - eps]) cube([len, w + 2 * e, eps]);
    }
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

// ---------- 3D: borchie ----------
// Le borchie vengono messe solo dove il loro centro è abbastanza lontano
// da bordi, asole, croce e fessure: così sono sempre intere.

// distanza punto-segmento
function _dot(u, v) = u[0] * v[0] + u[1] * v[1];
function _clamp(t) = max(0, min(1, t));
function dist_seg(p, s0, s1) =
    let(d = s1 - s0, t = _clamp(_dot(p - s0, d) / max(_dot(d, d), 1e-9)))
    norm(p - (s0 + t * d));

// segmenti degli assi delle asole (estremi dei centri dei semicerchi)
function seg_asole() = [
    for (k = [0:3], i = [0 : n_asole - 1])
        let(th = 45 + 90 * k, r = dist_asola(i), l = lungh_asola(r),
            c = r * [cos(th), sin(th)], u = [cos(th + 90), sin(th + 90)],
            h = (l - larghezza_asola) / 2)
        [c - h * u, c + h * u]
];
function seg_gole() = [
    for (k = [0:3], i = [0 : n_asole - 1])
        let(th = 45 + 90 * k, r = dist_asola(i), l = lungh_asola(r),
            c = r * [cos(th), sin(th)], u = [cos(th + 90), sin(th + 90)],
            h = (l - larghezza_asola) / 2)
        [c + h * u, c + (h + lato) * u]
];
function seg_croce() = let(h = (croce_lungh - croce_larg) / 2)
    [[[-h, 0], [h, 0]], [[0, -h], [0, h]]];

// distanza "verso l'interno" dal lato concavo più vicino (approssimata)
function dist_bordo(p) =
    let(x = abs(p[0]), y = abs(p[1]),
        bordo_y = a - rientro * (1 - min(x, a) / a),
        bordo_x = a - rientro * (1 - min(y, a) / a))
    min(bordo_y - y, bordo_x - x);

gioco = borchia_distanza + borchia_d / 2;
function ok_borchia(p) =
    dist_bordo(p) >= gioco + raggio_angoli / 2
    && min([for (s = seg_asole()) dist_seg(p, s[0], s[1])])
         >= larghezza_asola / 2 + smusso + gioco
    && min([for (s = seg_croce()) dist_seg(p, s[0], s[1])])
         >= croce_larg / 2 + smusso + gioco
    && (!asole_aperte ||
        min([for (s = seg_gole()) dist_seg(p, s[0], s[1])])
         >= larghezza_gola / 2 + smusso + gioco);

function centri_borchie() =
    let(n = ceil(lato / borchia_passo))
    [for (x = [-n : n], y = [-n : n])
        let(p = [x * borchia_passo + ((y % 2 == 0) ? 0 : borchia_passo / 2),
                 y * borchia_passo * sqrt(3) / 2])
        if (ok_borchia(p)) p];

module borchie_su_faccia(sopra = true) {
    d_punta = max(0.8, borchia_d - 2 * borchia_h);
    for (p = centri_borchie()) translate(p)
        if (sopra)
            translate([0, 0, spessore_piastra - eps])
                cylinder(h = borchia_h, d1 = borchia_d, d2 = d_punta, $fn = 20);
        else
            translate([0, 0, -borchia_h + eps])
                cylinder(h = borchia_h, d1 = d_punta, d2 = borchia_d, $fn = 20);
}

// ---------- assemblaggio ----------
module dryer_helper() {
    difference() {
        piastra();
        tagli();
    }
    if (borchie) {
        borchie_su_faccia(true);
        if (borchie_sotto) borchie_su_faccia(false);
    }
}

// la piastra poggia sul piano con le punte delle borchie inferiori
translate([0, 0, (borchie && borchie_sotto) ? borchia_h : 0])
    dryer_helper();
