// =====================================================================
//  PANEL - PIN HINGE  (v1)
// =====================================================================
//  Modular perforated panel. Panels snap into a fixed grid and are joined
//  by hinges; a length of 1.75 mm filament is used as the hinge pin.
//
//  GRID
//    Every panel is unit x N mm (unit = 50 by default). Hinges repeat per
//    grid unit, so any two panels that share an edge fit together
//    (a 2x1 next to two 1x1, a 4x3 next to a 1x3, ...).
//      left / bottom edges -> 2 knuckles per unit
//      right / top edges   -> 1 knuckle per unit
//    A panel's RIGHT edge mates with the next panel's LEFT edge, its TOP
//    edge with the BOTTOM edge of the panel above.
//
//  BORDER (TERMINAL) PANELS
//    Turn off the hinges on the outer sides: those sides extend to the
//    full grid edge, so the assembly covers exactly the planned area.
//    Use extra_x / extra_y for odd-size strips (>= ~20 mm to keep hinges).
//
//  HOW TO USE
//    One STL per variant: set the Customizer values, render (F6),
//    export STL, change values, export the next one.
//    Example 27 x 41 cm:  4x4 (no L,B)  1u+20 x 4 (no R,B)  4x3 (no L)
//                         1u+20 x 3 (no R)  4x1+10 (no L,T)  1u+20 x 1+10 (no R,T)
//
//  PRINT NOTES
//    - Bambu Studio "Infill failed": set Top surface pattern to Monotonic
//      (the default "Monotonic line" crashes on some vent layouts).
//    - The 1.8 mm horizontal pin hole sags while printing: 1.75 filament
//      may need sanding. Superseded by panel-snap-hinge.
//
//  STATUS: printed, works; pin fit is tight.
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

/* [Details] */
thickness   = 1.5;
corner_r    = 3;
vent_d      = 2;    // 0 = no vents
vent_pitch  = 3;
pin_d       = 1.8;
clearance   = 0.4;  // between knuckles and facing parts

/* [Hidden] */
$fn    = 32;
ks     = pin_d + 1.6;           // knuckle size
gap    = ks + clearance;        // gap between two hinged panels
margin = corner_r + gap / 2;    // keep knuckles off the corners

W = units_x * unit + extra_x;
H = units_y * unit + extra_y;

// [centre, length] of the knuckles on an edge of length L
function knuckles(L, two) = [
    for (s = [0 : unit : L - 0.01])
        let(len = min(unit, L - s), slot = (len - 2 * margin) / 3, k = slot - clearance)
        if (k >= 3)
            for (i = two ? [0, 2] : [1]) [s + margin + slot * (i + 0.5), k]
];

module knuckle(len) {   // along X, grows toward +Y; pin axis on the grid line
    c = 0.8;            // chamfer
    // The knuckle overlaps the plate by 0.5 mm, but only inside the plate
    // thickness; above the plate its inner face is flush with the plate edge,
    // so no hair-thin ledges are left for the slicer.
    difference() {
        rotate([90, 0, 90]) linear_extrude(len, center = true)
            polygon([[-0.5, 0], [ks - c, 0], [ks, c], [ks, ks - c],
                     [ks - c, ks], [c, ks], [0, ks - c],
                     [0, thickness], [-0.5, thickness]]);
        translate([0, gap / 2, ks / 2]) rotate([0, 90, 0])
            cylinder(d = pin_d, h = len + 2, center = true);
    }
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
            ox = (x0 + x1 - nx * dx) / 2;            // centre the pattern
            oy = (y0 + y1 - ny * vent_pitch) / 2;
            for (i = [0 : nx], j = [0 : ny])
                let(y = oy + j * vent_pitch + (i % 2) * vent_pitch / 2)
                if (y <= y1 - b)
                    translate([ox + i * dx, y, -1])
                        cylinder(d = vent_d, h = thickness + 2, $fn = 12);
        }
    }
    if (hinge_bottom) for (k = knuckles(W, true))
        translate([k[0], y0, 0]) mirror([0, 1, 0]) knuckle(k[1]);
    if (hinge_top) for (k = knuckles(W, false))
        translate([k[0], y1, 0]) knuckle(k[1]);
    if (hinge_left) for (k = knuckles(H, true))
        translate([x0, k[0], 0]) rotate(90) knuckle(k[1]);
    if (hinge_right) for (k = knuckles(H, false))
        translate([x1, k[0], 0]) rotate(-90) knuckle(k[1]);
}

echo(str("Panel ", W, " x ", H, " mm"));
translate([-W / 2, -H / 2, 0]) panel();
