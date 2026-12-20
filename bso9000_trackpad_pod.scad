// BSO-9000 Magnetic Trackpad Pod (Azoteq TPS43-201A-S + MECCANIXITY FFC Breakout)
// Screwless top-to-bottom (peak -> nose) slide-on dovetail lid (tuned for JLC Black Resin)
// Matches TPS43-201A-S rounded-corner outline (43.30 ±0.2 x 40.30 ±0.2 mm, r ~ 3.2 mm)
// Includes internal VHB-cushioned support rib behind TPS43 nose edge
//
// Set render_half and render_part before exporting STL (F6 -> F7):
render_half        = "right";     // "left" (attaches to left half) | "right" (attaches to right half)
render_part        = "tray"; // "assembly" (preview both) | "tray" (bottom wedge) | "lid" (top bezel)
align_bottom_flush = true;       // true = pod bottom flush w/ keyboard bottom; false = centered on bottom key
use_snap_detents   = false;      // false = smooth friction-fit rails (recommended for rigid SLA resin)

$fn = 64;

// =========================================================================
// Ergonomic, Alignment & Stackup Parameters
// =========================================================================
plate_bottom_t   = 1.60;                     // FR4 bottom plate thickness
pogo_z           = plate_bottom_t + 3.90;    // 5.50 mm from bottom of pod (matches Z_mid = 3.90 mm)
align_key_z      = plate_bottom_t + 9.15;    // 10.75 mm from bottom of pod

pod_peak_z       = 28.0;  // ~0.7-1.7 mm below Cherry R4 keycap top (30.0 mm w/ 2 mm SKUF feet)
tilt_angle       = 31.0;  // Thumb-facing roll tilt (degrees)
deck_len         = 46.0;  // Sloped deck length (clears 40.8 mm TPS43 + 1.5 mm peak/nose fillets)
pod_len_y        = 54.0;  // Portrait Y length
edge_r           = 1.50;  // Outer edge fillet radius (keeps z = 0 base & x = 0 mating zone flat)

// Pogo Y offset in pod local coords:
//   Keyboard bottom edge is 18.50 mm below pogo center (16.20 + 2.30 mm in config.yaml)
pogo_y_offset    = align_bottom_flush ? (-pod_len_y / 2 + 18.50) : 2.30;

// Derived wedge dimensions
pod_width_x      = deck_len * cos(tilt_angle);              // ~39.43 mm horizontal footprint
pod_nose_z       = pod_peak_z - deck_len * sin(tilt_angle); // ~4.31 mm nose height
lid_thickness    = 2.80;  // 1.0 mm front retaining lip + 1.8 mm TPS43 recess
wall_front_x     = 1.85;  // Matches keyboard middle-layer pogo front wall
wall_side_y      = 5.50;  // Hollow interior cavity is 43.0 mm wide (±21.50 mm)
floor_z          = 1.80;  // Bottom tray floor thickness
back_wall_clr    = 2.20;  // Sloped-normal clearance notch depth in peak wall for TPS43 components + FFC
notch_inset_y    = 7.50;  // Pull notch inward from each inner dovetail rail
notch_corner_r   = 0.80;  // Rounded corner radius on the peak-wall clearance notch

// Azoteq TPS43-201A-S dimensions (43.30 ±0.2 mm along Y, 40.30 ±0.2 mm along slope X, r ~ 3.2 mm)
tps_len_y        = 43.80; // 43.30 + 0.50 mm clearance for PCB + SLA tolerances
tps_width_s      = 40.80; // 40.30 + 0.50 mm clearance for PCB + SLA tolerances
tps_corner_r     = 3.20;  // Matches die-cut rounded corners on TPS43 PCB
tps_center_s     = deck_len / 2 + 0.50;

window_len_y     = 41.40; // Leaves uniform 1.20 mm retaining lip around entire perimeter
window_width_s   = 38.40;
window_corner_r  = 2.00;  // Concentric with pocket (3.20 - 1.20 mm lip)
lip_thickness    = 1.00;  // Front retaining lip thickness over TPS43 edges

// Reinforced slide-on dovetail rail parameters (in sloped deck local coords)
rail_start_s     = 3.00;  // Starts 3 mm below peak
rail_end_s       = deck_len - 7.50; // Stops 7.5 mm before nose (stays well above bottom floor)
rail_depth_z     = 2.00;  // Protrudes 2.00 mm below lid split plane
rail_y_inner     = 23.00; // 1.10 mm clear of ±21.90 mm TPS43 pocket
rail_y_top       = 24.70; // Neck width = 1.70 mm
rail_y_bot       = 25.40; // Tip width = 2.40 mm (~19 deg flare, prints support-free)
rail_clr         = 0.2;   // Sliding clearance per side for JLC3DP SLA (±0.20 mm rated tolerance)
detent_s         = 7.00;  // Snap-detent position along slope (unused when use_snap_detents = false)

// =========================================================================
// Helpers
// =========================================================================
module rounded_rect_2d(w, h, r) {
    offset(r = r)
        offset(delta = -r)
            square([w, h], center = true);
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

// Tapered alignment peg protruding -X into keyboard's 0.95 mm shallow blind socket
module tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20) {
    hull() {
        translate([0.20, 0, 0])
            stadium_yz(len_y = len_y, height_z = height_z, depth_x = 0.40);
        translate([-depth_x + 0.05, 0, 0])
            stadium_yz(len_y = len_y - 2*taper, height_z = height_z - 2*taper, depth_x = 0.10);
    }
}

// Transform into sloped deck local coordinates:
//   Local +X = down the slope (0 at peak -> deck_len at nose)
//   Local +Y = along pod portrait length
//   Local +Z = outward normal of trackpad surface (0 = outer touch face)
module on_sloped_deck() {
    translate([0, 0, pod_peak_z])
        rotate([0, tilt_angle, 0])
            children();
}

// Rounded outer wedge shell (flat z = 0 base, rounded vertical corners + peak/nose/side edges)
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

// Single dovetail rail extruded along sloped deck +X (side = +1 or -1)
module dovetail_rail_local(side, x_start, x_end, clr = 0) {
    y0 = side * (rail_y_inner - clr);
    y1 = side * (rail_y_top   + clr);
    y2 = side * (rail_y_bot   + clr);
    z_top = -lid_thickness + 0.40; // Slight overlap into lid for solid union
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

// =========================================================================
// Part 1: Top Bezel Lid (Slides Peak -> Nose onto Tray, Support-Free)
// =========================================================================
module trackpad_lid() {
    difference() {
        union() {
            // 1. Main sloped lid shell
            intersection() {
                wedge_outer_solid();
                on_sloped_deck()
                    translate([-5, -pod_len_y, -lid_thickness])
                        cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
            }

            // 2. Integral Left & Right Dovetail Slide Rails + Optional Snap Detent Bumps
            on_sloped_deck() {
                for (side = [-1, 1]) {
                    dovetail_rail_local(side, rail_start_s, rail_end_s, clr = 0);
                    if (use_snap_detents) {
                        translate([detent_s, side * ((rail_y_inner + rail_y_bot) / 2), -(lid_thickness + rail_depth_z)])
                            scale([1.4, 1.0, 0.7])
                                sphere(r = 0.45, $fn = 24);
                    }
                }
            }
        }

        // 3. Open Rounded Touch Window (38.40 mm along slope x 41.40 mm portrait along Y, r = 2.0 mm)
        on_sloped_deck()
            translate([tps_center_s, 0, 0])
                linear_extrude(height = 10.0, center = true)
                    rounded_rect_2d(window_width_s, window_len_y, window_corner_r);

        // 4. Underside Rounded Recessed Pocket for TPS43-201A-S (40.80 x 43.80 mm, r = 3.2 mm)
        on_sloped_deck()
            translate([tps_center_s, 0, -(lip_thickness + 4.0)])
                linear_extrude(height = 8.0, center = true)
                    rounded_rect_2d(tps_width_s, tps_len_y, tps_corner_r);
    }
}

// =========================================================================
// Part 2: Bottom Wedge Tray (Holds Pogo Connector, Align Peg, VHB Rib & FFC Adapter)
// =========================================================================
module trackpad_tray() {
    notch_half_y = max(1.0, rail_y_inner - notch_inset_y);
    notch_span_y = max(0.01, (notch_half_y - notch_corner_r) * 2);

    union() {
        difference() {
            // 1. Base tray solid (everything below the lid split plane, 0.15 mm seam clearance)
            difference() {
                wedge_outer_solid();
                on_sloped_deck()
                    translate([-5, -pod_len_y, -(lid_thickness + 0.15)])
                        cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
            }

            // 2. Hollow Interior Electronics Cavity (with nose-side support rib for 3M 5925 VHB tape)
            difference() {
                translate([wall_front_x, -(pod_len_y/2 - wall_side_y), floor_z])
                    cube([pod_width_x - wall_front_x - 3.8, pod_len_y - 2*wall_side_y, pod_peak_z]);

                // 4.0 mm wide support rib under the component-free nose edge of the TPS43
                on_sloped_deck()
                    translate([tps_center_s + tps_width_s/2 - 4.2, -pod_len_y/2, -25.0])
                        cube([4.0, pod_len_y, 25.0]);
            }

            // 3. Matching Dovetail Slide Channels (open at peak x < 0, closed stop at rail_end_s)
            on_sloped_deck() {
                for (side = [-1, 1]) {
                    dovetail_rail_local(side, -5.0, rail_end_s + rail_clr, clr = rail_clr);
                    if (use_snap_detents) {
                        translate([detent_s, side * ((rail_y_inner + rail_y_bot) / 2), -(lid_thickness + rail_depth_z + rail_clr)])
                            scale([1.5, 1.1, 0.8])
                                sphere(r = 0.50, $fn = 24);
                    }
                }
            }

            // 3b. Rounded Peak-Wall Clearance Notch (8 mm inward from each inner rail)
            intersection() {
                translate([-1.0, -pod_len_y, floor_z])
                    cube([wall_front_x + 2.0, pod_len_y * 2, pod_peak_z]);
                on_sloped_deck()
                    translate([0, 0, -(lid_thickness + 0.15 + back_wall_clr)])
                        hull() {
                            for (sy = [-notch_span_y / 2, notch_span_y / 2]) {
                                translate([0, sy, notch_corner_r])
                                    rotate([0, 90, 0])
                                        cylinder(h = 20.0, r = notch_corner_r, center = true, $fn = 36);
                            }
                            translate([0, 0, notch_corner_r + 6.0])
                                cube([20.0, notch_half_y * 2, 12.0], center = true);
                        }
            }

            // 4. 6-Pin Pogo Through-Slot at Z_pod = 5.50 mm
            translate([0, pogo_y_offset, pogo_z])
                stadium_yz(len_y = 23.00, height_z = 4.15, depth_x = 6.0);

            // 5. Internal Pogo Retention-Ear Relief behind Front Wall (25.00 mm wide)
            translate([wall_front_x + 1.5, pogo_y_offset, pogo_z])
                stadium_yz(len_y = 25.00, height_z = 4.30, depth_x = 3.0);
        }

        // 6. Protruding Upper Center Alignment Key Peg at Z_pod = 10.75 mm (0.80 mm long)
        translate([0, pogo_y_offset, align_key_z])
            tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20);

    }
}

// =========================================================================
// Render Selection
// =========================================================================
module render_selected_part() {
    if (render_part == "assembly") {
        color("#2E2E2E") trackpad_tray();
        color("#5A5A5A") trackpad_lid();
    } else if (render_part == "tray") {
        trackpad_tray();
    } else if (render_part == "lid") {
        // Flip lid flat onto its outer bezel face for clean support-free printing
        rotate([0, 180 - tilt_angle, 0])
            translate([0, 0, -pod_peak_z])
                trackpad_lid();
    }
}

if (render_half == "right") {
    render_selected_part();
} else {
    mirror([1, 0, 0])
        render_selected_part();
}