// standalone direct-drive check model, outer frame (wall 3, floor 3), solenoid at the knob stud (inner x 46, y 26)
wall = 3; floor_t = 3; in_h = 40.5;
dd_up = 2.5; dd_push = 0;
T = in_h + dd_up;
translate([wall + 46, wall + 26, floor_t]) {
  translate([-8, -6.5, T - 30]) cube([16, 13, 30]);
  translate([0, 0, T - 30 - 4 - dd_push]) cylinder(d = 7, h = 4, $fn = 32);
  translate([0, 0, T - 30 - 7.5 - dd_push]) cylinder(d = 3, h = 4.01, $fn = 16);
  translate([0, 0, T - 30 - 4 - dd_push]) cylinder(d = 6, h = 4 + 30 + 21 + dd_push, $fn = 32);
}
