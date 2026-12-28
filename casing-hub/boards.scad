// Simplified boards for fit checks and previews. Positions marked [?] in params.
include <params.scad>
module pi_board() translate([pi_x0,pi_y0,pi_z]) {
  color("green") difference() {
    cube([pi_l,pi_w,pi_t]);
    for (x=[pi_hole,pi_l-pi_hole], y=[pi_hole,pi_w-pi_hole])
      translate([x,y,-1]) cylinder(d=2.7,h=5);
  }
  color("silver") translate([0,0,pi_t]) {
    translate([hdmi_x-5.6,-1,0]) cube([11.2,7.5,3.3]);
    for (x=usb_x) translate([x-4.5,-1,0]) cube([9,7.4,3.2]);
    translate([-0.5,sd_y-6,0]) cube([12,12,1.5]);
  }
  // 40 pin header with Dupont housings
  color("black") translate([pi_l/2-25.4,pi_w-6,pi_t]) cube([50.8,5,16.5]);
}
module plugs() translate([pi_x0,pi_y0,pi_top+1.6]) color("dimgray") {
  translate([hdmi_x-7.5,-26,-4]) cube([15,25,8]);
  for (x=usb_x) translate([x-6.2,-26,-3.5]) cube([12.4,25,7]);
}
module lcd_board() {
  color("royalblue") translate([-lcd_l/2,-lcd_w/2,lcd_z]) cube([lcd_l,lcd_w,lcd_t]);
  color("black") translate([-23.4,-lcd_w/2,lcd_z+lcd_t]) cube([46.8,lcd_w,lcd_panel_t-0.05]);
  color("ivory") translate([lcd_l/2-8,-10,lcd_z-7]) cube([6,20,7]); // PH2.0 with plug
}
