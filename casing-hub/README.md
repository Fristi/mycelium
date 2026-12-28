# Hub case

Wall-mounted case for an Orange Pi Zero 2W with a Waveshare 1.8 inch LCD Module (landscape). About 72 x 55 x 38 mm. Ports point down.

| Part | Notes |
|---|---|
| shell | front and walls, LCD clips in from behind |
| back | carries the Pi, keyholes for the wall |
| clips | 4 clips that hold the LCD by its corners |
| coupon | front slice of the shell, to test the LCD fit |

## Measure first

Only the board outlines (65 x 30 and 56.5 x 34 mm) are confirmed. Values marked `[?]` in `params.scad` are estimates. Check these against your boards:

- LCD: panel height (`lcd_panel_t`), active area position (`win_off`), and that the corners are free of parts
- Pi: mounting holes (`pi_hole`), ports (`hdmi_x`, `usb_x`), microSD (`sd_y`)

The LCD's mounting holes are not used, so their spacing does not matter.

## Render

Needs OpenSCAD 2024 or newer: `nix shell nixpkgs#openscad-unstable`

```sh
./render.sh          # STLs, fit checks and previews into out/
./render.sh check    # fit checks only
SCAD_ARGS="-D gap=28" OUT=out/deep ./render.sh stl
```

Previews need OpenGL. The fit checks use the same estimates, so they do not replace measuring.

## Print

Print `coupon` first. PETG, no supports, STLs are already in print orientation. The port openings are short bridges.

Screws, self-tapping into plastic: 4x M2x6 (clips), 4x M2.5x6 (Pi), 2x M3x10 countersunk (back).

## Assemble

1. Lay the LCD face down in the shell and screw on the clips. Do not overtighten.
2. Screw the Pi to the back, header at the keyhole side. Connect the LCD cable.
3. Stick the WiFi antenna flat inside the top wall, clear of the vents.
4. Hook the tongues of the back into the bottom wall, close it, and fit the 2 M3 screws.
5. Hang on two screws 30 mm apart, head up to 7 mm.

The FPC connector is closed off by default: set `fpc_slot=true` to open the right wall.
