// 1:1 Trackpad Vinyl Overlay + OLED Mask Strip Cut File
// Press F6 (Render), then File -> Export -> Export as SVG

cut_style = "tucked"; // "tucked" (under bezel lip) | "window" (exposed patch)
auto_fit  = true;     // true = calculate copies from sheet size; false = use manual copies_x/y
sheet_w   = 127.0;    // 5.0 in (mm)
sheet_h   = 76.2;     // 3.0 in (mm)
margin    = 2.0;      // mm border inside sheet

copies_x  = 2;        // used when auto_fit = false
copies_y  = 1;        // used when auto_fit = false
gap       = 4.0;      // mm between pieces

// Extra strip rectangles (e.g., OLED bezel mask strips)
strip_w      = 35.8;
strip_h      = 5.0;
strip_copies = 2;
strip_gap    = 4.0;   // mm between strips (and gap below trackpad row)

$fn = 64;

w = (cut_style == "tucked") ? 40.0 : 38.0;
h = (cut_style == "tucked") ? 43.0 : 41.0;
r = (cut_style == "tucked") ? 3.2  : 2.0;

usable_w = max(0, sheet_w - 2 * margin);
usable_h = max(0, sheet_h - 2 * margin - strip_h - strip_gap); // reserve room for strips

fit_x = floor((usable_w + gap) / (w + gap));
fit_y = floor((usable_h + gap) / (h + gap));

nx = auto_fit ? max(1, fit_x) : copies_x;
ny = auto_fit ? max(1, fit_y) : copies_y;

grid_w = nx * w + max(0, nx - 1) * gap;
grid_h = ny * h + max(0, ny - 1) * gap;

strips_total_w = strip_copies * strip_w + max(0, strip_copies - 1) * strip_gap;
total_h        = grid_h + strip_gap + strip_h;

// Center the combined layout vertically and horizontally on the 3"x5" sheet
grid_origin_x  = (sheet_w - grid_w) / 2;
grid_origin_y  = (sheet_h - total_h) / 2 + strip_h + strip_gap;

strip_origin_x = (sheet_w - strips_total_w) / 2;
strip_origin_y = (sheet_h - total_h) / 2;

module rounded_rect_2d(width, height, radius) {
    rr = min(radius, min(width, height) / 2);
    offset(r = rr)
        square([max(0.1, width - 2 * rr), max(0.1, height - 2 * rr)], center = false);
}

// Optional reference border (comment out before cutting if your plotter cuts all paths)
// difference() {
//     square([sheet_w, sheet_h]);
//     offset(delta = -0.5) square([sheet_w, sheet_h]);
// }

// Trackpad overlays
for (ix = [0 : nx - 1]) {
    for (iy = [0 : ny - 1]) {
        translate([grid_origin_x + ix * (w + gap), grid_origin_y + iy * (h + gap)])
            rounded_rect_2d(w, h, r);
    }
}

// Two 35.8 x 5.0 mm rectangles
for (s = [0 : strip_copies - 1]) {
    translate([strip_origin_x + s * (strip_w + strip_gap), strip_origin_y])
        square([strip_w, strip_h], center = false);
}