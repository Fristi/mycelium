// Hub case parameters (mm). [?] = not confirmed by a drawing, measure your part.
// Axes: seen from the front, +x right, +y up, +z towards the viewer. z=0 is the wall.

/* [Orange Pi Zero 2W] */
pi_l = 65; pi_w = 30;
pi_t = 1.4;            // [?] PCB thickness
pi_hole = 3.5;         // [?] hole centre to board edge (Pi Zero pattern, 58 x 23)
hdmi_x = 12.4;         // [?] port centres from the left board edge
usb_x  = [41.4, 54];   // [?]
sd_y   = 16;           // [?] microSD centre from the port edge
fpc_slot = false;      // opening in the right wall for the 24 pin FPC

/* [Waveshare 1.8 inch LCD, landscape] */
lcd_l = 56.5; lcd_w = 34;
lcd_t = 1.6;           // [?] PCB thickness
lcd_panel_t = 3;       // [?] panel height above the PCB
win_l = 36; win_w = 29; // window: active area is about 35 x 28
win_off = [0, 0];      // [?] active area centre relative to PCB centre

/* [Case] */
wall = 2.4; face_t = 2; plate_t = 2.4;
standoff = 4;          // under the Pi
gap = 24;              // Pi to LCD: Dupont plugs on the header need this
lcd_clr = 0.3;         // around the LCD, per side
fit_clr = 0.25;        // back plate in shell, per side

/* [Hidden] */
$fn = $preview ? 32 : 64;
eps = 0.01;
in_x = pi_l/2 + 1.2;   // inner half sizes
in_y = 25;
pi_x0 = -pi_l/2;       // Pi lower left corner
pi_y0 = -in_y + 1.3;
pi_z  = plate_t + standoff;
pi_top = pi_z + pi_t;
lcd_z = pi_top + gap;                       // back of the LCD PCB
face_z = lcd_z + lcd_t + lcd_panel_t;       // inside of the front
case_h = face_z + face_t;
boss = [29.9, 21.2];                        // back plate screws (top corners)
clip_x = lcd_l/2 + lcd_clr + 2.8; clip_y = 13; // LCD clip screws

assert(gap >= 20, "gap must be at least 20 for Dupont plugs");
assert(lcd_w/2 + lcd_clr <= 17.4, "LCD hits the screw bosses: increase in_y and boss");
assert(lcd_panel_t >= 1.5, "clip bosses get too short for M2 screws");
