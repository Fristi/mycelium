# Modular self-watering pot

Three modules that slide together. Each has its own file and can be changed and printed alone. The only things they share are `params.scad` (sizes) and `lib/interface.scad` (how they connect).

| Module | File | Parts | Resizes |
|---|---|---|---|
| Tank | `tank.scad` | tank, cap, bracket, stem, float, strainer | yes |
| Pot | `pot.scad` | pot, gutter, probe_clip, probe_cover | yes |
| Electronics | `electronics.scad` | column, sled, hood, cradle, skirt | no (cradle follows the pump, skirt follows pot height) |

Water path: tank > strainer and tube > over the tank rim > pump > channel on the outside of the column > gutter > soil > floor slots > tank.

## Render

Needs OpenSCAD 2024 or newer (Manifold): `nix shell nixpkgs#openscad-unstable`

```sh
./render.sh          # STLs, fit checks and previews into out/
./render.sh check    # fit checks only
SCAD_ARGS="-D pot_w=200 -D pot_h=220" OUT=out/big ./render.sh stl
```

Previews need OpenGL. Set `view` in `assembly.scad` to full, back, exploded or section. Always run `check` after changing sizes.

## Print

- Print `fit_coupon` first. Too tight or loose: change `slide_clr` or `spigot_clr`.
- PETG. Tank: 4+ perimeters, 6+ top and bottom layers, slightly high flow. STLs are already in print orientation.
- Supports: only the hood, under its front shelf. The column floor is a 54 x 33 mm bridge, so use good cooling.
- **Leak test:** fill the tank to the scoop lip and leave it on paper for 24 hours before fitting electronics. If it weeps, coat the inside with epoxy.
- Float: 2 perimeters, 0% infill. Check that it floats for a day; seal with epoxy if needed.

## Extra parts

- 4x M2x6 (PCB), 2x M2x6 (probe), 2x M3x20 (hood), 2x M3x10 (skirt), all self-tapping into plastic
- 5V pump up to 31 x 72 mm, 6 mm OD soft silicone tube, 2 zip ties
- 4x magnets 4 x 3 mm, reed switches, resistors, JST PH plugs
- 12 x 12 x 1 mm clear sheet for the light window

A diaphragm or other self-priming pump is needed: the pump sits above the water. Submersible pumps will not work in this bay.

## Assemble

1. Glue magnets in the float, same pole up, and seal them. Hang the bracket on the tank's back rim, drop in the stem, push the float on from below, fit tube and strainer.
2. Lower the pot into the tank. Tube and level cable leave through the recess at the back.
3. Strap the pump to the cradle, slide it into the column from below, then screw on the skirt, which holds it in place.
4. Slide the column down the pot's rails. Lay the outlet tube in the channel and push its end into the gutter socket.
5. Screw the PCB to the sled, plug in the cables, screw on the hood, slide the sled in from the top.

Changing batteries: lift out the sled and undo the 2 hood screws, because the hood covers the top of the cells.

## Wiring

| Connector | Use |
|---|---|
| PUMP (J1) | pump |
| S2 (J5) | soil probe (`pcb/tanksensor-digital`), I2C |
| S1 (J6) | leave empty: no room for a plug under the hood. Same I2C bus as S2 |
| TANK (J3) | level sensor |

Level sensor: reeds sit in the dry stem, each from TANK pin 1 through its resistor to pin 2 (GND). The render output lists reed heights. Seal the top of the stem.

| Level | Resistor |
|---|---|
| 1 (empty) | 0 |
| 2 | 4.7k |
| 3 | 15k |
| 4 (full) | 47k |

Drive IO18 high and read IO36: higher voltage means more water. Between reeds no contact may be closed and the input reads as open, so keep the last valid level. For a simple low-water alarm use only reed 1. Test the magnets against your reeds first; if they do not switch through the stem, use stronger magnets. **The firmware does not read this input yet.**
