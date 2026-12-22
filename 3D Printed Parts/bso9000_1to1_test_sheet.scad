// BSO-9000 1:1 Verification Sheet (Matches flat views in standard Top View: Ctrl+4)
// Usage: Press F6 (Render) -> View -> Top (Ctrl+4) -> File -> Export -> Export as SVG

use <bso9000_middle_layers.scad>;
use <bso9000_trackpad_pod.scad>;

// Helper: Flipped trackpad lid oriented horizontally (54 mm wide along X, 46 mm tall along Y)
module lid_flat_horizontal() {
    rotate([0, 0, 90])
        rotate([0, 180 - 31.0, 0])
            translate([0, 0, -28.0])
                trackpad_lid();
}

// 1. 50.0 x 10.0 mm Calibration Bar (X: 0..50, Y: 0..10)
translate([0, 0])
    square([50, 10]);

// 2a. Middle Layer Outer Mating Face — 54 x 12 mm (X: 0..54, Y: 20..32)
//     Bottom corner on right; shows pogo through-slot & blind alignment socket
translate([0, 20])
    intersection() {
        square([54, 15]);
        projection(cut = true)
            rotate([-90, 0, 0])
                rotate([0, 0, 90])
                    translate([-215.40, 123.20, 0])
                        left_middle_layer();
    }

// 2b. Middle Layer Interior Pogo Pocket — 54 x 12 mm (X: 0..54, Y: 40..52)
//     Bottom corner on left (matches interior view); shows 25.0 mm ear channel + 19.2 mm PCB tab pocket
translate([0, 40])
    intersection() {
        square([54, 15]);
        projection(cut = true)
            rotate([-90, 0, 0])
                rotate([0, 0, -90])
                    translate([-210.80, 177.20, 0])
                        left_middle_layer();
    }

// 3. Trackpad Pod Mating Face — 54 x 28 mm (X: 70..124, Y: 20..48)
//    Sliced cleanly at x = 0.80 mm (inside 1.85 mm front wall), peg outline subtracted
translate([97, 20])
    difference() {
        projection(cut = true)
            rotate([-90, 0, 0])
                rotate([0, 0, 90])
                    translate([-0.80, 0, 0]) {
                        trackpad_tray();
                        trackpad_lid();
                    }
        projection(cut = true)
            rotate([-90, 0, 0])
                rotate([0, 0, 90])
                    translate([0.20, 0, 0])
                        trackpad_tray();
    }

// 4a. Trackpad Lid Combined Blueprint — 54 x 46 mm (X: 0..54, Y: 60..106)
//     Shows both the 38.40 x 41.40 mm touch window and a 0.35 mm outline of the 40.80 x 43.80 mm TPS43 pocket
translate([27, 106]) {
    difference() {
        projection(cut = true)
            translate([0, 0, -0.50])
                lid_flat_horizontal();
        difference() {
            offset(delta = 0.35)
                difference() {
                    projection(cut = true)
                        translate([0, 0, -0.50])
                            lid_flat_horizontal();
                    projection(cut = true)
                        translate([0, 0, -1.50])
                            lid_flat_horizontal();
                }
            difference() {
                projection(cut = true)
                    translate([0, 0, -0.50])
                        lid_flat_horizontal();
                projection(cut = true)
                    translate([0, 0, -1.50])
                        lid_flat_horizontal();
            }
        }
    }
}

// 4b. Standalone TPS43 Pocket Cutout — 54 x 46 mm (X: 70..124, Y: 60..106)
//     Drop your physical Azoteq TPS43-201A-S directly onto this 40.80 x 43.80 mm opening
translate([97, 106])
    projection(cut = true)
        translate([0, 0, -1.50])
            lid_flat_horizontal();