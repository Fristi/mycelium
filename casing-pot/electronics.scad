// Module 3: electronics column. z=0 is the pot rim. Fixed size: only the
// skirt (length) and cradle (pump) follow params.scad.
include <lib/interface.scad>
include <lib/hardware.scad>
part = "column"; // [column, sled, hood, cradle, skirt]

tilt  = 12;               // PCB leans back
pcb_y = 33.5; pcb_z = 12; // top edge of the component face
hw = 27; sw = 4;          // inner half width, side wall
in_f = 9;                 // inner front (thick wall holds rails and tube channel)
in_b = 42; bw = 3;        // inner back at the pump bay, back wall
slope_z = -42;            // back wall follows the PCB above this
rise = -slope_z*tan(tilt);
div_z = -62; div_t = 3;   // floor between PCB and pump

module tilted() translate([0,pcb_y,pcb_z]) rotate([-tilt,0,0]) children();
function tl(y,z) = [pcb_y+y*cos(tilt)+z*sin(tilt), pcb_z-y*sin(tilt)+z*cos(tilt)];

module sec(y0,y1,h,r=6) hull() {
  for (s=[-1,1]) {
    translate([s*(h-r),y1-r]) circle(r);
    translate([s*(h-1),y0+1]) circle(1);
  }
}
module slab(z) translate([0,0,z]) linear_extrude(eps) children();

// ---- sled geometry in tilted axes ------------------------------------
sled_y = pcb_t+4; sled_t = 3; sled_bot = -66; sled_top = 3;
sled_hw = hw+1.6; groove = 1.9;

module column() difference() {
  union() {
    translate([0,0,-col_len]) linear_extrude(col_len+slope_z) sec(col_gap,in_b+bw,hw+sw);
    hull() {
      slab(slope_z-eps) sec(col_gap,in_b+bw,hw+sw);
      slab(-eps) sec(col_gap,in_b+bw+rise,hw+sw);
    }
  }
  // pump bay, open at the bottom
  translate([0,0,-col_len-1]) linear_extrude(col_len+1+div_z) sec(in_f,in_b,hw,3);
  // electronics bay, open at the top
  translate([0,0,div_z+div_t]) linear_extrude(slope_z-div_z-div_t+eps) sec(in_f,in_b,hw,3);
  hull() {
    slab(slope_z) sec(in_f,in_b,hw,3);
    slab(1) sec(in_f,in_b+(1-slope_z)*tan(tilt),hw,3);
  }
  // sled grooves, slide in from the top
  tilted() for (s=[-1,1])
    translate([s*hw-groove,sled_y-slide_clr,sled_bot-0.3]) cube([2*groove,sled_t+2*slide_clr,110]);
  // cradle grooves, slide in from the bottom
  for (s=[-1,1]) translate([s*hw-groove,10-slide_clr,-col_len-1])
    cube([2*groove,3+2*slide_clr,col_len+1+div_z-1.5]);
  // dovetail sockets, open at the bottom
  for (s=[-1,1]) translate([s*rail_x,0,-col_len-1])
    linear_extrude(col_len+1+rail_top+0.2) rail2d(slide_clr);
  // tube channel on the outside: water never enters the electronics bay
  translate([-3.6,-1,-col_len-1]) cube([7.2,7.6,col_len+2]);
  // tube and cable entry at the bottom front
  translate([0,20,0]) rotate([90,0,0]) linear_extrude(30) polygon([
    [-13,-col_len-1],[13,-col_len-1],[13,-138],[3.6,-128],[-3.6,-128],[-13,-138]]);
  // cable hole between bays (collar added below)
  translate([18,17,div_z-1]) cylinder(d=11,h=10);
  // soil probe cable
  translate([7,-1,-11]) cube([6,12,12]);
  // skirt screws, M3
  for (s=[-1,1]) translate([s*(hw+sw+1),26,-col_len+6]) rotate([0,-90*s,0]) cylinder(d=3.4,h=8);
}
module collar() translate([18,17,div_z+div_t-eps]) difference() {
  cylinder(d=14,h=4); translate([0,0,-1]) cylinder(d=11,h=6);
}
module column_full() { column(); collar(); }

module sled() tilted() difference() {
  union() {
    for (s=[-1,1]) translate([s>0?18.2:-sled_hw,sled_y,sled_bot]) cube([sled_hw-18.2,sled_t,sled_top-sled_bot]);
    translate([-sled_hw,sled_y,sled_bot]) cube([2*sled_hw,sled_t,4.5]);
    for (h=pcb_holes) at_pcb(h,pcb_t) rotate([-90,0,0]) cylinder(d=4.4,h=4+eps);
  }
  for (h=pcb_holes) at_pcb(h,0) rotate([-90,0,0]) cylinder(d=1.7,h=20);
  for (s=[-1,1]) translate([s*23.8,0,-3]) rotate([-90,0,0]) cylinder(d=2.6,h=20);
}

// ---- hood: roof over the sensors, screwed to the sled ------------------
hood_hw = hw+sw+2; hood_in = hw+3;
win_y = -9;                    // outside of the window face
back_y = in_b+bw+rise+2;       // outside of the hood at rim level
module hood_out() polygon([[8,0],[8,2.4],tl(win_y,-10.5),tl(win_y,5.5),
  [back_y,tl(22,5.5)[1]],[back_y,0]]);
module hood_cav() polygon([[10,-1],[10,0.4],tl(win_y+2,-11.5)+[0,-1],tl(win_y+2,3.5),
  [back_y-2.4,tl(22,3.5)[1]],[back_y-2.4,-1]]);
module along_x(h) translate([-h,0,0]) rotate([90,0,90]) linear_extrude(2*h) children();

module hood() {
  lux = pcb_xz(lux_pos);
  difference() {
    union() {
      difference() { along_x(hood_hw) hood_out(); along_x(hood_in) hood_cav(); }
      // cheeks that hold the sled arms
      intersection() {
        along_x(hood_hw) hood_out();
        for (s=[-1,1]) translate([s>0?19:-hood_in-eps,0,0.2]) cube([hood_in-19+eps,100,40]);
        tilted() translate([-50,3.4,-30]) cube([100,60,40]);
      }
      // drip lip outside the column, not at the front (the hood lifts backwards)
      translate([0,0,-4]) linear_extrude(4+eps) intersection() {
        difference() {
          sec(col_gap,back_y,hood_hw);
          sec(col_gap,back_y-1.6,hood_hw-1.6);
        }
        translate([-50,14]) square([100,60]);
      }
    }
    tilted() {
      for (s=[-1,1]) {
        translate([s>0?18:-sled_hw-0.3,sled_y-0.2,-40]) cube([sled_hw+0.3-18,sled_t+0.4,40+sled_top+0.2]);
        translate([s*23.8,sled_y,-3]) rotate([-90,0,0]) cylinder(d=3.4,h=50);
        translate([s*23.8,sled_y+sled_t+7,-3]) rotate([-90,0,0]) cylinder(d=6.4,h=50);
      }
      // light window: opening plus recess for a 12 x 12 x 1 mm clear sheet
      translate([lux[0]-0.8,win_y,lux[1]]) {
        translate([-5.2,-1,-5.2]) cube([10.4,5,10.4]);
        translate([-6.2,-1,-6.2]) cube([12.4,2.1,12.4]);
      }
      // louvres on both sides, in front of the board: airflow over the SHTC3
      for (y=[-6,-3.2,-0.4]) translate([-50,y,-9]) cube([100,1.6,10]);
    }
  }
}

// ---- pump ------------------------------------------------------------------
crad_l = 74; crad_top = div_z-2;
axis_y = 10.5+pump_d/2;
module at_pump() translate([0,axis_y,crad_top-crad_l/2-pump_l/2]) children();
module cradle() difference() {
  union() {
    translate([-sled_hw,10,crad_top-crad_l]) cube([2*sled_hw,3,crad_l]);
    for (z=[-0.3,0.3]) translate([-pump_d/2-3,10,crad_top-crad_l/2+z*pump_l-5])
      cube([pump_d+6,pump_d*0.42,10]);
  }
  translate([0,axis_y,crad_top-crad_l-1]) cylinder(d=pump_d+0.5,h=crad_l+2);
  // zip tie slots
  for (z=[-0.3,0.3], s=[-1,1]) translate([s*(pump_d/2+4.8)-1,5,crad_top-crad_l/2+z*pump_l-2.5])
    cube([2,20,5]);
  // cable passage below the divider hole
  translate([15,0,crad_top-12]) cube([8,20,13]);
}

// ---- skirt: hides the tube between column and tank, holds the cradle up ----
skirt_len = pot_h-col_len+spigot_h;
module skirt() difference() {
  union() {
    translate([0,0,-col_len-skirt_len]) linear_extrude(skirt_len-0.2) difference() {
      sec(col_gap+0.2,in_b+bw,hw+sw);
      sec(-5,in_b,hw,3);
    }
    for (s=[-1,1]) translate([s*(hw-2-slide_clr)-2,14.5,-col_len-1]) cube([4,24,12.8]);
    // stops under the cradle, tied to the tabs
    for (s=[-1,1]) translate([s*(hw-2-slide_clr)-2,10.2,-col_len+1]) cube([4,5,10.8]);
    // tie the tabs to the side walls
    for (s=[-1,1]) translate([s*(hw-1.3)-3,14.5,-col_len-skirt_len]) cube([6,24,skirt_len-0.2]);
  }
  for (s=[-1,1]) translate([s*(hw+sw+1),26,-col_len+6]) rotate([0,-90*s,0]) cylinder(d=2.6,h=14);
}

if (part=="column") column_full();
if (part=="sled") rotate([-90,0,0]) rotate([tilt,0,0]) sled();
if (part=="hood") rotate([180,0,0]) rotate([tilt,0,0]) hood();
if (part=="cradle") rotate([90,0,0]) cradle();
if (part=="skirt") skirt();
