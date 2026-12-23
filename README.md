# rpi4-freenove-case — snap-together case for the Freenove FNK0078 7" touchscreen + Raspberry Pi 4B

This project started as a parametric OpenSCAD remake of
[wookiearocket's Printables model 768496](https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model)
("Touchscreen Case - Revised"): the same two-piece case for the Freenove FNK0078
7" DSI touchscreen and a Raspberry Pi 4B, rebuilt from the source 3MF as a
single self-contained `src/case.scad` (no external libraries), with every
dimension measured from the mesh or the official hardware drawings and kept as a
named, commented parameter.

The **only** functional change vs. the source: the front bezel **clips** onto the
back plate with printed snap clips instead of 4 × M2.5 × 20 screws (joint design
and dimensions: `docs/SPEC.md` §2). Vs. the source model, the sloped exterior edges are
removed (bezel edge chamfers are a parameter, `edge_cham`/`top_cham`; the back
plate's side walls are one vertical section meeting the back face at 90°, with an
optional `b_face_cham` edge break). The back-plate Pi cutout and everything else
are reproduced as measured.

On top of that, the repo adds a **rear pod** for the Pi (`pod()`): an open box
behind the back plate, fixed to the Pi with M2.5 hex spacers, with port cutouts
and optional venting / 40 mm fan hole.

Parts of this project were designed and debugged interactively with Mistral Vibe (AI
coding assistant).

## Files

- `src/case.scad` — the single source of truth: user-tweakable parameters at the
  top, then the measured source-model parameters and the modules `front()`,
  `backPlate()`, `coupon()`, `pod()`. Export one part at a time with
  `-D part=...` (see Build / export below).
- `stl/front.stl` — front bezel; print **face-down** so the clip arms print vertical.
- `stl/backplate.stl` — back plate; print **outer-face-down** (its original orientation).
- `stl/coupon.stl` — fit-test coupon (one clip joint, ~15 min print); print this
  first to validate the snap fit before the full parts.
- `stl/pod.stl` — rear pod for the Pi; print **back-down** (lid on the bed, rim up).
- `stl/stand.stl` — one stand foot for a bottom back-plate boss; print it
  twice, flat (base on the bed). Design details: `docs/SPEC.md` §9.
- `docs/SPEC.md` — the original design spec this reproduction follows.

## Build / export

### Using the command line

```sh
openscad -o stl/front.stl      --render -D 'part="front"'     src/case.scad
openscad -o stl/backplate.stl --render -D 'part="backplate"' src/case.scad
openscad -o stl/coupon.stl    --render -D 'part="coupon"'    src/case.scad
openscad -o stl/pod.stl       --render -D 'part="pod"'       src/case.scad
openscad -o stl/stand.stl     --render -D 'part="stand"'     src/case.scad   # print twice
```

`part="print"` lays out all parts on the bed in their print orientation
(front bezel-down, back plate back-down, pod lid-down, two feet flat), ready
to slice as one plate.

For a preview render of all parts assembled (not print-ready), use
`part="assembly"` and export to PNG, e.g.
`openscad -o preview.png --render -D 'part="assembly"' --camera=170,-240,150,0,0,6 src/case.scad`.

The main parameters live in the `USER PARAMETERS` block at the top of
`src/case.scad` and can be tweaked from OpenSCAD's customizer (or with `-D`):

| Parameter                                | Default           | Meaning                                                                                    |
| ---------------------------------------- | ----------------- | ------------------------------------------------------------------------------------------ |
| `part`                                   | `"front"`         | export selector: `"front"`, `"backplate"`, `"coupon"`, `"pod"`, `"stand"` (single foot — print twice), `"assembly"` (preview only) |
| `env_r`                                  | `12.70`           | outer corner radius of the case (`0` = square corners)                                     |
| `edge_cham`                              | `0.6`             | bezel face-edge 45° chamfer                                                                |
| `top_cham`                               | `0.6`             | bezel skirt-rim 45° chamfer                                                                |
| `b_face_cham`                            | `0.0`             | back-plate back-face edge chamfer (`0` = sharp 90°)                                        |
| `pod_r`                                  | `3.0`             | pod corner radius (`0` = square)                                                           |
| `spacer_h`                               | `20.0`            | M2.5 hex spacer length Pi↔pod lid (6/8/10/12/15/20 mm; 20 fills the space)                 |
| `pod_vent`                               | `"none"`          | pod venting: `"none"`, `"slots"` (45° side slots + lid slot grid), `"fan"` (side slots + 40 mm fan hole in the lid) |
| `port_fill_webs`                         | `true`            | keep the webs between the pod's port cutouts (`false` = one continuous slot per port wall) |
| `stand_tilt` / `stand_flip`              | `30` / `false`    | stand lean angle; `stand_flip=true` puts the stands on the opposite edge (screen upside down) |
| `fan_open_d` / `fan_hole_d` / `fan_grid` | `38` / `4` / `32` | fan blade opening, corner screw holes, hole grid (only with `pod_vent="fan"`)             |

### Using the GUI

Open the `src/case.scad` file with your OpenSCAD (preferably a nightly build) 
application and open the customizer panel. For the `part` parameter, enter `front`,
`backplate`, `coupon` or `pod` to pick the part to export (`assembly` gives an
assembled preview render).

## Print settings

- PLA or PETG, 0.2 mm layers, 3 walls / 3 top-bottom layers, 15-25% infill, organic supports.
- **Bezel face-down** (clip arms print vertical, so layer lines are not stressed
  in bending). Back plate outer-face-down (its original print orientation).
  Pod back-down, lid on the bed, rim up (walls vertical, no supports).
- Print `stl/coupon.stl` first: it must snap in with firm finger pressure, hold
  solid, and release with a tool through the pry notch without stress whitening.

## Assembly order

1. 4 × M2.5 standoffs (FNK0078 kit) onto the 4 bosses in the back plate
   (hex end into the Ø5.5 counterbores from the back-plate outer side).
2. Pi 4B onto the standoffs (component side toward the screen; DSI ribbon between
   them), fixed with 4 × M2.5 × 10 from the Pi side.
3. 4 × M2.5 × 15 screws through the screen's back holes into the standoffs.
4. Snap the bezel onto the back plate (joint design: `docs/SPEC.md` §2); release
   with a tool in the pry notch at one skirt corner.
5. Fit the rear pod OVER the Pi from behind the back plate: the pod is an open
   box (face toward the back plate removed), rim resting on the back plate's
   outer face around the cutout. 4 × M2.5 hex spacers between the pod lid and
   the Pi's mounting holes (58 × 49 mm grid, centered on the cutout). One M2.5
   screw through each pod-lid hole into one end of a spacer, one M2.5 screw
   through each Pi hole into the other end. The DSI ribbon passes from the Pi
   through the back-plate cutout to the screen (the pod is open at that face).
   Port cutouts (open at the rim, so the pod slides over the Pi): USB-C,
   2 × micro-HDMI, AV jack on one long wall; Ethernet + 2 × USB-A on the
   adjacent short wall, positioned per the official drawing RP-001185-MD-1
   (long edge 11.2 / 26.0 / 39.5 / 54.0 mm, short edge 9.0 / 27.0 / 45.75 mm
   from the board edges). Slot heights follow the drawing's Z values: 8 mm on
   the long edge (max port Z=6.0 + clearance), 18 mm on the short edge
   (USB stacks Z=16.0 + clearance). The GPIO header stays enclosed.

## Hardware (BOM)

- 4 × M2.5 standoffs (included with the FNK0078 kit)
- 4 × M2.5 × 15 and 4 × M2.5 × 10 screws
- **4 × M2.5 hex spacers, 20 mm** (pod-to-Pi fixing; chosen from the available
  6/8/10/12/15/20 mm — 20 mm fills the space between the Pi board's lid-side
  face and the pod lid boss pads, `spacer_h` in `src/case.scad`) + 8 × M2.5 × 10
  screws for them
- DSI ribbon cable (FNK0078 kit)
- Heatsinks (beware of the clearance if you are using a fan)
- A 40 mm 5V fan
- **No heat-set inserts** — the front-to-back joint is printed clips
- Feet: 2 × M2.5 × 12 screws from the foot side into the rear thread of the two
  bottom screen standoffs (the back plate is sandwiched between standoff and foot)

## License

- **Source code (`src/case.scad`)**: GPL-3.0-or-later (see `LICENSE`).
- **Exported STLs (`stl/`)**: derivatives of the source model —
  [Printables model 768496](https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model)
  by wookiearocket, licensed **CC BY-NC 4.0** (remixing allowed) — so the STLs are
  published under CC BY-NC 4.0 with attribution to the original author.
- Note: the source model's CC BY-NC 4.0 is **non-commercial** — the case design
  and any derivatives of it (including the STLs) may not be used commercially.
  The GPL-3.0 code license does not add or remove that restriction on the design.
