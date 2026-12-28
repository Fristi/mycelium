use <hub.scad>
use <boards.scad>
include <params.scad>
view = "front"; // [front, back, exploded, section]
check = "";     // set by render.sh: the result must be empty
e = view=="exploded" ? 1 : 0;
module all() {
  color("orange") translate([0,0,-e*25]) back();
  pi_board();
  color("gold") translate([0,0,e*15]) clips();
  translate([0,0,e*30]) lcd_board();
  color("whitesmoke") translate([0,0,e*60]) shell();
}
if (check=="") {
  if (view=="section") difference() { all(); translate([12,-100,-1]) cube(200); }
  else all();
}
if (check=="pi_shell") intersection() { pi_board(); shell(); }
if (check=="pi_shell_slide") intersection() { translate([0,0,-12]) pi_board(); shell(); }
if (check=="pi_back") intersection() { translate([0,0,eps]) pi_board(); back(); }
if (check=="pi_lcd") intersection() { pi_board(); union() { lcd_board(); clips(); } }
if (check=="lcd_shell") intersection() { translate([0,0,-eps]) lcd_board(); shell(); }
if (check=="lcd_shell_slide") intersection() { translate([0,0,-20]) lcd_board(); shell(); }
if (check=="lcd_clips") intersection() { translate([0,0,eps]) lcd_board(); clips(); }
if (check=="clips_shell") intersection() { clips(); shell(); }
if (check=="back_shell") intersection() { back(); shell(); }
if (check=="plugs_shell") intersection() { plugs(); shell(); }
