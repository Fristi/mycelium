// Module 2: pot. z=0 is the shoulder that rests on the tank rim.
include <lib/interface.scad>
use <lib/hardware.scad>
part = "pot"; // [pot, gutter, probe_clip, probe_cover]

module alcove2d(g=0) polygon([
  [0,-spigot_h-1],[-alcove_d-g,-spigot_h-1],[-alcove_d-g,alcove_z+g*0.41],
  [0,alcove_z+alcove_d+g*1.41]]);
module alcove(g=0,back=0) translate([-alcove_w/2-g,back,0]) rotate([90,0,90])
  linear_extrude(alcove_w+2*g) alcove2d(g);

module pot() {
  si = wall+spigot_clr;           // spigot inset
  difference() {
    union() {
      difference() {
        union() {
          linear_extrude(pot_h) footprint();
          translate([0,0,-spigot_h]) linear_extrude(spigot_h) footprint(si);
          hull() {
            translate([0,0,-(si-seat)]) linear_extrude(eps) footprint(si);
            translate([0,0,-eps]) linear_extrude(eps) footprint(seat);
          }
        }
        // soil space, tapered so the wall stays full at the shoulder
        translate([0,0,-spigot_h+floor_t]) linear_extrude(pot_h+spigot_h) footprint(si+wall);
        hull() {
          translate([0,0,2]) linear_extrude(eps) footprint(si+wall);
          translate([0,0,2+si]) linear_extrude(pot_h) footprint(wall);
        }
        drain();
      }
      intersection() {
        alcove(wall);
        translate([0,0,-spigot_h]) linear_extrude(pot_h) footprint(si);
      }
      for (s=[-1,1]) translate([s*rail_x,0,pot_h]) rail();
    }
    alcove(0,0.01);
  }
}

module rail() intersection() {
  translate([0,0,rail_bot]) linear_extrude(rail_top-rail_bot) rail2d();
  // 45 degree underside, so it prints without support
  translate([-10,0,0]) rotate([90,0,90]) linear_extrude(20)
    polygon([[-1,rail_bot-1],[rail_t+1,rail_bot+rail_t+1],[rail_t+1,0],[-1,0]]);
}

module drain() translate([0,0,-spigot_h-1]) linear_extrude(floor_t+2) intersection() {
  difference() {
    footprint(14);
    translate([-alcove_w/2-wall-2,-alcove_d-wall-2]) square([alcove_w+2*wall+4,alcove_d+10]);
  }
  for (x=[-pot_w/2:9:pot_w/2], y=[-pot_d:26:0]) translate([x,y]) square([2,20]);
}

// ---- drip gutter: along the back and the left side, hooks over the rim ----
g_in = wall+0.6; g_w = 12; g_h = 10; g_top = -2; g_t = 1.6;
module gutter2d(i=0) offset(delta=-i) intersection() {
  difference() { footprint(g_in); footprint(g_in+g_w); }
  union() {
    translate([-pot_w,-g_in-g_w-4]) square([pot_w+43,40]);
    translate([-pot_w,-gutter_arm]) square([pot_w-20,gutter_arm]);
  }
}
module hook(p,s) {
  translate([0,0,0.2]) linear_extrude(2) intersection() {
    difference() { footprint(-2.8); footprint(g_in+g_t); }
    translate(p) square(s,center=true);
  }
  translate([0,0,g_top-g_h]) linear_extrude(0.2+g_h-g_top+eps) intersection() {
    difference() { footprint(-2.8); footprint(-0.6); }
    translate(p) square(s,center=true);
  }
  translate([0,0,g_top-1]) linear_extrude(1-g_top+0.2+eps) intersection() {
    difference() { footprint(g_in); footprint(g_in+g_t); }
    translate(p) square(s,center=true);
  }
}
module gutter() translate([0,0,pot_h]) difference() {
  union() {
    difference() {
      translate([0,0,g_top-g_h]) linear_extrude(g_h) gutter2d();
      translate([0,0,g_top-g_h+g_t]) linear_extrude(g_h) gutter2d(g_t);
      // drip holes
      for (x=[-pot_w/2+16:14:39]) translate([x,-g_in-g_w/2,g_top-g_h-1]) cylinder(d=drip_d,h=4);
      for (y=[-30:-14:-gutter_arm+4]) translate([-pot_w/2+g_in+g_w/2,y,g_top-g_h-1]) cylinder(d=drip_d,h=4);
    }
    hook([-38.5,0],[7,30]);
    hook([38.5,0],[7,30]);
    hook([-pot_w/2,-gutter_arm+7],[40,9]);
    // tube socket, aimed into the gutter
    difference() {
      translate([-6,-g_in-6,g_top-1]) cube([12,6,18]);
      translate([0,-g_in+2,9.5]) rotate([80,0,0]) cylinder(d=tube_od+0.2,h=20);
    }
  }
}

// ---- soil probe clip -----------------------------------------------------
// Local axes: rim wall occupies y=0..wall, soil side is -y, z=0 is the rim.
clip_w = 24; clip_y = -5;
module probe_clip() difference() {
  union() {
    translate([-clip_w/2,clip_y,-24]) cube([clip_w,3,26.4]);
    translate([-7,clip_y,0.2]) cube([14,-clip_y+wall+0.4+2.4,2.2]);
    translate([-7,wall+0.4,-12]) cube([14,2.4,14]);
    translate([-7,clip_y+2.9,-10]) cube([14,-clip_y-3.1,12]);
    for (s=[-1,1]) translate([6*s,clip_y,-17]) rotate([90,0,0]) cylinder(d=4.6,h=3);
  }
  for (s=[-1,1]) translate([6*s,3,-17]) rotate([90,0,0]) cylinder(d=1.7,h=12);
}
module at_probe() translate([0,clip_y-3,0]) children();

// Slides down over the clip edges, shields the probe electronics
module probe_cover() {
  c=slide_clr; w=clip_w/2+c; t=1.6; y0=clip_y-3-1.6-11;
  difference() {
    translate([-w-t,y0-t,-23]) cube([2*(w+t),clip_y+3+c+1.2-y0+t,28.5]);
    translate([-w+1.6,y0,-24]) cube([2*w-3.2,clip_y-c-y0-1.2,27.9]);  // electronics
    translate([-w,clip_y-c,-24]) cube([2*w,3+2*c,27.9]);              // clip groove
    translate([-w+2.6,y0+8,-24]) cube([2*w-5.2,20,27.9]);             // open back
    translate([-3,clip_y,2.4]) cube([6,20,2]);                        // cable
  }
}
module at_side_rim(y=-33) translate([pot_w/2-wall,y,pot_h]) rotate(-90) children();

if (part=="pot") pot();
if (part=="gutter") gutter();
if (part=="probe_clip") rotate([0,90,0]) probe_clip();
if (part=="probe_cover") rotate([180,0,0]) probe_cover();
