/* [Output] */
export_part = "assembly"; // [assembly,liner,fit_coupon,top_coupon,schematic]
show_scan = false;

/* [TPU liner, mm] */
liner_length = 46;
coupon_length = 20;
side_clearance = 0.30;
floor_thickness = 8.00;
recess_diameter = 15.00;
recess_depth = 2.00;
wall_thickness = 4.80;
rim_above_claw = 1.00;
top_slot_width = 4.00;
top_slot_depth = 3.50;
tab_contour_top_z = 20.75;
wall_fill_inset = 2.70;
lock_end_clearance = 0.40;

/* [Upper slot coupon, mm] */
top_coupon_length = 10.00;
top_coupon_base = 7.00;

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
inner_tooth_crest = [[9.25, 21.65], [10.55, 22.30], [11.45, 22.50]];
outer_tip = concat([
    [18.50, 14.65], [18.10, 16.90], [17.00, 18.85], [15.45, 20.35],
    [13.65, 21.60], [12.35, 22.35]
], reverse_points(inner_tooth_crest));
outer_wall_profile = concat(outer_base, outer_tip);
claw_top_z = max([for (p = outer_tip) p[1]]);
rim_top_z = claw_top_z + rim_above_claw;
inner_wall_tip = inner_wall[len(inner_wall) - 1];
rim_outer_x = inner_wall_tip[0] - side_clearance;
floor_z = inner_wall[0][1];
claw_length = 50;
tip_start_y = 7.5;
tooth_gap_length = 2 * tip_start_y;
tab_base_z = 13.45;
tab_base_x = 16.40;
tab_setback = profile_x_at(outer_wall_profile, tab_base_z) - tab_base_x;

function reverse_points(points) =
    [for (i = [len(points) - 1 : -1 : 0]) points[i]];

function mirror_x(points) = [for (p = points) [-p[0], p[1]]];

function symmetric_section(right_side) =
    concat(right_side, mirror_x(reverse_points(right_side)));

function profile_x_at(profile, z, i = 0) =
    let(a = profile[i], b = profile[i + 1])
    z <= b[1] ? a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1])
              : profile_x_at(profile, z, i + 1);


function wall_x_at(z) = profile_x_at(inner_wall, z);

function tab_tooth_x_at(z) = profile_x_at(outer_wall_profile, z) - tab_setback;

function channel_inner_x(floor_top) =
    wall_x_at(floor_top) - side_clearance - wall_thickness - wall_fill_inset;

module xz_prism(points, length, y_center = 0) {
    translate([0, y_center, 0])
        rotate([90, 0, 0])
            linear_extrude(height = length, center = true)
                polygon(points);
}

module schematic_claw() {
    lower_inner = [for (i = [0 : 7]) inner_wall[i]];
    lower_outline = concat(outer_base, reverse_points(lower_inner));
    full_outline = concat(outer_wall_profile, reverse_points(inner_wall));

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
    assert(wall_thickness > 0);
    assert(side_clearance + wall_thickness < inner_wall[0][0]);

    assert(rim_above_claw >= 0 && floor_top < inner_wall_tip[1]);
    assert(wall_fill_inset >= 0);

    // Keep the upper rim inside the teeth without an outward lip.
    outer_wall = concat(
        [for (p = inner_wall) [p[0] - side_clearance, p[1]]],
        [[rim_outer_x, rim_top_z]]
    );
    fill_inner_x = channel_inner_x(floor_top);
    assert(fill_inner_x > 0 && fill_inner_x < min([for (p = outer_wall) p[0]]),
           "Wall fill must leave the channel open and fit inside the claw.");

    slot_half_width = top_slot_width / 2;
    slot_floor_z = rim_top_z - top_slot_depth;
    assert(slot_half_width > 0 && slot_half_width < fill_inner_x,
           "The top slot must be narrower than the base channel.");
    assert(top_slot_depth > 0 && slot_floor_z > floor_top,
           "The top slot must end above the base floor.");

    inner_liner = [[slot_half_width, slot_floor_z], [slot_half_width, rim_top_z]];

    xz_prism(symmetric_section(concat(outer_wall, reverse_points(inner_liner))),
             length);
}

// The tab follows the tooth contour with a setback that preserves its original base width.
module locking_tabs(length) {
    lock_length = tooth_gap_length - 2 * lock_end_clearance;
    assert(lock_end_clearance >= 0.2 && lock_length > 0 && lock_length < length);
    assert(tab_contour_top_z > tab_base_z && tab_contour_top_z <= inner_wall_tip[1]);

    contour_heights = concat(
        [tab_base_z],
        [for (p = outer_tip) if (p[1] > tab_base_z && p[1] < tab_contour_top_z) p[1]],
        [tab_contour_top_z]
    );
    // Bring the tabs flush with the walls by the tooth crest for insertion clearance.
    tab_outline = concat(
        [for (z = contour_heights) [tab_tooth_x_at(z), z]],
        [[rim_outer_x, claw_top_z]]
    );

    inner_x = channel_inner_x(floor_z + floor_thickness);
    chamfer_width = min(1.4, 0.75 * (rim_outer_x - inner_x));
    root_x = (inner_x + rim_outer_x - chamfer_width) / 2;
    end_y = lock_length / 2;

    vertices = [for (p = tab_outline)
        let(outer_x = p[0], z = p[1])
        each [
            [root_x, -end_y, z],
            [outer_x, -end_y, z],
            [outer_x, end_y - 2.0, z],
            [outer_x - chamfer_width, end_y, z],
            [root_x, end_y, z]
        ]
    ];
    section_size = 5;
    last = len(vertices) - section_size;
    faces = concat(
        [[for (i = [0 : section_size - 1]) i]],
        [for (section = [0 : len(tab_outline) - 2], i = [0 : section_size - 1])
            let(lower = section * section_size, upper = lower + section_size,
                next = (i + 1) % section_size)
            each [[lower + i, upper + i, upper + next],
                  [lower + i, upper + next, lower + next]]
        ],
        [[for (i = [section_size - 1 : -1 : 0]) last + i]]
    );

    polyhedron(vertices, faces);
    mirror([1, 0, 0]) polyhedron(vertices, faces);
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

module print_top_coupon() {
    height = top_slot_depth + top_coupon_base;
    bottom_z = rim_top_z - height;
    half_width = max([for (p = outer_wall_profile) p[0]]);
    assert(top_coupon_length > 0 && top_coupon_length <= liner_length,
           "The coupon must fit along the liner.");
    assert(top_coupon_base > 0 && bottom_z > floor_z,
           "The coupon must leave material below the slot and cut above the liner base.");

    translate([0, 0, -bottom_z])
        intersection() {
            tpu_liner(liner_length);
            translate([-half_width, -top_coupon_length / 2, bottom_z])
                cube([2 * half_width, top_coupon_length, height]);
        }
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
} else if (export_part == "top_coupon") {
    print_top_coupon();
} else if (export_part == "schematic") {
    schematic_claw();
}
