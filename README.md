# rpi4-freenove-case — parametric reproduction of Printables 768496 with a clip-on bezel

Raspberry Pi 4B + Freenove FNK0078 7" DSI touchscreen case. All geometry lives in
`src/case.scad` (self-contained, OpenSCAD, no external libraries), rebuilt
from the source 3MF of (wookiearocket's Printables model)[https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model].
As such, this model has to be considered as a remix.

The **only** functional change vs. the source: the front bezel
clips onto the back plate with 4 printed snap clips instead of 4 × M2.5 × 20 screws.
The back-plate Pi cutout and everything else are reproduced as measured.
Vs. the source model, the sloped exterior edges are removed: the bezel's outer
perimeter is square (the edge chamfers are a parameter, `edge_cham`/`top_cham`),
and the back plate's side walls are one vertical section from rim to back face —
the 45° exterior taper and inner draft are gone, so the side walls meet the back
plate at a sharp 90° (optional `b_face_cham` edge break at the back face).


## Files

```
src/case.scad    single source of truth: parameter block + front(), backPlate(), coupon(), pod(), debug mode
stl/front.stl    bezel, print face-down
stl/backplate.stl back plate, print outer-face-down
stl/coupon.stl   fit-test coupon (one clip joint, ~15 min print) — print this first
stl/pod.stl      rear pod for the Pi, print base-down
```

## Build / export

```sh
openscad -o stl/front.stl      --render -D 'part="front"'     src/case.scad
openscad -o stl/backplate.stl --render -D 'part="backplate"' src/case.scad
openscad -o stl/coupon.stl    --render -D 'part="coupon"'    src/case.scad
openscad -o stl/pod.stl       --render -D 'part="pod"'       src/case.scad
# overlay against the source mesh:
openscad -o debug.png -D 'debug=true' --imgsize=1400,1000 src/case.scad
```

## Print settings

- PLA or PETG, 0.2 mm layers, 3 walls / 3 top-bottom layers, 15-25% infill, no supports.
- **Bezel face-down** (clip arms print vertical, so layer lines are not stressed
  in bending). Back plate outer-face-down (its original print orientation).
  Pod rim-down, open face on the bed (walls vertical, no supports).
- Print `stl/coupon.stl` first: it must snap in with firm finger pressure, hold
  solid, and release with a tool through the pry notch without stress whitening.

## Assembly order

1. Screen (FNK0078) into the bezel, display side out, against the face-plate lip.
2. 4 × M2.5 standoffs (FNK0078 kit) onto the 4 bosses in the back plate
   (hex end into the Ø5.5 counterbores from the back-plate outer side).
3. Pi 4B onto the standoffs (component side toward the screen; DSI ribbon between
   them), fixed with 4 × M2.5 × 10 from the Pi side.
4. 4 × M2.5 × 15 screws through the screen's back holes into the standoffs.
   (Roles confirmed from the measured boss geometry: bosses Ø8.889 with Ø2.9
   through-holes and Ø5.5 counterbores on a 155 × 92.5 grid.)
5. Clip the bezel onto the back plate: skirt wraps the back-plate tongue; the 4
   cantilever arms at the edge midpoints snap into the slots. Release them by
   levering the bezel outward with a tool in the pry notch — a blind recess on
   the INNER face of the skirt wall at one corner (radially inwards, not through
   to the outer face), open at the top edge.
6. Fit the rear pod OVER the Pi from behind the back plate: the pod is an open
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
- **4 × M2.5 hex spacers, 6 mm** (pod-to-Pi fixing; chosen from the available
  6/8/10/12/15/20 mm — the smallest that clears the Pi's solder side
  (~2.5 mm) with margin, keeping the pod low) + 8 × M2.5 × 10 screws for them
- Geekworm P165-B 11 mm heatsink (or anything within the same clearance)
- DSI ribbon cable (FNK0078 kit)
- **No** M2.5 × 20 screws, no heat-set inserts — the front-to-back joint is printed clips

## Rear pod (`pod()` in `case.scad`)

Open box 100 × 63 × 26 mm, body shifted −4 mm in x (toward the no-port short
edge) relative to the Pi fixing holes (port cutouts and lid holes stay on the
Pi frame): the face toward
the back plate is removed, the rim rests on the back plate's outer face, closed 2 mm
lid outermost; 2 mm walls. Interior holds the whole Pi (85 × 56 × 17 mm, component
side toward the back plate) standing on the 6 mm spacers between the Pi solder side
and the lid. 4 screw holes in the lid at the Pi's mounting holes — 3.5 / 61.5 mm
from the left board edge, 3.5 / 52.5 mm from the bottom edge (the 58 × 49 grid is
asymmetric along the 85 mm axis, per RP-001185-MD-1) — exactly like the backplate
boss holes: Ø2.898 through with a Ø5.498 counterbore, 2.5 mm deep, so the M2.5
screw heads sit flush with the flat outer face; the lid stays 2 mm thick and each
hole gets a local Ø8.889 × 1 mm boss pad on the INNER face to seat the counterbore
(the 6 mm spacer stands between the Pi solder side and the lid inner face);
port cutouts open at the rim (no bottom bar, the pod slides over the Pi) at the Pi
4B port positions per RP-001185-MD-1: USB-C, 2 × micro-HDMI, AV jack in the long
(−y) wall at 11.2 / 26.0 / 39.5 / 54.0 mm from the board edge; Ethernet + 2 × USB-A
stacks in the adjacent short (+x) wall at 45.75 / 27.0 / 9.0 mm from the shared
corner edge. No GPIO cutout. Print rim-down (open face on the bed), no supports.

### Pod venting option (Malolo's screw-less Pi 4 case config — Printables 4074)

Single toggle `pod_vent = false|true`. When true: plain top (lid) with a 40 mm
fan hole centered (`fan_open_d` Ø38 + 4 × Ø4.0 on the 32 mm `fan_grid`), and
45° slanted slots on the two sides WITHOUT ports (the −x wall and the +y /
GPIO-side wall) — 2 × 12 mm rounded slots (`vent_slot_w/l`, slant `vent_slant`,
grid `vent_slot_pitch`/`vent_slot_z0`; the short −x wall gets `vent_short_cols`
columns centered on the wall, and the long −y (port) wall gets one centered row
of `vent_long_cols` slots above the port cutouts (`vent_long_row`); the +x port
wall stays plain.

Export e.g. `openscad -o stl/pod.stl -D 'part="pod"' -D 'pod_vent=true' src/case.scad`.

## Clip joint parameters (all in the `case.scad` parameter block)

Arm 1.1 mm thick × 6 mm wide, hook engagement 0.9 mm, hook deflects 0.675 mm (< 1 mm)
to snap, 0.175 mm running clearance per side, 45° lead-ins on arm hook and slot,
one pry notch at a skirt corner. Slots are 10 mm wide through the 1.6 mm tongue.

## License

- **Source code (`src/case.scad`)**: GPL-3.0-or-later (see `LICENSE`).
- **Exported STLs (`stl/`)**: derivatives of the source model —
  [Printables model 768496](https://www.printables.com/model/768496-case-for-freenove-fnk0078-7-touchscreen-wpi4-model)
  by wookiearocket, licensed **CC BY-NC 4.0** (remixing allowed) — so the STLs are
  published under CC BY-SA 4.0 with attribution to the original author.
