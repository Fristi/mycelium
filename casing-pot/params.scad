// User parameters (mm). Change these freely; asserts guard the limits.

/* [Pot and tank] */
pot_w   = 160;   // outer width (tank and pot share the footprint)
pot_d   = 145;   // outer depth, without the electronics column
pot_h   = 160;   // pot height above the tank rim
tank_h  = 90;    // tank height
wall    = 3;     // tank and pot wall
floor_t = 4;     // tank and pot floor

/* [Tank] */
scoop_w   = 50;  // fill scoop width
scoop_d   = 28;  // how far the scoop sticks out at the front
lip_drop  = 16;  // scoop lip below the tank rim = maximum water level
reeds     = 4;   // reed switches in the level stem

/* [Pump] */
pump_d  = 27;    // pump or motor body diameter (max 31)
pump_l  = 65;    // pump body length (max 72)
tube_od = 6;     // silicone tube outside diameter

/* [Watering] */
gutter_arm = 50; // gutter length along the left side
drip_d     = 2.5;

/* [Fit] */
slide_clr  = 0.3; // sliding parts, per side
spigot_clr = 0.4; // pot in tank, per side

/* [Hidden] */
$fn = $preview ? 48 : 96;
eps = 0.01;

assert(pot_w >= 120, "pot_w must be at least 120: the electronics column is 66 wide");
assert(pot_d >= 120, "pot_d must be at least 120: the probe clip needs a straight side");
assert(pot_h >= 150, "pot_h must be at least 150: the electronics column hangs 150 below the rim");
assert(tank_h >= 60, "tank_h must be at least 60: the float needs room to travel");
assert(wall >= 2.4 && wall <= 4, "wall must be 2.4 to 4");
assert(lip_drop >= 14, "lip_drop must be at least 14: keeps the water below the pot floor");
assert(pump_d <= 31 && pump_l <= 72, "pump does not fit the bay (max 31 x 72)");
assert(tube_od <= 6.2, "tube does not fit the channel (max 6.2)");
