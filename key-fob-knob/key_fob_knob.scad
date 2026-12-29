// =====================================================================
//  KEY FOB KNOB  (v1)
// =====================================================================
//  Replacement button for the remote in the key of a Toyota JZX100
//  (the round "TRUNK" / "LOCK" button). Parametric rebuild of "JZX100
//  FOB Key Knob" by MachineGunGrizzly, CC BY:
//    https://www.thingiverse.com/thing:5002841
//  The original has no pin: perno_h = 0 gives the same shape as its STL.
//
//  SHAPE  (round, axis on Z, pin end on z = 0)
//    A solid stem with a rounded top edge comes out through the hole in
//    the key shell; the wider flange stays inside and keeps the button
//    from falling out. A thinner pin, centred under the flange, presses
//    the switch.
//
//  FITTING
//    - Stem binds in the hole: lower tasto_d by 0.1-0.2.
//    - Button always pressed, or the shell does not close: lower
//      perno_h. Button does not reach the switch: raise it.
//    - Button sticks out too much or too little: tasto_h.
//
//  PRINT NOTES
//    - Upside down, the button's top face on the bed and the pin up:
//      no supports (the flange overhangs the stem by only 0.6 mm).
//      Use a brim, the contact area is small.
//    - It is tiny: 0.1 mm layers or less, print a few at once (or
//      slowly) so the layers can cool.
//
//  STATUS: geometry checked (without the pin, against the original
//  STL); not printed yet.
// =====================================================================

/* [Pin] */
perno_d   = 4;      // diameter of the pin under the flange, mm
perno_h   = 3;      // pin height below the flange, mm (0 = no pin)

/* [Flange] */
flangia_d = 8;      // flange diameter, wider than the hole in the shell, mm
flangia_h = 1;      // flange thickness, mm

/* [Button] */
tasto_d   = 6.8;    // stem diameter, narrower than the hole in the shell, mm
tasto_h   = 3;      // stem height above the flange, mm
// radius of the rounded top edge, mm
raggio    = 1;      // [0.1:0.1:3]

/* [Hidden] */
$fn = 128;
arco_n = 24;        // segments in the rounded edge
z_tasto = perno_h + flangia_h;  // where the stem starts

assert(flangia_d > tasto_d, "flangia_d must be larger than tasto_d");
assert(perno_d < flangia_d, "perno_d must be smaller than flangia_d");
assert(raggio <= tasto_h && raggio < tasto_d / 2, "raggio is too large for the stem");

// half section, revolved around Z
rotate_extrude()
    polygon(concat(
        [[0, 0], [perno_d / 2, 0], [perno_d / 2, perno_h],
         [flangia_d / 2, perno_h], [flangia_d / 2, z_tasto], [tasto_d / 2, z_tasto]],
        [for (i = [0 : arco_n])
            let (a = 90 * i / arco_n)
            [tasto_d / 2 - raggio + raggio * cos(a),
             z_tasto + tasto_h - raggio + raggio * sin(a)]],
        [[0, z_tasto + tasto_h]]
    ));
