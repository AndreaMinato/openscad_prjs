// =====================================================================
//  SPOOL STAND  (v1)
// =====================================================================
//  Pair of identical feet holding a metal rod on which a filament spool
//  turns, for filaments that cannot go through the AMS (TPU).
//
//  SHAPE
//    Each foot is an "A" made of thin ribbons: two legs, a floor tie and
//    a V brace that stops the legs from bowing. On top, a U saddle open
//    upwards, closed on the outer side by a thin wall: the rod ends stop
//    against it, so rod and feet cannot slide apart.
//    The ribbons are wide at the floor (prof_base) and narrow at the
//    saddle (prof_sella): the rod rests over the middle of the base, so
//    a foot stands up by itself.
//
//  HOW TO USE
//    1. Stand the feet facing each other, flat (printed-on-bed) side out.
//    2. Put the spool on the rod, drop the rod into the two saddles.
//    3. To change spool: lift rod + spool, swap, drop back. The feet
//       stay on the table; the weight keeps the rod in place.
//    The spool hangs from the rod by its bore, so its centre is lower
//    than the rod: the console prints the gap left from the floor and
//    the shortest rod that fits.
//
//  PRINT NOTES
//    - As exported: lying on the outer side, no supports, no brim.
//    - Two feet nested on one plate (256 mm bed); on smaller beds print
//      vista = 1 twice.
//    - spess = 1.6 is exactly 2 wall loops per side (0.4 nozzle): all
//      perimeters, no infill. For a stiffer stand 2.4 with 3 loops.
//    - PLA or PETG, 0.2-0.28 mm layers.
//
//  STATUS: geometry checked (OpenRSCAD); not printed yet.
// =====================================================================

/* [Rod] */
perno_d     = 10;     // rod diameter, mm
perno_h     = 145;    // rod centre height from the floor, mm
gioco       = 0.2;    // clearance per side around the rod, mm

/* [Foot] */
base        = 130;    // foot width on the floor, mm
prof_base   = 40;     // depth at the floor, along the rod, mm
prof_sella  = 18;     // depth of the saddle, along the rod, mm
prof_rinf   = 12;     // depth of floor tie and V brace, mm
spess       = 1.6;    // ribbon thickness, mm
spess_sella = 2.4;    // saddle wall thickness, mm

/* [Preview] */
vista       = 0;      // [0:Coppia da stampare, 1:Un piedino, 2:Montato con bobina]
perno_l     = 200;    // rod length, mm (preview only)
bobina_d    = 200;    // spool outer diameter, mm (preview and checks)
bobina_l    = 67;     // spool width, mm (preview and checks)
bobina_foro = 55;     // spool bore diameter, mm (preview and checks)

/* [Hidden] */
$fn = 64;
eps = 0.01;

r_sella  = perno_d / 2 + gioco;         // inner radius of the U
y_sella  = perno_h + gioco;             // U centre: the rod rests on the bottom, at perno_h
r_est    = r_sella + spess_sella;
braccio  = perno_d * 0.7;               // straight arms above the U centre
svaso    = 3;                           // funnel at the top of the arms
alt_tot  = y_sella + braccio + svaso;
parete   = 1.6;                         // outer wall the rod end stops against
appoggio = 12;                          // length of each floor pad
alt_app  = 2.6;                         // floor pad height
luce     = 1;                           // tie raised from the floor: it rests on the pads only

// ends of a leg centreline, and the V brace joint halfway up
gamba_a  = [r_sella + spess_sella / 2, y_sella - 2];
gamba_b  = [base / 2 - spess, alt_app / 2];
nodo     = (gamba_a + gamba_b) / 2;

bobina_y = perno_h + perno_d / 2 - bobina_foro / 2;   // spool centre, hanging on the rod
luce_bob = bobina_y - bobina_d / 2;
perno_min = bobina_l + 2 * prof_base + 4;

assert(prof_sella <= prof_base, "prof_sella must not exceed prof_base");
assert(prof_rinf <= prof_sella, "prof_rinf must not exceed prof_sella");
assert(luce_bob > 5, "the spool touches the floor: raise perno_h");
echo(str("spool ", luce_bob, " mm above the floor; rod at least ", perno_min, " mm long"));

// ---------- 2D, foot seen along the rod: x = width, y = height ----------
module nastro(a, b, s) {
    hull() { translate(a) circle(d = s, $fn = 16); translate(b) circle(d = s, $fn = 16); }
}

module u_piena() {          // outline of the saddle, not hollowed
    translate([0, y_sella]) circle(r = r_est);
    translate([-r_est, y_sella]) square([2 * r_est, braccio]);
    polygon([[-r_est, y_sella + braccio - eps], [r_est, y_sella + braccio - eps],
             [r_est + svaso, alt_tot], [-r_est - svaso, alt_tot]]);
}

module u_vuota() {          // room for the rod
    translate([0, y_sella]) circle(r = r_sella);
    translate([-r_sella, y_sella]) square([2 * r_sella, braccio + eps]);
    polygon([[-r_sella, y_sella + braccio], [r_sella, y_sella + braccio],
             [r_sella + svaso + eps, alt_tot + eps], [-r_sella - svaso - eps, alt_tot + eps]]);
}

module gambe_2d() {
    for (s = [-1, 1]) scale([s, 1]) {
        nastro(gamba_a, gamba_b, spess);
        translate([base / 2 - appoggio, 0]) square([appoggio, alt_app]);
    }
}

module rinforzi_2d() {
    translate([-base / 2 + 1, luce]) square([base - 2, spess]);
    for (s = [-1, 1]) nastro([0, luce + spess / 2], [s * nodo[0], nodo[1]], spess);
}

// ---------- 3D, as printed: outer side on the bed, z = along the rod ----------
module piedino() {
    difference() {
        union() {
            // legs and saddle, cut to the tapered depth
            intersection() {
                linear_extrude(prof_base) { gambe_2d(); u_piena(); }
                rotate([90, 0, 90]) translate([0, 0, -base])
                    linear_extrude(2 * base)
                        polygon([[-1, -1], [alt_tot + 1, -1], [alt_tot + 1, prof_sella],
                                 [y_sella - r_est, prof_sella], [alt_app, prof_base], [-1, prof_base]]);
            }
            linear_extrude(prof_rinf) rinforzi_2d();
        }
        translate([0, 0, parete]) linear_extrude(prof_base) u_vuota();
    }
}

// ---------- preview ----------
module bobina() {           // axis along z, centred
    difference() {
        union() {
            cylinder(d = 80, h = bobina_l, center = true);
            for (s = [-1, 1]) translate([0, 0, s * (bobina_l / 2 - 1.5)])
                cylinder(d = bobina_d, h = 3, center = true, $fn = 128);
        }
        cylinder(d = bobina_foro, h = bobina_l + 2, center = true);
    }
}

if (vista == 0) {
    // second foot upside down beside the first
    passo = base / 2 + r_est + svaso + 5;
    translate([-passo / 2, -alt_tot / 2, 0]) piedino();
    translate([passo / 2, alt_tot / 2, 0]) rotate([0, 0, 180]) piedino();
} else if (vista == 1) {
    translate([0, -alt_tot / 2, 0]) piedino();
} else {
    // z up, rod along y
    rotate([90, 0, 0]) {
        for (s = [0, 1]) mirror([0, 0, s])
            translate([0, 0, -perno_l / 2 - parete - 0.2]) color("orange") piedino();
        color("silver") translate([0, perno_h, 0]) cylinder(d = perno_d, h = perno_l, center = true);
        color("lightgray") translate([0, bobina_y, 0]) bobina();
    }
}
