// Combined Left BSO-9000 Middle Layer (Flipped Upside Down & Shifted Down) + Left Trackpad Tray (Moved Up) + Left Trackpad Lid in 1 STL
// Trackpad tray moved up along +Y from y = -8 -> y = 12; middle layer and lid keep their current positions.
layer_height = 12.0;    // Matches 12 mm standoffs directly
$fn = 64;

// =========================================================================
// 1. Left Middle Layer Parameters & Modules
// =========================================================================
middle_fn_x      = 45 + (6 * 19.05);          // 159.30 mm
middle_fn_y      = -165 + (5 * 19.05) + 9.0;  // -60.75 mm
index_fn_x       = 45 + (7 * 19.05);          // 178.35 mm
index_fn_y       = -165 + (5 * 19.05) + 6.0;  // -63.75 mm
inner1_bottom_x  = 45 + (8 * 19.05);          // 197.40 mm
inner1_bottom_y  = -165 + 4.0;                // -161.00 mm

pogo_center_y    = inner1_bottom_y + 2.30;    // -158.70 mm
pogo_wall_x      = inner1_bottom_x + 18.20;   // 215.60 mm
pogo_z_mid       = 3.90;                      // Housing spans Z = 1.90 to 5.90 mm
usbc_wall_y      = middle_fn_y + 16.20;       // -44.55 mm
top_bay_center_x = 160.80;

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
        linear_extrude(height = layer_height, convexity = 10)
            import("outputs/outlines/middle_layer.dxf");

        translate([0, pogo_center_y, 8.525])
            pocket_xy(
                x_in     = inner1_bottom_x + 12.00,
                x_out    = inner1_bottom_x + 16.35,
                len_y    = 19.20,
                size_z   = 7.05,
                corner_r = 1.5
            );

        translate([0, pogo_center_y, 0])
            rounded_rect_yz(
                x_in     = inner1_bottom_x + 12.00,
                x_out    = inner1_bottom_x + 16.35,
                len_y    = 25.00,
                z_bottom = 1.75,
                z_top    = 6.10,
                corner_r = 1.5
            );

        translate([pogo_wall_x - 3.0, pogo_center_y, pogo_z_mid])
            stadium_yz(len_y = 22.90, height_z = 4.15, depth_x = 8.0);

        translate([pogo_wall_x - 0.45, pogo_center_y, 9.15])
            stadium_yz(len_y = 8.0, height_z = 2.0, depth_x = 1.00);

        translate([top_bay_center_x, usbc_wall_y - 3.0, 0])
            open_bottom_arch(width_x = 42.4, height_z = layer_height - 2.0, depth_y = 10.0, corner_r = 2.0);
    }
}

// Flip middle layer upside down and restore Z = 0 bed seating
module left_middle_layer_flipped() {
    translate([0, 0, layer_height])
        rotate([180, 0, 0])
            left_middle_layer();
}

// =========================================================================
// 2. Left Trackpad Pod Parameters & Modules (align_bottom_flush = true)
// =========================================================================
plate_bottom_t = 1.60;
pogo_z         = plate_bottom_t + 3.90;
align_key_z    = plate_bottom_t + 9.15;

pod_peak_z     = 28.0;
tilt_angle     = 31.0;
deck_len       = 46.0;
pod_len_y      = 54.0;
edge_r         = 1.50;
pogo_y_offset  = -pod_len_y / 2 + 18.50;

pod_width_x    = deck_len * cos(tilt_angle);
lid_thickness  = 2.80;
wall_front_x   = 1.85;
wall_side_y    = 5.50;
floor_z        = 1.80;

tps_len_y      = 43.80;
tps_width_s    = 40.80;
tps_corner_r   = 3.20;
tps_center_s   = deck_len / 2 + 0.50;

window_len_y   = 41.40;
window_width_s = 38.40;
window_corner_r = 2.00;
lip_thickness  = 1.00;

rail_start_s   = 3.00;
rail_end_s     = deck_len - 7.50;
rail_depth_z   = 2.00;
rail_y_inner   = 23.00;
rail_y_top     = 24.70;
rail_y_bot     = 25.40;
rail_clr       = 0.2;

module rounded_rect_2d(w, h, r) {
    offset(r = r)
        offset(delta = -r)
            square([w, h], center = true);
}

module tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20) {
    hull() {
        translate([0.20, 0, 0])
            stadium_yz(len_y = len_y, height_z = height_z, depth_x = 0.40);
        translate([-depth_x + 0.05, 0, 0])
            stadium_yz(len_y = len_y - 2*taper, height_z = height_z - 2*taper, depth_x = 0.10);
    }
}

module on_sloped_deck() {
    translate([0, 0, pod_peak_z])
        rotate([0, tilt_angle, 0])
            children();
}

module wedge_outer_solid(r = edge_r) {
    dy = pod_len_y / 2 - r;
    z_peak_c = pod_peak_z - (r + r * sin(tilt_angle)) / cos(tilt_angle);
    z_nose_c = pod_peak_z - (r + (pod_width_x - r) * sin(tilt_angle)) / cos(tilt_angle);

    hull() {
        for (sx = [r, pod_width_x - r]) {
            for (sy = [-dy, dy]) {
                translate([sx, sy, 0])
                    cylinder(h = 0.05, r = r, $fn = 36);
            }
        }
        for (sy = [-dy, dy]) {
            translate([r, sy, z_peak_c])
                sphere(r = r, $fn = 36);
            translate([pod_width_x - r, sy, z_nose_c])
                sphere(r = r, $fn = 36);
        }
    }
}

module dovetail_rail_local(side, x_start, x_end, clr = 0) {
    y0 = side * (rail_y_inner - clr);
    y1 = side * (rail_y_top   + clr);
    y2 = side * (rail_y_bot   + clr);
    z_top = -lid_thickness + 0.40;
    z_bot = -(lid_thickness + rail_depth_z + clr);

    translate([x_start, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(height = x_end - x_start)
                polygon(points = [
                    [y0, z_top],
                    [y1, z_top],
                    [y2, z_bot],
                    [y0, z_bot]
                ]);
}

module trackpad_lid() {
    difference() {
        union() {
            intersection() {
                wedge_outer_solid();
                on_sloped_deck()
                    translate([-5, -pod_len_y, -lid_thickness])
                        cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
            }

            on_sloped_deck() {
                for (side = [-1, 1]) {
                    dovetail_rail_local(side, rail_start_s, rail_end_s, clr = 0);
                }
            }
        }

        on_sloped_deck()
            translate([tps_center_s, 0, 0])
                linear_extrude(height = 10.0, center = true)
                    rounded_rect_2d(window_width_s, window_len_y, window_corner_r);

        on_sloped_deck()
            translate([tps_center_s, 0, -(lip_thickness + 4.0)])
                linear_extrude(height = 8.0, center = true)
                    rounded_rect_2d(tps_width_s, tps_len_y, tps_corner_r);
    }
}

module trackpad_tray() {
    union() {
        difference() {
            difference() {
                wedge_outer_solid();
                on_sloped_deck()
                    translate([-5, -pod_len_y, -(lid_thickness + 0.15)])
                        cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
            }

            difference() {
                translate([wall_front_x, -(pod_len_y/2 - wall_side_y), floor_z])
                    cube([pod_width_x - wall_front_x - 3.8, pod_len_y - 2*wall_side_y, pod_peak_z]);

                on_sloped_deck()
                    translate([tps_center_s + tps_width_s/2 - 4.2, -pod_len_y/2, -25.0])
                        cube([4.0, pod_len_y, 25.0]);
            }

            on_sloped_deck() {
                for (side = [-1, 1]) {
                    dovetail_rail_local(side, -5.0, rail_end_s + rail_clr, clr = rail_clr);
                }
            }

            translate([0, pogo_y_offset, pogo_z])
                stadium_yz(len_y = 22.90, height_z = 4.15, depth_x = 6.0);

            translate([wall_front_x + 1.5, pogo_y_offset, pogo_z])
                stadium_yz(len_y = 25.00, height_z = 4.30, depth_x = 3.0);
        }

        translate([0, pogo_y_offset, align_key_z])
            tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20);
    }
}

module trackpad_lid_flat() {
    rotate([0, 180 - tilt_angle, 0])
        translate([0, 0, -pod_peak_z])
            trackpad_lid();
}

// =========================================================================
// 3. Combined Single-STL Output (Tray Moved Up +Y to y = 12)
// =========================================================================
union() {
    // 1. Left Middle Layer (flipped upside down onto Z = 0, shifted to y = -101)
    translate([-130, -101, 0])
        left_middle_layer_flipped();

    // 2. Left Trackpad Tray (moved up +Y from y = -8 -> y = 12)
    translate([-72, 12, 0])
        trackpad_tray();

    // 3. Left Trackpad Lid (in place)
    translate([54, 16, 0])
        trackpad_lid_flat();
}
