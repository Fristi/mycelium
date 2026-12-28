// All modules together. view: full, exploded, section, sensors
include <lib/interface.scad>
use <lib/hardware.scad>
use <tank.scad>
use <pot.scad>
use <electronics.scad>
view = "full"; // [full, exploded, section, back]
e = view=="exploded" ? 1 : 0;

module tank_all() {
  color("steelblue") tank();
  color("lightblue") translate([0,0,lip_z+e*30]) cap();
  translate([0,0,e*45]) {
    color("orange") bracket();
    color("white") stem();
    color("tomato") float_ring();
    color("gray") strainer();
  }
}
module pot_all() {
  color("tan") pot();
  color("seagreen") translate([0,0,e*40]) gutter();
  translate([0,0,e*40]) at_side_rim() {
    color("orange") probe_clip();
    at_probe() soil_probe();
    color("white") translate([0,0,e*35]) probe_cover();
  }
}
module electronics_all() {
  color("slategray") column_full();
  translate([0,e*25,e*110]) {
    color("gold") sled();
    tilted() controller();
    color("white") translate([0,e*8,e*40]) hood();
  }
  translate([0,0,-e*100]) { color("gold") cradle(); at_pump() pump(); }
  color("lightslategray") translate([0,0,-e*190]) skirt();
}
module all() {
  tank_all();
  translate([0,0,tank_h+e*90]) pot_all();
  translate([0,e*70,tank_h+pot_h+e*90]) electronics_all();
}
if (view=="section") difference() { all(); translate([0,-500,-500]) cube(1000); }
else all();
