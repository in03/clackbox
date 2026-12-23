// Morse key prototype box - v4
// Units: mm. Open in OpenSCAD, set `part` below (or in the Customizer), render with F6, export STL.
//
// Orientation (top view): X across, Y toward the back. The key's long axis runs front to back and its
// knob end faces the front (-Y), toward you.
//
// Changes from v3:
//   - Speaker moved to the knob end (half exposed ahead of the key base); magnet depth is modelled
//   - Board sits under the speaker's magnet zone (low stack); nothing shares space with the solenoid
//   - Cable leaves through the BACK wall; the clamp block is built into the back/right wall corner
//   - Solenoid tilts SIDEWAYS (toward -X) at 40 degrees instead of 55, and the slotted cheek cradle is back
//     (cheeks are printed with the base; the body bolts through its own two holes in vertical-ish slots)
//   - The plunger pushes a vertical M3 bolt ("pin") that slides in a printed guide through the lid
//     and the key's spring hole, and touches the arm underside where the spring used to pull

part = "assembly";   // "assembly", "base", "lid", "clamp", "retainer", "guide"
explode = 0;         // lifts parts apart in the assembly view
show_ghosts = true;  // board, speaker, solenoid and pin stand-ins
show_key = true;     // placeholder key on the lid

/* [Print] */
wall = 3;
floor_t = 3;
lid_t = 6;
tol = 0.4;
box_r = 6;
chamfer = 1.5;
feet_d = 12;
feet_depth = 1.2;
feet_inset = 16;
$fn = 48;

/* [Key: measured 2 Dec] */
key_w = 54;
key_l = 109;
key_base_h = 18;
key_hole_inset = 5.5;
key_hole_d = 4;
key_csk_d = 7;
spring_u = 35;          // key back edge to the spring / tensioner axis (CHECK)
spring_hole_d = 9;      // hole in the key base under the arm (guessed, not confirmed)
arm_under_h = 19.8;     // arm underside above the key base top at the tensioner (measured)
arm_t = 8;              // PLACEHOLDER
arm_w = 13;             // PLACEHOLDER
knob_over = 25;
knob_flange_d = 42;     // PLACEHOLDER

/* [Screws and nuts] */
nut_af = 5.5;
nut_t = 2.4;
lid_hole_d = 4;

/* [Solenoid] */
sol_l = 30;
sol_in_plane = 16;      // body size in the tilt plane (X-Z)
sol_across = 13;        // body size across the tilt plane (the mounting holes go through this)
plunger_l = 58;
stroke = 10;
nub_out_rest = 3;       // push (threaded) end beyond the body with the plunger fully out
p_rest = 8;             // how far into the stroke the plunger starts (mostly extended)
tilt = 40;              // degrees from vertical; the tail points toward -X. Use 55 for a lower box, less force
sol_hole1 = 6;          // mounting hole distances from the nub end of the body
sol_hole2 = 22;
sol_screw_d = 3;
adj = 8;                // slot travel along the plunger axis
cheek_t = 5;
cheek_u = 9;            // cheek half-width in the tilt plane
nut_depth = 2.6;
nub_in_lid = 0.3;       // nub tip height above the lid underside

/* [Pin and guide] */
pin_d = 3;              // M3 bolt, head down
pin_head_d = 5.5;
pin_head_h = 2.4;
lid_pin_hole_d = 10.6;
guide_od = 8.0;         // must fit the key's spring hole (9 mm guess)
guide_bore = 3.6;
guide_collar_d = 13.6;
guide_collar_t = 1.5;

/* [Speaker] */
spk_d = 76;
spk_depth = 22;         // total depth including the magnet (estimated)
spk_body_d = 40;        // body diameter below the lip (the magnet, 32 mm, is inside)
spk_rim_t = 2.5;        // lip thickness
spk_lip_w = 3;          // lip width: the retainer bites this much
gasket = 1.5;
spk_clear = 0.8;
spk_wall = 7;
spk_over = 4;           // key base front edge behind the speaker centre
grille_d = 4.5;

/* [Board and USB] */
board_l = 80;           // along Y
board_w = 55;           // along X
board_h = 13;
pad_h = 3;
usb_dx = 14;            // Pico USB centre in from the board's right edge (USB faces the back)
usb_z = 18;
plug_len = 22;
cable_d = 4;
hole_w = 16;
hole_h = 11;
clamp_len = 16;
clamp_w = 18;
clamp_screw_x = 6.5;
bar_t = 4;

// ---------- derived ----------
spk_ro = spk_d / 2 + spk_wall;
in_w = max(key_w + 2 * 16, 2 * spk_ro + 2);
kx0 = (in_w - key_w) / 2;
spk_cx = in_w / 2;
spk_cy = spk_ro + 1;
ky0 = spk_cy + spk_over;
sx = in_w / 2;                          // spring axis, inner frame
sy = ky0 + key_l - spring_u;
in_l = ky0 + key_l + 8;
ct = cos(tilt);
st = sin(tilt);
nub_out = nub_out_rest + p_rest;
in_h_tilt = 1 + plunger_l * ct + 3 * st - nub_in_lid;
in_h_stack = pad_h + board_h + 1 + spk_depth + gasket;
in_h = ceil(max(in_h_tilt, in_h_stack) * 2) / 2;
z_T = in_h + nub_in_lid;                // nub tip height, inner frame
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h + lid_t;
arm_z0 = key_base_h + arm_under_h;
arm_under = in_h + lid_t + arm_z0;
ring_h = spk_rim_t + gasket;
spk_r_in = spk_d / 2 + spk_clear;
r_p = (spk_r_in + spk_ro) / 2;
bd_x = in_w - 2 - board_w;
bd_y = 10;
usb_x = bd_x + board_w - usb_dx;
grip_r = cable_d / 2 - 0.25;
clamp_y1 = in_l - 12;               // keeps the block clear of the back-right lid-screw post
clamp_y0 = clamp_y1 - clamp_len;
cheek_cy = (sol_across + tol) / 2 + cheek_t / 2;
v_lo = -(nub_out + sol_hole2 + adj / 2 + 6);     // cheek rectangle, local axis coordinates
v_hi = -(nub_out + sol_hole1 - adj / 2 - 6);
function gx(u, v) = sx + u * ct + v * st;
function gz(u, v) = z_T - u * st + v * ct;
foot_x0 = gx(-cheek_u, v_lo) - 4;
foot_x1 = gx(cheek_u, v_lo) + 6;
key_hole_pts = [[key_hole_inset, key_hole_inset], [key_w - key_hole_inset, key_hole_inset],
                [key_hole_inset, key_l - key_hole_inset], [key_w - key_hole_inset, key_l - key_hole_inset]];

assert(out_l <= 218 && out_w <= 218, "Box too big for a 220 mm bed");
assert(z_T - plunger_l * ct - 3 * st >= 1 - 0.01, "Plunger tail would hit the floor");
assert(in_h - gasket - spk_depth >= pad_h + board_h + 1, "Speaker magnet would hit the board");
assert(foot_x0 >= 1.5, "Cradle foot runs into the left wall: reduce tilt or widen the box");
assert(clamp_y0 >= bd_y + board_l + plug_len, "Clamp block too close to the board's USB plug");

echo("Outer size X Y Z =", out_w, out_l, out_h);
echo("Inner height =", in_h, " nub tip z =", z_T, " tail tip z =", z_T - plunger_l * ct - 3 * st);
echo("Key origin on lid (x, y, z) =", wall + kx0, wall + ky0, out_h);
echo("Spring axis (inner) =", sx, sy, " pin shaft length (above head) =", arm_under - z_T - pin_head_h);
echo("Cradle foot x =", foot_x0, foot_x1, " tilt =", tilt, " vertical force share =", ct);

// ---------- helpers ----------
module rrect(l, w, r, h) {
  hull() for (x = [r, l - r], y = [r, w - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}

// ---------- placeholder key (key frame: X across, Y from the front edge, Z from the base bottom) ----------
module key_blue() {
  difference() {
    union() {
      rrect(key_w, key_l, 3, key_base_h);
      translate([key_w / 2, key_l - 9, key_base_h - 0.01]) cylinder(d = 12, h = 6);
    }
    for (p = key_hole_pts) translate([p[0], p[1], 0]) {
      translate([0, 0, -1]) cylinder(d = key_hole_d, h = key_base_h + 2);
      translate([0, 0, key_base_h - (key_csk_d - key_hole_d) / 2])
        cylinder(d1 = key_hole_d, d2 = key_csk_d, h = (key_csk_d - key_hole_d) / 2 + 0.01);
    }
    translate([key_w / 2, key_l - spring_u, -1]) cylinder(d = spring_hole_d, h = key_base_h + 2);
  }
}

module key_dark() {
  y_f = -(knob_over + 6);
  y_b = key_l - 3;
  translate([key_w / 2 - arm_w / 2, y_f, arm_z0]) cube([arm_w, y_b - y_f, arm_t]);
  for (s = [-1, 1])
    translate([key_w / 2 + s * (arm_w / 2 + 1.5) - 1.5, key_l - 48 - 9.5, key_base_h - 0.01]) cube([3, 19, arm_under_h + arm_t + 0.01]);
  translate([key_w / 2 - 22, key_l - 48, arm_z0 + arm_t / 2]) rotate([0, 90, 0]) cylinder(d = 4, h = 44);
  translate([key_w / 2, key_l - 7, key_base_h + 5.99]) cylinder(d = 3, h = arm_z0 + arm_t - key_base_h - 5.9);
  translate([key_w / 2, key_l - 86, arm_z0 - 4]) cylinder(d = 3, h = 4.01);
}

module key_acc() {
  translate([key_w / 2, key_l - spring_u, arm_z0 + arm_t]) cylinder(d = 12, h = 4);
  translate([key_w / 2, key_l - 7, arm_z0 + arm_t]) cylinder(d = 10, h = 8);
  translate([key_w / 2, key_l - 86, key_base_h - 0.01]) cylinder(d = 7, h = arm_under_h - 5);
}

module key_ivory() {
  translate([key_w / 2, -knob_over, arm_z0 + arm_t]) {
    cylinder(d = knob_flange_d, h = 2.5);
    cylinder(d = 14, h = 14);
    translate([0, 0, 14]) cylinder(d = 28, h = 8);
  }
}

// ---------- base ----------
module corner_posts() {
  for (cx = [5, in_w - 5], cy = [5, in_l - 5])
    difference() {
      translate([cx, cy, -0.01]) cylinder(d = 9, h = in_h + 0.01);
      translate([cx, cy, in_h - 12]) cylinder(d = 2.6, h = 12.1);
    }
}

module pad_corner() {
  translate([-tol, -tol, -0.01]) cube([8, 8, pad_h + 0.01]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([2, 10, pad_h + 6]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([10, 2, pad_h + 6]);
}

module board_pads() {
  for (ix = [0, 1], iy = [0, 1])
    translate([bd_x + ix * board_w, bd_y + iy * board_l, 0])
      scale([ix == 0 ? 1 : -1, iy == 0 ? 1 : -1, 1]) pad_corner();
}

module clamp_block() {   // built into the back/right wall corner; the cable lies in the groove, the bar clamps it
  difference() {
    translate([usb_x - clamp_w / 2, clamp_y0, -0.01]) cube([in_w - (usb_x - clamp_w / 2) + 0.5, clamp_len, usb_z + 0.01]);
    translate([usb_x, clamp_y0 - 1, usb_z]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1])
      translate([usb_x + s * clamp_screw_x, clamp_y0 + clamp_len / 2, usb_z - 12]) cylinder(d = 2.6, h = 12.1);
  }
}

// solenoid cradle: two cheeks beside the body, slotted along the plunger axis (inner frame)
module cheek2d() {
  intersection() {
    union() {
      translate([sx, z_T]) rotate(-tilt) translate([-cheek_u, v_lo]) square([2 * cheek_u, v_hi - v_lo]);
      hull() {
        translate([sx, z_T]) rotate(-tilt) translate([-cheek_u, v_lo]) square([2 * cheek_u, 8]);
        translate([foot_x0, -0.5]) square([foot_x1 - foot_x0, 0.5]);
      }
    }
    translate([1, -0.5]) square([in_w, in_h - 1.5 + 0.5]);
  }
}

module cheek_solid(side) {
  translate([0, sy + side * cheek_cy, 0]) rotate([90, 0, 0]) linear_extrude(height = cheek_t, center = true) cheek2d();
}

module nut_slot(hz, dir) {
  y_face = dir * (cheek_cy + cheek_t / 2);
  hull() for (dz = [-adj / 2, adj / 2])
    translate([0, y_face - dir * nut_depth, -(nub_out + hz) + dz])
      rotate([-dir * 90, 0, 0]) rotate([0, 0, 30]) cylinder(d = (nut_af + 0.3) / cos(30), h = nut_depth + 0.2, $fn = 6);
}

module cradle() {
  difference() {
    union() { cheek_solid(1); cheek_solid(-1); }
    translate([sx, sy, z_T]) rotate([0, tilt, 0]) {
      for (hz = [sol_hole1, sol_hole2]) hull() for (dz = [-adj / 2, adj / 2])
        translate([0, 0, -(nub_out + hz) + dz]) rotate([90, 0, 0])
          cylinder(d = sol_screw_d + 0.4, h = 2 * cheek_cy + cheek_t + 2, center = true);
      nut_slot(sol_hole1, 1);
      nut_slot(sol_hole2, -1);
    }
  }
}

module base_outer() {
  h = floor_t + in_h;
  hull() {
    translate([chamfer, chamfer, 0]) rrect(out_w - 2 * chamfer, out_l - 2 * chamfer, box_r - chamfer, 0.01);
    translate([0, 0, chamfer]) rrect(out_w, out_l, box_r, h - chamfer);
  }
}

module base_shell() {
  difference() {
    union() {
      difference() {
        base_outer();
        translate([wall, wall, floor_t]) rrect(in_w, in_l, box_r - wall, in_h + 1);
      }
      translate([wall, wall, floor_t]) {
        corner_posts();
        board_pads();
        clamp_block();
      }
    }
    // cable hole through the back wall
    translate([wall + usb_x - hole_w / 2, wall + in_l - 1, floor_t + usb_z - hole_h / 2]) cube([hole_w, wall + 2, hole_h]);
    for (fx = [feet_inset, out_w - feet_inset], fy = [feet_inset, out_l - feet_inset])
      translate([fx, fy, -0.01]) cylinder(d = feet_d, h = feet_depth + 0.01);
  }
}

module base() {
  base_shell();
  translate([wall, wall, floor_t]) cradle();
}

// ---------- lid (underside at z = 0, top at z = lid_t, speaker ring below) ----------
module grille_hole(dx, dy) {
  y_in = spk_cy + dy;
  if (y_in + grille_d / 2 + 0.8 <= ky0)   // only holes ahead of the key base
    translate([wall + spk_cx + dx, wall + y_in, -1]) cylinder(d = grille_d, h = lid_t + 2);
}

module grille() {
  grille_hole(0, 0);
  for (r = [8, 16, 24]) {
    n = round(2 * PI * r / 8.4);
    for (i = [0 : n - 1]) grille_hole(r * cos(i * 360 / n), r * sin(i * 360 / n));
  }
}

module lid_outer() {
  hull() {
    rrect(out_w, out_l, box_r, lid_t - chamfer);
    translate([chamfer, chamfer, lid_t - chamfer]) rrect(out_w - 2 * chamfer, out_l - 2 * chamfer, box_r - chamfer, chamfer);
  }
}

module lid_cuts() {
  for (cx = [5, in_w - 5], cy = [5, in_l - 5])
    translate([wall + cx, wall + cy, 0]) {
      translate([0, 0, -1]) cylinder(d = 3.4, h = lid_t + 2);
      translate([0, 0, lid_t - 1.7]) cylinder(d1 = 3.4, d2 = 6.6, h = 1.71);
    }
  for (p = key_hole_pts)
    translate([wall + kx0 + p[0], wall + ky0 + p[1], 0]) {
      translate([0, 0, -1]) cylinder(d = lid_hole_d, h = lid_t + 2);
      translate([0, 0, -0.01]) rotate([0, 0, 30]) cylinder(d = (nut_af + 0.3) / cos(30), h = nut_t + 0.4, $fn = 6);
    }
  // pin hole through the lid (the nub pokes into it) with a recess for the guide collar
  translate([wall + sx, wall + sy, -1]) cylinder(d = lid_pin_hole_d, h = lid_t + 2);
  translate([wall + sx, wall + sy, lid_t - guide_collar_t]) cylinder(d = guide_collar_d + 0.4, h = guide_collar_t + 1);
  translate([wall + kx0 - 0.4, wall + ky0 - 0.4, lid_t - 0.6])
    difference() {
      cube([key_w + 0.8, key_l + 0.8, 1]);
      translate([0.8, 0.8, -1]) cube([key_w - 0.8, key_l - 0.8, 3]);
    }
  grille();
}

module spk_ring() {
  translate([wall + spk_cx, wall + spk_cy, -ring_h])
    difference() {
      cylinder(r = spk_ro, h = ring_h + 0.01);
      translate([0, 0, -1]) cylinder(r = spk_r_in, h = ring_h + 2);
    }
}

module spk_pilots() {
  for (a = [90, 210, 330])
    translate([wall + spk_cx + r_p * cos(a), wall + spk_cy + r_p * sin(a), -ring_h - 0.1])
      cylinder(d = 2.6, h = 8);
}

module lid() {
  difference() {
    union() {
      difference() { lid_outer(); lid_cuts(); }
      spk_ring();
    }
    spk_pilots();
  }
}

// ---------- small parts ----------
module retainer() {
  difference() {
    cylinder(r = spk_ro, h = 3);
    translate([0, 0, -1]) cylinder(r = spk_d / 2 - spk_lip_w, h = 5);
    for (a = [90, 210, 330])
      translate([r_p * cos(a), r_p * sin(a), -1]) cylinder(d = 3.4, h = 5);
  }
}

module clamp_bar() {
  difference() {
    translate([-clamp_w / 2, -clamp_len / 2, 0]) cube([clamp_w, clamp_len, bar_t]);
    translate([0, -clamp_len / 2 - 1, 0]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1]) translate([s * clamp_screw_x, 0, -1]) cylinder(d = 3.4, h = bar_t + 2);
  }
}

module guide_local() {   // origin on the pin axis at the lid underside; collar seats in the lid-top recess
  translate([0, 0, lid_t - guide_collar_t]) difference() {
    union() {
      cylinder(d = guide_collar_d, h = guide_collar_t);
      cylinder(d = guide_od, h = guide_collar_t + key_base_h - 2);
    }
    translate([0, 0, -1]) cylinder(d = guide_bore, h = guide_collar_t + key_base_h + 2);
  }
}

// ---------- stand-ins (inner frame) ----------
module sol_local() {   // origin at the nub tip, plunger axis pointing down (-Z)
  translate([0, 0, -plunger_l]) cylinder(d = 6, h = plunger_l);
  translate([-sol_in_plane / 2, -sol_across / 2, -(nub_out + sol_l)]) cube([sol_in_plane, sol_across, sol_l]);
}

module sol_placed() { translate([sx, sy, z_T]) rotate([0, tilt, 0]) sol_local(); }

module pin() {
  translate([sx, sy, z_T]) {
    cylinder(d = pin_head_d, h = pin_head_h);
    cylinder(d = pin_d, h = arm_under - z_T);
  }
}

module board_ghost() { translate([bd_x, bd_y, pad_h]) cube([board_w, board_l, board_h]); }

module spk_ghost() {
  z0 = in_h - gasket - spk_rim_t;
  translate([spk_cx, spk_cy, z0]) cylinder(d = spk_d, h = spk_rim_t);
  translate([spk_cx, spk_cy, in_h - gasket - spk_depth]) cylinder(d = spk_body_d, h = spk_depth - spk_rim_t + 0.01);
}

module ghosts() {
  color("green", 0.35) { board_ghost(); spk_ghost(); sol_placed(); pin(); }
}

module assembly() {
  base();
  translate([0, 0, floor_t + in_h + explode]) lid();
  translate([wall + sx, wall + sy, floor_t + in_h + explode]) guide_local();
  translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z + explode / 2]) clamp_bar();
  translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3 - explode / 2]) retainer();
  if (show_ghosts) translate([wall, wall, floor_t]) ghosts();
  if (show_key) translate([wall + kx0, wall + ky0, out_h + explode * 1.6]) { key_blue(); key_dark(); key_acc(); key_ivory(); }
}

// ---------- output ----------
if (part == "assembly") assembly();
else if (part == "base") base();
else if (part == "lid") translate([0, out_l, lid_t]) rotate([180, 0, 0]) lid();   // printed top-face down
else if (part == "clamp") translate([0, 0, bar_t]) rotate([180, 0, 0]) clamp_bar();
else if (part == "retainer") retainer();
else if (part == "guide") translate([0, 0, -(lid_t - guide_collar_t)]) guide_local();
// assembled-position exports for the web viewer
else if (part == "v_base") base_shell();
else if (part == "v_cradle") translate([wall, wall, floor_t]) cradle();
else if (part == "v_lid") translate([0, 0, floor_t + in_h]) lid();
else if (part == "v_guide") translate([wall + sx, wall + sy, floor_t + in_h]) guide_local();
else if (part == "v_clamp") translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z]) clamp_bar();
else if (part == "v_retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
else if (part == "v_ghosts") translate([wall, wall, floor_t]) ghosts();
else if (part == "v_key_blue") translate([wall + kx0, wall + ky0, out_h]) key_blue();
else if (part == "v_key_dark") translate([wall + kx0, wall + ky0, out_h]) key_dark();
else if (part == "v_key_acc") translate([wall + kx0, wall + ky0, out_h]) key_acc();
else if (part == "v_key_ivory") translate([wall + kx0, wall + ky0, out_h]) key_ivory();
// separate stand-ins for collision checks (outer frame)
else if (part == "c_sol") translate([wall, wall, floor_t]) sol_placed();
else if (part == "c_pin") translate([wall, wall, floor_t]) pin();
else if (part == "c_board") translate([wall, wall, floor_t]) board_ghost();
else if (part == "c_spk") translate([wall, wall, floor_t]) spk_ghost();
// interior view without lid and key
else if (part == "inner") { base(); translate([wall, wall, floor_t]) ghosts(); }
