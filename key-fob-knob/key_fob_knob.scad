// =====================================================================
//  KEY FOB KNOB  (v1)
// =====================================================================
//  Replacement button for the remote in the key of a Toyota JZX100
//  (the round "TRUNK" / "LOCK" button). Parametric rebuild of "JZX100
//  FOB Key Knob" by MachineGunGrizzly, CC BY:
//    https://www.thingiverse.com/thing:5002841
//  The defaults give the same shape as the original STL.
//
//  SHAPE  (round, axis on Z, flange on z = 0)
//    A solid stem with a rounded top edge comes out through the hole in
//    the key shell; the wider flange stays inside and keeps the button
//    from falling out. The flat underside presses the switch.
//
//  FITTING
//    - Stem binds in the hole: lower tasto_d by 0.1-0.2.
//    - Button always pressed, or the shell does not close: lower
//      flangia_h. Button does not reach the switch: raise it.
//    - Button sticks out too much or too little: tasto_h.
//
//  PRINT NOTES
//    - Flange on the bed, no supports. It is tiny: 0.1 mm layers or
//      less, print a few at once (or slowly) so the layers can cool.
//
//  STATUS: geometry checked against the original STL; not printed yet.
// =====================================================================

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

assert(flangia_d > tasto_d, "flangia_d must be larger than tasto_d");
assert(raggio <= tasto_h && raggio < tasto_d / 2, "raggio is too large for the stem");

// half section, revolved around Z
rotate_extrude()
    polygon(concat(
        [[0, 0], [flangia_d / 2, 0], [flangia_d / 2, flangia_h], [tasto_d / 2, flangia_h]],
        [for (i = [0 : arco_n])
            let (a = 90 * i / arco_n)
            [tasto_d / 2 - raggio + raggio * cos(a),
             flangia_h + tasto_h - raggio + raggio * sin(a)]],
        [[0, flangia_h + tasto_h]]
    ));
