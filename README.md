# Lifting jack claw liner

Parametric one-piece TPU liner for the floor and inner walls of the jack claw.
The two side walls follow the inside claw profile and extend vertically to Z23.50, 1 mm above the tooth crests. The interior is filled along the length of the liner, leaving a centered, open-ended top slot 4.00 mm wide and 3.50 mm deep.
Two mirrored tabs extend from above the shoulders across the central tooth gaps, one per side. Their ends limit motion along the claw. The outer face of each tab follows the outer tooth profile with a horizontal setback up to Z20.75, then tapers flush with the side wall at the tooth crest height of Z22.50. Each tab has a flat underside. Both positive-Y outer corners have mirrored 1.4 × 2.0 mm lead-in chamfers.

## Reference geometry

The supplied `lifting_jack.stl` measures 37 × 50 × 22.5 mm. The interior floor
lies at Z3.7 and is 22.2 mm wide between the corner profiles. On each side, the
central gap has a 15 mm straight portion, with short transitions to the raised
teeth. The low inner shoulder reaches Z13.1. The schematic simplifies the
transitions and omits the end reliefs. Toggle `show_scan` to inspect the actual
tooth gaps in the assembly preview.

## Parameters

| Parameter | Default | Purpose |
| --- | ---: | --- |
| `liner_length` | 46 mm | Length of the full liner |
| `coupon_length` | 20 mm | Center section with both tabs and enough length to reach the adjacent teeth |
| `side_clearance` | 0.30 mm | Horizontal assembly clearance per side |
| loor_thickness | 8.00 mm | Material above the floor |
| `recess_diameter` | 15.00 mm | Diameter of the centered recess opening on the underside |
| `recess_depth` | 2.00 mm | Flat-bottom recess depth, leaving 6.00 mm of material above the recess |
| `wall_thickness` | 4.80 mm | Base wall thickness used for the base channel and tab roots |
| `rim_above_claw` | 1.00 mm | Height of the liner rim above the highest point of the claw |
| `top_slot_width` | 4.00 mm | Width of the centered slot along the top of the liner |
| `top_slot_depth` | 3.50 mm | Slot depth measured down from the liner rim |
| `tab_contour_top_z` | 20.75 mm | Height where the locking tabs start tapering into the side walls |
| `wall_fill_inset` | 2.70 mm | Inward offset used to size the base channel and tab roots |
| `lock_end_clearance` | 0.40 mm | Nominal clearance at each end of each tab, giving a tab length of 14.20 mm |

## Preview, export and fit

1. Open `lifting_jack.scad`, choose `assembly` and press F5. Toggle `show_scan`
   to see the two tabs aligned with the tooth gaps in the reference STL.
2. Set `export_part = "fit_coupon"`, press F6 and export as STL. Slice the
   coupon floor-down on the Bambu Lab X2D with the TPU 95A HF profile. Inspect the underside recess roof and the locking tabs in the
   layer preview. Supports may be needed under the tabs. Remove them fully
   before checking the fit.
3. With the jack unloaded, align the tabs with the gaps and press the liner
   fully against the floor. Check that both tabs seat between the teeth and
   limit front-to-back movement. The tabs provide longitudinal location.
   Adjust the clearances if needed and recheck with a coupon.
4. Select `liner`, render with F6 and export as `lifting_jack_tpu_liner.stl`.
   Use the same material and settings as for the coupon. Check full-length fit
   on the unloaded claw.

### Upper slot test coupon

Select `top_coupon` to preview a centered 10 mm-long slice of the upper liner.
It retains the full width and the 4.00 × 3.50 mm slot, with 7.00 mm of material
below the slot. The overall height is 10.50 mm. The flat cut face is at Z0 for printing with the slot facing up.
The intended material and printer are TPU 95A HF and the Bambu Lab X2D.
Check the slot, outside slopes, and tab undersides in the layer preview before printing.

## Fit and validation

The dimensions are derived from the STL. The printed fit, tab engagement,
retention and vehicle-side engagement require physical verification. This
print is a fit prototype without a load rating. For lifting the vehicle,
follow the manufacturer's manual and use the recommended contact interface.

[Dacia Duster owner's manual](https://cdn.group.renault.com/dac/de/pdfs/bedienungsanleitungen/dacia-duster-p1310-bedienungs-und-wartungsanleitung.pdf)
