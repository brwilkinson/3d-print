// Rack-to-GoPro light mount — built one step at a time.
// STEP 1: one plain rack plate. Save a separate backplate before adding the GoPro interface.
// All dimensions are in millimeters.

$fn = 64;

plate_length = 70;       // User specified overall length.
plate_width = 19;        // User selected to match the GoPro reference width.
plate_thickness = 6.5;   // User updated thickness; verify flatness and bolt engagement with print.
hole_spacing = 50;       // User specified center-to-center spacing for the rack holes.
m5_clearance = 5.3;      // Provisional clearance diameter; verify with a physical print and bolts.
corner_radius = 3;       // STEP 2: adjustable outline corner radius; preserves overall plate dimensions.
edge_roundover = 0.8;    // STEP 3 trial: top outside-edge roundover radius.
hole_roundover = 0.5;    // STEP 5 target: top-side roundover around M5 clearance holes; geometry pending.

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

difference() {
    top_rounded_plate_body();
    for (x = [-hole_spacing / 2, hole_spacing / 2])
        translate([x, 0, 0])
            cylinder(d = m5_clearance, h = plate_thickness + 2, center = true);
    // STEP 5 target recorded: top-side hole-edge roundover is deferred because
    // the first torus cutter produced a non-manifold export. Countersinking stays
    // reserved for the future GoPro-side plate.
}
