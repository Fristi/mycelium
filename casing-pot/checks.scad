// Fit checks: each `check` must render to nothing. Run by ./render.sh check
include <lib/interface.scad>
use <lib/hardware.scad>
use <tank.scad>
use <pot.scad>
use <electronics.scad>
check = "pot_tank";
s = 0;                       // slide distance

module el() translate([0,0,pot_h+s]) children();       // electronics on pot
module tilt_move() translate([0,s*sin(12),s*cos(12)]) children();
module inserts() { bracket(); stem(); float_ring(); strainer(); }

if (check=="pot_tank") intersection() { translate([0,0,tank_h+s+0.01]) pot(); union() { tank(); inserts(); } }
if (check=="cap") intersection() { translate([0,0,lip_z+0.01+s]) cap(); union() { tank(); translate([0,0,tank_h]) pot(); } }
if (check=="inserts_tank") intersection() { translate([0,0,s+0.01]) inserts(); tank(); }
if (check=="float") intersection() { translate([0,0,min(s,float_travel())]) float_ring(); union() { tank(); bracket(); stem(); translate([0,0,tank_h]) pot(); } }
if (check=="column_pot") intersection() { el() union() { column_full(); skirt(); } union() { pot(); gutter(); } }
if (check=="skirt_tank") intersection() { translate([0,0,tank_h+pot_h+s]) union() { column_full(); skirt(); } union() { tank(); inserts(); } }
if (check=="sled_column") intersection() { tilt_move() union() { sled(); tilted() controller(); } column_full(); }
if (check=="hood_column") intersection() { tilt_move() translate([0,0,0.01]) hood(); column_full(); }
if (check=="hood_sled") intersection() { hood(); union() { sled(); tilted() controller(); } }
if (check=="hood_pot") intersection() { translate([0,0,pot_h]) hood(); union() { pot(); gutter(); } }
if (check=="sled_pcb") intersection() { sled(); tilted() translate([0,-0.01,0]) controller(); }
if (check=="cradle_column") intersection() { translate([0,0,-s]) union() { cradle(); at_pump() pump(); } column_full(); }
if (check=="cradle_pump") intersection() { cradle(); at_pump() pump(); }
if (check=="skirt_column") intersection() { translate([0,0,-s-0.01]) skirt(); union() { column_full(); cradle(); at_pump() pump(); } }
if (check=="gutter_pot") intersection() { translate([0,0,s+0.01]) gutter(); pot(); }
if (check=="probe_pot") intersection() { translate([0,0,s+0.01]) at_side_rim() { probe_clip(); at_probe() soil_probe(); probe_cover(); } union() { pot(); gutter(); } }
if (check=="probe_clip") intersection() { union() { probe_clip(); at_probe() translate([0,-0.01,0]) soil_probe(); } translate([0,0,s]) probe_cover(); }
// Leak check: water filled to the lip, 1 mm into the outside of the shell.
if (check=="leak") intersection() {
  difference() {
    linear_extrude(lip_z-0.1) union() { footprint(); scoop2d(); }
    translate([0,0,2]) linear_extrude(lip_z) union() { footprint(2); scoop2d(2); }
  }
  difference() { linear_extrude(lip_z-0.1) { footprint(); scoop2d(); } tank(); }
}
