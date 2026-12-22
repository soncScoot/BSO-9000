// BSO-9000 Magnetic Thumbstick Pod (GuliKit NS40T TMR + MECCANIXITY 5-Pin FFC + RP2040-Zero)
// Built directly on bso9000_trackpad_pod.scad geometry — lid is drop-in compatible with the trackpad tray.
// Screwless top-to-bottom (peak -> nose) slide-on dovetail lid (tuned for JLC Black Resin).
//
// Set render_half and render_part before exporting STL (F6 -> F7):
render_half        = "left";     // "left" (attaches to left half) | "right" (attaches to right half)
render_part        = "assembly";      // "assembly" (preview both) | "tray" (bottom wedge) | "lid" (top bezel)
align_bottom_flush = true;       // true = pod bottom flush w/ keyboard bottom; false = centered on bottom key
use_snap_detents   = false;      // false = smooth friction-fit rails (recommended for rigid SLA resin)
include_vhb_rib    = false;      // false = open cavity for RP2040-Zero + 5-pin FFC breakout

$fn = 64;

// =========================================================================
// Ergonomic, Alignment & Stackup Parameters (Matched to bso9000_trackpad_pod.scad)
// =========================================================================
plate_bottom_t   = 1.60;                     // FR4 bottom plate thickness
pogo_z           = plate_bottom_t + 3.90;    // 5.50 mm from bottom of pod
align_key_z      = plate_bottom_t + 9.15;    // 10.75 mm from bottom of pod

pod_peak_z       = 28.0;  // ~0.7-1.7 mm below Cherry R4 keycap top (30.0 mm w/ 2 mm SKUF feet)
tilt_angle       = 31.0;  // Thumb-facing roll tilt (degrees)
deck_len         = 46.0;  // Sloped deck length
pod_len_y        = 54.0;  // Portrait Y length
edge_r           = 1.50;  // Outer edge fillet radius

pogo_y_offset    = align_bottom_flush ? (-pod_len_y / 2 + 18.50) : 2.30;

// Derived wedge dimensions
pod_width_x      = deck_len * cos(tilt_angle);              // ~39.43 mm horizontal footprint
pod_nose_z       = pod_peak_z - deck_len * sin(tilt_angle); // ~4.31 mm nose height
lid_thickness    = 2.80;  // Matches trackpad_lid split plane & dovetail rails
wall_front_x     = 1.85;  // Matches keyboard middle-layer pogo front wall
wall_side_y      = 5.50;  // Hollow interior cavity is 43.0 mm wide (±21.50 mm)
floor_z          = 1.80;  // Bottom tray floor thickness
back_wall_clr    = 2.20;  // Sloped-normal clearance notch depth in peak wall
notch_inset_y    = 7.50;  // Pull notch inward from each inner dovetail rail
notch_corner_r   = 0.80;  // Rounded corner radius on the peak-wall clearance notch

// =========================================================================
// GuliKit NS40T (Joy-Con TMR) Mounting Parameters
// NOTE: Verify stick_boss_xy and stick_hole_d with calipers once NS40T arrives!
// =========================================================================
stick_center_s   = 22.00; // Along slope from peak (keeps ~21+ mm from pogo magnets)
stick_center_y   = 0.00;  // Centered along pod Y
stick_rot_deg    = 0;     // Rotate 0/90/180/270 for cleanest FFC ribbon routing; compensate in QMK

stick_bezel_t    = 1.20;  // Top wall thickness directly around stick shaft (recessed from 2.80 mm lid)
stick_hole_d     = 15.80; // Circular bezel opening for Joy-Con shaft/dust skirt (remove cap to install)
stick_pocket_s   = 26.00; // Underside recess along slope (fits ~18 mm body + mounting ears)
stick_pocket_y   = 26.00; // Underside recess along Y (stays well inside ±23.0 mm dovetail rails)
stick_pocket_r   = 2.00;  // Corner radius of underside recess

// Diagonal mounting ear hole coordinates [local_s, local_y] relative to stick center
// Update these two [x, y] pairs after calipering the physical NS40T ears:
stick_boss_xy    = [
    [ 10.50,  6.50],
    [-10.50, -6.50]
];
boss_od          = 4.20;  // Screw boss outer diameter
boss_hole_d      = 1.65;  // Pilot hole (1.45 for M1.6 self-tap / 1.65-1.75 for M2 self-tap)
boss_h           = 3.50;  // Boss height downward from recessed shelf (ends at z = -4.70 mm)

// =========================================================================
// Reinforced Slide-On Dovetail Rail Parameters (Matched to bso9000_trackpad_pod.scad)
// =========================================================================
rail_start_s     = 3.00;
rail_end_s       = deck_len - 7.50;
rail_depth_z     = 2.00;
rail_y_inner     = 23.00;
rail_y_top       = 24.70;
rail_y_bot       = 25.40;
rail_clr         = 0.20;
detent_s         = 7.00;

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

module tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20) {
    hull() {
        translate([0.20, 0, 0])
            stadium_yz(len_y = len_y, height_z = height_z, depth_x = 0.40);
        translate([-depth_x + 0.05, 0, 0])
            stadium_yz(len_y = len_y - 2*taper, height_z = height_z - 2*taper, depth_x = 0.10);
    }
}

// Local +X = down slope (0 at peak -> deck_len at nose)
// Local +Y = along pod portrait length
// Local +Z = outward normal of top deck (0 = outer face, -lid_thickness = tray split plane)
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

// =========================================================================
// Part 1: Thumbstick Lid (Slides Peak -> Nose onto Tray, Support-Free)
// =========================================================================
module thumbstick_lid() {
    union() {
        difference() {
            union() {
                // 1. Main sloped lid shell
                intersection() {
                    wedge_outer_solid();
                    on_sloped_deck()
                        translate([-5, -pod_len_y, -lid_thickness])
                            cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
                }

                // 2. Integral Left & Right Dovetail Slide Rails + Optional Snap Detents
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

            // 3. Underside Recessed Pocket for NS40T Body + Ears (leaves stick_bezel_t top wall)
            on_sloped_deck()
                translate([stick_center_s, stick_center_y, -(stick_bezel_t + 4.0)])
                    rotate([0, 0, stick_rot_deg])
                        linear_extrude(height = 8.0, center = true)
                            rounded_rect_2d(stick_pocket_s, stick_pocket_y, stick_pocket_r);

            // 4. Circular Top Opening for Joy-Con / NS40T Shaft & Dust Skirt
            on_sloped_deck()
                translate([stick_center_s, stick_center_y, 0])
                    cylinder(h = 10.0, d = stick_hole_d, center = true);
        }

        // 5. Underside Mounting Screw Bosses (anchored cleanly into recessed ceiling)
        on_sloped_deck()
            translate([stick_center_s, stick_center_y, 0])
                rotate([0, 0, stick_rot_deg])
                    for (p = stick_boss_xy) {
                        translate([p[0], p[1], -stick_bezel_t])
                            difference() {
                                translate([0, 0, -(boss_h - 0.40) / 2])
                                    cylinder(h = boss_h + 0.40, d = boss_od, center = true);
                                translate([0, 0, -boss_h / 2 - 0.10])
                                    cylinder(h = boss_h + 0.40, d = boss_hole_d, center = true);
                            }
                    }
    }
}

// =========================================================================
// Part 2: Bottom Wedge Tray (Identical Mating Geometry to Trackpad Tray)
// =========================================================================
module thumbstick_tray() {
    notch_half_y = max(1.0, rail_y_inner - notch_inset_y);
    notch_span_y = max(0.01, (notch_half_y - notch_corner_r) * 2);

    union() {
        difference() {
            // 1. Base tray solid
            difference() {
                wedge_outer_solid();
                on_sloped_deck()
                    translate([-5, -pod_len_y, -(lid_thickness + 0.15)])
                        cube([deck_len + 15, pod_len_y * 2, lid_thickness + 10]);
            }

            // 2. Hollow Interior Electronics Cavity
            difference() {
                translate([wall_front_x, -(pod_len_y/2 - wall_side_y), floor_z])
                    cube([pod_width_x - wall_front_x - 3.8, pod_len_y - 2*wall_side_y, pod_peak_z]);

                if (include_vhb_rib) {
                    on_sloped_deck()
                        translate([39.7, -pod_len_y/2, -25.0])
                            cube([4.0, pod_len_y, 25.0]);
                }
            }

            // 3. Matching Dovetail Slide Channels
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

            // 3b. Rounded Peak-Wall Clearance Notch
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

        // 6. Protruding Upper Center Alignment Key Peg at Z_pod = 10.75 mm
        translate([0, pogo_y_offset, align_key_z])
            tapered_align_peg(len_y = 7.60, height_z = 1.70, depth_x = 0.80, taper = 0.20);
    }
}

// =========================================================================
// Render Selection
// =========================================================================
module render_selected_part() {
    if (render_part == "assembly") {
        color("#2E2E2E") thumbstick_tray();
        color("#5A5A5A") thumbstick_lid();
    } else if (render_part == "tray") {
        thumbstick_tray();
    } else if (render_part == "lid") {
        // Flip lid flat onto its outer bezel face for clean support-free printing
        rotate([0, 180 - tilt_angle, 0])
            translate([0, 0, -pod_peak_z])
                thumbstick_lid();
    }
}

if (render_half == "right") {
    render_selected_part();
} else {
    mirror([1, 0, 0])
        render_selected_part();
}