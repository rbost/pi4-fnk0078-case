# Case spec — Raspberry Pi 4B + Freenove FNK0078 7" touchscreen: parametric reproduction of Printables model 768496 with a clip-on bezel

This document is the full brief to hand to a coding agent (Vibe CLI / VS Code / Code tab) working on your machine, where OpenSCAD is installed. Copy the **Agent prompt** section as the initial task message.

## 0. Architecture decision

**Reproduce, don't redesign.** The case is [wookiearocket's 2-piece case for the Freenove FNK0078 + Pi 4B](https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model) (Printables model 768496, the "Touchscreen Case - Revised" variant), rebuilt as self-contained parametric OpenSCAD with exactly two modifications:

1. **The front bezel clips onto the back plate.** The original joins the two covers with 4 × M2.5 × 20 screws; that joint, its bosses and any insert features are removed and replaced by printed snap clips. The author's own description invites this remix ("the design could be remixed for the covers to snap together instead of requiring the M2.5 x 20mm fasteners").
2. **The back plate's Pi cutout stays exactly as it is** in the revised model. Do not resize, center or "improve" it.

Everything else reproduces the original geometry faithfully. A rear pod for the Pi **is** part of this build ; its design is specified in §8.

**Implementation is self-contained parametric OpenSCAD** (no YAPP/BOSL/MCAD dependencies), with the original 3MF imported as a reference mesh for overlay verification.

## 1. Hardware facts

**Raspberry Pi 4B** (component side = GPIO/USB/SoC/DSI side)
- Official mechanical spec: Raspberry Pi 4 Model B datasheet, RP-008341-DS-1, Release 1.1, March 2024 (https://pip-assets.raspberrypi.com/categories/545-raspberry-pi-4-model-b/documents/RP-008341-DS-1-raspberry-pi-4-datasheet.pdf). The mechanical dimensions are **Figure 1, a drawing**: render that page as an image to read it. The values below were verified against the official mechanical drawing (RP-008343-DS-1).
- Board: 85 × 56 mm, corner radius 3 mm; height ≈ 17 mm with connectors.
- Mounting holes: 4 × Ø2.7 mm (M2.5 clearance), centers 3.5 mm from the nearest edges → 58 × 49 mm hole grid.
- Component heights: USB-A stacks 16.0 mm, Ethernet 13.5 mm, GPIO header 8.5 mm, DSI/CSI connectors 5.5 mm, SoC 2.4 mm, USB-C 3.2 mm, micro-HDMI 3.0 mm; board 1.4 mm.
- Port center positions (from the official drawing, measured from the corner mounting hole at 3.5 / 3.5 mm; use them to sanity-check the mesh measurements, not to drive cutouts — cutouts are reproduced from the mesh): USB-C ≈ 11.2 mm, micro-HDMI ≈ 26.0 mm and 39.5 mm, CSI connector ≈ 47.0 mm; Ethernet / USB3 / USB2 centers ≈ 45.75 / 27.0 / 9.0 mm along the opposite edge.

**Freenove FNK0078 — 7" touchscreen for Raspberry Pi** (official store listing and docs)
- 800 × 480 px, 5-point capacitive touch, **MIPI DSI only** (no HDMI port), driver-free on Raspberry Pi OS.
- Kit ships with: touchscreen, ribbon cables set, screwdriver, screws + standoffs for the Pi-behind-screen assembly.
- The screen's 4 back mounting holes sit on the Pi's 58 × 49 mm hole grid (that is what the kit's own assembly relies on).
- Exact module outline, thickness, ribbon-inlet position and back-hole positions: from the mechanical drawing in Freenove's tutorial PDF (repo: https://github.com/Freenove/Freenove_Touchscreen_Monitor_for_Raspberry_Pi, 32.5 MB `Tutorial_FNK0078_H.pdf` at the root), or ask the user to measure with calipers.

**Reference model (the geometry to reproduce)** — https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model
- Author: wookiearocket; updated August 30, 2024; 2-piece case (front cover / back plate) designed around the FNK0078, the Pi 4B, and a **Geekworm P165-B 11 mm heatsink** on the Pi.
- Original assembly hardware: 4 × M2.5 × 15, 4 × M2.5 × 10, 4 × M2.5 × 20 screws + the 4 M2.5 standoffs included with the screen.
- The "Revised" variant: right side of the frame brought in ~2 mm and the bottom of the Pi cutout raised ~5 mm for better screen centering and an even gap around the Pi.
- Source mesh (3MF, multiple objects): https://files.printables.com/media/prints/768496/stls/7467504_1a11d992-9e08-427a-80fa-0bea9f566c53_90f35fa9-0a49-4ba6-80ce-b1f9f9dea45b/touchscreen-case-revised_updated.3mf
- **License**: read it on the Printables page before doing anything beyond a private copy. Unless it explicitly permits remixes/publication, the derived parametric version stays private (the repo and any published remix are the user's call).

## 2. Design decisions

| Topic                                     | Decision                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| ----------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Reproduction principle                    | Outer envelope, wall thicknesses, screen pocket, port cutouts and above all the back-plate Pi cutout are reproduced to the original geometry. Measured dimensions become named parameters, annotated with how they were measured. Target: key dimensions within ±0.2 mm of the source mesh                                                                                                                                                                                                                                                                |
| Measurement discipline                    | Every number comes from the 3MF (parsed mesh) or the official hardware drawings. If a dimension cannot be measured confidently from the mesh (hidden faces, ambiguous features), STOP and ask the user for calipers. Never guess                                                                                                                                                                                                                                                                                                                          |
| Front → back joint (the one modification) | The 4 × M2.5 × 20 corner fasteners, their bosses/holes and any insert features are removed. Replaced by **printed clips**: bezel skirt wraps the back-plate edge; 4 cantilever clip arms (edge midpoints) snap into rectangular slots cut in the back-plate edge. Arm thickness 1.0–1.2 mm, hook engagement 0.8–1.0 mm, chamfered lead-in on both parts, 0.15–0.2 mm running clearance, one pry notch at a corner. Clip arms printed vertical (perpendicular to the bed) so layer lines are not stressed in bending. Outer silhouette otherwise unchanged |
| Back-plate Pi cutout                      | Kept exactly as the revised model: right frame ~2 mm narrower, cutout bottom ~5 mm higher than the first version. Measure from the mesh; do not alter                                                                                                                                                                                                                                                                                                                                                                                                     |
| Heatsink compatibility                    | The original is designed around the Geekworm P165-B (11 mm). Reproducing the geometry keeps that compatibility; no changes                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Retained hardware                         | Screen and Pi keep the original model's screw plan (the 4 kit standoffs plus the M2.5 × 15 / M2.5 × 10 screws; confirm each screw's role from the measured geometry). Only the front-to-back joint hardware disappears                                                                                                                                                                                                                                                                                                                                    |
| Print                                     | Bezels face down, clip arms vertical; back plate in its original print orientation; walls as the original; no supports; PLA or PETG                                                                                                                                                                                                                                                                                                                                                                                                                       |

Implemented clip values (all in the `case.scad` parameter block): cantilever arm 1.1 mm thick x 6 mm wide, hook engagement 0.9 mm (deflects 0.675 mm < 1 mm to snap), 0.175 mm running clearance per side, 45 deg lead-ins (hook 0.45 mm, slot 0.5 mm), slots 10 mm wide through the 1.6 mm tongue with 1.5 / 1.1 mm wall left below/above, arm side reliefs 0.8 mm wide with 0.45 mm attachment at the top, one pry notch at a skirt corner (6 x 11 mm, 1.1 mm deep blind recess on the inner wall face, end chamfered 10 deg from vertical). The bezel skirt wraps the back-plate tongue; arms at the 4 edge midpoints snap into the slots.

## 3. Parametric structure (self-contained OpenSCAD)

- One file, `src/case.scad`, no external libraries; OpenSCAD 2021.01 or newer (it can `import()` 3MF directly via lib3mf).
- If the local OpenSCAD build lacks 3MF support: a 3MF is a ZIP archive; unzip it and parse `3D/3dmodel.model` (XML mesh) with a small Python script to extract per-object bounding boxes, hole centers and wall thicknesses, or open the 3MF in PrusaSlicer and export the objects as STLs for `import()`.
- Modules `front()`, `backPlate()`, `coupon()`, `pod()`. (A temporary `debug=true` overlay against the imported source mesh was used during the rebuild and has since been removed.)
- A single shared parameter block: all measured source-model dimensions, screen/Pi dimensions, clip geometry. Never inline a number.
- Export per part via `-D part=...`: `front`, `backplate`, `coupon`, `pod`.

## 4. Agent prompt (copy-paste, historical)

This is the original brief, kept for reference. The `debug=true` overlay it describes was removed after verification, and the one-off mesh parsing produced the parameters now recorded in the code.

```text
Reproduce a Printables case in self-contained parametric OpenSCAD (2021.01+,
no external libraries), then modify exactly one joint. Work in this repo and
render with the local OpenSCAD binary.

Source model
- Printables 768496, "Touchscreen Case - Revised" for Freenove FNK0078 +
  Pi 4B, by wookiearocket:
  https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model
- 3MF: https://files.printables.com/media/prints/768496/stls/7467504_1a11d992-9e08-427a-80fa-0bea9f566c53_90f35fa9-0a49-4ba6-80ce-b1f9f9dea45b/touchscreen-case-revised_updated.3mf
- Download it (with the page for reference). Also read the license on the
  page; the derived file is for private use unless the license clearly
  allows remixes. Do not commit the downloaded 3MF to the repo.

Setup
1. Import the 3MF into OpenSCAD (import(), lib3mf build) or extract the
   mesh: unzip the 3MF, parse 3D/3dmodel.model with a small Python script
   (per-object vertices), or open it in PrusaSlicer and export objects as
   STLs. Identify the objects: front cover, back plate, anything else.
2. Measure and record as parameters (with a comment saying how you measured):
   - outer envelope of each part, wall thicknesses, skirt/mating geometry
   - screen pocket, bezel opening, any ribs/lips on the front
   - the back plate: Pi cutout outline and position, port cutouts, screen
     bosses and Pi standoff bosses, the 4 front-to-back fastener features
     (these will be removed), screw hole sizes and positions
   - the kit standoff length the design assumes (from the assembly's stack
     heights; cross-check against the Freenove tutorial PDF if needed)
   - sanity-check the Pi port cutout positions in the mesh against the
     official Pi 4B datasheet (RP-008341-DS-1):
     https://pip-assets.raspberrypi.com/categories/545-raspberry-pi-4-model-b/documents/RP-008341-DS-1-raspberry-pi-4-datasheet.pdf
     (Figure 1 is a drawing; render that page as an image to read it)
3. If any dimension cannot be measured confidently from the mesh, STOP and
   ask me to measure it with calipers. Never guess.

Rebuild
4. Create src/case.scad: shared parameter block, modules front(), backPlate(),
   coupon(), exported via -D part=front|backplate|coupon. A debug=true mode
   overlays the rebuilt parts on the imported source mesh (% modifier) with
   matching section planes and placeholder solids for screen and Pi.
5. Modification, the ONLY functional change: the front-to-back joint.
   Remove the 4 corner fastener bosses/screw features of that joint
   entirely. Add printed clips instead: bezel skirt wraps the back-plate
   edge, 4 cantilever arms at edge midpoints snapping into rectangular
   slots in the back-plate edge; arm 1.0-1.2 mm thick, hook engagement
   0.8-1.0 mm, chamfered lead-ins on both parts, 0.15-0.2 mm running
   clearance, one pry notch. Arms printed vertical. Outer silhouette
   unchanged. Everything else reproduces the source geometry; the
   back-plate Pi cutout must be IDENTICAL to the source, not improved.

Verify before handing over
- Overlay sections (debug mode) vs the imported mesh: key dimensions within
  +/- 0.2 mm; call out every deviation you deliberately introduced.
- Pi cutout reproduced unchanged; no leftover geometry from the removed
  fasteners (no stray holes, no thin walls).
- Screen pocket, port cutouts match the source and the Pi 4 / FNK0078
  layouts; clips deflect < 1 mm to snap, engagement 0.8-1.0 mm.
- Every part renders with openscad -o part.stl --render, no manifold
  warnings; orientations support-free.

Deliver
- src/case.scad, front.stl, backplate.stl, a fit-test coupon STL (one clip
  joint: bezel edge segment + matching back-plate edge segment, ~15 min
  print) and a README with print settings, assembly order and hardware
  list (kit standoffs + the M2.5x15 / M2.5x10 screws, roles confirmed by
  measurement; NO M2.5x20 screws anymore).
```

## 5. Fit-test coupon (print this first)

One small STL: a ~40 mm segment of the bezel edge with one clip arm, plus the matching ~40 mm segment of the back-plate edge with its slot. It must snap in with firm finger pressure, hold solid under normal handling, and release with a tool through the pry notch without white lines. Only then print the full parts.

## 6. Bill of materials (after the remix)

- 4 × M2.5 standoffs included with the FNK0078 screen kit
- 4 × M2.5 × 15 and 4 × M2.5 × 10 screws (roles per the original assembly; confirm from the measured geometry)
- Geekworm P165-B heatsink (11 mm), or any heatsink that fits inside the same clearance
- DSI ribbon cable (included in the FNK0078 kit)
- **No** M2.5 × 20 screws, no heat-set inserts: the front-to-back joint is printed clips

## 7. Project layout (commit this spec)

```
rpi4-freenove-case/
├── AGENTS.md          # standing rules + "read docs/SPEC.md before coding"
├── docs/
│   └── SPEC.md        # this document, verbatim
├── src/
│   └── case.scad      # single source of truth
├── reference/        # downloaded source model, gitignored (third-party)
├── stl/               # final exports, committed at version tags
└── .gitignore         # reference/, preview PNGs, render caches
```

With the spec committed, the initial agent message collapses to: "Read `docs/SPEC.md` and implement it; verify per its workflow section."

## 8. Rear pod (implemented in `pod()`)

An open box slipped over the Pi from behind the back plate (the face toward the
back plate is open; the rim rests on the back plate's outer face). An earlier
sketch (flat-back pod on 21 mm printed spacers with an NF-A4x10 fan, M2.5 x 30
screws into the kit standoffs) is superseded by the design below.

- Footprint 100 x 63 x 25.4 mm (2 mm walls/lid, corner radius `pod_r`), body offset
  `pod_off_x = -4` mm in x from the Pi fixing-hole grid (toward the no-port short
  edge); port cutouts and lid holes stay on the Pi frame. Print back-down (lid on
  the bed, rim up), no supports.
- Fixing: 4 x M2.5 hex spacers between the Pi board's lid-side face and the lid
  boss pads, length `spacer_h = 20` mm — chosen from the available
  6/8/10/12/15/20 mm; 20 mm fills the space (the lid sits at
  `pi_comp_z + pi_board_t + spacer_h + pod_boss_h`, so the spacer length is exactly
  `spacer_h`). Screw plan:
  M2.5 through each lid hole into one spacer end, M2.5 through each Pi hole into
  the other end. No inserts, no other mounting points.
- Lid screw holes match the backplate boss holes exactly: Ø2.898 through
  (`boss_hole_d`) + Ø5.498 counterbore (`boss_cbore_d`), 2.5 mm deep from the
  outer face so M2.5 heads sit flush; the lid stays 2 mm and each hole gets a
  Ø8.889 x 1 mm boss pad on the INNER face. Holes at the Pi's mounting holes:
  3.5 / 61.5 mm from the left board edge, 3.5 / 52.5 mm from the bottom edge
  (58 x 49 grid, asymmetric along the 85 mm axis, per RP-001185-MD-1).
- Port cutouts, open at the rim (the pod slides over the Pi), at the Pi 4B port
  positions per RP-001185-MD-1: long (-y) wall USB-C / micro-HDMI x2 / AV jack at
  11.2 / 26.0 / 39.5 / 54.0 mm from the left board edge; short (+x) wall
  USB2 / USB3 / Ethernet at 9.0 / 27.0 / 45.75 mm from the shared corner edge.
  Slot heights from the drawing's Z values: 8 mm on the long edge (max port
  Z = 6.0 + clearance), 18 mm on the short edge (USB stacks Z = 16.0 + clearance).
  `port_fill_webs` toggles the webs between port slots. No GPIO cutout.
- Venting option `pod_vent` (Malolo's screw-less Pi 4 case config, Printables
  4074), three choices: `"none"`; `"slots"` — 45° slanted slot rows on the
  port-free walls (-x and +y), one centered row above the ports on the -y
  wall (the +x port wall stays plain), plus a slanted slot grid across the lid
  (the pod's back); `"fan"` — the same side slots plus a 40 mm fan hole
  centered in the lid (Ø38 opening + 4 x Ø4 holes on the 32 mm grid) instead
  of the lid slot grid.

## 9. Stand feet (implemented in `foot()`)

Two identical feet, one on each bottom back-plate boss (the screen standoffs
at x = -78.5 / +76.5, y = -47.75). The case stands on its bottom edge, tilted
back by `stand_tilt` = 30 deg from the vertical plane. Export one foot with
`-D part="stand"` and print it twice, flat (base on the bed, legs up). In
`part="assembly"` the feet are shown counter-rotated by `-stand_tilt` about
the bottom-edge axis, so their backrests are parallel to the upright
case's back and the screw axes land on the bosses.

`stand_flip = true` mounts the stands on the OPPOSITE edge (bosses at
y = +44.74) for an upside-down screen (the Pi's long-edge ports then face
down at the back). The feet are mirrored in y, so the screw holes still land
exactly on the back-plate boss holes.

Each foot has three parts:

- **Backrest**, parallel to the back plate's back: thickness
  `foot_backrest_t` = 4 mm, extends `foot_backrest_top` = 8 mm above the boss center,
  tilted `stand_tilt` from vertical about the bottom-edge axis. Carries the
  screw hole (Ø2.898 through, `boss_hole_d`) and the head counterbore
  (`foot_cbore_d` = Ø5.498 x `foot_cbore_depth` = 2.0 mm) on its outer face.
- **Front leg**: platform under the case's bottom, running from the case's
  back face to half the case depth. Its top edge is parallel to the tilted
  case's bottom (perpendicular to the backrest) and lifted `foot_gap`
  = 1 mm above it (a 1 mm gap was measured on a test print); its front edge
  is parallel to the case's back; its back edge is fused to the back leg's
  full front face.
- **Back leg**: horizontal, `foot_back_leg` = 40 mm behind the case,
  `foot_base_t` = 5 mm thick, lying flat on the support surface and holding
  the case's weight. The counterbore axis continues through it as a Ø5.498
  hole, so the screw can be tightened through the back leg.

Foot width `foot_w` = `foot_cbore_d` + 2 x `foot_side` (`foot_side` = 3 mm of
material on each side of the holding screw). Fixing: one M2.5 x 11 screw per
foot, from the foot side through the backrest and the back-plate boss
into the standoff's rear thread (the back plate is sandwiched between standoff
and foot; ~4 mm of thread engagement). Requires the kit standoffs to be
threaded at their rear end. In flipped mode the hole gets an extra
`foot_hole_dy` = 1.5 mm offset along the case edge (caliper-measured).