// case.scad — parametric reproduction of Printables model 768496
// ("Touchscreen Case - Revised", Freenove FNK0078 7" DSI screen + Raspberry Pi 4B),
// with the ONLY functional change: the front bezel clips onto the back plate
// (printed snap clips) instead of 4 x M2.5 x 20 corner screws.
//
// Self-contained, OpenSCAD 2021.01+. No external libraries.
// Dimensions measured from the source 3MF (reference/touchscreen-case-revised.3mf,
// objects "Front Bezel - Revised" / "Back Cover - Revised"); annotations say how.
//
// Export per part (print-ready orientation, part resting on z=0):
//   openscad -o stl/front.stl      -D part=\"front\"     --render src/case.scad
//   openscad -o stl/backplate.stl -D part=\"backplate\" --render src/case.scad
//   openscad -o stl/coupon.stl     -D part=\"coupon\"    --render src/case.scad
//   openscad -o stl/pod.stl        -D part=\"pod\"       --render src/case.scad
// Debug overlay against the source mesh + hardware placeholders:
//   openscad -o debug.png -D debug=true --imgsize=1400,1000 src/case.scad

part  = "front";    // "front" | "backplate" | "coupon" | "pod"   (override -D part=...)
debug = false;     // true: overlay rebuilt parts on the imported source 3MF

$fa = 2; $fs = 0.25;  // curve resolution for print-quality arcs

// ---------------------------------------------------------------------------
// Shared measured parameters
// ---------------------------------------------------------------------------
env_w = 188.48;   // envelope x extent — mesh bbox x[-94.24, +94.24] (both objects)
env_h = 120.98;   // envelope y extent — mesh bbox y[-60.49, +60.49]
env_r = 12.70;    // outer corner radius — LSQ circle fit on corner arc of the
                  // z=2.0 section loop (max residual 0.001 mm)
wall_t = 1.60;    // skirt/wall thickness — outer 94.24 minus inner 92.64 half-widths
in_w = env_w - 2*wall_t;  // 185.28 — inner loop bbox x[-92.64, 92.64] at mid-height
in_h = env_h - 2*wall_t;  // 117.78 — inner loop bbox y[-58.89, 58.89]
in_r = 11.11;     // inner corner radius — circle fit (env_r - wall_t)

// ---- Front bezel, design z = source local z (face at z = -5.675) -----------
f_face_z  = -5.675;  // front face plane — mesh z-min / z-histogram extreme
f_plate_z = -3.325;  // face-plate back — big vertex plane where the skirt starts
f_skirt_z =  5.675;  // source skirt top — mesh z-max
aper_w = 158.0;     // screen aperture — section loop bbox x[-79.0, 79.0], z=-4.0..-3.4
aper_h =  90.5;     // aperture bbox y[-45.25, 45.25]; sharp corners
aper_cham = 1.2;    // 45 deg face lead-in — opening 160.4 x 92.99 at z = f_face_z
                    // (screen aperture edge, interior feature — kept)
edge_cham = 0;      // outer bottom edge: 45 deg chamfer REMOVED (was 1.2) —
                    // exterior edge is square per request
top_cham  = 0;       // outer top edge break REMOVED (was 0.6) — square

// ---- Back plate, design z = source local z (rim -5.262, outer face +5.262) -
b_rim_z   = -5.262;  // open rim — mesh z-min
b_wall_z  = -3.738;  // wall base — z-slices below this show only the 4 rim tabs
b_taper_z =  0.26;   // wall starts tapering 45 deg (both faces) — z-profile
b_plate_z =  3.674;  // pocket floor / plate underside — ring closes to solid plate
b_face_z  =  5.262;  // outer face — mesh z-max; plate 1.588 thick
// plate outer: source tapered 45 deg from 181.66 x 114.16 (at b_plate_z) down to
// 178.48 x 110.98 (at b_face_z); the sloped exterior rim is REMOVED per request —
// the plate side is vertical at the wall-top size, back face edge is a sharp 90 deg.
// wall taper: half-width at z is (env_w/2) - (z - b_taper_z), 45 deg, until plate

// ---- Back plate: Pi cutout (reproduced EXACTLY as the revised model) --------
// outline from the z=4.5 section loop (constant through the plate):
// main rounded rect + right-side lobe (where the rib sits), see loop dump
// y values below include the +1.5 mm re-centering on the long axis (caliper: 3 mm
// side-to-side hole/edge difference / 2); x unchanged.
pi_main = [-50.500, 38.500, -40.004, 20.250];  // x0,x1,y0,y1 of the main rect
pi_r    = 2.0;                                 // main corner radius (arc fit)
pi_lobe = [38.500, 46.500, -20.250, -0.250];   // lobe x0,x1,y0,y1
pi_lobe_r = 0.762;                             // lobe corner radius (arc fit)
// ---- Back plate: rib right of the cutout lobe (x=49 vertical section) ---
rib_z0  = 1.25;                                 // rib bottom
rib_b   = [47.18, 51.16, -19.49, -1.01];       // footprint at rib bottom (loop scan, +1.5 y)
rib_m   = [46.807, 51.263, -19.489, -1.011];   // at z = 2.5
rib_t   = [46.50, 52.04, -20.27, -0.23];       // at rib top z = b_plate_z

// ---- Back plate: 4 screen-standoff bosses (circle loops, z = 0.5..3.67) ---
boss_x = [ 76.5, -78.5];   // boss centers x — 155.0 grid
boss_y = [ 44.74, -47.75]; // boss centers y — 92.49 grid; mesh values 43.24/-49.25
                           // shifted +1.5 in y to re-center on the long axis
                           // (caliper: 3 mm side-to-side hole/edge difference / 2)
boss_d = 8.889;            // boss OD below flare
boss_z0 = 0.262;           // boss bottom — first z with boss circles
boss_flare_z = 2.974;      // 45 deg top flare: OD 8.889 -> 10.27 at the plate
boss_hole_d  = 2.898;      // through hole (M2.5 clearance)
boss_cbore_d = 5.498;       // counterbore (standoff hex pocket, open at outer face)
boss_cbore_z = 2.3;

// ---- REMOVED source features (the M2.5 x 20 corner joint) -----------------
// front: 4 x OD 5.674 boss pads + OD 2.5 holes at (+/-85.36, +/-51.60),
//        z f_plate_z..f_skirt_z, diagonal ribs to the wall corners.
// back:  4 x OD 5.674 bosses + OD 3.4 through-holes at (+/-85.36, +/-51.62),
//        z -3.7..b_face_z, ribs to corners.
// back rim tabs: 4 x 15.875 x 0.6 at edge midpoints, z b_rim_z..b_wall_z
//        (bridged the old butt seam — removed with the old joint).

// ---------------------------------------------------------------------------
// The one modification: printed snap clips
// ---------------------------------------------------------------------------
// Bezel skirt wraps the back-plate edge: the back wall becomes a "tongue" sized
// to run inside the bezel skirt with clearance. 4 cantilever arms at the edge
// midpoints snap into rectangular slots cut through the tongue. Arms print
// vertical (bezel prints face-down). Outer silhouette unchanged.

clip_clear = 0.175;                 // running clearance per side (spec 0.15-0.2)
tongue_w = in_w - 2*clip_clear;    // 184.93 tongue outer
tongue_h = in_h - 2*clip_clear;    // 117.43
tongue_r = in_r - clip_clear;      // tongue outer corner R
tongue_in_w = tongue_w - 2*wall_t;   // 181.73 tongue inner
tongue_in_h = tongue_h - 2*wall_t;     // 114.73
tongue_in_r = tongue_r - wall_t;
// The wall is one vertical section from the rim to the back face: the source's
// 45 deg exterior taper (and the inner draft) are removed per request, so the
// side walls meet the back plate at a sharp 90 deg. The section is the tongue
// size so the bezel skirt still wraps it with clip_clear.

asm_dz = 9.413;   // assembly: assembly_z = bezel_z + 5.675 = back_z + 15.088
                  // (source butt joint; back_z = bezel_z - asm_dz)
skirt_top_z = b_plate_z + asm_dz;   // 13.087 — skirt extended to wrap the tongue;
                  // skirt top lands exactly on the plate underside

slot_w    = 10.0;    // clip slot width along the edge
slot_margin_bot = 1.5;  // wall left below the slot (rim side) — was 0.5, too thin
                       // to print; the slot moved away from the rim accordingly
slot_margin_top = 1.1;  // wall left above the slot (plate side)
slot_z0   = b_wall_z + slot_margin_bot;   // slot bottom (back local z)
slot_z1   = b_plate_z - slot_margin_top;  // slot top, inside the vertical wall
slot_cham = 0.5;     // 45 deg lead-in on the slot bottom edge (outer face)

arm_w   = 6.0;                    // clip arm width along the edge
arm_t   = 1.1;                    // arm thickness, radial (spec 1.0-1.2)
arm_z0  = slot_z0 + asm_dz;        // arm bottom (bezel local z = 6.175)
arm_z1  = slot_z1 + asm_dz;       // arm top (bezel local z = 10.948)
arm_fix = 0.45;                   // attachment length at arm top (side reliefs below)
arm_gap = 0.8;                    // width of the side reliefs
hook_eng   = 0.9;                 // hook engagement (spec 0.8-1.0): hook top face
                                  // vs slot bottom edge = arm_z0 + hook_eng - slot bottom
hook_depth = 1.1;                // hook reaches past the tongue inner face
hook_cham  = 0.45;                // 45 deg lead-in on the hook tip
pry_w = 6.0; pry_h = 11.0; pry_d = 1.1; pry_cham_angle = 10;  // pry notch at one
                           // skirt corner: blind recess on the INNER face of the wall
                           // (radial depth pry_d, NOT through — leaves 0.5 mm skin to the
                           // outer face), open at the top edge and extending pry_h deep
                           // in Z down the wall; end wall chamfered at pry_cham_angle
                           // degrees FROM VERTICAL (run pry_cham) instead of straight.
                           // Tool purchase to lever the skirt and release the clip hooks
pry_cham = pry_d / tan(pry_cham_angle);   // z-run of the chamfer

// ---- Hardware placeholders (debug overlay only) ----------------------------
pi_w = 85.0; pi_h = 56.0; pi_thk = 17.0;   // Pi 4B, RP-008341-DS-1 (incl. connectors)
scr_w = 165.0; scr_h = 100.0; scr_thk = 6.5;  // FNK0078 module (approx, tutorial PDF)

// ---------------------------------------------------------------------------
// REAR POD (user-requested addition): open box slipped OVER the Pi 4B from
// behind the back plate — the face toward the back plate is OPEN (removed), the
// rim rests on the back-plate outer face. Encloses the whole Pi + DSI ribbon.
// Fixed to the Pi with 4 x M2.5 hex spacers through the Pi's 58 x 49 hole grid
// (spacers anchored in the pod LID); no inserts, no other mounts.
// Pi orientation inside the pod: component side toward the back plate/screen,
// solder side toward the lid; Pi long axis along pod x. Per the official
// drawing (RP-001185-MD-1): USB-C / micro-HDMI x2 / AV jack are on one LONG
// edge (pod -y wall), Ethernet / USB3 / USB2 on the adjacent SHORT edge
// (pod +x wall) — NOT on the opposite long edge.
// ---------------------------------------------------------------------------
pod_cx = (pi_main[0] + pi_main[1]) / 2;   // centered on the back-plate Pi cutout
pod_cy = (pi_main[2] + pi_main[3]) / 2;   // (carries the +1.5 y re-centering)
pod_w  = 100.0;   // pod outer x — Pi 85 + port overhang + 2 walls; fits the plate
pod_d  = 63.0;    // pod outer y — Pi 56 + 2 walls; shrunk 5 mm per print feedback
pod_off_x = -4.0; // pod body shifted -x (toward the no-port short edge) with
                  // respect to the fixing screw holes / Pi hole grid, per print
                  // feedback; port cutouts and lid holes stay on the Pi frame
pod_r  = 3.0;     // outer corner radius
pod_wall  = 2.0;  // side wall thickness
pod_lid_t = 2.0;  // lid thickness (the closed face, outermost)
// local boss pads on the INNER face of the lid around the 4 screw holes, giving
// enough material for the counterbore while keeping the pod's back (outer face)
// flat — screw heads sit flush with it
pod_boss_d = boss_d;       // same OD as the backplate bosses (8.889)
pod_boss_h = 1.0;          // pad height into the pod interior
spacer_h = 6.0;   // CHOSEN M2.5 hex spacer height from {6,8,10,12,15,20}: spans the
                  // gap between the Pi solder side and the pod lid inner face; the
                  // smallest that clears the solder bumps (~2.5 mm) with margin.
                  // Screw plan: M2.5 through each pod-lid hole into one spacer end,
                  // M2.5 through each Pi hole into the other end (no inserts).
hole_grid_x = 58.0; hole_grid_y = 49.0;   // Pi 4B mounting-hole grid, RP-001185-MD-1
hole_edge_x = 3.5;   // first hole 3.5 mm from the LEFT board edge (drawing chain
                     // 3.5 | 29 | 29: holes at 3.5 and 61.5 -> grid asymmetric in x)
hole_edge_y = 3.5;   // holes 3.5 mm from the bottom/top board edges (49 grid)
// screw holes in the lid: exactly the backplate's boss holes — Ø2.898 through
// (boss_hole_d) + Ø5.498 counterbore (boss_cbore_d) from the outer face, recess
// depth = M2.5 SHCS head height so the heads sit flush with the pod's back
pod_cbore_depth = 2.5;
rim_clear = 1.0;                          // gap between pod rim and Pi component side
pi_comp_z = b_face_z + rim_clear;         // Pi component side (faces the back plate)
pi_back_z = pi_comp_z + pi_thk;           // Pi solder side (faces the lid)
pod_lid_in_z = pi_back_z + spacer_h;      // lid inner face = Pi back + spacer
pod_top_z = pod_lid_in_z + pod_lid_t;    // pod closed face
// Port cutouts. Positions from the official mechanical drawing RP-001185-MD-1
// (long edge, from the left board edge): USB-C = 3.5 (edge->hole) + 7.7 = 11.2;
// HDMI centers = 14.8 and 28.3 from the USB-C center -> 26.0 and 39.5; AV jack =
// 14.5 right of the rightmost HDMI -> 54.0. Short edge (from the bottom board
// edge, the corner shared with the long edge): USB2 9.0 / USB3 27.0 /
// Ethernet 45.75. Pi-center coords along the edge: x_local = v - pi_w/2 (long
// edge), y_local = v - pi_h/2 (short edge). The Pi board edges in pod frame are
// pi_x0 / pi_y0 below — port positions are from the BOARD edges, not the case.
// The ports protrude a little past the board edge, so the cutouts in the pod
// wall (outside the board edge) clear them.
// Format: [v_from_board_edge, cutout_width_along_edge]
pi_x0 = pod_cx - pi_w/2;   // Pi left board edge in pod frame (the Pi board is
pi_y0 = pod_cy - pi_h/2;   // centered on the cutout; its holes follow the grid)
port_long = [  // -y wall: USB-C / micro-HDMI x2 / AV jack
    [11.2,  9.5],   // USB-C (8.4 x 3.2 + clearance)
    [26.0,  7.5],   // micro-HDMI (~6.4 mm shell + clearance)
    [39.5,  7.5],   // micro-HDMI
    [54.0,  9.0],   // 3.5 mm AV jack (Z=6.0 on the drawing)
];
port_short = [  // +x wall: USB2 / USB3 / Ethernet (from the -y corner)
    [9.0,   15.0],  // USB2 stack (USB-A + clearance)
    [27.0,  15.0],  // USB3 stack (USB-A + clearance)
    [45.75, 17.5],  // Ethernet RJ45 (16.0 x 13.5 shell + clearance)
];
port_z0 = b_face_z;   // cutouts are OPEN AT THE RIM (no bottom bar): the pod
                      // slides on top of the Pi
// slot heights from the drawing's Z values: long-edge ports max Z=6.0 (AV jack),
// short-edge USB stacks Z=16.0 / Ethernet Z=13.5 -> keep those slots tall
port_h_long  = 6.0 + 2.0;    // max long-edge port height + clearance
port_h_short = 16.0 + 2.0;   // max short-edge port height + clearance
port_fill_webs = true;   // true: keep the wall webs between port slots (separate
                         // openings per port); false: no webs — one continuous
                         // slot spanning all ports on each wall
// Venting option — Malolo's screw-less Pi 4 case config (Printables 4074):
// plain top with a 40 mm fan hole; slanted (45 deg) slots on the sides WITHOUT
// ports (the -x wall and the +y / GPIO-side wall); port walls stay plain.
pod_vent = false;        // true: fan hole in the lid + slanted slots on port-free walls
fan_open_d = 38.0;       // 40 mm fan: blade opening in the lid (centered)
fan_hole_d = 4.0;        // fan corner screw holes (M4 clearance)
fan_grid   = 32.0;       // fan corner hole grid
vent_slot_w = 2.0;       // vent slots: width
vent_slot_l = 12.0;      // vent slots: length
vent_slant  = 45.0;      // vent slots: slant angle in the wall plane
vent_slot_pitch = 10.0;  // vent slots: grid pitch along the wall and in z
vent_slot_z0 = 6.0;      // vent slots: first row offset above the rim
vent_short_cols = 6;     // slot columns on the short (-x) wall, centered on it
                         // (even count -> columns at half-pitch offsets)
vent_long_cols = 9;      // slot columns on the long (-y) wall, centered on it
vent_long_row = 8.0;     // z offset of the single slot row on the long (-y) wall
                         // above the port cutouts; 8.0 puts it at the same height
                         // as the TOP slot row on the -x/+y side walls

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
module rrect(w, h, r) {  // rounded rectangle centered on origin (XY plane);
    hull() for (sx = [-1, 1], sy = [-1, 1])   // r <= 0 gives sharp square corners
        translate([sx*(w/2 - max(r, 0)), sy*(h/2 - max(r, 0))])
            circle(r = max(r, 0.001));
}
module rrect3(w, h, r, z0, z1) { translate([0, 0, z0]) linear_extrude(z1 - z0) rrect(w, h, r); }
module ring3(ow, oh, orr, iw, ih, ir, z0, z1) {  // constant-section ring
    difference() { rrect3(ow, oh, orr, z0, z1); rrect3(iw, ih, ir, z0 - 1, z1 + 1); }
}
// prism with 45 deg chamfers cb (bottom) and ct (top) shrinking the section
module prism_cham(w, h, r, z0, z1, cb, ct) {
    union() {
        if (cb > 0) hull() { rrect3(w - 2*cb, h - 2*cb, r - cb, z0, z0 + 0.01);
                             rrect3(w, h, r, z0 + cb, z0 + cb + 0.01); }
        if (ct > 0) hull() { rrect3(w, h, r, z1 - ct, z1 - ct + 0.01);
                             rrect3(w - 2*ct, h - 2*ct, r - ct, z1, z1 + 0.01); }
        rrect3(w, h, r, z0 + cb, z1 - ct);  // full-size middle
    }
}

// ---------------------------------------------------------------------------
// FRONT BEZEL (design coords = source local; printed face-down)
// ---------------------------------------------------------------------------
module front() {
    difference() {
        union() {
            // face plate, 45 deg chamfer on the bottom edge
            prism_cham(env_w, env_h, env_r, f_face_z, f_plate_z, edge_cham, 0);
            // skirt (extended to wrap the back tongue), edge break at the top
            difference() {
                prism_cham(env_w, env_h, env_r, f_plate_z, skirt_top_z, 0, top_cham);
                rrect3(in_w, in_h, in_r, f_plate_z - 1, skirt_top_z + 1);  // inner void
            }
            // 4 clip arms at the edge midpoints
            for (s = [0:3]) edgePlace(s, in_w, in_h) clipArm();
        }
        // screen aperture, 45 deg lead-in at the face (wider at the face)
        union() {
            rrect3(aper_w, aper_h, 0.01, f_face_z + aper_cham, f_plate_z + 1);
            hull() {
                rrect3(aper_w + 2*aper_cham, aper_h + 2*aper_cham, aper_cham,
                       f_face_z - 1, f_face_z + 0.01);
                rrect3(aper_w, aper_h, 0.01, f_face_z + aper_cham, f_face_z + aper_cham + 0.01);
            }
        }
        // side reliefs freeing the clip arms (top stays attached)
        for (s = [0:3]) edgePlace(s, in_w, in_h) clipArmGaps();
        // pry notch at one corner: blind recess on the INNER face of the skirt
        // wall (radially inwards, not through), open at the top edge, extending
        // pry_h deeper in z; steep chamfered end wall (trapezoid in radial-z plane)
        translate([env_w/2 - env_r, env_h/2 - env_r, 0])
            rotate([0, 0, 45])
                translate([0, pry_w/2, 0]) rotate([90, 0, 0]) linear_extrude(pry_w)
                    polygon([  // (radial, z): full depth at top edge, straight for
                               // pry_h - pry_cham, then chamfer (pry_cham_angle from vertical)
                               // down to the inner face at the notch bottom
                        [in_r - 0.5, skirt_top_z + 1],
                        [in_r + pry_d, skirt_top_z + 1],
                        [in_r + pry_d, skirt_top_z - pry_h + pry_cham],
                        [in_r - 0.5, skirt_top_z - pry_h],
                    ]);
    }
}

// place a canonical +y-edge feature (defined around local y=0, wall radially
// inward = -y) onto edge s: 0:+y 1:-y 2:+x 3:-x
module edgePlace(s, ew, eh) {
    ang = [0, 180, -90, 90][s];
    d   = (s < 2) ? eh/2 : ew/2;
    rotate([0, 0, ang]) translate([0, d, 0]) children();
}

// canonical clip arm for the +y edge: fin on the skirt inner face (local y=0),
// cantilever fixed at its top, hook at the bottom bending toward the case center
module clipArm() {
    union() {
        translate([-arm_w/2, -arm_t, arm_z0]) cube([arm_w, arm_t, arm_z1 - arm_z0]);  // fin
        // hook wedge at the bottom: profile in (radial, z), extruded along the edge
        translate([-arm_w/2 + 0.3, 0, 0]) rotate([0, 90, 0]) linear_extrude(arm_w - 0.6)
            polygon([  // 2D (px, py) -> final (x=extrusion, y=py, z=-px)
                [-arm_z0, 0],
                [-(arm_z0 + hook_cham), -(arm_t + hook_depth)],
                [-(arm_z0 + hook_eng), -(arm_t + hook_depth)],
                [-(arm_z0 + hook_eng), 0],
            ]);
    }
}
module clipArmGaps() {  // reliefs beside the fin, from arm_z0 to arm_z1 - arm_fix
    for (sx = [-1, 1])
        translate([sx > 0 ? arm_w/2 : -arm_w/2 - arm_gap, -arm_t - 0.2, arm_z0])
            cube([arm_gap, wall_t + arm_t + 0.4, arm_z1 - arm_fix - arm_z0]);
}

// ---------------------------------------------------------------------------
// BACK PLATE (design coords = source local; printed outer-face-down)
// ---------------------------------------------------------------------------
module backSolid() {
    union() {
        // side wall: single vertical section, rim to plate underside (the section
        // wrapped by the bezel skirt) — no exterior slope, 90 deg at the back
        ring3(tongue_w, tongue_h, tongue_r, tongue_in_w, tongue_in_h, tongue_in_r,
              b_wall_z, b_plate_z);
        // back plate: vertical side at the same size, sharp 90 deg edge at the face
        rrect3(tongue_w, tongue_h, tongue_r, b_plate_z, b_face_z);

        // 4 screen-standoff bosses hanging from the plate into the pocket
        for (bx = boss_x, by = boss_y) translate([bx, by, boss_z0]) {
            cylinder(d = boss_d, h = b_plate_z - boss_z0);
            hull() {  // 45 deg top flare into the plate
                cylinder(d = boss_d, h = 0.01);
                translate([0, 0, b_plate_z - boss_flare_z])
                    cylinder(d = boss_d + 2*(b_plate_z - boss_flare_z), h = 0.01);
            }
        }
        // rib right of the cutout lobe (drafted, as measured)
        hull() {
            translate([rib_b[0], rib_b[2], rib_z0])
                cube([rib_b[1]-rib_b[0], rib_b[3]-rib_b[2], 0.01]);
            translate([rib_m[0], rib_m[2], 2.5])
                cube([rib_m[1]-rib_m[0], rib_m[3]-rib_m[2], 0.01]);
            translate([rib_t[0], rib_t[2], b_plate_z - 0.01])
                cube([rib_t[1]-rib_t[0], rib_t[3]-rib_t[2], 0.01]);
        }
    }
}

module backPlate() {
    difference() {
        backSolid();
        // 4 clip slots through the tongue at the edge midpoints
        for (s = [0:3]) edgePlace(s, tongue_w, tongue_h) clipSlot();
        // Pi cutout — source outline, re-centered +1.5 in y with the boss grid
        // (through the plate only): main rounded rect + lobe
        translate([(pi_main[0]+pi_main[1])/2, (pi_main[2]+pi_main[3])/2, b_plate_z - 1])
            linear_extrude(b_face_z - b_plate_z + 2) union() {
                rrect(pi_main[1] - pi_main[0], pi_main[3] - pi_main[2], pi_r);
                translate([(pi_lobe[0]+pi_lobe[1])/2 - (pi_main[0]+pi_main[1])/2,
                           (pi_lobe[2]+pi_lobe[3])/2 - (pi_main[2]+pi_main[3])/2])
                    rrect(pi_lobe[1] - pi_lobe[0], pi_lobe[3] - pi_lobe[2], pi_lobe_r);
            }
        // standoff boss holes: OD 2.898 through, OD 5.498 counterbore from top
        for (bx = boss_x, by = boss_y) translate([bx, by, -1]) {
            cylinder(d = boss_hole_d, h = b_face_z + 2);
            translate([0, 0, boss_cbore_z])
                cylinder(d = boss_cbore_d, h = b_face_z - boss_cbore_z + 1);
        }
    }
}

// canonical clip slot for the +y edge (through the tongue wall; local y=0 is the
// tongue outer face, -y is inward), back local z
module clipSlot() {
    translate([-slot_w/2, -wall_t - 0.5, slot_z0])
        cube([slot_w, wall_t + 1.0, slot_z1 - slot_z0]);
    // 45 deg lead-in on the slot bottom edge at the outer face
    translate([-slot_w/2, -slot_cham*2, slot_z0]) rotate([45, 0, 0])
        cube([slot_w, slot_cham*2, slot_cham*2]);
}

// ---------------------------------------------------------------------------
// Fit-test coupon: 40 mm bezel edge segment with one clip arm + the matching
// 40 mm back-plate edge segment with its slot, in assembled relative position
// ---------------------------------------------------------------------------
coupon_len = 40.0;
module coupon() {
    difference() {  // bezel segment (+y edge): skirt + one arm
        union() {
            intersection() {
                ring3(env_w, env_h, env_r, in_w, in_h, in_r, f_plate_z, skirt_top_z);
                translate([-coupon_len/2, 0, f_plate_z - 1]) cube([coupon_len, env_h, skirt_top_z - f_plate_z + 2]);
            }
            edgePlace(0, in_w, in_h) clipArm();
        }
        edgePlace(0, in_w, in_h) clipArmGaps();
    }
    translate([0, 0, asm_dz])   // back segment (+y edge): tongue + one slot,
                                // shifted so the slot aligns with the arm (assembly)
        difference() {
            intersection() {
                ring3(tongue_w, tongue_h, tongue_r, tongue_in_w, tongue_in_h, tongue_in_r,
                      b_wall_z, b_plate_z);
                translate([-coupon_len/2, 0, b_wall_z - 1]) cube([coupon_len, env_h, b_plate_z - b_wall_z + 2]);
            }
            edgePlace(0, tongue_w, tongue_h) clipSlot();
        }
}

// ---------------------------------------------------------------------------
// REAR POD: open box over the Pi (open face toward the back plate, rim on the
// outer face at z = b_face_z, closed lid at pod_top_z). Encloses the Pi
// (component side at pi_comp_z) and the DSI ribbon. Port cutouts in the -y and
// +x walls; spacer holes in the lid. Port cutouts are open at the rim (no bottom
// bar) so the pod slides on top of the Pi.
// ---------------------------------------------------------------------------
module pod() {
    difference() {
        union() {
            translate([pod_cx + pod_off_x, pod_cy, 0]) union() {
                ring3(pod_w, pod_d, pod_r, pod_w - 2*pod_wall, pod_d - 2*pod_wall,
                      pod_r - pod_wall, b_face_z, pod_top_z - pod_lid_t);   // walls
                rrect3(pod_w, pod_d, pod_r, pod_top_z - pod_lid_t, pod_top_z);  // lid
            }
            // boss pads on the INNER face of the lid around the 4 screw holes
            for (hx = [hole_edge_x, hole_edge_x + hole_grid_x],
                 hy = [hole_edge_y, hole_edge_y + hole_grid_y])
                translate([pi_x0 + hx, pi_y0 + hy, pod_top_z - pod_lid_t - pod_boss_h])
                    cylinder(d = pod_boss_d, h = pod_boss_h);
        }
        // 4 screw holes through lid + boss, at the Pi's mounting holes:
        // pi_x0 + [3.5, 3.5+58], pi_y0 + [3.5, 3.5+49] from the board edges —
        // same as the backplate boss holes: Ø2.898 through + Ø5.498 counterbore
        // from the OUTER face (flat pod back, flush screw heads)
        for (hx = [hole_edge_x, hole_edge_x + hole_grid_x],
             hy = [hole_edge_y, hole_edge_y + hole_grid_y])
            translate([pi_x0 + hx, pi_y0 + hy, pod_top_z - pod_lid_t - pod_boss_h - 1]) {
                cylinder(d = boss_hole_d, h = pod_lid_t + pod_boss_h + 2);
                translate([0, 0, pod_lid_t + pod_boss_h + 1 - pod_cbore_depth])
                    cylinder(d = boss_cbore_d, h = pod_cbore_depth + 1);
            }
        // venting (Malolo config): 40 mm fan hole in the lid; 45 deg slanted
        // slots on the port-free walls (-x wall and +y / GPIO-side wall)
        if (pod_vent) {
            translate([pod_cx + pod_off_x, pod_cy, pod_top_z - pod_lid_t - 1]) {
                cylinder(d = fan_open_d, h = pod_lid_t + 2);
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx*fan_grid/2, sy*fan_grid/2, 0])
                        cylinder(d = fan_hole_d, h = pod_lid_t + 2);
            }
            // -x wall: slots slanted 45 deg in the (y, z) plane, vent_short_cols
            // columns centered on the wall
            for (c = [0 : vent_short_cols - 1],
                 j = (c - (vent_short_cols - 1)/2) * vent_slot_pitch,
                 k = [b_face_z + vent_slot_z0 : vent_slot_pitch :
                      pod_top_z - pod_lid_t - vent_slot_z0])
                translate([pod_cx + pod_off_x - pod_w/2 - (pod_wall+4)/2, pod_cy + j, k])
                    rotate([vent_slant, 0, 0])
                        hull() {
                            translate([0, -(vent_slot_l - vent_slot_w)/2, 0])
                                rotate([0, 90, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                            translate([0,  (vent_slot_l - vent_slot_w)/2, 0])
                                rotate([0, 90, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                        }
            // +y wall (GPIO side): slots slanted 45 deg in the (x, z) plane,
            // grid centered; cutter extends in +y through the wall
            for (i = [-floor((pod_w/2 - pod_wall)/vent_slot_pitch)*vent_slot_pitch :
                      vent_slot_pitch :
                      floor((pod_w/2 - pod_wall)/vent_slot_pitch)*vent_slot_pitch],
                 k = [b_face_z + vent_slot_z0 : vent_slot_pitch :
                      pod_top_z - pod_lid_t - vent_slot_z0])
                translate([pod_cx + pod_off_x + i, pod_cy + pod_d/2 - (pod_wall+4)/2, k])
                    rotate([0, -vent_slant, 0])
                        hull() {
                            translate([-(vent_slot_l - vent_slot_w)/2, 0, 0])
                                rotate([-90, 0, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                            translate([ (vent_slot_l - vent_slot_w)/2, 0, 0])
                                rotate([-90, 0, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                        }
            // -y wall (long edge with the ports): one centered row of slanted
            // slots above the port cutouts; cutter extends in -y through the wall
            for (c = [0 : vent_long_cols - 1],
                 i = (c - (vent_long_cols - 1)/2) * vent_slot_pitch)
                translate([pod_cx + pod_off_x + i, pod_cy - pod_d/2 + (pod_wall+4)/2,
                           b_face_z + port_h_long + vent_long_row])
                    rotate([0, vent_slant, 0])
                        hull() {
                            translate([-(vent_slot_l - vent_slot_w)/2, 0, 0])
                                rotate([90, 0, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                            translate([ (vent_slot_l - vent_slot_w)/2, 0, 0])
                                rotate([90, 0, 0]) cylinder(d = vent_slot_w, h = pod_wall + 4);
                        }
        }
        // port cutouts, -y wall (long edge: USB-C / HDMI / AV), along x
        if (port_fill_webs)
            for (p = port_long)
                translate([pi_x0 + p[0] - p[1]/2,
                           pod_cy - pod_d/2 - 1, port_z0 - 1])
                    cube([p[1], pod_wall + 2, port_h_long + 1]);
        else  // one continuous slot spanning all long-edge ports
            translate([pi_x0 + min([for (p = port_long) p[0] - p[1]/2]),
                       pod_cy - pod_d/2 - 1, port_z0 - 1])
                cube([max([for (p = port_long) p[0] + p[1]/2])
                      - min([for (p = port_long) p[0] - p[1]/2]),
                      pod_wall + 2, port_h_long + 1]);
        // port cutouts, +x wall (short edge: USB / Ethernet), along y
        if (port_fill_webs)
            for (p = port_short)
                translate([pod_cx + pod_off_x + pod_w/2 - pod_wall - 1,
                           pi_y0 + p[0] - p[1]/2, port_z0 - 1])
                    cube([pod_wall + 2, p[1], port_h_short + 1]);
        else  // one continuous slot spanning all short-edge ports
            translate([pod_cx + pod_off_x + pod_w/2 - pod_wall - 1,
                       pi_y0 + min([for (p = port_short) p[0] - p[1]/2]), port_z0 - 1])
                cube([pod_wall + 2,
                      max([for (p = port_short) p[0] + p[1]/2])
                      - min([for (p = port_short) p[0] - p[1]/2]),
                      port_h_short + 1]);
    }
}

// ---------------------------------------------------------------------------
// Debug overlay: rebuilt parts over the source 3MF, assembled, with hardware
// ---------------------------------------------------------------------------
// 3MF build-plate (print) transforms, from the <build> items of the source file
tf_front = [[-2.22e-16, 1, 0, 189.490001],
            [-1, -2.22e-16, 0, 127.999995],
            [0, 0, 1, 5.67474985],
            [0, 0, 0, 1]];
tf_back  = [[-3.89e-16, -1, 0, 66.509999],
            [1.22e-16, -3.89e-16, 2.04e-32, 128.000005],
            [0, -1.22e-16, -1, 5.26200008],
            [0, 0, 0, 1]];

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------
if (debug) {
    %import("../reference/touchscreen-case-revised.3mf", convexity = 4);  // source, build-plate coords
    multmatrix(tf_front) front();       // rebuilt bezel over the source bezel
    multmatrix(tf_back) backPlate();   // rebuilt back over the source back
    // hardware placeholders in the bezel's frame (behind the face plate)
    multmatrix(tf_front) {
        translate([-scr_w/2, -scr_h/2, f_plate_z - scr_thk])
            color("blue", 0.4) cube([scr_w, scr_h, scr_thk]);
        translate([(pi_main[0]+pi_main[1])/2 - pi_w/2, (pi_main[2]+pi_main[3])/2 - pi_h/2,
                   f_plate_z + scr_thk])
            color("green", 0.4) cube([pi_w, pi_h, pi_thk]);
    }
    // pod + the Pi it encloses (back-plate frame)
    multmatrix(tf_back) {
        color("orange", 0.6) pod();
        translate([pod_cx - pi_w/2, pod_cy - pi_h/2, pi_comp_z])
            color("green", 0.4) cube([pi_w, pi_h, pi_thk]);
    }
} else if (part == "front") {
    translate([0, 0, -f_face_z]) front();          // face down on the bed
} else if (part == "backplate") {
    translate([0, 0, -b_face_z]) backPlate();      // outer face down on the bed
} else if (part == "coupon") {
    coupon();
} else if (part == "pod") {
    translate([0, 0, -b_face_z]) pod();          // base down on the bed
}
