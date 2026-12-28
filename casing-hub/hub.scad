// Printable parts, in assembled position unless `part` is set.
include <params.scad>
part = "none"; // [none, shell, back, clips, coupon]

module box2d(x,y,r) offset(r) square([2*(x-r),2*(y-r)],center=true);
module hole_xy() for (x=[pi_hole,pi_l-pi_hole], y=[pi_hole,pi_w-pi_hole])
  translate([pi_x0+x,pi_y0+y,0]) children();
module bosses() for (s=[-1,1]) translate([s*boss[0],boss[1],0]) children();
module clip_xy() for (sx=[-1,1], sy=[-1,1]) translate([sx*clip_x,sy*clip_y,0]) children();

// 45 degree tongues at the bottom edge hold the plate, screws hold the top
module tongues(c=0) for (s=[-1,1]) translate([s*20-6-c,-in_y,0])
  rotate([90,0,90]) linear_extrude(12+2*c)
    polygon([[1,0.7-c],[-c,0.7-c],[-1.3-c,2-c],[-1.3-c,plate_t+c],[1,plate_t+c]]);

// opening through the bottom wall, x from the left board edge
module port(x0,x1,z0,z1) translate([pi_x0+x0,-in_y-wall-1,pi_top+z0]) cube([x1-x0,wall+2,z1-z0]);

module shell() difference() {
  union() {
    difference() {
      hull() {   // chamfered front edge
        linear_extrude(case_h-1.2) box2d(in_x+wall,in_y+wall,4);
        linear_extrude(case_h) box2d(in_x+wall-1.2,in_y+wall-1.2,3);
      }
      translate([0,0,-1]) linear_extrude(face_z+1) box2d(in_x,in_y,1.6);
    }
    intersection() {
      linear_extrude(face_z+eps) box2d(in_x+1,in_y+1,2);
      union() {
        bosses() translate([0,0,plate_t+0.1]) hull() for (y=[0,2]) translate([0,y,0]) cylinder(d=7,h=face_z-plate_t);
        clip_xy() translate([0,0,lcd_z+0.2]) cylinder(d=5,h=face_z-lcd_z);
        // pads carry the LCD PCB at its corners, so the panel is not loaded
        for (sx=[-1,1], sy=[-1,1]) translate([sx*(lcd_l/2-1),sy*clip_y,lcd_z+lcd_t])
          translate([-1.5,-3,0]) cube([3,6,lcd_panel_t+eps]);
        // ribs locate the long sides
        for (sx=[-1,1], sy=[-1,1]) translate([sx*18-4,sy*(lcd_w/2+lcd_clr+0.8)-0.8,lcd_z])
          cube([8,1.6,face_z-lcd_z+eps]);
      }
    }
  }
  // window, bevelled outwards
  translate([win_off[0],win_off[1],face_z]) hull() {
    translate([0,0,-1]) linear_extrude(1.6) square([win_l,win_w],center=true);
    translate([0,0,face_t+eps]) linear_extrude(eps) square([win_l+2.8,win_w+2.8],center=true);
  }
  bosses() translate([0,0,-1]) cylinder(d=2.6,h=15);
  clip_xy() translate([0,0,lcd_z-1]) cylinder(d=1.7,h=face_z-lcd_z+1);
  tongues(fit_clr);
  port(hdmi_x-8.5,hdmi_x+8.5,-2.8,6.2);
  port(usb_x[0]-7.5,usb_x[1]+7.5,-2.8,6.2);
  translate([-in_x-wall-1,pi_y0+sd_y-9,pi_top-3]) cube([wall+2,18,7]);
  if (fpc_slot) translate([in_x-1,pi_y0+5,pi_top-1]) cube([wall+2,20,5]);
  // vents in the top wall, air enters at the ports
  for (x=[-20:5:20]) translate([x-1,in_y-1,10]) cube([2,wall+2,18]);
}

module back() difference() {
  union() {
    linear_extrude(plate_t) box2d(in_x-fit_clr,in_y-fit_clr,1.4);
    tongues();
    hole_xy() cylinder(d=5.5,h=pi_z);
  }
  hole_xy() translate([0,0,1]) cylinder(d=2.1,h=pi_z);
  bosses() { translate([0,0,-1]) cylinder(d=3.4,h=9);
             translate([0,0,-eps]) cylinder(d1=6.2,d2=3.4,h=1.5); }
  // keyholes for the wall
  for (s=[-1,1]) translate([s*15,0,-1]) {
    translate([0,13.2,0]) cylinder(d=7.5,h=9);
    hull() for (y=[13.2,18.5]) translate([0,y,0]) cylinder(d=3.8,h=9);
  }
  for (x=[-20:5:20]) translate([x-1,-15,-1]) cube([2,17,9]);
}

module clip() difference() {   // one clip, screw at the origin, reaches to -x
  translate([-5.8,-3,0]) cube([8,6,2]);
  translate([0,0,-1]) cylinder(d=2.4,h=4);
}
module clips() for (sx=[-1,1], sy=[-1,1])
  translate([sx*clip_x,sy*clip_y,lcd_z-2]) rotate([0,0,sx>0?0:180]) clip();

if (part=="shell") translate([0,0,case_h]) rotate([180,0,0]) shell();
if (part=="back") back();
if (part=="clips") for (i=[0:3]) translate([0,i*9,0]) clip();
// front 8 mm of the shell: test LCD fit and window before the full print
if (part=="coupon") translate([0,0,case_h]) rotate([180,0,0]) intersection() {
  shell(); translate([-100,-100,lcd_z-1]) cube([200,200,50]);
}
