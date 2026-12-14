# rpi4-freenove-case — parametric reproduction of Printables 768496 with a clip-on bezel

Raspberry Pi 4B + Freenove FNK0078 7" DSI touchscreen case. All geometry lives in
`src/case.scad` (self-contained, OpenSCAD 2021.01+, no external libraries), rebuilt
from the source 3MF ("Touchscreen Case - Revised", Printables model 768496 by
wookiearocket). The **only** functional change vs. the source: the front bezel
clips onto the back plate with 4 printed snap clips instead of 4 × M2.5 × 20 screws.
The back-plate Pi cutout and everything else are reproduced as measured.
Per request, the sloped edges are squared off: the bezel's outer perimeter
chamfers are removed (sharp 90° edge at the face), and the back plate's side
walls are one vertical section from rim to back face — the 45° exterior taper
and inner draft are gone, so the side walls meet the back plate at a sharp 90°.

The source 3MF stays in `reference/` (gitignored, third-party — check the
Printables license before publishing any remix; this repo is private by default).

## Files

```
src/case.scad    single source of truth: parameter block + front(), backPlate(), coupon(), debug mode
stl/front.stl    bezel, print face-down
stl/backplate.stl back plate, print outer-face-down
stl/coupon.stl   fit-test coupon (one clip joint, ~15 min print) — print this first
```

## Build / export

```sh
openscad -o stl/front.stl      --render -D 'part="front"'     src/case.scad
openscad -o stl/backplate.stl --render -D 'part="backplate"' src/case.scad
openscad -o stl/coupon.stl    --render -D 'part="coupon"'    src/case.scad
# overlay against the source mesh:
openscad -o debug.png -D 'debug=true' --imgsize=1400,1000 src/case.scad
```

## Print settings

- PLA or PETG, 0.2 mm layers, 3 walls / 3 top-bottom layers, 15-25% infill, no supports.
- **Bezel face-down** (clip arms print vertical, so layer lines are not stressed
  in bending). Back plate outer-face-down (its original print orientation).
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

## Hardware (BOM)

- 4 × M2.5 standoffs (included with the FNK0078 kit)
- 4 × M2.5 × 15 and 4 × M2.5 × 10 screws
- Geekworm P165-B 11 mm heatsink (or anything within the same clearance)
- DSI ribbon cable (FNK0078 kit)
- **No** M2.5 × 20 screws, no heat-set inserts — the front-to-back joint is printed clips

## Clip joint parameters (all in the `case.scad` parameter block)

Arm 1.1 mm thick × 6 mm wide, hook engagement 0.9 mm, hook deflects 0.675 mm (< 1 mm)
to snap, 0.175 mm running clearance per side, 45° lead-ins on arm hook and slot,
one pry notch at a skirt corner. Slots are 10 mm wide through the 1.6 mm tongue.
