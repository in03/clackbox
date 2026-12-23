// Morse key prototype box - v2
// Units: mm. Open in OpenSCAD, set `part` below (or in the Customizer), render with F6, export STL.
// Key dimensions are still PLACEHOLDERS until the key arrives.
//
// What changed from v1:
//   - Low profile: 45 mm tall instead of 67, and a plain rounded rectangle about the size of the key plus a speaker strip
//   - Speaker centre sits just behind the key's back edge, so about half the grille is exposed behind the key
//   - Solenoid body sits higher: it is set from `tail_h` (height of the key tail above the lid) instead of hanging deep in the box
//   - Ergonomics: rounded corners, chamfered top edge, chamfered bottom edge (also avoids elephant foot), rubber-foot recesses
//
// Layout (top view, X right, Y back):
//   - solenoid cradle at the left, in a window in the lid (key tail overhangs the key base there)
//   - key base at the front, speaker grille behind it (half hidden under the key)
//   - Pico board at the back right, under the speaker
//   - USB cable leaves through the left wall: plug -> S-bend posts -> screw-down clamp -> wall hole

part = "assembly";   // "assembly", "base", "lid", "cradle", "clamp", "retainer"
explode = 0;         // lifts parts apart in the assembly view
show_ghosts = true;  // faint stand-ins for board, speaker and solenoid in the assembly view

/* [Print] */
wall = 3;
floor_t = 3;
lid_t = 4;
tol = 0.4;
box_r = 6;              // outer corner radius
chamfer = 1.5;          // top edge of lid and bottom edge of base
feet_d = 12;            // recesses for self-adhesive rubber feet
feet_depth = 1.2;
feet_inset = 16;        // foot centre from each outer edge
rest_len = 0;           // extra flat deck in front of the key, for a palm rest (0 = none)
$fn = 48;

/* [Key: PLACEHOLDERS, measure when it arrives] */
key_l = 120;            // base length along X
key_w = 70;             // base width along Y
key_holes = [[10, 10], [110, 10], [10, 60], [110, 60]];  // mounting holes from the base's front-left corner
key_screw_d = 4;        // mounting screw diameter
key_slot_len = 14;      // slot length along X (gives you adjustment)
sol_gap = 14;           // key base left edge to solenoid centre (how far the tail overhangs)
key_y0 = 10 + rest_len; // key base front edge, from the inner front wall (clears the corner screws)
sol_zone = 30;          // lid strip left of the key base for the solenoid window
tail_h = 28;            // height of the key tail underside above the lid top (PLACEHOLDER)

/* [Solenoid] */
sol_l = 30;             // body length (plunger axis)
sol_w = 13;             // body width (the mounting holes go through this)
sol_h = 16;             // body height
sol_total = 55;         // body top to plunger tip at rest, plunger hanging down
sol_hole1 = 6;          // hole distances from the nub end
sol_hole2 = 22;
sol_screw_d = 3;        // use 2.5 if M3 won't pass the 3 mm holes
nut_af = 5.5;           // nut across flats (M3 = 5.5)
nut_t = 2.4;
nub_h = 3;              // nub above the body top
nub_gap = 1;            // gap between nub tip and the key tail at rest
adj = 8;                // total height adjustment in the slots
cheek_t = 5;
plate_l = 28;
plate_w = 26;
plate_t = 3;
rim_t = 2;
pocket_h = 4;

/* [Speaker] */
spk_d = 70;
spk_t = 15;
spk_rim_t = 5;          // thickness of the speaker's flange (measure)
gasket = 1.5;           // foam ring between speaker and lid
spk_clear = 1.2;
spk_ro = 43;
spk_over = 4;           // speaker centre behind the key's back edge (0 = exactly half the grille is exposed)
grille_d = 4.5;

/* [Board and USB] */
board_l = 90;
board_w = 60;
board_h = 13;           // tallest thing on the board (breadboard, Pico on headers)
pad_h = 3;
usb_dy = 18;            // Pico USB centre from the board's front edge (board turned so USB faces the left wall)
usb_z = 18;             // USB socket centre height above the floor (measure)
plug_len = 22;          // micro plug overmold length
cable_d = 4;
hole_w = 16;
hole_h = 11;
clamp_len = 16;
clamp_w = 18;
clamp_screw_y = 6.5;
bar_t = 4;
post_r = 3;
snake_off = 3;
snake_pitch = 10;

// ---------- derived ----------
in_h = 38;
in_l = sol_zone + key_l + 10;   // right margin clears the corner screws
spk_cy = key_y0 + key_w + spk_over;
in_w = spk_cy + spk_ro + 2;
key_x0 = sol_zone + 2;
sx = key_x0 - sol_gap;
sy = key_y0 + key_w / 2;
spk_cx = key_x0 + key_l / 2;
spk_r_in = spk_d / 2 + spk_clear;
ring_h = spk_rim_t + gasket;
r_p = (spk_r_in + spk_ro) / 2;
bd_x = in_l - board_l - 5;
bd_y = in_w - board_w - 10;
usb_x = bd_x;
usb_y = bd_y + usb_dy;
body_above_lid = tail_h - nub_h - nub_gap;
body_top_z = in_h + lid_t + body_above_lid;
hz1 = body_top_z - sol_hole1;
hz2 = body_top_z - sol_hole2;
cheek_top = body_top_z + 2;
cheek_l = sol_h + 8;
cheek_out = (sol_w + tol) / 2 + cheek_t;
nut_depth = nut_t + 0.4;
grip_r = cable_d / 2 - 0.25;
snake_x0 = usb_x - plug_len - 6;
clamp_x1 = snake_x0 - snake_pitch - post_r - 3;
clamp_x0 = clamp_x1 - clamp_len;
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h + lid_t;

assert(out_l <= 218 && out_w <= 218, "Box too big for a 220 mm bed: shrink key_l / key_w or print elsewhere");
assert(sx - plate_l / 2 - 0.2 - rim_t >= 0, "Solenoid pocket pokes through the left wall: raise sol_gap or sol_zone");
assert(clamp_x0 >= 2, "Cable clamp runs out of room before the left wall");
assert(body_top_z - sol_total - adj / 2 >= plate_t + 2, "Plunger tip would hit the cradle plate: raise tail_h or in_h, or cut adj");
assert(in_h - gasket - spk_t >= pad_h + board_h + 1, "Speaker would hit the board: raise in_h or lower board_h");
assert(clamp_w / 2 + usb_y - clamp_w / 2 >= 0, "usb_y out of range");

echo("Outer size X Y Z =", out_l, out_w, out_h);
echo("Key origin on lid (x, y, z) =", wall + key_x0, wall + key_y0, out_h);
echo("Solenoid: body top above lid =", body_above_lid, " plunger tip above floor =", body_top_z - sol_total);

// ---------- helpers ----------
module rrect(l, w, r, h) {
  hull() for (x = [r, l - r], y = [r, w - r]) translate([x, y, 0]) cylinder(r = r, h = h);
}

module vslot(zc, len, d, h) {
  hull() for (dz = [-len / 2, len / 2])
    translate([0, 0, zc + dz]) rotate([90, 0, 0]) cylinder(d = d, h = h, center = true);
}

module nut_pocket(zc, len, y_face, dir) {
  hull() for (dz = [-len / 2, len / 2])
    translate([0, y_face - dir * nut_depth, zc + dz])
      rotate([-dir * 90, 0, 0]) rotate([0, 0, 30])
        cylinder(d = (nut_af + 0.3) / cos(30), h = nut_depth + 0.2, $fn = 6);
}

// ---------- solenoid cradle (origin: solenoid centre, z = 0 on the floor) ----------
module cheek(side) {
  y_face = side * cheek_t / 2;
  nz = (side > 0) ? hz1 : hz2;
  difference() {
    translate([-cheek_l / 2, -cheek_t / 2, 0]) cube([cheek_l, cheek_t, cheek_top]);
    vslot(hz1, adj, sol_screw_d + 0.4, cheek_t + 2);
    vslot(hz2, adj, sol_screw_d + 0.4, cheek_t + 2);
    nut_pocket(nz, adj, y_face, side);
  }
}

module cradle() {
  cy = (sol_w + tol) / 2 + cheek_t / 2;
  translate([-plate_l / 2, -plate_w / 2, 0]) cube([plate_l, plate_w, plate_t]);
  for (s = [-1, 1]) translate([0, s * cy, 0]) cheek(s);
}

// ---------- base ----------
module corner_posts() {
  for (cx = [5, in_l - 5], cy = [5, in_w - 5])
    difference() {
      translate([cx, cy, -0.01]) cylinder(d = 9, h = in_h + 0.01);
      translate([cx, cy, in_h - 12]) cylinder(d = 2.6, h = 12.1);
    }
}

module sol_pocket() {
  translate([sx, sy, 0])
    difference() {
      translate([-(plate_l / 2 + 0.2 + rim_t), -(plate_w / 2 + 0.2 + rim_t), -0.01])
        cube([plate_l + 0.4 + 2 * rim_t, plate_w + 0.4 + 2 * rim_t, pocket_h]);
      translate([-(plate_l / 2 + 0.2), -(plate_w / 2 + 0.2), 0])
        cube([plate_l + 0.4, plate_w + 0.4, pocket_h + 1]);
    }
}

module pad_corner() {
  translate([-tol, -tol, -0.01]) cube([8, 8, pad_h + 0.01]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([2, 10, pad_h + 6]);
  translate([-tol - 2, -tol - 2, -0.01]) cube([10, 2, pad_h + 6]);
}

module board_pads() {
  for (ix = [0, 1], iy = [0, 1])
    translate([bd_x + ix * board_l, bd_y + iy * board_w, 0])
      scale([ix == 0 ? 1 : -1, iy == 0 ? 1 : -1, 1]) pad_corner();
}

module cable_features() {
  // clamp block with a half-round groove and two pilot holes
  difference() {
    translate([clamp_x0, usb_y - clamp_w / 2, -0.01]) cube([clamp_len, clamp_w, usb_z + 0.01]);
    translate([clamp_x0 - 1, usb_y, usb_z]) rotate([0, 90, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1])
      translate([clamp_x0 + clamp_len / 2, usb_y + s * clamp_screw_y, usb_z - 12]) cylinder(d = 2.6, h = 12.1);
  }
  // two posts that kink the cable into an S before the clamp
  translate([snake_x0, usb_y + snake_off, -0.01]) cylinder(r = post_r, h = usb_z + 3);
  translate([snake_x0 - snake_pitch, usb_y - snake_off, -0.01]) cylinder(r = post_r, h = usb_z + 3);
}

module base_outer() {
  h = floor_t + in_h;
  hull() {
    translate([chamfer, chamfer, 0]) rrect(out_l - 2 * chamfer, out_w - 2 * chamfer, box_r - chamfer, 0.01);
    translate([0, 0, chamfer]) rrect(out_l, out_w, box_r, h - chamfer);
  }
}

module base() {
  difference() {
    union() {
      difference() {
        base_outer();
        translate([wall, wall, floor_t]) rrect(in_l, in_w, box_r - wall, in_h + 1);
      }
      translate([wall, wall, floor_t]) {
        corner_posts();
        sol_pocket();
        board_pads();
        cable_features();
      }
    }
    // cable hole through the left wall
    translate([-1, wall + usb_y - hole_w / 2, floor_t + usb_z - hole_h / 2])
      cube([wall + 2, hole_w, hole_h]);
    // recesses for rubber feet
    for (fx = [feet_inset, out_l - feet_inset], fy = [feet_inset, out_w - feet_inset])
      translate([fx, fy, -0.01]) cylinder(d = feet_d, h = feet_depth + 0.01);
  }
}

// ---------- lid (underside at z = 0, top at z = lid_t, speaker ring below) ----------
module grille_hole(dx, dy) {
  keep_y = key_y0 + key_w + grille_d / 2 + 0.8;   // holes under the key would be blocked, so skip them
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
    rrect(out_l, out_w, box_r, lid_t - chamfer);
    translate([chamfer, chamfer, lid_t - chamfer]) rrect(out_l - 2 * chamfer, out_w - 2 * chamfer, box_r - chamfer, chamfer);
  }
}

module lid_cuts() {
  // corner screws, countersunk from the top
  for (cx = [5, in_l - 5], cy = [5, in_w - 5])
    translate([wall + cx, wall + cy, 0]) {
      translate([0, 0, -1]) cylinder(d = 3.4, h = lid_t + 2);
      translate([0, 0, lid_t - 1.7]) cylinder(d1 = 3.4, d2 = 6.6, h = 1.71);
    }
  // solenoid window: the cradle cheeks stand up through it
  translate([wall + sx - (cheek_l + 2.4) / 2, wall + sy - (cheek_out + 1.2), -1])
    cube([cheek_l + 2.4, 2 * (cheek_out + 1.2), lid_t + 2]);
  // key mounting slots
  for (p = key_holes)
    translate([wall + key_x0 + p[0], wall + key_y0 + p[1], -1])
      hull() for (sg = [-1, 1])
        translate([sg * key_slot_len / 2, 0, 0]) cylinder(d = key_screw_d + 0.4, h = lid_t + 2);
  // shallow outline of the key footprint
  translate([wall + key_x0 - 0.4, wall + key_y0 - 0.4, lid_t - 0.6])
    difference() {
      cube([key_l + 0.8, key_w + 0.8, 1]);
      translate([0.8, 0.8, -1]) cube([key_l - 0.8, key_w - 0.8, 3]);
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

module lid() {
  difference() {
    union() {
      difference() {
        lid_outer();
        lid_cuts();
      }
      spk_ring();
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
    translate([-clamp_len / 2, -clamp_w / 2, 0]) cube([clamp_len, clamp_w, bar_t]);
    translate([-clamp_len / 2 - 1, 0, 0]) rotate([0, 90, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1]) translate([0, s * clamp_screw_y, -1]) cylinder(d = 3.4, h = bar_t + 2);
  }
}

// ---------- ghosts for the assembly view ----------
module ghosts() {
  color("green", 0.35) {
    translate([bd_x, bd_y, pad_h]) cube([board_l, board_w, board_h]);
    translate([spk_cx, spk_cy, in_h - gasket - spk_t]) cylinder(d = spk_d, h = spk_t);
    translate([sx - sol_h / 2, sy - sol_w / 2, body_top_z - sol_l]) cube([sol_h, sol_w, sol_l]);
    translate([sx, sy, body_top_z]) cylinder(d = 5, h = nub_h);
    translate([sx, sy, body_top_z - sol_total]) cylinder(d = 6, h = sol_total - sol_l);
  }
}

module assembly() {
  base();
  translate([0, 0, floor_t + in_h + explode]) lid();
  translate([wall + sx, wall + sy, floor_t + explode / 2]) cradle();
  translate([wall + clamp_x0 + clamp_len / 2, wall + usb_y, floor_t + usb_z + explode / 2]) clamp_bar();
  translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3 - explode / 2]) retainer();
  if (show_ghosts) translate([wall, wall, floor_t]) ghosts();
}

// ---------- output ----------
if (part == "assembly") assembly();
else if (part == "base") base();
else if (part == "lid") translate([0, out_w, lid_t]) rotate([180, 0, 0]) lid();   // printed top-face down
else if (part == "cradle") cradle();
else if (part == "clamp") translate([0, 0, bar_t]) rotate([180, 0, 0]) clamp_bar();       // groove face up
else if (part == "retainer") retainer();
// assembled-position exports for the web viewer
else if (part == "v_base") base();
else if (part == "v_lid") translate([0, 0, floor_t + in_h]) lid();
else if (part == "v_cradle") translate([wall + sx, wall + sy, floor_t]) cradle();
else if (part == "v_clamp") translate([wall + clamp_x0 + clamp_len / 2, wall + usb_y, floor_t + usb_z]) clamp_bar();
else if (part == "v_retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
else if (part == "v_ghosts") translate([wall, wall, floor_t]) ghosts();
