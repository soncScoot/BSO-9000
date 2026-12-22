// 1:1 Trackpad Vinyl Overlay Cut File (Azoteq TPS43-201A-S)
// Press F6 (Render), then File -> Export -> Export as SVG

cut_style = "tucked"; // "tucked" (under bezel lip) | "window" (exposed patch)
copies_x  = 3;
copies_y  = 2;
gap       = 4.0;      // mm between pieces

$fn = 64;

w = (cut_style == "tucked") ? 40.0 : 38.0;
h = (cut_style == "tucked") ? 43.0 : 41.0;
r = (cut_style == "tucked") ? 3.2  : 2.0;

module rounded_rect_2d(width, height, radius) {
    offset(r = radius)
        offset(delta = -radius)
            square([width, height], center = false);
}

for (ix = [0 : copies_x - 1]) {
    for (iy = [0 : copies_y - 1]) {
        translate([ix * (w + gap), iy * (h + gap)])
            rounded_rect_2d(w, h, r);
    }
}