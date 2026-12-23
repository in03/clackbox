// Morse key prototype box - v9
// Units: mm. Open in OpenSCAD, set `part` below (or in the Customizer), render with F6, export STL.
//
// Orientation (top view): X across, Y toward the back. The key's long axis runs front to back and its
// knob end faces the front (-Y), toward you.
//
// Changes from v8:
//   - Measured: solenoid holes are 3 mm and 2 mm deep; board is 16 mm at the centre and up to 22 mm at the edges.
//     The taller board makes the box 3 mm taller (see the notes in MORSE_MEASUREMENTS.md for ways to win that back).
//   - Nut traps everywhere a screw used to cut its own thread in plastic: the four lid-screw posts, the two cable
//     clamp screws, and the three speaker retainer screws. Hex pockets hold M3 nuts; the key screws already did.
//     Posts are wider, the clamp block and bar are wider, and the retainer has three ears to make room.
//   - Rev 2: board pads removed (pad_h = 0), the board's foam base sits on the floor: box back to 49.5 mm.
//   - Hardware: lid M3 x 10 countersunk (x4), clamp M3 x 10 pan head (x2), retainer M3 x 10 pan head (x3),
//     key M3 or M4 as before, and M3 nuts for all of them.

part = "assembly";   // "assembly", "base", "lid", "clamp", "retainer"
explode = 0;         // lifts parts apart in the assembly view
show_ghosts = true;  // board, speaker, solenoid and linkage stand-ins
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
nut_pocket_d = (nut_af + 0.3) / cos(30);   // hex pocket, across corners
nut_pocket_h = nut_t + 0.4;
post_d = 10.6;          // lid-screw posts (wide enough for the nut trap)
ear_d = 9;              // ears around the speaker retainer screws
r_s = 43.7;             // retainer screw circle radius: ears just clear the speaker bore
lid_hole_d = 4;

/* [Solenoid] */
sol_l = 30;
sol_in_plane = 16;      // body size in the tilt plane (X-Z)
sol_across = 13;        // body size across the tilt plane (the mounting holes go through this)
plunger_l = 58;
stroke = 10;
nub_out_rest = 3;       // push (threaded) end beyond the body with the plunger fully out
p_rest = 8;             // how far into the stroke the plunger starts (mostly extended)
tilt = 0;               // vertical (direct drive). The linkage below assumes 0
sol_hole1 = 6;          // mounting hole distances from the nub end of the body
sol_hole2 = 22;
sol_screw_d = 3;
body_above_lid = 4;     // how far the solenoid body top stands above the lid top (the key recess allows about 5)
sol_hole_d = 3.0;       // diameter of the solenoid mounting holes (measured)
sol_hole_depth = 2;     // depth of the holes on each face (measured: stops short of the coil)
cheek_t = 5;
cheek_u = 10;           // cheek half-width
nut_depth = 2.6;
pin_d = 1.8;            // pivot pin: smaller than the hole, so the body floats about +-(hole - pin)/2 sideways
pin_len = 1.2;          // how far the pin stands off the cheek face
pin_tip = 0.5;          // lead-in cone on the pin
lid_hole_l = 20;        // lid cutout length along Y, the side the solenoid wires leave on
key_cavity_w = 20;      // recess in the key base underside around the spring hole (ASSUMED, please measure)
key_cavity_l = 18;
key_cavity_h = 6;
cavity_margin = 1;      // keep the body top this far below the top of the recess
tab_w = 8;              // flexing tab that carries each pin: width
tab_t = 1.0;            // thickness (this sets the spring force)
tab_down = 18;          // length below the pivot height (the root)
tab_up = 6;             // length above it
tab_slot = 1.2;         // gap around the tab

/* [Linkage] */
coupling_d = 6.4;       // female-female M3 standoff, across corners
link_l = 15;            // standoff length (M3 on both ends assumed)
stud_l = 5;             // plunger stud length (ASSUMED M3 x 5, please check)
engage = 5;             // thread engagement at each end
screw_d = 3;            // tensioner screw (thread and length still to be checked)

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
board_h = 16;           // height at the CENTRE of the board, its lowest point (measured)
board_h_max = 22;       // highest points around the edges, e.g. the solenoid driver terminals (measured)
pad_h = 0;              // the board's own foam base sits straight on the floor (was 3)
usb_z = 18;
plug_len = 22;
cable_d = 4;
hole_w = 16;
hole_h = 11;
clamp_len = 16;
clamp_w = 22;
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
in_h_stack = pad_h + board_h + 1 + spk_depth + gasket;
in_h = ceil(in_h_stack * 2) / 2;
body_top_nom = in_h + lid_t + body_above_lid;       // body top, inner frame
z_T = body_top_nom + nub_out;                       // plunger stud tip height
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h + lid_t;
arm_z0 = key_base_h + arm_under_h;
arm_under = in_h + lid_t + arm_z0;
ring_h = spk_rim_t + gasket;
spk_r_in = spk_d / 2 + spk_clear;
r_p = (spk_r_in + spk_ro) / 2;
bd_x = (in_w - board_w) / 2;           // centred: equal free wall left and right
bd_y = 8;                              // puts the board centre about under the speaker magnet; 8 mm of wall for the JST plug
usb_x = in_w - 14;                      // cable hole and clamp (the cable runs diagonally from the Pico)
grip_r = cable_d / 2 - 0.25;
clamp_y1 = in_l - 12;               // keeps the block clear of the back-right lid-screw post
clamp_y0 = clamp_y1 - clamp_len;
cheek_cy = (sol_across + tol) / 2 + cheek_t / 2;
v_lo = -(nub_out + sol_hole2 + 9);     // cheek rectangle around the pivot height (the lower hole)
v_hi = -(nub_out + sol_hole2 - 9);
function gx(u, v) = sx + u * ct + v * st;
function gz(u, v) = z_T - u * st + v * ct;
foot_x0 = gx(-cheek_u, v_lo) - 4;
foot_x1 = gx(cheek_u, v_lo) + 6;
key_hole_pts = [[key_hole_inset, key_hole_inset], [key_w - key_hole_inset, key_hole_inset],
                [key_hole_inset, key_l - key_hole_inset], [key_w - key_hole_inset, key_l - key_hole_inset]];

assert(out_l <= 218 && out_w <= 218, "Box too big for a 220 mm bed");
assert(z_T - plunger_l >= 1 - 0.01, "Plunger tail would hit the floor");
assert(z_T + v_hi <= in_h, "Cheeks run into the lid");
assert(body_above_lid <= key_cavity_h - cavity_margin + 0.01, "Body top would hit the roof of the key recess");
assert(in_h - gasket - spk_depth >= pad_h + board_h + 1, "Speaker magnet would hit the board");
assert(sy + (foot_x0 - sx) >= bd_y + board_l + 2, "Cradle foot runs into the board");
assert(sy + (foot_x1 - sx) <= in_l - 1.5, "Cradle foot runs into the back wall");
assert(clamp_y0 >= bd_y + board_l + plug_len, "Clamp block too close to the board's USB plug");

echo("Outer size X Y Z =", out_w, out_l, out_h);
echo("Inner height =", in_h, " stud tip z =", z_T, " tail tip z (nominal) =", z_T - plunger_l, " body top z =", body_top_nom, " lid underside z =", in_h);
echo("Key origin on lid (x, y, z) =", wall + kx0, wall + ky0, out_h);
echo("Spring axis (inner) =", sx, sy, " arm underside z =", arm_under, " tensioner screw must protrude below the arm by =", arm_under - (z_T - engage + link_l - engage), " (standoff", link_l, ")");
echo("Board free wall: left/right =", bd_x, " front =", bd_y, " back to cradle =", sy + (foot_x0 - sx) - (bd_y + board_l));
echo("Cradle foot x =", foot_x0, foot_x1);
echo("Body above lid top =", body_above_lid, " pivot pin height =", body_top_nom - sol_hole2, " tail tip z =", z_T - plunger_l, " pin float +-", (sol_hole_d - pin_d) / 2);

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
    // recess in the underside for the solenoid body (ASSUMED size)
    translate([key_w / 2 - key_cavity_w / 2, key_l - spring_u - key_cavity_l / 2, -1]) cube([key_cavity_w, key_cavity_l, key_cavity_h + 1]);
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
module nut_pocket(h = nut_pocket_h, rot = 0) { rotate([0, 0, rot]) cylinder(d = nut_pocket_d, h = h, $fn = 6); }

module corner_posts() {
  for (cx = [5, in_w - 5], cy = [5, in_l - 5])
    difference() {
      translate([cx, cy, -0.01]) cylinder(d = post_d, h = in_h + 0.01);
      translate([cx, cy, in_h - nut_pocket_h]) nut_pocket(nut_pocket_h + 0.1);   // M3 nut dropped in from above, the lid closes it in
      translate([cx, cy, in_h - 14]) cylinder(d = 3.4, h = 14.1);                // clearance for the screw tip below the nut
    }
}

module pad_corner() {
  translate([-tol, -tol, -0.01]) cube([8, 8, pad_h + 0.01]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([2, 10, 9]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([10, 2, 9]);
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
    for (s = [-1, 1]) {
      translate([usb_x + s * clamp_screw_x, clamp_y0 + clamp_len / 2, usb_z - nut_pocket_h]) nut_pocket(nut_pocket_h + 0.1, 30);
      translate([usb_x + s * clamp_screw_x, clamp_y0 + clamp_len / 2, usb_z - 12]) cylinder(d = 3.4, h = 12.1);
    }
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
    translate([1, -0.5]) square([in_w, in_h - 0.8 + 0.5]);
  }
}

module cheek_solid(side) {
  translate([0, sy + side * cheek_cy, 0]) rotate([90, 0, 0]) linear_extrude(height = cheek_t, center = true) cheek2d();
}

module sol_rot() { translate([sx, sy, 0]) rotate([0, 0, 90]) translate([-sx, -sy, 0]) children(); }   // solenoid holes along X
module mirror_y() { translate([0, sy, 0]) mirror([0, 1, 0]) translate([0, -sy, 0]) children(); }

module tab_cuts() {   // free a flexing tab in the -Y cheek (cradle frame, before the 90 degree turn)
  zp = z_T - nub_out - sol_hole2;
  translate([sx, sy - cheek_cy, 0]) {
    for (sg = [-1, 1])
      translate([sg * (tab_w / 2 + tab_slot / 2) - tab_slot / 2, -cheek_t / 2 - 1, zp - tab_down])
        cube([tab_slot, cheek_t + 2, tab_down + tab_up + tab_slot]);
    translate([-(tab_w / 2 + tab_slot), -cheek_t / 2 - 1, zp + tab_up]) cube([tab_w + 2 * tab_slot, cheek_t + 2, tab_slot]);
    translate([-(tab_w / 2 + tab_slot), -cheek_t / 2 - 1, zp - tab_down])
      cube([tab_w + 2 * tab_slot, 1 + cheek_t - tab_t, tab_down + tab_up + tab_slot]);   // thins the tab from outside
  }
}

module tab_pin() {
  zp = z_T - nub_out - sol_hole2;
  yi = sy - cheek_cy + cheek_t / 2;   // inner face of the -Y cheek
  translate([sx, yi - tab_t, zp]) rotate([-90, 0, 0]) {
    cylinder(d = pin_d, h = tab_t + pin_len - pin_tip);
    translate([0, 0, tab_t + pin_len - pin_tip]) cylinder(d1 = pin_d, d2 = pin_d - 0.8, h = pin_tip);
  }
}

module cradle_local() {
  difference() {
    union() { cheek_solid(1); cheek_solid(-1); }
    tab_cuts();
    mirror_y() tab_cuts();
  }
  tab_pin();
  mirror_y() tab_pin();
}

module cradle() { sol_rot() cradle_local(); }

module cradle_plate() {   // base plate for the standalone test print
  sol_rot() translate([foot_x0 - 4, sy - cheek_cy - cheek_t / 2 - 4, -2])
    cube([foot_x1 - foot_x0 + 8, 2 * (cheek_cy + cheek_t / 2) + 8, 2]);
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
  // full hole: the solenoid body rises through the lid into the recess under the key base
  translate([wall + sx - (sol_across + 2.5) / 2, wall + sy - lid_hole_l / 2, -1]) cube([sol_across + 2.5, lid_hole_l, lid_t + 2]);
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
      union() {
        cylinder(r = spk_ro, h = ring_h + 0.01);
        for (a = [90, 210, 330]) translate([r_s * cos(a), r_s * sin(a), 0]) cylinder(d = ear_d, h = ring_h + 0.01);
      }
      translate([0, 0, -1]) cylinder(r = spk_r_in, h = ring_h + 2);
    }
}

module spk_pilots() {
  for (a = [90, 210, 330])
    translate([wall + spk_cx + r_s * cos(a), wall + spk_cy + r_s * sin(a), -ring_h - 0.1]) {
      nut_pocket(nut_pocket_h + 0.1, a + 90);                // flats face the ring walls, nut opens downward
      cylinder(d = 3.4, h = ring_h + 3.6);                   // screw tip clearance, stops inside the lid
    }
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
    union() {
      cylinder(r = spk_ro, h = 3);
      for (a = [90, 210, 330]) translate([r_s * cos(a), r_s * sin(a), 0]) cylinder(d = ear_d, h = 3);
    }
    translate([0, 0, -1]) cylinder(r = spk_d / 2 - spk_lip_w, h = 5);
    for (a = [90, 210, 330])
      translate([r_s * cos(a), r_s * sin(a), -1]) cylinder(d = 3.4, h = 5);
  }
}

module clamp_bar() {
  difference() {
    translate([-clamp_w / 2, -clamp_len / 2, 0]) cube([clamp_w, clamp_len, bar_t]);
    translate([0, -clamp_len / 2 - 1, 0]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1]) translate([s * clamp_screw_x, 0, -1]) cylinder(d = 3.4, h = bar_t + 2);
  }
}

// ---------- stand-ins (inner frame) ----------
module sol_local() {   // origin at the nub tip, plunger axis pointing down (-Z); body and plunger shaft
  translate([0, 0, -plunger_l]) cylinder(d = 6, h = plunger_l - stud_l);
  difference() {
    translate([-sol_in_plane / 2, -sol_across / 2, -(nub_out + sol_l)]) cube([sol_in_plane, sol_across, sol_l]);
    for (sg = [-1, 1])   // mounting hole on each face (the second one is drilled by you)
      translate([0, sg * sol_across / 2, -(nub_out + sol_hole2)]) rotate([90, 0, 0]) cylinder(d = sol_hole_d, h = 2 * sol_hole_depth, center = true);
  }
}

module sol_placed() { sol_rot() translate([sx, sy, z_T]) rotate([0, tilt, 0]) sol_local(); }
module stud_placed() { translate([sx, sy, z_T - stud_l]) cylinder(d = screw_d, h = stud_l); }

module standoff_m() {   // female-female M3 standoff, hollow so the stud and screw ends show inside
  translate([sx, sy, z_T - engage]) difference() {
    cylinder(d = coupling_d, h = link_l);
    translate([0, 0, -1]) cylinder(d = screw_d, h = link_l + 2);
  }
}
module screw_m() {   // tensioner screw, wound down from the arm into the standoff
  translate([sx, sy, z_T - engage + link_l - engage]) cylinder(d = screw_d, h = arm_under - (z_T - engage + link_l - engage));
}
module link() { standoff_m(); screw_m(); }

module board_ghost() {
  translate([bd_x, bd_y, pad_h]) {
    cube([board_w, board_l, board_h]);   // the low part, at the centre of the board
    difference() {                       // tall parts elsewhere, kept clear of the speaker body
      cube([board_w, board_l, board_h_max]);
      translate([spk_cx - bd_x, spk_cy - bd_y, -1]) cylinder(d = spk_body_d + 6, h = board_h_max + 2);
    }
  }
}

module spk_ghost() {
  z0 = in_h - gasket - spk_rim_t;
  translate([spk_cx, spk_cy, z0]) cylinder(d = spk_d, h = spk_rim_t);
  translate([spk_cx, spk_cy, in_h - gasket - spk_depth]) cylinder(d = spk_body_d, h = spk_depth - spk_rim_t + 0.01);
}

module ghosts() {
  color("green", 0.35) { board_ghost(); spk_ghost(); sol_placed(); }
  color("red") stud_placed();
  color("orange", 0.6) standoff_m();
  color("magenta") screw_m();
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
else if (part == "cradle_solo") translate([-sx, -sy, 2]) { cradle(); cradle_plate(); }   // standalone test print
// assembled-position exports for the web viewer
else if (part == "v_base") base_shell();
else if (part == "v_cradle") translate([wall, wall, floor_t]) cradle();
else if (part == "v_lid") translate([0, 0, floor_t + in_h]) lid();
else if (part == "v_clamp") translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z]) clamp_bar();
else if (part == "v_retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
else if (part == "v_ghosts") translate([wall, wall, floor_t]) { board_ghost(); spk_ghost(); }
else if (part == "v_sol") translate([wall, wall, floor_t]) sol_placed();
else if (part == "v_stud") translate([wall, wall, floor_t]) stud_placed();
else if (part == "v_standoff") translate([wall, wall, floor_t]) standoff_m();
else if (part == "v_screw") translate([wall, wall, floor_t]) screw_m();
else if (part == "v_key_blue") translate([wall + kx0, wall + ky0, out_h]) key_blue();
else if (part == "v_key_dark") translate([wall + kx0, wall + ky0, out_h]) key_dark();
else if (part == "v_key_acc") translate([wall + kx0, wall + ky0, out_h]) key_acc();
else if (part == "v_key_ivory") translate([wall + kx0, wall + ky0, out_h]) key_ivory();
// separate stand-ins for collision checks (outer frame)
else if (part == "c_sol") translate([wall, wall, floor_t]) sol_placed();
else if (part == "c_link") translate([wall, wall, floor_t]) link();
else if (part == "c_stud") translate([wall, wall, floor_t]) stud_placed();
else if (part == "c_standoff") translate([wall, wall, floor_t]) standoff_m();
else if (part == "c_screw") translate([wall, wall, floor_t]) screw_m();
else if (part == "c_board") translate([wall, wall, floor_t]) board_ghost();
else if (part == "c_spk") translate([wall, wall, floor_t]) spk_ghost();
// interior view without lid and key
else if (part == "inner") { base(); translate([wall, wall, floor_t]) ghosts(); }
// interior and section views for checking
else if (part == "inner") { base(); translate([wall, wall, floor_t]) ghosts(); }
else if (part == "section") difference() { assembly(); translate([-1, wall + sy, -1]) cube([300, 300, 300]); }
