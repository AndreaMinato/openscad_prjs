// =====================================================================
//  PANEL - SNAP HINGE  (v2)
// =====================================================================
//  Modular perforated panel with snap-on C-clip hinges: no extra parts,
//  panels click together and still fold.
//
//  GRID
//    Every panel is unit x N mm (unit = 50 by default). Hinges repeat per
//    grid unit, so any two panels that share an edge fit together.
//      left / bottom edges -> a rod held by 2 posts per unit
//      right / top edges   -> 1 C-clip per unit, open at the top
//    A panel's RIGHT edge mates with the next panel's LEFT edge, its TOP
//    edge with the BOTTOM edge of the panel above.
//
//  ASSEMBLY
//    Lay the clip panel flat, put the rod panel next to it and press the
//    rod down into the clips. Folds freely from about -120 to +95 degrees.
//
//  BORDER (TERMINAL) PANELS
//    Turn off the hinges on the outer sides: those sides extend to the
//    full grid edge, so the assembly covers exactly the planned area.
//    Use extra_x / extra_y for odd-size strips (>= ~22 mm to keep hinges).
//
//  HOW TO USE
//    One STL per variant: set the Customizer values, render (F6),
//    export STL, change values, export the next one.
//    Print a 1x1 test pair first (vent_d = 0) to tune the snap.
//
//  TUNING THE SNAP  (see [Snap hinge])
//    too hard / clip cracks -> clip_open up (120) or clip_wall down
//    falls apart            -> clip_open down (100)
//    rod too tight / loose  -> rod_play
//
//  PRINT NOTES
//    - Print flat, no supports: the rod bridges ~12 mm between its posts.
//    - Bambu Studio "Infill failed": set Top surface pattern to Monotonic.
//    - NOT compatible with panel-pin-hinge (panel gap 6.1 mm vs 3.8 mm).
//
//  STATUS: geometry checked (fit, folding, watertight); not printed yet.
// =====================================================================

/* [Size] */
unit    = 50;  // grid pitch in mm
units_x = 1;   // [0:1:10]
units_y = 1;   // [0:1:10]
extra_x = 0;   // extra mm, for odd-size terminal panels
extra_y = 0;

/* [Hinges] */
hinge_left   = true;
hinge_right  = true;
hinge_top    = true;
hinge_bottom = true;

/* [Plate] */
thickness  = 1.5;
corner_r   = 3;
vent_d     = 2;    // 0 = no vents
vent_pitch = 3;

/* [Snap hinge] */
rod_d      = 3;     // rod diameter
clip_wall  = 1;     // C-clip wall thickness (thinner = softer snap)
rod_play   = 0.15;  // radial play between rod and clip
clip_open  = 110;   // opening of the C in degrees (smaller = stronger snap)
clearance  = 0.4;   // gaps between moving parts

/* [Hidden] */
$fn    = 48;
rr     = rod_d / 2;
ri     = rr + rod_play;          // clip bore radius
ro     = ri + clip_wall;         // outer radius of clips and posts
flat   = 0.3;                    // flat underside so clips/posts sit on the bed
za     = ro - flat;              // hinge axis height
gap    = 2 * (ro + clearance);   // plate-to-plate gap between hinged panels
margin = corner_r + gap / 2;     // keep hinges off the corners

W = units_x * unit + extra_x;
H = units_y * unit + extra_y;

// per grid unit of an edge of length L: [start, slot length]
function segs(L) = [
    for (s = [0 : unit : L - 0.01])
        let(len = min(unit, L - s), slot = (len - 2 * margin) / 3)
        if (slot - clearance >= 3) [s + margin, slot]
];

// 2D section (y = outward from the plate edge, z = up): round boss on the
// hinge axis, joined to the plate edge by a web; flat on the bed.
module boss_section() {
    intersection() {
        hull() {
            translate([gap / 2, za]) circle(ro);
            translate([-0.5, 0]) square([0.5, thickness]);
        }
        translate([-1, 0]) square([gap, 2 * ro]);
    }
}

module post(len) {
    rotate([90, 0, 90]) linear_extrude(len, center = true) boss_section();
}

module clip(len) {
    R = 3 * ro;
    rotate([90, 0, 90]) linear_extrude(len, center = true) difference() {
        boss_section();
        translate([gap / 2, za]) circle(ri);
        // opening at the top, widening outward = built-in lead-in
        polygon([[gap / 2, za],
                 [gap / 2 + R * cos(90 - clip_open / 2), za + R * sin(90 - clip_open / 2)],
                 [gap / 2 + R * cos(90 + clip_open / 2), za + R * sin(90 + clip_open / 2)]]);
    }
}

// along +X from 0 to L, growing toward +Y from the plate edge (y = 0)
module rod_side(L) {
    for (sg = segs(L)) {
        a = sg[0]; sl = sg[1]; k = sl - clearance;
        translate([a + sl * 0.5, 0, 0]) post(k);
        translate([a + sl * 2.5, 0, 0]) post(k);
        translate([a + sl * 0.5, gap / 2, za]) rotate([0, 90, 0])
            cylinder(r = rr, h = 2 * sl);
    }
}

module clip_side(L) {
    for (sg = segs(L))
        translate([sg[0] + sg[1] * 1.5, 0, 0]) clip(sg[1] - clearance);
}

module panel() {
    x0 = hinge_left   ? gap / 2 : 0;  x1 = hinge_right ? W - gap / 2 : W;
    y0 = hinge_bottom ? gap / 2 : 0;  y1 = hinge_top   ? H - gap / 2 : H;
    difference() {
        translate([x0, y0, 0]) linear_extrude(thickness)
            offset(r = corner_r) offset(delta = -corner_r) square([x1 - x0, y1 - y0]);
        if (vent_d > 0) {
            b  = 2 + vent_d / 2 + corner_r / 2;   // border kept solid
            dx = vent_pitch * sin(60);
            nx = floor((x1 - x0 - 2 * b) / dx);
            ny = floor((y1 - y0 - 2 * b) / vent_pitch);
            ox = (x0 + x1 - nx * dx) / 2;          // centre the pattern
            oy = (y0 + y1 - ny * vent_pitch) / 2;
            for (i = [0 : nx], j = [0 : ny])
                let(y = oy + j * vent_pitch + (i % 2) * vent_pitch / 2)
                if (y <= y1 - b)
                    translate([ox + i * dx, y, -1])
                        cylinder(d = vent_d, h = thickness + 2, $fn = 12);
        }
    }
    if (hinge_bottom) translate([0, y0, 0]) mirror([0, 1, 0]) rod_side(W);
    if (hinge_left)   translate([x0, 0, 0]) rotate(90) rod_side(H);
    if (hinge_top)    translate([0, y1, 0]) clip_side(W);
    if (hinge_right)  translate([x1, 0, 0]) rotate(90) mirror([0, 1, 0]) clip_side(H);
}

echo(str("Panel ", W, " x ", H, " mm, hinge axis ", za, " mm high, panel gap ", gap, " mm"));
translate([-W / 2, -H / 2, 0]) panel();
