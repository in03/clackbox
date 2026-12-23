// Morse Pi Mk2c: Mk2b with every fastener and fitting modelled: heat-set inserts and jam nuts on the arm screws,
// a printed spring cap, clamp nuts and solder lugs on the contacts, wiring, and two weights that no longer collide.
// Mk2b: Mk2 with the owned JF-0530B lying flat and driving the key through a 2:1 bell crank,
// and an EC11 volume encoder under the right-hand knob. Mk2 itself: a camelback key that works on its own (a plain switch), plus a slim tray with the electronics
// and a solenoid that clips on underneath. CONCEPT MODEL: not printed or bench tested.
// Units mm. X across, Y front (knob, y=0) to back, Z up. z=0 is the underside of the tray floor.
part = "assembly";

W = 52; L = 110; R = 6;          // footprint
tray_h = 24;                     // tray floor underside to plate underside
floor_t = 2; wall = 2.4;
plate_t = 7;
pz = tray_h + plate_t;           // plate top surface
cx = W/2;

/* key geometry (positions along Y) */
y_pivot = 66; pivot_z = pz + 13.5;
y_knob = 12; y_contact = y_pivot - 30; y_spring = y_pivot - 16;
y_stop = y_pivot + 20; y_sol = y_pivot + 34;
arm_w = 10; contact_gap = 1.2;
term_y = 84; term_x = [10, W-10];   // left: terminal; right: terminal on the stand-alone key, encoder knob on the full unit
contact_x = [cx-3.5, cx+3.5];
weights = [[15, 54], [36.5, 65]];
// arm screw seats (height above plate top): insert melted in from the top, jam nut sits on it
z_stop_seat = 14.8; z_tail_seat = 13.3; z_spring_seat = 16.4;
ins_d = 4.0; ins_len = 4.5;               // hole for an M3 x 4 heat-set insert, 4.2 mm OD
crec = 2.3;                               // recess depth under the contact screws (sets the contact gap)

/* solenoid JF-0530B, lying along Y: tail (slot end) forward, push stud to the back */
jf_l = 30;
jf_x = 16; jf_z = 13;                     // [M] 16 x 13 x 30
jf_dia = 6;                               // plunger tail diameter ASSUMED
stud_rest = 9; stud_cap = 1;              // 4 mm short of fully in (stud 3 out..13 in), plus a dome nut
/* bell crank */
crank_a = 12; crank_b = 6;                // input arm down, output arm back: force x2, stroke / 2
crank_w = 8; crank_t = 4;
sol_axis = floor_t + jf_z/2;
piv_z = sol_axis + crank_a; piv_y = y_sol - crank_b;
jf_y1 = piv_y - crank_t/2 - stud_rest - stud_cap;   // back face of body
jf_y0 = jf_y1 - jf_l;                               // front face
tail_end = jf_y0 - (58 - jf_l - stud_rest);         // tail tip at rest
tail_travel = 1.25 / (y_pivot - y_contact) * (y_sol - y_pivot);   // at the key tail
crank_th = tail_travel / crank_b * 180 / PI;        // crank angle, degrees
plunger_travel = crank_a * tail_travel / crank_b;
echo(tail_travel=tail_travel, crank_th=crank_th, plunger_travel=plunger_travel, jf_y0=jf_y0, jf_y1=jf_y1, tail_end=tail_end);

/* board */
pcb_z = 17.9; pcb_t = 1.6; pcb_top = pcb_z + pcb_t;
spk = [cx, 18];                  // speaker centre
usb_x = 12;

/* clips */
clip_y = [22, 73]; clip_w = 10; clip_t = 1.4; barb = 0.7; clip_up = 5;
slot_depth = 5.6;
$fn = 48;
closed = asin(1.25 / (y_pivot - y_contact));   // arm angle at contact
module cpose() translate([0, piv_y, piv_z]) rotate([crank_th, 0, 0]) translate([0, -piv_y, -piv_z]) children();
module pose() translate([0, y_pivot, pivot_z]) rotate([closed, 0, 0]) translate([0, -y_pivot, -pivot_z]) children();

module rrect(w, l, h, r) { translate([r, r, 0]) linear_extrude(h) offset(r) square([w-2*r, l-2*r]); }
module cyl(x, y, z, d, h) { translate([x, y, z]) cylinder(d=d, h=h); }
module box(x0, x1, y0, y1, z0, z1) { translate([x0, y0, z0]) cube([x1-x0, y1-y0, z1-z0]); }

/* ---------------- tray ---------------- */
module clip_finger(side, y) {
  xi = side ? W - wall : wall - clip_t;          // inner face layer of the wall
  translate([xi, y - clip_w/2, floor_t]) {
    cube([clip_t, clip_w, tray_h - floor_t + clip_up]);
    // barb points outward, sloped top to lead in
    z = tray_h - floor_t + clip_up - 2.0;
    translate([side ? clip_t : 0, 0, z]) rotate([-90, 0, 0]) linear_extrude(clip_w)
      polygon(side ? [[0,0], [barb,0], [0,-2]] : [[0,0], [-barb,0], [0,-2]]);
  }
}
module tray() {
  difference() {
    union() {
      difference() {
        rrect(W, L, tray_h, R);
        translate([wall, wall, floor_t]) rrect(W-2*wall, L-2*wall, tray_h, R-wall);
      }
      // solenoid cradle: side walls with snap lips, a front stop that takes the reaction
      for (s = [-1, 1]) {
        xw = cx + s*(jf_x/2 + 0.25);
        box(min(xw, xw + s*1.8), max(xw, xw + s*1.8), jf_y0 + 3, jf_y1 - 3, floor_t, sol_axis + jf_z/2 + 1.2);
        box(min(xw, xw - s*0.9), max(xw, xw - s*0.9), jf_y0 + 12, jf_y0 + 20, sol_axis + jf_z/2 + 0.2, sol_axis + jf_z/2 + 1.2);
      }
      difference() { box(cx - jf_x/2 - 2, cx + jf_x/2 + 2, jf_y0 - 2.5, jf_y0, floor_t, sol_axis + 4);
                     box(cx - jf_dia/2 - 0.5, cx + jf_dia/2 + 0.5, jf_y0 - 3, jf_y0 + 1, sol_axis - jf_dia/2 - 0.5, 30); }
      // bell crank posts
      for (s = [-1, 1]) { x0 = cx + s*(crank_w/2 + 0.4);
        box(min(x0, x0 + s*2.6), max(x0, x0 + s*2.6), piv_y - 4.5, piv_y + 3.5, floor_t, piv_z + 3); }
      // stroke stop screw post, behind the plunger tail
      box(cx - 4.5, cx + 4.5, tail_end - 8, tail_end - 2, floor_t, sol_axis + 4);
      // board ledges
      for (p = [[wall, 8], [wall, 62], [W-wall-3, 8], [W-wall-3, 62], [wall, 96], [W-wall-3, 96]])
        box(p[0], p[0]+3, p[1], p[1]+5, floor_t, pcb_z);
      // board snap posts
      for (p = [[wall, 40], [W-wall-1.2, 40]]) {
        box(p[0], p[0]+1.2, p[1], p[1]+6, floor_t, pcb_top + 1.4);
        box(p[0] - (p[0] > cx ? 0.5 : 0), p[0] + 1.2 + (p[0] > cx ? 0 : 0.5), p[1], p[1]+6, pcb_top + 0.1, pcb_top + 1.1);
      }
    }
    // crank pivot pin
    translate([cx - 9, piv_y, piv_z]) rotate([0, 90, 0]) cylinder(d=3.0, h=18);
    // stop screw: pilot in the post, screwdriver hole through the front wall
    translate([cx, tail_end - 9, sol_axis]) rotate([-90, 0, 0]) cylinder(d=2.8, h=10);
    translate([cx, -1, sol_axis]) rotate([-90, 0, 0]) cylinder(d=6.5, h=wall + 2);
    // slits that free the clip fingers, and remove the wall outside them
    for (s = [0, 1], y = clip_y) {
      xo = s ? W - wall - 0.01 : -0.01;
      for (yy = [y - clip_w/2 - 1, y + clip_w/2]) box(s ? W-wall-0.01 : -0.01, s ? W+1 : wall+0.01, yy, yy+1, 8, tray_h + 1);
      box(s ? W - wall + clip_t : -1, s ? W + 1 : wall - clip_t, y - clip_w/2, y + clip_w/2, 8, tray_h + 1);
    }
    // USB-C opening, back wall
    box(usb_x - 4.8, usb_x + 4.8, L - wall - 1, L + 1, pcb_top - 0.2, pcb_top + 3.5);
    // feet recesses
    for (x = [8, W-8], y = [9, L-9]) cyl(x, y, -0.01, 10.4, 0.8);
  }
  for (s = [0, 1], y = clip_y) clip_finger(s, y);
}

/* ---------------- key plate (lid of the tray, base of the stand-alone key) ---------------- */
module plate() {
  difference() {
    union() {
      translate([0, 0, tray_h]) rrect(W, L, plate_t, R);
      // pivot posts
      for (s = [-1, 1]) {
        x0 = cx + s*(arm_w/2 + 0.5);
        hull() {
          translate([min(x0, x0 + s*4), y_pivot - 7, pz]) cube([4, 14, 1]);
          translate([min(x0, x0 + s*4), y_pivot, pivot_z]) rotate([0, 90, 0]) cylinder(d=8, h=4);
        }
      }
    }
    // pin holes
    translate([cx - 12, y_pivot, pivot_z]) rotate([0, 90, 0]) cylinder(d=3.0, h=24);
    // clip slots with a ledge for the barb
    for (s = [0, 1], y = clip_y) {
      xi = s ? W - wall - 0.2 : wall - clip_t - 0.2;
      box(s ? xi - barb : xi, s ? xi + clip_t + 0.4 : xi + clip_t + 0.4 + barb, y - clip_w/2 - 0.3, y + clip_w/2 + 0.3, tray_h - 1, tray_h + slot_depth);
      box(s ? xi - barb : -0.5, s ? W + 0.5 : xi + clip_t + 0.4 + barb,   // release window in the edge
          y - clip_w/2 - 0.3, y + clip_w/2 + 0.3, tray_h + 2.8, tray_h + slot_depth);
    }
    // pushrod bore, with room underneath for its collar
    cyl(cx, y_sol, tray_h - 1, 4.4, 20);
    cyl(cx, y_sol, tray_h - 0.01, 7, 2);
    // spring seat
    cyl(cx, y_spring, pz - 3, 6.6, 5);
    // contact screws and stop screw (heads recessed underneath)
    for (x = contact_x) { cyl(x, y_contact, tray_h - 1, 3.2, 20); cyl(x, y_contact, tray_h - 0.01, 6.6, crec);
      box(x - 1.6, x + 1.6, y_contact, y_contact + 9, tray_h - 0.01, tray_h + crec + 0.01); }   // solder lug tail
    // terminals (nut recessed underneath)
    for (x = term_x) { cyl(x, term_y, tray_h - 1, 4.3, 20); cyl(x, term_y, tray_h - 0.01, 8.8, 2.8); }
    // right-hand side also takes the encoder: body pocket underneath and an M7 bushing bore
    box(term_x[1] - 6.3, term_x[1] + 6.3, term_y - 6.9, term_y + 6.9, tray_h - 1, tray_h + 3);
    cyl(term_x[1], term_y, tray_h, 7.3, 20);
    // speaker grille
    for (i = [-3 : 3]) {
      half = sqrt(max(0, 81 - pow(i*2.6, 2)));
      if (half > 2) box(spk[0] + i*2.6 - 0.7, spk[0] + i*2.6 + 0.7, spk[1] - half, spk[1] + half, tray_h - 1, pz + 1);
    }
    // weight pockets and feet recesses (used when the key stands alone)
    for (p = weights) cyl(p[0], p[1], tray_h - 0.01, 25, 3.5);
    for (x = [8, W-8], y = [9, L-9]) cyl(x, y, tray_h - 0.01, 10.4, 0.8);
  }
}

/* ---------------- arm and knob ---------------- */
arm_profile = [[7, 8.5], [30, 8.2], [50, 8.5], [66, 9], [80, 8.6], [106, 8], [106, 13], [90, 14.5],
               [76, 19], [66, 20], [56, 19], [42, 15], [22, 13.5], [7, 14]];   // [y, height above plate top]
module arm_blank() {
  translate([cx - arm_w/2, 0, pz]) rotate([90, 0, 90]) linear_extrude(arm_w) polygon(arm_profile);
}
module screw_seat(y, z) {
  cyl(cx, y, pz, 3.4, 30);                 // clearance
  cyl(cx, y, pz + z - ins_len, ins_d, ins_len + 0.01);
  cyl(cx, y, pz + z, 7, 10);               // flat for the jam nut
}
module arm() {
  difference() {
    arm_blank();
    // bearing seats, both faces, and pin clearance
    for (s = [-1, 1]) translate([cx + s*(arm_w/2 - 2.6), y_pivot, pivot_z]) rotate([0, s*90, 0]) cylinder(d=6.05, h=2.7);
    translate([cx - arm_w, y_pivot, pivot_z]) rotate([0, 90, 0]) cylinder(d=3.6, h=2*arm_w);
    screw_seat(y_sol, z_tail_seat);        // tail screw
    screw_seat(y_spring, z_spring_seat);   // spring preload screw
    screw_seat(y_stop, z_stop_seat);       // return stop screw
    cyl(cx, y_spring, pz, 7.4, 11.4);      // pocket for the spring cap
    cyl(cx, y_knob, pz, 3.4, 30);          // knob screw
    cyl(cx, y_knob, pz, 6.2, 10.6);        // knob screw head, sunk
    box(cx - arm_w/2 - 1, cx + arm_w/2 + 1, y_contact - 3.2, y_contact + 3.2, pz + 8.0, pz + 9.0);  // seat for contact bridge
  }
}
knob_z = pz + 14;
module knob() {
  difference() {
    translate([cx, y_knob, knob_z]) rotate_extrude() polygon([[0,0], [12,0], [12,1.6], [10.5,3], [4.5,3.6],
        [3.8,6], [5.5,8], [8.5,9.5], [9,11], [7.5,12.6], [4,13.6], [0,14]]);
    cyl(cx, y_knob, knob_z - 1, 3.4, 9);
    cyl(cx, y_knob, knob_z - 0.01, ins_d, ins_len);
  }
}

/* ---------------- bought parts (stand-ins) ---------------- */
module bearings() for (s = [-1, 1]) translate([cx + s*(arm_w/2 - 2.5), y_pivot, pivot_z]) rotate([0, s*90, 0])
  difference() { cylinder(d=6, h=2.5); translate([0,0,-1]) cylinder(d=3, h=5); }
module pin() translate([cx - 10, y_pivot, pivot_z]) rotate([0, 90, 0]) cylinder(d=2.95, h=20);
module hexnut(af, h, bore=3) difference() { rotate([0,0,30]) cylinder(d=af/cos(30), h=h, $fn=6); translate([0,0,-1]) cylinder(d=bore, h=h+2); }
module screw(x, y, zu, len, d=2.95, hd=5.5, hh=2) { cyl(x, y, zu, d, len); cyl(x, y, zu + len, hd, hh); }   // zu = tip, head on top
module screw_up(x, y, zu, len, d=2.95, hd=5.5, hh=2) { cyl(x, y, zu, d, len); cyl(x, y, zu - hh, hd, hh); }  // zu = head underside
lug_z = tray_h + crec - 0.5;
/* contacts: brass screws from below, clamped by a nut on top of the plate */
module contacts() for (x = contact_x) screw_up(x, y_contact, lug_z, 12);
module clampnuts() for (x = contact_x) translate([x, y_contact, pz]) hexnut(5.5, 2.4);
module lugs() for (x = contact_x) translate([0, 0, lug_z]) difference() {
  union() { cyl(x, y_contact, 0, 6, 0.5); box(x - 1.2, x + 1.2, y_contact, y_contact + 6.5, 0, 0.5); }
  cyl(x, y_contact, -1, 3.1, 3); }
module terminal(i) { x = term_x[i];
  screw_up(x, term_y, tray_h + 2.8, 12, 3.9, 8, 2.6);
  translate([x, term_y, pz]) difference() { union() { cylinder(d=9, h=1); translate([0,0,1]) cylinder(d=8, h=3); translate([0,0,4]) cylinder(d=10, h=3.5); }
    translate([0,0,-1]) cylinder(d=4, h=12); }
}
/* arm screws */
module scr_knob() screw_up(cx, y_knob, pz + 10.6, 8);
module scr_tail() screw(cx, y_sol, pz + 1.3, 16);
module scr_stop() screw(cx, y_stop, pz, 20);
module scr_spring() screw(cx, y_spring, pz + 9.5, 12);
module jamnuts() for (p = [[y_sol, z_tail_seat], [y_spring, z_spring_seat], [y_stop, z_stop_seat]]) translate([cx, p[0], pz + p[1]]) hexnut(5.5, 2.4);
module insert(y, z) translate([cx, y, z]) difference() { cylinder(d=4.2, h=4); translate([0,0,-1]) cylinder(d=3, h=6); }
module inserts() { insert(y_sol, pz + z_tail_seat - 4); insert(y_spring, pz + z_spring_seat - 4); insert(y_stop, pz + z_stop_seat - 4); insert(y_knob, knob_z); }
module bridge() difference() { box(cx - 6, cx + 6, y_contact - 3, y_contact + 3, pz + 8.0, pz + 8.9); arm(); }
module springcap() { cyl(cx, y_spring, pz + 8.0, 6.8, 1.5); cyl(cx, y_spring, pz + 6.2, 4, 1.8); }
module spring() { for (i = [0:5]) translate([cx, y_spring, pz - 3 + i*2.0]) rotate_extrude() translate([2.6, 0.5]) circle(d=0.9, $fn=12); }
module ycyl(x, y0, z, d, len) { translate([x, y0, z]) rotate([-90, 0, 0]) cylinder(d=d, h=len); }
module solenoid() box(cx - jf_x/2, cx + jf_x/2, jf_y0, jf_y1, floor_t, floor_t + jf_z);
module plunger() {
  ycyl(cx, tail_end, sol_axis, jf_dia, jf_y0 - tail_end);
  ycyl(cx, jf_y1, sol_axis, 2.95, stud_rest);           // M3 x 5 threaded end
}
module domenut() difference() {                          // M3 dome nut, screwed on until its tip is 1 mm past the stud
  translate([cx, jf_y1 + stud_rest - 5, sol_axis]) rotate([-90, 0, 0]) {
    cylinder(d=5.5/cos(30), h=3.6, $fn=6);
    translate([0, 0, 3.6]) scale([1, 1, 0.9]) difference() { sphere(d=5.4); translate([-5, -5, -10]) cube(10); } }
  ycyl(cx, jf_y1 + stud_rest - 6, sol_axis, 3, 6);
}
module stopscrew() { ycyl(cx, tail_end - 10, sol_axis, 2.95, 10); ycyl(cx, tail_end - 12, sol_axis, 5.5, 2); }
module crank() difference() {
  union() {
    hull() { translate([cx - crank_w/2, piv_y, piv_z]) rotate([0, 90, 0]) cylinder(d=6.4, h=crank_w);
             box(cx - crank_w/2, cx + crank_w/2, piv_y - crank_t/2, piv_y + crank_t/2, sol_axis - 3, sol_axis + 1); }
    hull() { translate([cx - crank_w/2, piv_y, piv_z]) rotate([0, 90, 0]) cylinder(d=6.4, h=crank_w);
             translate([cx - crank_w/2, y_sol, piv_z + 0.2]) rotate([0, 90, 0]) cylinder(d=3.6, h=crank_w); }
  }
  translate([cx - 9, piv_y, piv_z]) rotate([0, 90, 0]) cylinder(d=3.15, h=18);
}
module crankpin() translate([cx - 7, piv_y, piv_z]) rotate([0, 90, 0]) cylinder(d=2.95, h=14);
module pushrod() {
  z0 = piv_z + 2;                                   // sits on the output arm
  translate([cx, y_sol, z0 + 0.6]) scale([1, 1, 0.3]) sphere(d=4);
  cyl(cx, y_sol, z0 + 0.6, 4, pz + 1.3 - z0 - 0.6);
  cyl(cx, y_sol, z0 + 0.6, 6, 0.9);                 // collar
}
module encoder() { ex = term_x[1];
  box(ex - 6, ex + 6, term_y - 6.6, term_y + 6.6, pcb_top, pcb_top + 7);
  cyl(ex, term_y, pcb_top + 7, 7, 7); cyl(ex, term_y, pcb_top + 14, 6, 6);
}
module encnut() translate([term_x[1], term_y, pz]) { difference() { cylinder(d=10, h=0.5); translate([0,0,-1]) cylinder(d=7.2, h=3); }
  translate([0, 0, 0.5]) hexnut(9, 2, 7.1); }
module encknob() { ex = term_x[1];
  difference() { union() { cyl(ex, term_y, pz + 2.6, 9, 1.4); cyl(ex, term_y, pz + 4, 12, 6.5); }
                 cyl(ex, term_y, pz, 6.1, pcb_top + 20.3 - pz); cyl(ex, term_y, pz - 0.1, 7.6, 3.6); }
}
module feet() for (x = [8, W-8], y = [9, L-9]) cyl(x, y, -2.2, 10, 3);
module pcb() difference() {
  box(wall + 0.7, W - wall - 0.7, 4, 106, pcb_z, pcb_top);
  box(cx - 8.2, cx + 8.2, piv_y - 8, 108, pcb_z - 1, pcb_top + 1);
}
module speaker() { difference() { cyl(spk[0], spk[1], pcb_top, 20, 3.1); cyl(spk[0], spk[1], pcb_top + 2.2, 17, 2); } cyl(spk[0], spk[1], pcb_top + 2.2, 8, 0.9); }
module gasket() difference() { cyl(spk[0], spk[1], pcb_top + 3.1, 21, tray_h - pcb_top - 3.1); cyl(spk[0], spk[1], pcb_top, 18, 10); }
module esp() { box(wall + 0.8, wall + 0.8 + 16.6, 30, 43.2, pcb_top, pcb_top + 0.8); box(wall + 6.8, wall + 0.8 + 16.2, 30.6, 42.6, pcb_top + 0.8, pcb_top + 2.4); }
module usb() box(usb_x - 4.47, usb_x + 4.47, L - wall - 7.35 + 1.6, L - wall + 1.6, pcb_top, pcb_top + 3.26);
module comps() {
  box(34, 37, 30, 33, pcb_top, pcb_top + 0.8);          // MAX98357A
  box(8, 10.9, 91, 92.6, pcb_top, pcb_top + 1.1);        // MOSFET
  box(8, 12.3, 84, 86.6, pcb_top, pcb_top + 2.3);      // flyback diode
  cyl(40, 70, pcb_top, 8, 4.2);                          // bulk capacitor, low profile
  box(10, 13, 66, 72.5, pcb_top, pcb_top + 1.8);        // 3V3 regulator
  box(36.5, 41.5, 94, 97.5, pcb_top, pcb_top + 1.6);      // key socket, JST SH 2-pin
  for (p = [[34, 36], [38, 30], [38, 33], [19.5, 33], [19.5, 36], [14, 86], [14, 90], [40, 58], [15, 74]])
    box(p[0], p[0] + 1.6, p[1], p[1] + 0.8, pcb_top, pcb_top + 0.6);     // resistors and capacitors
}

module plug() box(36.5, 41.5, 94, 97.5, pcb_top + 1.6, pcb_top + 3);
module wire(pts) for (i = [0:len(pts)-2]) hull() { translate(pts[i]) sphere(d=1.2, $fn=8); translate(pts[i+1]) sphere(d=1.2, $fn=8); }
module keywires() for (k = [0, 1]) let(x = contact_x[k], ya = y_contact + 6, xr = 33 + k*1.1)
  wire([[x, ya, lug_z], [x, ya + 2, 22.4], [xr, 52, 22.2], [xr, 92.5 - k, 22.2], [37.6 + k*2.6, 95.5, 22.6]]);
module solwires() for (k = [0, 1]) let(x = 30.5 + k*1.4)
  wire([[x, jf_y1 + 0.7, 12 + k], [33.6, 85, 13 + k], [33.6, 87 + k*1.5, 21], [35.1, 88 + k*1.5, pcb_top + 0.6]]);
module termwires() { wire([[contact_x[0], y_contact + 6, lug_z], [18, 52, 22], [term_x[0], term_y - 4, 24], [term_x[0], term_y, 23.6]]);
  wire([[contact_x[1], y_contact + 6, lug_z], [33, 52, 22], [term_x[1], term_y - 4, 24], [term_x[1], term_y, 23.6]]); }
module ringlugs() for (x = term_x) translate([x, term_y, tray_h - 0.3]) difference() {     // M4 ring lugs, stand-alone key
  union() { cylinder(d=8, h=0.5); translate([-1.3, -7.5, 0]) cube([2.6, 7.5, 0.5]); } translate([0,0,-1]) cylinder(d=4, h=3); }
module spkwires() for (s = [-1, 1]) wire([[spk[0] + s*3, spk[1] + 9.8, pcb_top + 1.5], [spk[0] + s*3.5, spk[1] + 13, pcb_top + 0.5]]);
module weightwashers() for (p = weights) translate([p[0], p[1], tray_h + 0.9]) difference() { cylinder(d=24, h=2.5); translate([0,0,-1]) cylinder(d=13, h=5); }

module assembly() {
  color("#6f8fae") tray();  color("#d9b36c") plate(); color("#3b3b40") arm(); color("#222") knob();
  color("silver") { bearings(); pin(); weightwashers(); inserts(); scr_knob(); scr_tail(); scr_stop(); scr_spring(); } color("#c9a13b") { contacts(); clampnuts(); lugs(); terminal(0); jamnuts(); bridge(); } color("#eee") springcap(); color("#c33") { keywires(); solwires(); plug(); } color("gray") spring();
  color("green") pcb(); color("#333") { speaker(); esp(); comps(); feet(); } color("#999") usb(); color("#4caf50") solenoid(); color("#ccc") gasket();
  color("silver") { plunger(); domenut(); crankpin(); stopscrew(); encnut(); } color("#e8743b") crank(); color("#eee") pushrod(); color("#4a4a52") encoder(); color("#c9a13b") encknob();
}

if (part == "assembly") assembly();
if (part == "tray") tray();
if (part == "plate") plate();
if (part == "arm") arm();
if (part == "knob") knob();
if (part == "bearings") bearings();
if (part == "pin") pin();
if (part == "spring") spring();
if (part == "springcap") springcap();
if (part == "inserts") inserts();
if (part == "jamnuts") jamnuts();
if (part == "scr_knob") scr_knob();
if (part == "scr_tail") scr_tail();
if (part == "scr_stop") scr_stop();
if (part == "scr_spring") scr_spring();
if (part == "bridge") bridge();
if (part == "contacts") contacts();
if (part == "clampnuts") clampnuts();
if (part == "lugs") lugs();
if (part == "feet") feet();
if (part == "weightwashers") weightwashers();
if (part == "pcb") pcb();
if (part == "speaker") speaker();
if (part == "gasket") gasket();
if (part == "esp") esp();
if (part == "comps") comps();
if (part == "usb") usb();
if (part == "plug") plug();
if (part == "keywires") keywires();
if (part == "solwires") solwires();
if (part == "termwires") termwires();
if (part == "ringlugs") ringlugs();
if (part == "spkwires") spkwires();
if (part == "solenoid") solenoid();
if (part == "plunger") plunger();
if (part == "domenut") domenut();
if (part == "stopscrew") stopscrew();
if (part == "crank") crank();
if (part == "crankpin") crankpin();
if (part == "pushrod") pushrod();
if (part == "encoder") encoder();
if (part == "encnut") encnut();
if (part == "encknob") encknob();
if (part == "terminal_l") terminal(0);
if (part == "terminal_r") terminal(1);
if (part == "arm_c") pose() arm();
if (part == "knob_c") pose() knob();
if (part == "inserts_c") pose() inserts();
if (part == "jamnuts_c") pose() jamnuts();
if (part == "scr_knob_c") pose() scr_knob();
if (part == "scr_tail_c") pose() scr_tail();
if (part == "scr_stop_c") pose() scr_stop();
if (part == "scr_spring_c") pose() scr_spring();
if (part == "bridge_c") pose() bridge();
if (part == "springcap_c") pose() springcap();
if (part == "crank_c") cpose() crank();
if (part == "pushrod_c") translate([0, 0, tail_travel]) pushrod();
if (part == "plunger_c") translate([0, plunger_travel - 0.05, 0]) plunger();
if (part == "domenut_c") translate([0, plunger_travel - 0.05, 0]) domenut();
