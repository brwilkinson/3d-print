// Rack-to-GoPro light mount — built one step at a time.
// STEP 1: one plain rack plate. Save a separate backplate before adding the GoPro interface.
// All dimensions are in millimeters.

$fn = 64;

// GoPro geometry copied directly from GoPro_Mount.scad.
extra_mount_depth = 3;
gopro_mount_offset_z = 13.55; // Lower the restored gap version by one 0.2 mm layer.

plate_length = 70;       // User specified overall length.
plate_width = 19;        // STEP 11: original 15 mm width plus 2 mm on each side.
plate_thickness = 6.5;   // User updated thickness; verify flatness and bolt engagement with print.
hole_spacing = 50;       // User specified center-to-center spacing for the rack holes.
m5_clearance = 5.3;      // Provisional clearance diameter; verify with a physical print and bolts.
corner_radius = 3;       // STEP 2: adjustable outline corner radius; preserves overall plate dimensions.
edge_roundover = 0.8;    // STEP 3 trial: top outside-edge roundover radius.
hole_roundover = 0.5;    // STEP 5 target: top-side roundover around M5 clearance holes; geometry pending.
nut_across_flats = 8;    // STEP 6: measured M5 hex nut width across opposite flats.
nut_fit = 0.2;           // STEP 6: provisional clearance on each side of the nut pocket.
nut_pocket_depth = 3;   // STEP 6: depth from the rounded/front face.
circular_recess_diameter = 10; // STEP 7 trial; increase to 10.5 or 11 after hardware review.
circular_recess_depth = 1.5;   // STEP 7 trial depth from the rounded/front face.
circular_recess_roundover = 0.5; // STEP 8 target; deferred because the trial cutter was non-manifold.

module plate_outline() {
    offset(r = corner_radius)
        square([plate_length - 2 * corner_radius, plate_width - 2 * corner_radius], center = true);
}

module plate_body() {
    // STEP 1/2: plate with rounded outline corners.
    linear_extrude(height = plate_thickness, center = true)
        plate_outline();
}

// STEP 3: trial top-side edge roundover only. The underside remains square
// for a flat rack/plate interface; this is intentionally a reversible experiment.
module rounded_edges_body() {
    minkowski() {
        linear_extrude(height = plate_thickness - 2 * edge_roundover, center = true)
            offset(r = -edge_roundover)
                plate_outline();
        sphere(r = edge_roundover);
    }
}

module top_rounded_plate_body() {
    // Keep the lower body square and use only the upper band of the rounded body.
    union() {
        translate([0, 0, -edge_roundover / 2])
            linear_extrude(height = plate_thickness - edge_roundover, center = true)
                plate_outline();
        intersection() {
            rounded_edges_body();
            translate([0, 0, plate_thickness / 2 - edge_roundover / 2])
                cube([plate_length + 2, plate_width + 2, edge_roundover], center = true);
        }
    }
}

module hex_nut_pocket() {
    // STEP 6: six-sided M5 nut pocket. OpenSCAD's circumradius is
    // across-flats / sqrt(3) for a regular hexagon.
    cylinder(r = (nut_across_flats + 2 * nut_fit) / sqrt(3),
             h = nut_pocket_depth + 0.1, $fn = 6, center = false);
}

module gopro_nut_hole() {
    rotate([0, 90, 0])
        rotate([90, 0, 0])
            for (i = [0:(360 / 3):359])
                rotate([0, 0, i])
                    cube([4.6765, 8.1, 5], center = true);
}

module gopro_flap(width) {
    rotate([90, 0, 0])
        union() {
            translate([3.5, -7.5, 0])
                cube([4 + extra_mount_depth, 15, width]);
            translate([0, -7.5, 0])
                cube([7.5 + extra_mount_depth, 4, width]);
            translate([0, 3.5, 0])
                cube([7.5 + extra_mount_depth, 4, width]);
            difference() {
                cylinder(h = width, d = 15);
                translate([0, 0, -1])
                    cylinder(h = width + 2, d = 6);
            }
        }
}

module gopro_circular_recess() {
    // Straight 8 mm circular recess, 3 mm deep, along the flap thickness axis.
    rotate([90, 0, 0])
        cylinder(d = 8, h = 3, center = false);
}

module gopro_mount2() {
    union() {
        translate([0, 4, 0]) gopro_flap(3);
        difference() {
            translate([0, 13.5, 0]) gopro_flap(6);
            translate([0, 13.5, 0]) gopro_circular_recess();
        }
    }
}

module gopro_mount3() {
    union() {
        difference() {
            translate([0, -2.5, 0]) gopro_flap(8);
            translate([0, -8.5, 0]) gopro_nut_hole();
        }
        gopro_mount2();
    }
}

module circular_recess_cutter() {
    // STEP 7/8: named debug module for the circular recess profile.
    cylinder(d = circular_recess_diameter,
             h = circular_recess_depth + 0.1, center = false);
}

module top_rim_roundover_cutter() {
    // STEP 8 final experiment: one connected concave profile, revolved.
    // The top opening is wider than the vertical recess wall; the profile
    // narrows into the 10 mm circular recess without an undercut lip.
    rotate_extrude($fn = 64)
        polygon([
            [circular_recess_diameter / 2, plate_thickness / 2 - circular_recess_depth],
            [circular_recess_diameter / 2 + circular_recess_roundover, plate_thickness / 2],
            [circular_recess_diameter / 2 + circular_recess_roundover, plate_thickness / 2 + 0.1],
            [0, plate_thickness / 2 + 0.1],
            [0, plate_thickness / 2 - circular_recess_depth]
        ]);
}

// STEP 9: add the straight centered GoPro interface after the plate cuts.
union() {
    difference() {
        top_rounded_plate_body();
    for (x = [-hole_spacing / 2, hole_spacing / 2])
        translate([x, 0, 0])
            cylinder(d = m5_clearance, h = plate_thickness + 2, center = true);
    // STEP 5 target recorded: top-side hole-edge roundover is deferred because
    // the first torus cutter produced a non-manifold export.

    // STEP 6: capture one M5 nut at each rack hole from the rounded/front face.
    for (x = [-hole_spacing / 2, hole_spacing / 2])
        translate([x, 0, plate_thickness / 2 - nut_pocket_depth])
            hex_nut_pocket();

    // STEP 7/8: circular relief around each hex pocket with a smooth top
    // entry rim. The hex pocket and its capture edges remain square.
    for (x = [-hole_spacing / 2, hole_spacing / 2]) {
        translate([x, 0, plate_thickness / 2 - circular_recess_depth])
            circular_recess_cutter();
        // STEP 8 experiment: quarter-round cutter at the top entry lip.
        // The profile starts at the recess wall below the top and expands
        // outward at the plate's top surface. Remove if visual review rejects it.
        translate([x, 0, 0])
            top_rim_roundover_cutter();
    }
    }
    // STEP 9: use the original GoPro three-flap geometry, centered over the plate.
    // Restored STEP 10/11: original parallel mount at the gap-version height.
    // No added bridge or leg extension; not ready to print until the gap is fixed.
    translate([2.5, 0, gopro_mount_offset_z])
        rotate([0, 0, 90])
            rotate([0, 90, 0])
                gopro_mount3();
}
