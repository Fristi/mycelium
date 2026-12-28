// Dummies measured from pcb/*.kicad_pcb, for fit checks and previews.
include <../params.scad>

pcb_l = 60; pcb_w = 46; pcb_t = 1.6;
bat_h = 17;                                   // Keystone 2462 with cells
pcb_holes = [[29,3.5],[51.5,3.5],[29,42.5],[51.5,42.5]]; // from top, from +x edge
sht_pos = [3.8,2.8];
lux_pos = [3.8,7.6];

// board (from top, from right) -> module x,z. Component face at y=0, facing -y.
function pcb_xz(p) = [pcb_w/2-p[1], -p[0]];

module at_pcb(p,y=0) translate([pcb_xz(p)[0], y, pcb_xz(p)[1]]) children();

module controller() {
  color("green") difference() {
    rotate([90,0,0]) mirror([0,0,1]) linear_extrude(pcb_t) polygon([
      [-23,0],[23,0],[23,-53.25],[16.25,-60],[-17,-60],[-23,-54]]);
    for (h=pcb_holes) at_pcb(h,-1) rotate([-90,0,0]) cylinder(d=2.2,h=5);
  }
  // Battery holder on the back
  color("dimgray") translate([-17.1,pcb_t,-60]) cube([33.4,bat_h,60]);
  // ESP32 module, antenna up
  color("silver") translate([-9,-3.3,-25.5]) cube([18,3.3,25.5]);
  // JST PH, with mated plug and wire bend. [from top, from right, length]
  color("ivory") for (j=[[42.2,0.7,6],[33.8,40.95,6],[42.8,40.95,6],[16.4,40.95,10]])
    translate([pcb_w/2-j[1]-4.5,-11,-j[0]-j[2]]) cube([4.5,11,j[2]]);
  // S1 header stays empty: it sits under the hood. S2 is the same I2C bus.
  color("ivory") translate([pcb_w/2-45.45,-6.2,-15.6]) cube([4.5,6.2,10]);
  color("black") at_pcb(sht_pos) translate([-1,-0.8,-1]) cube([2,0.8,2]);
  color("orange") at_pcb(lux_pos) translate([-1.6,-0.8,-0.8]) cube([3.2,0.8,1.6]);
}

// Soil probe: top edge at z=0, back at y=0, components towards -y
probe_l = 91.5; probe_w = 18;
module soil_probe() {
  color("green") difference() {
    rotate([90,0,0]) linear_extrude(pcb_t)
      polygon([[-9,0],[9,0],[9,-82.5],[0,-91.5],[-9,-82.5]]);
    for (s=[-1,1]) translate([6*s,1,-17]) rotate([90,0,0]) cylinder(d=2.2,h=5);
  }
  color("ivory") translate([-8,-pcb_t-9,-5]) cube([12,9,5]);
}

module pump() color("steelblue") cylinder(d=pump_d,h=pump_l);
