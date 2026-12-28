// The ONLY contract between tank, pot and electronics.
// Axes: x centred, y=0 is the flat back of pot and tank (front is -y,
// electronics are +y).
include <../params.scad>

// ---- shared footprint -------------------------------------------------
front_ry = pot_d*0.6;
module footprint(inset=0) offset(delta=-inset) hull() {
  for (s=[-1,1]) translate([s*(pot_w/2-8),-8]) circle(8);
  translate([0,-(pot_d-front_ry)]) intersection() {   // front half of an ellipse
    scale([pot_w/2,front_ry]) circle(1,$fn=2*$fn);
    translate([-pot_w,-2*pot_d]) square([2*pot_w,2*pot_d]);
  }
}

// ---- pot in tank --------------------------------------------------------
spigot_h = 12;     // pot part inside the tank rim
seat     = 1.2;    // flat part of the shoulder, the rest is a 45 degree cone
lip_z    = tank_h - lip_drop;

// Recess at the pot's lower back: tube and float cable leave over the tank rim
alcove_w = 48;
alcove_d = 22 + wall;
alcove_z = 8;      // vertical part above the tank rim, then a 45 degree roof

// ---- pot to electronics ---------------------------------------------------
// Heights are measured from the pot rim, so pot size never changes the column.
rail_x   = 20;
rail_n   = 6;      // width at the pot
rail_w   = 10;     // width at the outside
rail_t   = 5;
rail_top = -6;
rail_bot = -110;
col_len  = 150;
col_gap  = 0.4;    // column front to pot back

module rail2d(clr=0) polygon([
  [-rail_n/2-clr,-eps],[rail_n/2+clr,-eps],
  [rail_n/2+clr,0.6],[rail_w/2+clr,rail_t-1],[rail_w/2+clr,rail_t+clr],
  [-rail_w/2-clr,rail_t+clr],[-rail_w/2-clr,rail_t-1],[-rail_n/2-clr,0.6]]);
