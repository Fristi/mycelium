// Module 1: water tank. z=0 is the bottom of the tank.
include <lib/interface.scad>
part = "tank"; // [tank, cap, bracket, stem, float, strainer]

module scoop2d(i=0) offset(delta=-i) hull() {
  for (s=[-1,1]) translate([s*(scoop_w/2-8),-pot_d-scoop_d+8]) circle(8);
  translate([-scoop_w/2,-pot_d+14]) square([scoop_w,1]);
}

// Vertical cavity with a 45 degree chamfer at the floor
module cavity(h,c=2) {
  hull() {
    translate([0,0,floor_t]) linear_extrude(eps) offset(delta=-c) children();
    translate([0,0,floor_t+c]) linear_extrude(h-floor_t-c) children();
  }
}

module tank() {
  difference() {
    union() {
      linear_extrude(tank_h) footprint();
      linear_extrude(lip_z) scoop2d();
    }
    cavity(tank_h+1) footprint(wall);
    // cone that seats and centres the pot
    hull() {
      translate([0,0,tank_h-(wall+spigot_clr-seat)]) linear_extrude(eps) footprint(wall);
      translate([0,0,tank_h]) linear_extrude(eps) footprint(seat-spigot_clr);
    }
    difference() {
      cavity(lip_z+1) scoop2d(wall);
      linear_extrude(tank_h) footprint();
    }
    // scoop to tank opening: pointed arch, prints without support
    a = scoop_w/2-wall-2;
    translate([0,-pot_d+18,0]) rotate([90,0,0]) linear_extrude(18+6) polygon([
      [-a,floor_t+4],[a,floor_t+4],[a,lip_z-a],[0,lip_z],[-a,lip_z-a]]);
  }
}

// Loose cap: keeps insects and light out, the vent lets air in
module cap() difference() {
  union() {
    linear_extrude(2.4) difference() { scoop2d(-1); footprint(-0.5); }
    translate([0,0,-6]) linear_extrude(6+eps) difference() {
      scoop2d(wall+slide_clr); footprint(-0.5); offset(delta=-1.6) difference() {
        scoop2d(wall+slide_clr); footprint(-0.5); }
    }
    translate([-10,-pot_d-scoop_d-6,0]) cube([20,8,2.4]);
  }
  translate([0,-pot_d-scoop_d/2,-1]) cylinder(d=3,h=5);
}

// ---- level sensor and pickup tube -------------------------------------
stem_pos = [-8,-wall-13.6];
stem_od = 10; stem_id = 7;
float_od = 24; float_id = 11.2; float_h = 22; float_t = 1;
mag_d = 4.2; mag_h = 3.2; mags = 4;
stem_z0 = floor_t+1.5;
stem_len = tank_h+7-stem_z0;
pick_pos = [10,-wall-9];

// Hooks over the tank rim inside the pot's alcove; slides on from above
module bracket() translate([0,0,tank_h]) difference() {
  union() {
    translate([-12,-wall-slide_clr-2.6,0.2]) cube([24,wall+2*slide_clr+5,2.6]); // over the rim
    translate([-12,slide_clr,-8]) cube([24,2.4,9]);                             // outside
    translate([-18,-wall-slide_clr-2.6,-12]) cube([36,2.6,14.8]);                 // inside
    translate([0,0,-7]) linear_extrude(9.8) {   // flush with the top: prints upside down without support
      hull() { translate(stem_pos) circle(d=13.4); translate([stem_pos[0]-6.7,-wall-3]) square([13.4,1]); }
      hull() { translate(pick_pos) circle(d=tube_od+4); translate([pick_pos[0]-5,-wall-3]) square([10,1]); }
    }
  }
  translate([each stem_pos,-30]) cylinder(d=stem_od+0.5,h=40);
  translate([each pick_pos,-30]) cylinder(d=tube_od+0.4,h=40);
}

module stem() translate([each stem_pos,0]) difference() {
  union() {
    translate([0,0,stem_z0]) cylinder(d=stem_od,h=stem_len);
    translate([0,0,tank_h+2.8]) cylinder(d=13,h=2);
  }
  translate([0,0,stem_z0+2]) cylinder(d=stem_id,h=stem_len);
}

float_lo = floor_t+0.5;
// PETG shell, 4x3 mm magnets, pocket walls
float_ring_a = PI/4*(float_od^2-float_id^2);
float_g = (2*float_ring_a*float_t+PI*(float_od+float_id)*float_h*float_t)*1.27e-3
  + mags*(PI/4*16*3*7.5e-3) + 0.6;
float_sub = float_g/(float_ring_a*float_h*1e-3);
float_hi = min(lip_z-float_h*float_sub, tank_h-spigot_h-float_h-0.5); // stays below the pot floor
function float_travel() = float_hi-float_lo;
module float_ring(z=float_lo) translate([each stem_pos,z]) difference() {
  cylinder(d=float_od,h=float_h);
  translate([0,0,-1]) cylinder(d=float_id,h=float_h+2);
  difference() {
    translate([0,0,float_t]) difference() {
      cylinder(d=float_od-2*float_t,h=float_h-2*float_t);
      translate([0,0,-1]) cylinder(d=float_id+2*float_t,h=float_h);
    }
    for (a=[0:mags-1]) rotate(a*360/mags) translate([(float_od+float_id)/4,0,float_h-mag_h-1])
      cylinder(d=mag_d+2,h=mag_h+2);
  }
  for (a=[0:mags-1]) rotate(a*360/mags) translate([(float_od+float_id)/4,0,float_h-mag_h])
    cylinder(d=mag_d,h=mag_h+1);
}

// Weighs down the tube end and keeps roots out of the pump
module strainer() translate([each pick_pos,floor_t]) difference() {
  cylinder(d=12,h=14);
  translate([0,0,-1]) cylinder(d=8,h=7);
  translate([0,0,5]) cylinder(d=tube_od+0.1,h=20);
  for (a=[0:30:150]) rotate(a) translate([-10,-0.6,-1]) cube([20,1.2,5]);
}

module report() {
  // polygon-free estimate: half ellipse plus rectangle
  w=pot_w-2*wall; ry=front_ry-wall; r=pot_d-front_ry-wall;
  echo(str("Tank capacity to the scoop lip: about ",
    round((PI*w/2*ry/2 + w*r)*(lip_z-floor_t)/1e4)/100," L"));
  echo(str("Float: ",round(float_g*10)/10," g, ",round(float_sub*100),"% submerged"));
  assert(float_sub<0.85,"float does not float");
  for (i=[0:reeds-1])
    echo(str("Reed ",i+1," centre above stem bottom: ",
      round(float_lo+float_h-mag_h/2-stem_z0+(reeds==1?0:i*(float_hi-float_lo)/(reeds-1)))," mm"));
}

if (part=="tank") { report(); tank(); }
if (part=="cap") rotate([180,0,0]) cap();
if (part=="bracket") rotate([180,0,0]) bracket();
if (part=="stem") stem();
if (part=="float") float_ring(0);
if (part=="strainer") rotate([180,0,0]) strainer();
