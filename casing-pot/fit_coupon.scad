// Small test prints for the three sliding fits. Print before the big parts.
include <lib/interface.scad>
h = 15;
// dovetail pair
translate([0,0,0]) union() { translate([-9,-4,0]) cube([18,4,h]); linear_extrude(h) rail2d(); }
translate([25,0,0]) difference() { translate([-9,0,0]) cube([18,9,h]); translate([0,0,-1]) linear_extrude(h+2) rail2d(slide_clr); }
// tank rim and pot spigot, front segment
module seg() intersection() { children(); translate([-25,-pot_d-1,-20]) cube([50,14,60]); }
translate([0,pot_d-30,0]) {
  seg() difference() {
    linear_extrude(h) footprint();
    translate([0,0,-1]) linear_extrude(h+2) footprint(wall);
    hull() {
      translate([0,0,h-(wall+spigot_clr-seat)]) linear_extrude(eps) footprint(wall);
      translate([0,0,h]) linear_extrude(eps) footprint(seat-spigot_clr);
    }
  }
}
// pot part, printed spigot down
translate([0,pot_d-50,0]) seg() difference() {
  si=wall+spigot_clr;
  union() {
    linear_extrude(spigot_h) footprint(si);
    hull() {
      translate([0,0,spigot_h-(si-seat)]) linear_extrude(eps) footprint(si);
      translate([0,0,spigot_h-eps]) linear_extrude(eps) footprint(seat);
    }
    translate([0,0,spigot_h]) linear_extrude(5) footprint();
  }
  translate([0,0,-1]) linear_extrude(30) footprint(si+wall);
}
// sled rail pair: groove block and a strip of the sled
translate([50,0,0]) difference() { cube([10,10,h]); translate([-1,3.5-slide_clr,-1]) cube([2.9,3+2*slide_clr,h+2]); }
translate([66,0,0]) cube([10,3,h]);
