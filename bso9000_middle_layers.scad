// BSO-9000 12.0 mm Middle Layer (Left & Mirrored Right Halves)
// Set render_half = "left" or "right" before exporting STL (F6 -> F7)
render_half  = "right"; // "left" | "right"
layer_height = 12.0;    // Matches 12 mm standoffs directly

$fn = 64;

// =========================================================================
// Exact Ergogen Coordinate Anchors (from config.yaml: anchor [45, -165])
// =========================================================================
middle_fn_x       = 45 + (6 * 19.05);          // 159.30 mm
middle_fn_y       = -165 + (5 * 19.05) + 9.0;  // -60.75 mm

index_fn_x        = 45 + (7 * 19.05);          // 178.35 mm
index_fn_y        = -165 + (5 * 19.05) + 6.0;  // -63.75 mm

inner1_bottom_x   = 45 + (8 * 19.05);          // 197.40 mm
inner1_bottom_y   = -165 + 4.0;                // -161.00 mm

// Pogo connector center & wall X (flush at x = inner1_bottom_x + 18.20)
// Vertical stackup (slight foam compression = 1.50 mm):
//   B.Cu = 12.00 - (4.60 + 1.50) = 5.90 mm -> pogo center = 5.90 - 2.00 = 3.90 mm
pogo_center_y     = inner1_bottom_y + 2.30;    // -158.70 mm
pogo_wall_x       = inner1_bottom_x + 18.20;   // 215.60 mm
pogo_z_mid        = 3.90;                      // Housing spans Z = 1.90 to 5.90 mm

// Top USB-C wall Y (from _middle_outer_raw: matrix_middle_fn + 16.20)
usbc_wall_y       = middle_fn_y + 16.20;       // -44.55 mm
top_bay_center_x  = 160.80; // Centered on PCB top tab (matrix_middle_fn + 1.50)

// Helper: Top-down X-Y pocket with rounded back corners (for upper PCB tab pocket)
module pocket_xy(x_in, x_out, len_y, size_z, corner_r = 1.5) {
    dy = len_y / 2 - corner_r;
    hull() {
        translate([x_in, 0, 0])
            cube([0.02, len_y, size_z], center = true);
        for (sy = [-dy, dy]) {
            translate([x_out - corner_r, sy, 0])
                cylinder(h = size_z, r = corner_r, center = true);
        }
    }
}

// Helper: Pure Y-Z rounded rectangle extruded straight along X (flat back & sides, curved facing corners)
module rounded_rect_yz(x_in, x_out, len_y, z_bottom, z_top, corner_r = 1.5) {
    depth_x = x_out - x_in;
    x_mid   = (x_in + x_out) / 2;
    dy      = len_y / 2 - corner_r;
    hull() {
        for (sy = [-dy, dy]) {
            for (sz = [z_bottom + corner_r, z_top - corner_r]) {
                translate([x_mid, sy, sz])
                    rotate([0, 90, 0])
                        cylinder(h = depth_x, r = corner_r, center = true);
            }
        }
    }
}

// Helper: Stadium / rounded capsule oriented along Y-Z plane
module stadium_yz(len_y, height_z, depth_x) {
    r = height_z / 2;
    span = len_y - height_z;
    hull() {
        for (sy = [-span/2, span/2]) {
            translate([0, sy, 0])
                rotate([0, 90, 0])
                    cylinder(h = depth_x, r = r, center = true);
        }
    }
}

// Helper: Open-bottom arch cutout with rounded top corners
module open_bottom_arch(width_x, height_z, depth_y, corner_r = 2.0) {
    hull() {
        for (sx = [-width_x/2, width_x/2]) {
            translate([sx, 0, -0.5])
                cube([0.01, depth_y, 1.0], center = true);
        }
        for (sx = [-(width_x/2 - corner_r), (width_x/2 - corner_r)]) {
            translate([sx, 0, height_z - corner_r])
                rotate([90, 0, 0])
                    cylinder(h = depth_y, r = corner_r, center = true);
        }
    }
}

module left_middle_layer() {
    difference() {
        // 1. Base 12.0 mm extrusion from Ergogen DXF
        linear_extrude(height = layer_height, convexity = 10)
            import("outputs/outlines/middle_layer.dxf");

        // 2a. Upper PCB Tab Relief Pocket (Z = 5.00 to 12.05 mm, 19.20 mm Y span)
        //     Overlaps into the lower channel (Z = 6.10 mm) so zero coplanar Z-fighting occurs
        translate([0, pogo_center_y, 8.525])
            pocket_xy(
                x_in     = inner1_bottom_x + 12.00,
                x_out    = inner1_bottom_x + 16.35,
                len_y    = 19.20,
                size_z   = 7.05,
                corner_r = 1.5
            );

        // 2b. Lower Open-Back Pogo Ear Channel (Z = 1.75 to 6.10 mm, 25.00 mm Y span)
        //     Flat back/top/bottom walls with only the 4 facing Y-Z corners curved (r = 1.5 mm)
        translate([0, pogo_center_y, 0])
            rounded_rect_yz(
                x_in     = inner1_bottom_x + 12.00,
                x_out    = inner1_bottom_x + 16.35,
                len_y    = 25.00,
                z_bottom = 1.75,
                z_top    = 6.10,
                corner_r = 1.5
            );

        // 3. 6-Pin Pogo Through-Slot in the 1.85 mm Front Wall at Z = 3.90 mm
        translate([pogo_wall_x - 3.0, pogo_center_y, pogo_z_mid])
            stadium_yz(len_y = 23.00, height_z = 4.15, depth_x = 8.0);

        // 4. Shallow Blind Alignment Key Socket (0.95 mm deep, leaves 0.90 mm solid back wall)
        translate([pogo_wall_x - 0.45, pogo_center_y, 9.15])
            stadium_yz(len_y = 8.0, height_z = 2.0, depth_x = 1.00);

        // 5. Centered Open-Bottom Portal for PCB Top Tab + RP2040 USB-C + Split USB-C Breakout
        translate([top_bay_center_x, usbc_wall_y - 3.0, 0])
            open_bottom_arch(width_x = 42.4, height_z = layer_height - 2.0, depth_y = 10.0, corner_r = 2.0);
    }
}

// Center the finished frame near [0, 0, 0] for clean viewport & slicer placement
if (render_half == "left") {
    translate([-130, 113, 0])
        left_middle_layer();
} else {
    translate([130, 113, 0])
        mirror([1, 0, 0])
            left_middle_layer();
}