// Morse key prototype box - v3 (draft layout with the real key measurements)
// Units: mm. Open in OpenSCAD, set `part` below (or in the Customizer), render with F6, export STL.
//
// Orientation (top view): X across, Y toward the back. The key's long axis runs front to back and its
// knob end faces the front (-Y), toward you. The speaker sits behind the key, half under its back edge.
//
// Changes from v2:
//   - Real key: 109 x 54 x 18 base, 98 x 43 corner holes, countersunk 4 mm / 7 mm
//   - Key screws (M3 countersunk x 25) thread into M3 nuts in flush hex pockets under a 6 mm lid
//   - Solenoid sits under the spring hole, tilted toward the empty middle of the box, hinged link up to the arm
//     (cradle not designed yet: only a stand-in is shown)
//   - Placeholder key model in the assembly (blue base, dark arm and bracket, ivory knob)
//   - USB cable leaves through the front wall

part = "assembly";   // "assembly", "base", "lid", "clamp", "retainer"
explode = 0;         // lifts parts apart in the assembly view
show_ghosts = true;  // board, speaker, solenoid and link stand-ins
show_key = true;     // placeholder key on the lid

/* [Print] */
wall = 3;
floor_t = 3;
lid_t = 6;              // thicker than v2 so the key nuts sit flush in the underside
tol = 0.4;
box_r = 6;
chamfer = 1.5;
feet_d = 12;
feet_depth = 1.2;
feet_inset = 16;
$fn = 48;

/* [Key: measured 2 Dec] */
key_w = 54;             // across (X)
key_l = 109;            // along (Y)
key_base_h = 18;
key_hole_inset = 5.5;   // 98 x 43 pattern, assumed centred
key_hole_d = 4;
key_csk_d = 7;
spring_u = 35;          // key back edge to the spring / tensioner axis (CHECK: photos look closer to 28-31)
spring_hole_d = 10;     // hole in the base under the arm (PLACEHOLDER)
arm_top = 19.8;         // top of the arm above the base top at the tensioner
arm_t = 8;              // PLACEHOLDER
arm_w = 13;             // PLACEHOLDER
knob_over = 25;         // knob centre beyond the base front edge (from the 155 mm overall length)
knob_flange_d = 42;     // PLACEHOLDER

/* [Screws and nuts] */
nut_af = 5.5;           // M3 nut across flats
nut_t = 2.4;
lid_hole_d = 4;         // clearance for the key screws through the lid

/* [Solenoid] */
sol_l = 30;
sol_in_plane = 16;      // body size in the tilt plane
sol_across = 13;        // body size across the tilt plane (mounting holes go through this)
plunger_l = 58;
stroke = 10;
nub_out_rest = 3;       // short (threaded) end beyond the body with the plunger fully out
p_rest = 8;             // how far into the stroke the plunger sits at rest (mostly extended, as discussed)
tilt = 55;              // degrees from vertical; the plunger tail points toward the front
link_d = 4;

/* [Speaker] */
spk_d = 70;
spk_t = 15;
spk_rim_t = 5;
gasket = 1.5;
spk_clear = 1.2;
spk_wall = 8;           // ring wall beyond the speaker edge
spk_over = 6;           // speaker centre behind the key's back edge
grille_d = 4.5;

/* [Board and USB] */
board_l = 90;           // along Y
board_w = 60;           // along X
board_h = 13;
pad_h = 3;
usb_dx = 8;             // Pico USB centre from the board's left edge (USB faces the front)
usb_z = 18;
plug_len = 22;
cable_d = 4;
hole_w = 16;
hole_h = 11;
clamp_len = 16;
clamp_w = 18;
clamp_screw_x = 6.5;
bar_t = 4;
post_r = 3;
snake_off = 3;
snake_pitch = 10;

// ---------- derived ----------
front_deck = 12;        // inner front wall to the key's front edge (clears the corner screws)
in_h = 39;
spk_ro = spk_d / 2 + spk_wall;
in_w = max(key_w + 2 * 16, 2 * spk_ro + 2);
kx0 = (in_w - key_w) / 2;
ky0 = front_deck;
sx = kx0 + key_w / 2;                 // spring axis, inner frame
sy = ky0 + key_l - spring_u;
spk_cx = in_w / 2;
spk_cy = ky0 + key_l + spk_over;
in_l = spk_cy + spk_ro + 2;
spk_r_in = spk_d / 2 + spk_clear;
ring_h = spk_rim_t + gasket;
r_p = (spk_r_in + spk_ro) / 2;
bd_x = (in_w - board_w) / 2;
bd_y = in_l - 2 - board_l;
usb_x = bd_x + usb_dx;
out_l = in_l + 2 * wall;              // Y
out_w = in_w + 2 * wall;              // X
out_h = floor_t + in_h + lid_t;
nub_out = nub_out_rest + p_rest;
z_T = in_h - 1.5 + nub_out * cos(tilt) - (sol_in_plane / 2) * sin(tilt);   // nub tip height, inner frame
arm_z0 = key_base_h + arm_top - arm_t;                                      // arm underside above key base bottom
arm_under = in_h + lid_t + arm_z0;                                          // same, inner frame
grip_r = cable_d / 2 - 0.25;
snake_y0 = bd_y - plug_len - 6;
clamp_y1 = snake_y0 - snake_pitch - post_r - 3;
clamp_y0 = clamp_y1 - clamp_len;
key_hole_pts = [[key_hole_inset, key_hole_inset], [key_w - key_hole_inset, key_hole_inset],
                [key_hole_inset, key_l - key_hole_inset], [key_w - key_hole_inset, key_l - key_hole_inset]];

assert(out_l <= 218 && out_w <= 218, "Box too big for a 220 mm bed");
assert(clamp_y0 >= 2, "Cable clamp runs out of room before the front wall");
assert(z_T - plunger_l * cos(tilt) - 3 * sin(tilt) >= 1, "Plunger tail would hit the floor: raise in_h or tilt more");
assert(in_h - gasket - spk_t >= pad_h + board_h + 1, "Speaker would hit the board");

echo("Outer size X Y Z =", out_w, out_l, out_h);
echo("Key origin on lid (x, y, z) =", wall + kx0, wall + ky0, out_h);
echo("Spring axis (inner) =", sx, sy, " nub tip z =", z_T, " tail tip z =", z_T - plunger_l * cos(tilt));

// ---------- helpers ----------
module rrect(l, w, r, h) {   // l along X, w along Y
  hull() for (x = [r, l - r], y = [r, w - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}

// ---------- placeholder key (key frame: X across, Y from the front edge, Z from the base bottom) ----------
module key_blue() {
  difference() {
    union() {
      rrect(key_w, key_l, 3, key_base_h);
      translate([key_w / 2, key_l - 9, key_base_h - 0.01]) cylinder(d = 12, h = 6);   // stop pylon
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
  translate([key_w / 2 - arm_w / 2, y_f, arm_z0]) cube([arm_w, y_b - y_f, arm_t]);          // arm
  for (s = [-1, 1])                                                                         // pivot bracket plates
    translate([key_w / 2 + s * (arm_w / 2 + 1.5) - 1.5, key_l - 48 - 9.5, key_base_h - 0.01]) cube([3, 19, 17]);
  translate([key_w / 2 - 22, key_l - 48, 31.5]) rotate([0, 90, 0]) cylinder(d = 4, h = 44);  // pivot pin
  translate([key_w / 2, key_l - 7, key_base_h + 5.99]) cylinder(d = 3, h = arm_z0 + arm_t - key_base_h - 5.9);  // stop screw
  translate([key_w / 2, key_l - 86, arm_z0 - 4]) cylinder(d = 3, h = 4.01);                 // contact screw tip
}

module key_acc() {
  translate([key_w / 2, key_l - spring_u, arm_z0 + arm_t]) cylinder(d = 12, h = 4);   // tensioner washer
  translate([key_w / 2, key_l - 7, arm_z0 + arm_t]) cylinder(d = 10, h = 8);          // stop screw cap
  translate([key_w / 2, key_l - 86, key_base_h - 0.01]) cylinder(d = 7, h = 5);       // contact post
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

module cable_features() {
  // clamp block with a half-round groove and two pilot holes; cable runs along Y toward the front wall
  difference() {
    translate([usb_x - clamp_w / 2, clamp_y0, -0.01]) cube([clamp_w, clamp_len, usb_z + 0.01]);
    translate([usb_x, clamp_y0 - 1, usb_z]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1])
      translate([usb_x + s * clamp_screw_x, clamp_y0 + clamp_len / 2, usb_z - 12]) cylinder(d = 2.6, h = 12.1);
  }
  // two posts that kink the cable into an S before the clamp
  translate([usb_x + snake_off, snake_y0, -0.01]) cylinder(r = post_r, h = usb_z + 3);
  translate([usb_x - snake_off, snake_y0 - snake_pitch, -0.01]) cylinder(r = post_r, h = usb_z + 3);
}

module base_outer() {
  h = floor_t + in_h;
  hull() {
    translate([chamfer, chamfer, 0]) rrect(out_w - 2 * chamfer, out_l - 2 * chamfer, box_r - chamfer, 0.01);
    translate([0, 0, chamfer]) rrect(out_w, out_l, box_r, h - chamfer);
  }
}

module base() {
  difference() {
    union() {
      difference() {
        base_outer();
        translate([wall, wall, floor_t]) rrect(in_w, in_l, box_r - wall, in_h + 1);
      }
      translate([wall, wall, floor_t]) {
        corner_posts();
        board_pads();
        cable_features();
      }
    }
    // cable hole through the front wall
    translate([wall + usb_x - hole_w / 2, -1, floor_t + usb_z - hole_h / 2]) cube([hole_w, wall + 2, hole_h]);
    // recesses for rubber feet
    for (fx = [feet_inset, out_w - feet_inset], fy = [feet_inset, out_l - feet_inset])
      translate([fx, fy, -0.01]) cylinder(d = feet_d, h = feet_depth + 0.01);
  }
}

// ---------- lid (underside at z = 0, top at z = lid_t, speaker ring below) ----------
module grille_hole(dx, dy) {
  keep_y = ky0 + key_l + grille_d / 2 + 0.8;   // holes under the key would be blocked
  if (spk_cy + dy >= keep_y)
    translate([wall + spk_cx + dx, wall + spk_cy + dy, -1]) cylinder(d = grille_d, h = lid_t + 2);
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
  // lid screws, countersunk from the top
  for (cx = [5, in_w - 5], cy = [5, in_l - 5])
    translate([wall + cx, wall + cy, 0]) {
      translate([0, 0, -1]) cylinder(d = 3.4, h = lid_t + 2);
      translate([0, 0, lid_t - 1.7]) cylinder(d1 = 3.4, d2 = 6.6, h = 1.71);
    }
  // key screws: clearance hole plus a flush hex pocket for the M3 nut in the underside
  for (p = key_hole_pts)
    translate([wall + kx0 + p[0], wall + ky0 + p[1], 0]) {
      translate([0, 0, -1]) cylinder(d = lid_hole_d, h = lid_t + 2);
      translate([0, 0, -0.01]) rotate([0, 0, 30]) cylinder(d = (nut_af + 0.3) / cos(30), h = nut_t + 0.4, $fn = 6);
    }
  // hole under the spring axis for the link to the arm
  translate([wall + sx, wall + sy, -1]) cylinder(d = spring_hole_d, h = lid_t + 2);
  // shallow outline of the key footprint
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
      cylinder(d = 2.6, h = 9);
}

module sol_clear() {   // solenoid body and link, inflated, to notch the speaker ring
  g = 2;
  translate([sx, sy, z_T]) {
    rotate([-tilt, 0, 0]) translate([-sol_across / 2 - g, -sol_in_plane / 2 - g, -(nub_out + sol_l) - g])
      cube([sol_across + 2 * g, sol_in_plane + 2 * g, sol_l + 2 * g + 10]);
    cylinder(d = spring_hole_d, h = in_h + 10 - z_T);
  }
}

module lid() {
  difference() {
    union() {
      difference() {
        lid_outer();
        lid_cuts();
      }
      difference() {
        spk_ring();
        translate([wall, wall, -in_h]) sol_clear();   // notch where the solenoid nub pokes up beside the ring
      }
    }
    spk_pilots();
  }
}

// ---------- small parts ----------
module retainer() {   // screws onto the ring and clamps the speaker flange against the foam
  difference() {
    cylinder(r = spk_ro, h = 3);
    translate([0, 0, -1]) cylinder(r = spk_d / 2 - 4, h = 5);
    for (a = [90, 210, 330])
      translate([r_p * cos(a), r_p * sin(a), -1]) cylinder(d = 3.4, h = 5);
  }
}

module clamp_bar() {  // as installed (groove face down), origin at block top centre
  difference() {
    translate([-clamp_w / 2, -clamp_len / 2, 0]) cube([clamp_w, clamp_len, bar_t]);
    translate([0, -clamp_len / 2 - 1, 0]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1]) translate([s * clamp_screw_x, 0, -1]) cylinder(d = 3.4, h = bar_t + 2);
  }
}

// ---------- stand-ins (inner frame) ----------
module sol_local() {   // origin at the nub tip, plunger axis pointing down (-Z)
  translate([0, 0, -plunger_l]) cylinder(d = 6, h = plunger_l);
  translate([-sol_across / 2, -sol_in_plane / 2, -(nub_out + sol_l)]) cube([sol_across, sol_in_plane, sol_l]);
}

module ghosts() {
  color("green", 0.35) {
    translate([bd_x, bd_y, pad_h]) cube([board_w, board_l, board_h]);
    translate([spk_cx, spk_cy, in_h - gasket - spk_t]) cylinder(d = spk_d, h = spk_t);
    translate([sx, sy, z_T]) rotate([-tilt, 0, 0]) sol_local();
    translate([sx, sy, z_T]) sphere(d = 8);                                          // hinge at the nub tip
    translate([sx, sy, z_T]) cylinder(d = link_d, h = arm_under - z_T);              // link up to the arm
  }
}

module assembly() {
  base();
  translate([0, 0, floor_t + in_h + explode]) lid();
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
// assembled-position exports for the web viewer
else if (part == "v_base") base();
else if (part == "v_lid") translate([0, 0, floor_t + in_h]) lid();
else if (part == "v_clamp") translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z]) clamp_bar();
else if (part == "v_retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
else if (part == "v_ghosts") translate([wall, wall, floor_t]) ghosts();
else if (part == "v_key_blue") translate([wall + kx0, wall + ky0, out_h]) key_blue();
else if (part == "v_key_dark") translate([wall + kx0, wall + ky0, out_h]) key_dark();
else if (part == "v_key_acc") translate([wall + kx0, wall + ky0, out_h]) key_acc();
else if (part == "v_key_ivory") translate([wall + kx0, wall + ky0, out_h]) key_ivory();
// separate stand-ins for collision checks
else if (part == "c_sol") translate([wall, wall, floor_t]) translate([sx, sy, z_T]) rotate([-tilt, 0, 0]) sol_local();
else if (part == "c_link") translate([wall, wall, floor_t]) translate([sx, sy, z_T]) cylinder(d = link_d, h = arm_under - z_T);
else if (part == "c_board") translate([wall, wall, floor_t]) translate([bd_x, bd_y, pad_h]) cube([board_w, board_l, board_h]);
else if (part == "c_spk") translate([wall, wall, floor_t]) translate([spk_cx, spk_cy, in_h - gasket - spk_t]) cylinder(d = spk_d, h = spk_t);
