// =====================================================================
//  CITOFONO TARGHETTA  (v1)
// =====================================================================
//  Name card for a BPT Targha door entry panel (single button kit KHPS
//  61814100). It replaces the paper card that sits behind the clear
//  polycarbonate cover: white plate, black name inlaid flush in the
//  face, so there is no ink to fade.
//
//  SIZE
//    BPT does not publish the card size. Measured on the panel: 54 x 12
//    mm (larghezza x altezza); gioco is taken off each side.
//    In capitals at dimensione 4.4 "MINATO - ZANINI" is about 48.5 mm
//    wide: longer text needs a smaller dimensione, or adatta = 1.
//    BPT allows custom cards up to 2 mm thick.
//    Variant "prova" (variants/prova.txt) is a blank 0.6 mm plate that
//    prints in a couple of minutes: check the fit before the real one.
//
//  HOW TO PRINT (Bambu Studio, two colours)
//    1. ./export.sh citofono-targhetta  -> export/minato_zanini/bianco.stl
//       and nero.stl (same origin, they fit into each other).
//    2. Import both at once, answer "yes" to loading them as a single
//       object with multiple parts; give nero.stl the black filament.
//    3. Print as exported: FACE DOWN on the smooth plate. The face comes
//       out as smooth as the plate and the text is in the first layers.
//       That is why the text is mirrored in the "Pezzo da stampare" view;
//       vista = 1 shows the card as it reads on the panel.
//    Without AMS: pause after the last black layer (intarsio / layer
//    height) and swap filament by hand.
//
//  PRINT NOTES
//    - PETG or ASA (UV); PLA warps and yellows in the sun.
//    - Layer 0.12-0.2 mm; intarsio should be a whole number of layers.
//    - Strokes thinner than ~0.5 mm do not print with a 0.4 nozzle:
//      keep a bold font and dimensione >= 4.
//
//  STATUS: geometry checked (OpenRSCAD); size measured, not printed yet.
// =====================================================================

/* [Card] */
larghezza   = 54;     // [30:0.1:80] card width as measured on the old card, mm
altezza     = 12;     // [8:0.1:30] card height as measured on the old card, mm
gioco       = 0.2;    // [0:0.05:0.6] clearance taken off each side, mm
spessore    = 1.2;    // [0.4:0.1:2] card thickness, mm (BPT max 2)
raggio      = 0.8;    // [0:0.1:3] corner radius, mm

/* [Text] */
riga1       = "MINATO - ZANINI";   // first line
riga2       = "";                  // second line (empty = one line only)
font        = "Liberation Sans:style=Bold";   // font, bold reads and prints better
dimensione  = 4.4;    // [3:0.1:10] text size (about the capital height), mm
interlinea  = 1.35;   // [1:0.05:2] line spacing, times dimensione (two lines only)
spaziatura  = 1;      // [0.8:0.01:1.3] letter spacing
adatta      = 0;      // [0:Dimensione fissa, 1:Riempi la larghezza] 1 = scale the text to fill the width inside margine
margine     = 2;      // [0:0.1:6] free border around the text, mm

/* [Inlay] */
intarsio    = 0.4;    // [0.12:0.04:1] depth of the black text from the face, mm (whole layers)

/* [Export] */
parte       = 0;      // [0:Entrambi, 1:Bianco, 2:Nero] piece to export (two STLs for two colours)
vista       = 0;      // [0:Pezzo da stampare, 1:Fronte leggibile] 1 is only a preview, do not export it

/* [Hidden] */
$fn = 32;
eps = 0.01;

w      = larghezza - 2 * gioco;
h      = altezza - 2 * gioco;
area_w = w - 2 * margine;
area_h = h - 2 * margine;
righe  = riga2 == "" ? [riga1] : [riga1, riga2];
passo  = dimensione * interlinea;

assert(spessore <= 2, "BPT accepts cards up to 2 mm thick");
assert(riga1 == "" && riga2 == "" || intarsio < spessore - 0.2, "intarsio too deep: keep at least 0.2 mm of white behind the text");
assert(raggio * 2 < min(w, h), "raggio too large for the card");
assert(area_w > 0 && area_h > 0, "margine too large for the card");

echo(str("card ", w, " x ", h, " x ", spessore, " mm (", larghezza, " x ", altezza,
         " minus gioco ", gioco, "); text area ", area_w, " x ", area_h, " mm; ",
         len(righe), " line(s), first ", round(intarsio / 0.2), " layers at 0.2 mm are black"));

// ---------- 2D ----------
module card_2d() {
    offset(r = raggio) offset(delta = -raggio) square([w, h], center = true);
}

module righe_2d() {
    for (i = [0 : len(righe) - 1])
        translate([0, ((len(righe) - 1) / 2 - i) * passo])
            text(righe[i], size = dimensione, font = font, spacing = spaziatura,
                 halign = "center", valign = "center");
}

// text as read from the front, centred, optionally fitted to the width
module testo_2d() {
    if (adatta == 1) resize([area_w, 0], auto = true) righe_2d();
    else righe_2d();
}

// ---------- 3D, print orientation: face on the bed (z = 0) ----------
// seen from above the face is mirrored, so the text is mirrored here
module nero() {
    linear_extrude(intarsio) mirror([1, 0, 0]) testo_2d();
}

module bianco() {
    difference() {
        linear_extrude(spessore) card_2d();
        translate([0, 0, -eps]) linear_extrude(intarsio + eps) mirror([1, 0, 0]) testo_2d();
    }
}

module pezzo() {
    if (parte != 2) color("white") bianco();
    if (parte != 1) color("black") nero();
}

if (vista == 1)
    // flipped over: as it reads behind the cover
    translate([0, 0, spessore]) rotate([0, 180, 0]) pezzo();
else
    pezzo();
