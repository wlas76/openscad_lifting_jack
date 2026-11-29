/* [Output] */
export_part = "assembly"; // [assembly,liner,fit_coupon,schematic]
show_scan = false;

/* [TPU liner, mm] */
liner_length = 46;
coupon_length = 20;
side_clearance = 0.30;
floor_thickness = 8.00;
recess_diameter = 15.00;
recess_depth = 2.00;
wall_thickness = 4.80;
liner_top_z = 16.00;
lock_end_clearance = 0.40;

/* [Hidden] */
// Positive-X profiles in the reference X/Z coordinate system.
inner_wall = [
    [11.10, 3.70], [12.10, 3.95], [12.90, 4.55], [13.35, 5.50],
    [13.45, 7.10], [13.65, 9.55], [13.85, 12.00], [14.05, 13.10],
    [14.10, 14.65], [13.85, 16.25], [12.65, 17.50], [11.15, 18.50],
    [10.15, 19.25], [9.35, 20.15], [8.95, 21.00]
];
outer_base = [
    [11.10, 0], [13.70, 0.45], [14.60, 1.00], [15.50, 1.55],
    [16.10, 2.30], [16.70, 3.05], [17.35, 4.85], [17.60, 7.30],
    [17.95, 10.05], [18.25, 12.35]
];
outer_tip = [
    [18.50, 14.65], [18.10, 16.90], [17.00, 18.85], [15.45, 20.35],
    [13.65, 21.60], [12.35, 22.35], [11.45, 22.50], [10.55, 22.30],
    [9.25, 21.65]
];
floor_z = inner_wall[0][1];
claw_length = 50;
tip_start_y = 7.5;
tooth_gap_length = 2 * tip_start_y;

function reverse_points(points) =
    [for (i = [len(points) - 1 : -1 : 0]) points[i]];

function mirror_x(points) = [for (p = points) [-p[0], p[1]]];

function symmetric_section(right_side) =
    concat(right_side, mirror_x(reverse_points(right_side)));

function wall_x_at(z, i = 0) =
    let(a = inner_wall[i], b = inner_wall[i + 1])
    z <= b[1] ? a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1])
              : wall_x_at(z, i + 1);

module xz_prism(points, length, y_center = 0) {
    translate([0, y_center, 0])
        rotate([90, 0, 0])
            linear_extrude(height = length, center = true)
                polygon(points);
}

module schematic_claw() {
    lower_inner = [for (i = [0 : 7]) inner_wall[i]];
    lower_outline = concat(outer_base, reverse_points(lower_inner));
    full_outline = concat(outer_base, outer_tip, reverse_points(inner_wall));

    xz_prism(symmetric_section(lower_outline), claw_length);
    // Conservative simplification of the short transitions to the tall ends.
    for (side = [-1, 1])
        xz_prism(symmetric_section(full_outline), claw_length / 2 - tip_start_y,
                 side * (claw_length / 2 + tip_start_y) / 2);
}

module liner_channel(length) {
    floor_top = floor_z + floor_thickness;
    assert(length > 0 && length <= 47.8, "Liner must stay inside the end reliefs.");
    assert(side_clearance >= 0 && floor_thickness > 0);
    assert(liner_top_z > max(floor_top, 13.45) && liner_top_z <= 16.25);
    assert(wall_thickness > 0);
    assert(side_clearance + wall_thickness < inner_wall[0][0]);

    outer_wall = concat(
        [for (p = inner_wall) if (p[1] < liner_top_z)
            [p[0] - side_clearance, p[1]]],
        [[wall_x_at(liner_top_z) - side_clearance, liner_top_z]]
    );
    inner_liner = concat(
        [[wall_x_at(floor_top) - side_clearance - wall_thickness, floor_top]],
        [for (p = inner_wall) if (p[1] > floor_top && p[1] < liner_top_z)
            [p[0] - side_clearance - wall_thickness, p[1]]],
        [[wall_x_at(liner_top_z) - side_clearance - wall_thickness, liner_top_z]]
    );
    xz_prism(symmetric_section(concat(outer_wall, reverse_points(inner_liner))),
             length);
}

// The short tabs sit above the shoulders and stop within the tooth width.
module locking_tabs(length) {
    lock_length = tooth_gap_length - 2 * lock_end_clearance;
    assert(lock_end_clearance >= 0.2 && lock_length > 0 && lock_length < length);
    bridge_bottom = 13.45;
    bridge_top = liner_top_z;
    root_bottom = wall_x_at(bridge_bottom) - side_clearance - wall_thickness / 2;
    root_top = wall_x_at(bridge_top) - side_clearance - wall_thickness / 2;
    tab_outer_x = 16.40;
    profile = [
        [root_bottom, bridge_bottom], [tab_outer_x, bridge_bottom],
        [tab_outer_x, bridge_top], [root_top, bridge_top]
    ];
    // Trim the positive-Y outer corners in plan view.
    tab_end_y = lock_length / 2;
    lead_in = [
        [tab_outer_x - 1.4, tab_end_y],
        [tab_outer_x + 1, tab_end_y + 1],
        [tab_outer_x + 1, tab_end_y - 2.0],
        [tab_outer_x, tab_end_y - 2.0]
    ];

    difference() {
        union() {
            xz_prism(profile, lock_length);
            xz_prism(mirror_x(profile), lock_length);
        }
        translate([0, 0, bridge_bottom - 0.01])
            linear_extrude(height = bridge_top - bridge_bottom + 0.02) {
                polygon(lead_in);
                polygon(mirror_x(lead_in));
            }
    }
}

module tpu_liner(length) {
    floor_half_width = inner_wall[0][0];
    assert(recess_depth > 0 && recess_depth < floor_thickness,
           "The recess must leave a solid floor.");
    assert(recess_diameter > 0 && recess_diameter < min(length, 2 * floor_half_width),
           "The recess must fit inside the floor.");

    difference() {
        union() {
            liner_channel(length);
            locking_tabs(length);
        }
        translate([0, 0, floor_z - 0.01])
            cylinder(d = recess_diameter, h = recess_depth + 0.01, $fn = 120);
    }
}

module print_liner(length) {
    translate([0, 0, -floor_z])
        tpu_liner(length);
}

if (export_part == "assembly") {
    if (show_scan)
        %import("lifting_jack.stl", convexity = 8);
    else
        color("Silver") schematic_claw();
    color("DarkOrange") tpu_liner(liner_length);
} else if (export_part == "liner") {
    print_liner(liner_length);
} else if (export_part == "fit_coupon") {
    print_liner(coupon_length);
} else if (export_part == "schematic") {
    schematic_claw();
}
