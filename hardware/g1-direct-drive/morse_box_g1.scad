// Morse key box - BRANCH F1 (9 Dec): one solenoid pulls the knob end down with a clear nylon line. Solenoid, two pulleys and a plate hang from the LID underside in the front strip under the knob; the speaker and board slide back under the key base; sound leaves through recesses and slots in the lid side strips. Derived from the D1 file (dual = false keeps the old v22 mount code, unused here).
// Morse key prototype box - v21 (feedback on the printed v20 ring): the ring opening is 1 mm bigger on every side (the v20 ring was so tight it felt like it would snap and deformed the coil pack), the wire groove is gone (it thinned the hinge wall and made the ring weak), the slit is wider (3.6 mm) so the clamp bolt still takes up the extra slack, and the lid window is wider for the bigger ring and brackets. v20c: slimmer M3 coupler (hex 5.6 across flats, 6.5 across corners, was 7 / 8.1) for more wiggle room in the key tensioner tunnel, and two on the mount plate (one spare). v20b: coupler lengthened to 22 mm so the 25 mm M3 screws Caleb has reach (screw head on top of the arm, thread hanging down into the coupler). v20 (feedback from the printed v18 mount): no locating bumps in the ring (the clamp alone holds the solenoid), wire relief groove, more slack in every slide-in nut tunnel (the ring split when a nut was pushed in),
// much longer slots in the brackets (vertical +6 / -10 mm, lengthways 4.5 forward / 8 back), and an M3-to-M3 coupler (self-tapping, no nuts) so the M4 tensioner screw and its printed coupler head can be replaced by a thin long M3 screw.
// (v19 notes follow)  v19: side-insert nut traps everywhere the bolt is the turned part (no glue). Built on v18b (v18 with a longer, wider stud slot: 4 mm forward, 6 mm back, 4.6 mm wide) (direct solenoid mount: ring + two L-brackets on the key studs, big lid window)
// v19: every nut that used to drop in from one face (and fall out again) now slides in sideways along a tunnel with a floor and a roof, so it stays put:
//   - 4 lid-screw posts in the base: tunnel toward the inside of the box, 1.2 mm roof under the lid
//   - 2 cable-clamp nuts: tunnel to the front face of the clamp block, 1.2 mm roof under the bar
//   - 3 speaker-retainer nuts in the lid ears: tunnel outward through the ear, 1.2 mm floor under the nut (the retainer closes it)
//   - 4 key-bolt nuts in the lid: tunnel to the nearest side face of the lid, 1.2 mm floor (set key_nut_style = "press" for the old drop-in pockets)
//   The ring (v18) and the coupler (v16) already had side-loaded traps. Key stud nuts stay loose (the studs are fixed to the key, a captured nut cannot be turned).
// v18 changes from v17/v16b: the cradle is gone. A clamping ring (pincher) holds the solenoid by its two mounting holes; two
// L-brackets hang the ring from the key's terminal studs. Brackets have a lengthways slot (stud end) and two vertical slots each
// (ring end, M3 bolt + slide-in nut) so plunger depth and position can be dialled in. The lid has one window under the key base.
// (older header notes below are from v10)
// Units: mm. Open in OpenSCAD, set `part` below (or in the Customizer), render with F6, export STL.
//
// Orientation (top view): X across, Y toward the back. The key's long axis runs front to back and its
// knob end faces the front (-Y), toward you.
//
// Changes from v9:
//   - The breadboard has snap-together bumps (DAC-side long edge and the far, non-USB end) that stand 1 mm proud, and
//     slots on the other two edges. The four corner holders now leave 1 mm extra room on the bump sides, and each leg is
//     9 mm long (rule: at least 8 mm; at most 10 mm on the DAC-side leg at the USB end).
//   - The board stand-in is now a set of separate parts, each with its own part name and viewer toggle: breadboard,
//     snap bumps, Pico W (real STEP-derived mesh, pico_w_light.stl), header pins, solenoid driver, its terminal blocks,
//     DAC, JST, capacitor, USB plug, and three speaker pieces. Module positions are estimates from photos.
//   - No change to the box size: 98 x 173 x 49.5 mm.

part = "assembly";   // "assembly", "base", "lid", "clamp", "retainer"
explode = 0;         // lifts parts apart in the assembly view
show_ghosts = true;  // board, speaker, solenoid and linkage stand-ins
show_key = true;     // placeholder key on the lid

/* [F1: single solenoid pulls the knob down with a line] */
f1 = true;
g1 = true;               // G1: direct drive. Lid holds the solenoid vertically at the knob stud; a printed bail links its tail to the knob stud. The base is identical to F1b.
spk_dy = 11;            // F1b: speaker, ring, retainer and sound recess move this much further toward the back than the board, so the front key bolts (and the plate) clear the speaker ring (key bolts must be >= 47 mm from the speaker centre; centre y 89 to 104)
stack_dy = 35;          // speaker and board move this far toward the back (the front strip is then free for the line mechanism)
stud_back = 125;        // key base back edge to the knob stud (Caleb, 9 Dec 20:59). UNCERTAIN: the old model had 134 (knob 25 mm past the base edge)
stud_y = 26;            // knob stud (and the line) from the inner front wall
pivot_u = 50;           // arm pivot from the back edge (Caleb: 50)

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
spring_u = 30;          // v14: was 35. Key back edge to the spring / tensioner axis; the real tube sits 5 mm further back than assumed (measured on the printed lid, 5 Dec)
spring_hole_d = 9;      // hole in the key base under the arm (guessed, not confirmed)
arm_under_h = 19.8;     // arm underside above the key base top at the tensioner (measured)
arm_t = 8;              // PLACEHOLDER
arm_w = 13;             // PLACEHOLDER
knob_over = stud_back - key_l;   // F1: knob/stud centre this far ahead of the key base front edge (16)
knob_flange_d = 40;     // measured 9 Dec

/* [Screws and nuts] */
nut_af = 5.5;
nut_t = 2.4;
nut_slack_w = 0.6;      // v20: extra width in every slide-in tunnel over the nut across flats (was 0.3; the ring split when a nut was forced in)
nut_slack_t = 0.6;      // v20: extra height over the nut thickness (was 0.2 to 0.4)
nut_pocket_d = (nut_af + nut_slack_w) / cos(30);   // hex pocket, across corners
nut_pocket_h = nut_t + nut_slack_t;
post_d = 10.6;          // lid-screw posts (wide enough for the nut trap)
ear_d = 9;              // ears around the speaker retainer screws
r_s = 43.7;             // retainer screw circle radius: ears just clear the speaker bore
lid_hole_d = 4;
ns_floor = 1.2;         // v19: material under a side-insert nut (the screw passes through a 3.4 mm hole)
ns_roof = 1.2;          // v19: material over a side-insert nut where the screw enters from above
ns_w = nut_af + nut_slack_w;    // v19: tunnel width over the nut across flats (v20: +0.6)
key_nut_style = f1 ? "press" : "side"; // v19: "side" = tunnel to the lid edge (a thin slit shows on the lid sides), "press" = old pocket open to the underside

/* [Solenoid] */
sol_l = 30;
sol_in_plane = 13;      // body size in the tilt plane (X-Z) (v11: swapped, measured on the printed cradle)
sol_across = 16;        // body size across the tilt plane = gap between the cheeks (the mounting holes go through this) (v11: 16, was 13)
plunger_l = 58;
stroke = 10;
nub_out_rest = 3;       // push (threaded) end beyond the body with the plunger fully out
p_rest = 8;             // how far into the stroke the plunger starts (mostly extended)
tilt = 0;               // vertical (direct drive). The linkage below assumes 0
sol_hole1 = 6;          // mounting hole distances from the nub end of the body
sol_hole2 = 22;
sol_screw_d = 3;
dual = false;           // BRANCH D1 (parked): two solenoids side by side along Y, joined by one yoke. false = the single-solenoid v22 mount
body_above_lid = dual ? -11 : 4;   // D1: the bodies hang entirely under the lid (top 11 mm below the lid top, below the bracket flanges). Only the yoke (in the lid window) and its stem (through the key base hole) go up. The plunger tails then poke 12 mm below the floor.     // how far the solenoid body top stands above the lid top (the key recess is 12 deep, so it allows up to 11 with the 1 mm margin)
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
key_cavity_h = 12;       // v16: measured 12 mm deep (5 Dec); width and length are still assumed
cavity_margin = 1;      // keep the body top this far below the top of the recess
tab_w = 8;              // flexing tab that carries each pin: width
tab_t = 1.0;            // thickness (this sets the spring force)
tab_down = 18;          // length below the pivot height (the root)
tab_up = 6;             // length above it
cradle_separate = true;  // v12: the cradle is printed on its own plate and glued into a pocket in the floor (false = printed as part of the base)
pocket_clear = 0.2;     // gap between the cradle plate and its pocket, each side (the glue goes here)
plate_t = 2;            // cradle plate thickness = pocket depth (leaves floor_t - plate_t of floor underneath)
tab_slot = 1.5;         // gap around the tab (v11: was 1.2, goop bridged it on the first print)

/* [Linkage] */
coupling_d = 6.4;       // female-female M3 standoff, across corners
link_l = 15;            // standoff length (M3 on both ends assumed)
stud_l = 5;             // plunger stud length (ASSUMED M3 x 5, please check)
engage = 5;             // thread engagement at each end
screw_d = 3;            // plunger stud, M3 x 5 (confirmed 5 Dec)
tens_d = 4;             // v16: key tensioner screw is M4, 24 mm long, about 20 mm of thread below the arm (measured 5 Dec)
screw_below_arm = 20;
/* [Pincher, v17 draft: fit-test ring that clamps the solenoid body; replaces the cradle] */
pn_grow = 1.0;          // v21: extra clearance on EVERY side of the body (Caleb: the ring was too tight, "make the clamp bigger by 1 mm on all sides")
pn_tol = 0.3 + 2 * pn_grow;   // total clearance over the measured body (16 x 13): 0.3 + 1 mm either side = 2.3, so the opening is 18.3 x 15.3
pn_wx = 6.0;            // wall on the bump faces (+-X); v18: thick enough for the side nut traps
pn_wy = 2.5;            // wall on the other two faces (+-Y)
pn_h = 12;              // ring height along the plunger axis, centred on the mounting hole
pn_bump_d = 2.6;        // locating bump, goes into the 3 mm hole (2 mm deep)
pn_bump_h = 1.5;
pn_bumps = false;        // v20: the printed ring had to have its bumps shaved off, the clamp alone holds the solenoid well
pn_wire_w = 6;          // v20: wire relief groove in the inside of the -Y wall (the solenoid wires leave the push end and are taped to the body)
pn_wnotch_w = 7;        // v22: wire notch at both ring end faces, opening up the slit (Caleb: widen the gap where the clamp bolt goes so the solenoid wires have a natural channel and the ring can sit higher on the body)
pn_wnotch_d = 2.6;      // v22: notch depth from each end face (the nut tunnel starts 3.05 from the middle, the notch 3.4)
pn_wire_d = 0;           // v21: wire groove removed (it halved the hinge wall; the extra 1 mm of room is for the wires)
pn_slit = 3.6;          // v21: gap that the clamp bolt closes (was 1.6). With 1.15 mm of clearance per side the bolt has to close the slit by about 3 mm to grip; each side wall then moves in about 0.35 mm per mm of slit. Needs an M3 x 16 to 20 bolt.
pn_lug_t = 6.0;         // lug thickness: 1.4 + 2.6 nut tunnel + 1.5
pn_lug_l = 8;           // lug length beyond the ring (v18: 10 to 8 so the ring passes through the lid window)
/* [D1 dual solenoid: two bodies in one double ring, one yoke] */
d_pitch = sol_in_plane + pn_tol + pn_wy;   // plunger spacing along Y: one 15.3 pocket plus the 2.5 shared wall = 17.8
yk_w = 8;               // yoke plate width (X); the stem and a nut sit inside it
yk_t = 2.0;             // plate thickness: 2.0 + one M3 nut (2.4) = 4.4, under the 5 mm stud
yk_hole = 4.2;          // oversize stud holes (+-0.4): the yoke lines the two plungers up, then the clamps are tightened
yk_l = d_pitch + 8;     // plate length: 25.8
yk_rib_w = 3;           // stiffening rib between the nuts
yk_rib_h = 1.8;
yk_top = 78.5;          // stem top, absolute (same as the single coupler); the long M3 screw bites 15 mm into it
dual_foot_h = 14;       // D1: feet under the base so the plunger tails can poke through the floor (tail tip 11.5 mm below the floor top at rest, 3 mm more when pulled in, the floor is 3 mm). Or shorten the tails by about 12 mm.
tail_hole_d = 9;
pn_by = dual ? [0] : [-5, 5];          // D1: one bracket bolt per side per pocket, at the pocket centre
mnt_by = dual ? [-d_pitch / 2, d_pitch / 2] : [-5, 5];   // bolt rows in the bracket (mount frame)
/* [Mount, v18: ring + L-brackets] */
ring_dz = 0;            // demo/tuning: ring + solenoid raised by this much inside the bracket slots (+-4 is available)
post_dx = 8.5;          // key studs: either side of the spring axis (measured)
post_dy = -20;          // key studs: this far along Y from the spring axis (measured 20 mm; toward the knob is ASSUMED)
stud_below = 10;        // how far the key studs stick out below the key base (ASSUMED, please measure)
brk_t = 3;              // flange thickness
brk_wt = 4.0;           // v22: web and rail thickness (was 3; Caleb snapped one at the root and the thin plates flexed and let the ring wobble). 4.0 is the most the lid window allows: outer face 19.15 from the axis against the 19.7 window, because the key screw holes sit at 21.5
brk_rail_h = 10;        // v22: rail height along the flange edge (was 8), a longer joint between the plate and the flange
brk_slot_w = 4.6;       // v18b: stud slot width, 1.6 mm wider than the stud so the ring can shift +-0.8 mm sideways (a 5.5 mm nut still bears on both edges); the bolt slots are 3.4 (vertical travel +-4 mm)
brk_slot_fwd = 4.5;       // v18b: stud slot travel toward the knob from the nominal 20 mm (limited by the lid window)
brk_slot_back = 8;      // v18b: and toward the ring (limited by the web and the ring)
brk_nut_gap = 0.0;
brk_vz_lo = dual ? -10 : -12;        // v20: vertical channel travel below the nominal ring height (was -4)
brk_vz_hi = 6;          // v20: and above it (was +4). The body top may rise 7 mm before it meets the recess ceiling, and the ring must stay under the flange nut
win_hw = 19.7;          // v21: was 18.2; the bigger ring puts the bracket webs at 18.15 from the axis          // lid window half-width (x), centred on the spring axis
win_y0 = -28.7;         // lid window front edge relative to the spring axis (the speaker retainer ear at the back of the speaker ring is 1.1 mm beyond it)
win_y1 = 19;            // lid window back edge
/* [Coupler, v16: printed M3-stud to M4-screw link, two side-loaded nut traps, no glue] */
cpl_d = 8.4;            // body and neck; goes through the 9 mm hole in the key base (about 0.3 mm each side: trim if it rubs)
cpl_head_d = 11.6;      // top, holds the M4 nut
cpl_floor = 1.0;        // under the M3 nut (the stud passes through)
cpl_roof = 1.2;         // over each nut
cpl_m4_z = 12;          // bottom of the M4 nut trap above the stud base (the key base top is 8 above the stud base, so the head clears it by 2+ mm)
m4_af = 7;
m4_t = 3.2;
/* [v20 link: M3 to M3 coupler, no nuts] */
link_style = "m3";      // "m3" = plunger stud -> printed hex coupler (threads cut into the plastic) -> long M3 screw up to the key arm; "m4" = the v16 coupler on the M4 tensioner screw
m3c_af = 5.6;           // coupler hex across flats (v20c: 5.6, corners 6.5 mm, was 7 / 8.1; leaves about 1.25 mm all round in a 9 mm spring hole). The wall at the flats is (5.6 - bore) / 2 = 1.4 mm
m3c_h = 22;             // coupler length (v20b: 22, was 16). Screw tip sits about 20 mm below the arm underside with a 25 mm screw and a 4 mm arm, so the coupler top (78.5 mm) leaves about 15 mm of thread engagement and 2.9 mm under the nut on the arm underside
m3c_bore = 2.8;         // through bore (v20c: 2.8, was 2.7, so the thin wall does not split when the screw cuts its thread). The M3 stud and the long screw cut their own thread into it; drill out to 2.5 if too loose, 3.0 if too tight
m3_screw_l = 25;        // v20b: the long M3 screw (longest Caleb has), head on top of the arm
m3_arm_t = 4;           // ASSUMED arm thickness at the screw hole (the old M4 screw was 24 mm with about 20 mm below the arm)
lid_bolt_style = "recess";   // v16: "recess" = round counterbore for hex-head bolts (socket or spanner fits), "proud" = plain hole, heads stand about 2 mm proud
lid_cb_d = 10;
lid_cb_h = 3.4;
// v16b: the lid wire hole sits at the CENTRE of the key base footprint (it was beside the base in v16, which was wrong). Terminals are 22 and 65 mm from the spring axis toward the front, so the centre (54.5 mm from the axis) lies between them

/* [Speaker] */
spk_d = 76;
spk_depth = 22;         // total depth including the magnet (estimated)
spk_body_d = 40;        // body diameter below the lip (the magnet, 32 mm, is inside)
spk_rim_t = 2.5;        // lip thickness
spk_lip_w = 2;          // lip width: the retainer bites this much (v13: 2, was 3; the 70 mm bore touched the sloped shoulder behind the lip)
gasket = 1.5;
spk_clear = 0.8;
spk_wall = 7;
spk_over = -1;          // v14: was 4. Key base front edge relative to the speaker centre (negative = ahead of it): the key moved 5 mm toward the front so the real spring tube lines up with the existing cradle
grille_d = 4.5;
spk_ears = f1 ? [260, 30, 150] : [90, 210, 330];      // F1: the back ear would sit under the key base spring pocket, so the three ears turn round
spk_ear_dir = f1 ? [270, 0, 180] : [90, 270, 270];

/* [Board model, v10: positions from photos unless noted] */
bump = 1;               // snap bumps stand this far proud of the DAC-side long edge and the far end (measured)
bump_w = 3;             // bump width along the edge (measured)
bump_h = 4;             // bump height (estimate)
bump_long = [12, 65];       // DAC-side long edge: two bumps, each 12 mm from its nearest corner, about 50 mm apart (measured)
bump_end = [3.5, 26, 48.5]; // far end: three bumps, outer ones about 3 mm from the corners, about 19 mm between neighbours (measured, split between two readings)
holder_leg = 9;         // corner holder leg along each board edge (at least 8; at most 10 at the USB end, DAC side)
holder_h = 9;
hdr_h = 2.54;           // header plastic between the breadboard and the Pico
pin_above = 3;          // header pin tips above the Pico's top face
pico_u = 24;            // Pico centreline from the solenoid-driver-side long edge (photos)
pico_flush = 0;         // Pico PCB end minus board end (0 = flush; the USB connector then sticks out 1.2 mm)
mod_t = 1.6;            // module PCB thickness
spk_cone_d0 = 66;       // inner edge of the lip, where the basket cone starts (estimate)
spk_neck_depth = 8;     // where the cone meets the 40 mm pot, measured down from the top of the lip (from photos)
spk_pot_depth = 12;     // bottom of the 40 mm pot, same reference; the 32 mm magnet runs from here to the full depth (from photos)
mag_h = spk_depth - spk_pot_depth;
spk_mag_d = 32;
pico_mesh = false;       // true: import pico_w_full.stl (not in this repo). false: plain box for the Pico. The full mesh (pico_w_full.stl, 103k triangles) slows an F6 render of `assembly`; the printed parts do not use it
term_w = 9;             // one terminal block along the board edge (two blocks, hole pitch 9 mm)
term_out = 10;          // how far the blocks stick out past the long edge (measured, about 1 cm)
term_h = 11;            // terminal block height above the driver PCB (measured)

/* [Board and USB] */
board_l = 83.5;         // along Y. v15: was 80; the real breadboard is 3 to 4 mm longer than the holders allowed (printed base, 5 Dec). The far (JST) end stays put, so the USB end and its corner holders move 3.5 mm toward the solenoid
board_w = 55;           // along X
board_h = 16;           // height at the CENTRE of the board, its lowest point (measured)
board_h_max = 22;       // highest points around the edges, e.g. the solenoid driver terminals (measured)
pad_h = 0;              // the board's own foam base sits straight on the floor (was 3)
usb_z = 18;
key_wire_d = 6;         // v15: through hole in the lid for the key switch wires
plug_len = 14;          // v14: right-angle micro-USB plug, reaches this far past the Pico end (was 22 for a straight plug)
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
spk_cy = spk_ro + 1 + (f1 ? stack_dy + spk_dy : 0);
ky0 = f1 ? stud_y + knob_over : spk_cy + spk_over;
sx = in_w / 2;                          // spring axis, inner frame
sy = ky0 + key_l - spring_u;
in_l = f1 ? ceil(max(ky0 + key_l + 13, 8 + stack_dy + board_l + plug_len + 28)) : spk_cy + 4 + key_l + 8;   // v14: box length kept as in v13 (it was ky0 + key_l + 8 with spk_over = 4), so the base does not change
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
bd_y = 8 + (f1 ? stack_dy : 0);                              // puts the board centre about under the speaker magnet; 8 mm of wall for the JST plug
usb_x = in_w - 14;                      // cable hole and clamp (the cable runs diagonally from the Pico)
grip_r = cable_d / 2 - 0.25;
bb_t = board_h - hdr_h - 1 - pin_above;   // breadboard thickness with its foam: derived so the pin tips reach board_h (ASSUMED)
drv_z0 = bb_t;                            // driver PCB sits on the breadboard: PCB 1.6 + blocks 11 gives the measured 22 mm top (ASSUMED)
dac_z0 = bb_t + 2.5;                      // DAC sits on its header plastic (ASSUMED)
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
assert(dual || z_T - plunger_l >= 1 - 0.01, "Plunger tail would hit the floor");   // D1: the tails go through holes in the floor, see base_d1
assert(z_T + v_hi <= in_h, "Cheeks run into the lid");
assert(body_above_lid <= key_cavity_h - cavity_margin + 0.01, "Body top would hit the roof of the key recess");
assert(in_h - gasket - spk_depth >= pad_h + board_h + 1, "Speaker magnet would hit the board");
assert(f1 || sy + (foot_x0 - sx) >= bd_y + board_l + 2, "Cradle foot runs into the board");
assert(f1 || sy + (foot_x1 - sx) <= in_l - 1.5, "Cradle foot runs into the back wall");
assert(clamp_y0 >= bd_y + board_l + plug_len, "Clamp block too close to the board's USB plug");
assert(holder_leg >= 8 && holder_leg <= 10, "Corner holder legs must be 8 to 10 mm");

echo("Outer size X Y Z =", out_w, out_l, out_h);
echo("Inner height =", in_h, " stud tip z =", z_T, " tail tip z (nominal) =", z_T - plunger_l, " body top z =", body_top_nom, " lid underside z =", in_h);
echo("Key origin on lid (x, y, z) =", wall + kx0, wall + ky0, out_h);
echo("Spring axis (inner) =", sx, sy, " arm underside z =", arm_under, " tensioner screw tip z =", arm_under - screw_below_arm);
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
    translate([key_w / 2 + s * (arm_w / 2 + 1.5) - 1.5, key_l - pivot_u - 9.5, key_base_h - 0.01]) cube([3, 19, arm_under_h + arm_t + 0.01]);
  translate([key_w / 2 - 22, key_l - pivot_u, arm_z0 + arm_t / 2]) rotate([0, 90, 0]) cylinder(d = 4, h = 44);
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
// v19: side-insert nut trap. Local frame: origin on the bolt axis at the floor of the pocket, the tunnel runs along +X for `len` mm (rotate it to aim it).
// The hex has its corners on the tunnel axis and its flats against the tunnel walls, so a nut slides in without turning and cannot spin under the bolt.
module side_nut(len, h = nut_pocket_h) {
  cylinder(d = nut_pocket_d, h = h, $fn = 6);
  translate([0, -ns_w / 2, 0]) cube([len, ns_w, h]);
}

// F1: the front-right lid-screw post moves back (y 31.5) so the solenoid and plate can use the front-right corner
post_pts = [[5, 5], [in_w - 5, f1 ? 36 : 5], [5, in_l - 5], [in_w - 5, in_l - 5]];
module corner_posts() {
  for (pp = post_pts) let (cx = pp[0], cy = pp[1])
    difference() {
      translate([cx, cy, -0.01]) cylinder(d = post_d, h = in_h + 0.01);
      translate([cx, cy, in_h - ns_roof - nut_pocket_h]) rotate([0, 0, cx < in_w / 2 ? 0 : 180]) side_nut(post_d / 2 + 1);   // v19: M3 nut slides in from the inside of the box under a roof; the lid screw goes through the roof
      translate([cx, cy, in_h - 14]) cylinder(d = 3.4, h = 14.1);                // clearance for the screw tip below the nut
    }
}

module holder(gx, gy) {   // L-shaped corner holder; gx, gy = gap between board edge and wall on each side
  translate([-gx - 2, -gy - 2, -0.01]) cube([2, holder_leg + gy + 2, holder_h]);
  translate([-gx - 2, -gy - 2, -0.01]) cube([holder_leg + gx + 2, 2, holder_h]);
}

module board_pads() {   // ix 0 = DAC side (bumps), iy 0 = far end (bumps): those walls stand back by an extra `bump`
  for (ix = [0, 1], iy = [0, 1])
    translate([bd_x + ix * board_w, bd_y + iy * board_l, 0])
      scale([ix == 0 ? 1 : -1, iy == 0 ? 1 : -1, 1]) holder(tol + (ix == 0 ? bump : 0), tol + (iy == 0 ? bump : 0));
}

module clamp_block() {   // built into the back/right wall corner; the cable lies in the groove, the bar clamps it
  difference() {
    translate([usb_x - clamp_w / 2, clamp_y0, -0.01]) cube([in_w - (usb_x - clamp_w / 2) + 0.5, clamp_len, usb_z + 0.01]);
    translate([usb_x, clamp_y0 - 1, usb_z]) rotate([-90, 0, 0]) cylinder(r = grip_r, h = clamp_len + 2);
    for (s = [-1, 1]) {
      translate([usb_x + s * clamp_screw_x, clamp_y0 + clamp_len / 2, usb_z - ns_roof - nut_pocket_h]) rotate([0, 0, -90]) side_nut(clamp_len / 2 + 1);   // v19: slides in from the front face of the block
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
  sol_rot() translate([foot_x0 - 4, sy - cheek_cy - cheek_t / 2 - 4, -plate_t])
    cube([foot_x1 - foot_x0 + 8, 2 * (cheek_cy + cheek_t / 2) + 8, plate_t]);
}

module cradle_pocket() {   // recess in the floor that takes the cradle plate (inner frame: origin at the floor top)
  c = pocket_clear;
  sol_rot() translate([foot_x0 - 4 - c, sy - cheek_cy - cheek_t / 2 - 4 - c, -plate_t])
    cube([foot_x1 - foot_x0 + 8 + 2 * c, 2 * (cheek_cy + cheek_t / 2) + 8 + 2 * c, plate_t + 0.01]);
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
  if (f1) base_shell();
  else if (cradle_separate) difference() { base_shell(); translate([wall, wall, floor_t]) cradle_pocket(); }
  else { base_shell(); translate([wall, wall, floor_t]) cradle(); }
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
  for (pp = post_pts) let (cx = pp[0], cy = pp[1])
    translate([wall + cx, wall + cy, 0]) {
      translate([0, 0, -1]) cylinder(d = 3.4, h = lid_t + 2);
      if (lid_bolt_style == "recess") translate([0, 0, lid_t - lid_cb_h]) cylinder(d = lid_cb_d, h = lid_cb_h + 1);   // v16: hex-head bolts
    }
  for (p = key_hole_pts)
    translate([wall + kx0 + p[0], wall + ky0 + p[1], 0]) {
      translate([0, 0, -1]) cylinder(d = lid_hole_d, h = lid_t + 2);
      if (key_nut_style == "side")   // v19: tunnel along X to the nearest side face of the lid, floor under the nut
        translate([0, 0, ns_floor]) rotate([0, 0, p[0] < key_w / 2 ? 180 : 0])
          side_nut((p[0] < key_w / 2 ? wall + kx0 + p[0] : out_w - (wall + kx0 + p[0])) + 1);
      else if (key_nut_style == "press") translate([0, 0, -0.01]) rotate([0, 0, 30]) cylinder(d = (nut_af + 0.3) / cos(30), h = nut_t + 0.4, $fn = 6);
      // F1b: "press" = plain hex recess open to the underside, exactly nut-thick, so the nut sits flush with the lid underside (no tunnel, nothing to jam, it can be poked out)
    }
  // v16b: through hole for the key's switch wires (Morse-to-text), at the centre of the key base footprint
  // (v18: the wire hole is now inside the window)
  // full hole: the solenoid body rises through the lid into the recess under the key base
  // v18: one big window under the key base for the whole mount (ring + brackets pass through it)
  if (!f1) translate([wall + sx - win_hw, wall + sy + win_y0, -1]) cube([2 * win_hw, win_y1 - win_y0, lid_t + 2]);
  translate([wall + kx0 - 0.4, wall + ky0 - 0.4, lid_t - 0.6])
    difference() {
      cube([key_w + 0.8, key_l + 0.8, 1]);
      translate([0.8, 0.8, -1]) cube([key_w - 0.8, key_l - 0.8, 3]);
    }
  if (f1) { f1_lid_cuts(); f1_window(); } else grille();
}

module spk_ring() {
  translate([wall + spk_cx, wall + spk_cy, -ring_h])
    difference() {
      union() {
        cylinder(r = spk_ro, h = ring_h + 0.01);
        for (a = spk_ears) translate([r_s * cos(a), r_s * sin(a), 0]) cylinder(d = ear_d, h = ring_h + 0.01);
      }
      translate([0, 0, -1]) cylinder(r = spk_r_in, h = ring_h + 2);
    }
}

module spk_pilots() {
  // v19: nut slides in through the ear (floor under it, the lid above it); the retainer plate closes the underside. Ears at 210 and 330 degrees face the walls, so their tunnels aim at the front (270) instead of outward.
  for (i = [0 : 2]) {
    a = spk_ears[i]; dir = spk_ear_dir[i];
    translate([wall + spk_cx + r_s * cos(a), wall + spk_cy + r_s * sin(a), -ring_h]) {
      translate([0, 0, ring_h - nut_pocket_h]) rotate([0, 0, dir]) side_nut(ear_d / 2 + 1, nut_pocket_h);
      translate([0, 0, -0.1]) cylinder(d = 3.4, h = ring_h + 3.6);   // screw tip clearance, stops inside the lid
    }
  }
}

module lid() {
  difference() {
    union() {
      difference() { lid_outer(); lid_cuts(); }
      spk_ring();
      if (f1 && !g1) f1_ears();
      if (g1) g_holster_solid();
    }
    spk_pilots();
    if (f1) { if (!g1) f1_ear_pockets(); key_tip_relief(); }
    if (g1) g_holster_cuts();
  }
}

// ---------- small parts ----------
module retainer() {
  difference() {
    union() {
      cylinder(r = spk_ro, h = 3);
      for (a = spk_ears) translate([r_s * cos(a), r_s * sin(a), 0]) cylinder(d = ear_d, h = 3);
    }
    translate([0, 0, -1]) cylinder(r = spk_d / 2 - spk_lip_w, h = 5);
    for (a = spk_ears)
      translate([r_s * cos(a), r_s * sin(a), -1]) cylinder(d = 3.4, h = 5);
    // F1b: the plate ear at (62, 38) hangs from the lid through the retainer's plane and sits 3.6 mm into its rim, so the rim has a round notch there
    if (f1 && norm([f_ear_xy[2][0] - spk_cx, f_ear_xy[2][1] - spk_cy]) < spk_ro + 5.5) translate([f_ear_xy[2][0] - spk_cx, f_ear_xy[2][1] - spk_cy, -1]) cylinder(d = 9.8, h = 5, $fn = 48);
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

module sol_placed() { if (g1) g_sol(); else if (f1) f_sol(); else for (s = dual ? [-1, 1] : [0]) translate([0, s * d_pitch / 2, 0]) sol_rot() translate([sx, sy, z_T]) rotate([0, tilt, 0]) sol_local(); }
module stud_placed() { if (!f1) for (s = dual ? [-1, 1] : [0]) translate([sx, sy + s * d_pitch / 2, z_T - stud_l]) cylinder(d = screw_d, h = stud_l); }

module coupler() {   // local frame: origin on the axis at the stud base (the plunger face), Z up; M3 trap at the bottom, M4 trap at the top; the nut slots open to +X (M3) and -X (M4)
  m3_af = nut_af + 0.3; m3_h = nut_t + 0.2;
  m4_afp = m4_af + 0.3; m4_h = m4_t + 0.3;
  z_m3 = cpl_floor; z_m3r = z_m3 + m3_h;
  top = cpl_m4_z + m4_h + cpl_roof;
  difference() {
    union() {
      cylinder(d = cpl_d, h = cpl_m4_z - 1.6 + 0.01);
      translate([0, 0, cpl_m4_z - 1.6]) cylinder(d1 = cpl_d, d2 = cpl_head_d, h = 1.6);
      translate([0, 0, cpl_m4_z]) cylinder(d = cpl_head_d, h = top - cpl_m4_z);
    }
    translate([0, 0, -1]) cylinder(d = 3.4, h = z_m3r + cpl_roof + 2);                                   // stud hole through floor, nut trap and roof
    translate([0, 0, z_m3]) { cylinder(d = m3_af / cos(30), h = m3_h, $fn = 6); translate([0, -m3_af / 2, 0]) cube([cpl_d, m3_af, m3_h]); }
    translate([0, 0, z_m3r + cpl_roof - 0.01]) cylinder(d = tens_d + 0.6, h = cpl_m4_z - z_m3r - cpl_roof + 0.02);   // cavity for the screw tip
    translate([0, 0, cpl_m4_z]) rotate([0, 0, 180]) { cylinder(d = m4_afp / cos(30), h = m4_h, $fn = 6); translate([0, -m4_afp / 2, 0]) cube([cpl_head_d, m4_afp, m4_h]); }
    translate([0, 0, cpl_m4_z - 1]) cylinder(d = tens_d + 0.5, h = top - cpl_m4_z + 2);                  // screw hole through the top
  }
}
module coupler_m3() {   // hex body, one through bore: the plunger stud screws in from below (5 mm), the long M3 screw from above, no nut anywhere in the load path
  difference() {
    translate([0, 0, 0]) cylinder(d = m3c_af / cos(30), h = m3c_h, $fn = 6);
    translate([0, 0, -1]) cylinder(d = m3c_bore, h = m3c_h + 2, $fn = 32);
  }
}
module standoff_m() { if (!f1) translate([sx, sy, z_T - stud_l]) { if (dual) yoke(); else if (link_style == "m3") coupler_m3(); else coupler(); } }   // viewer id "standoff"   // name kept for the viewer and collision parts: this is the coupler now
module screw_m() { if (!f1) {   // v16: M4 tensioner screw hanging from the arm. v20 ("m3"): long M3 screw from the coupler up to 4 mm into the arm
  if (link_style == "m3") translate([sx, sy, arm_under + m3_arm_t - m3_screw_l]) cylinder(d = 3, h = m3_screw_l, $fn = 16);   // v20b: 25 mm screw, ends at the top of the arm (head not drawn)
  else translate([sx, sy, arm_under - screw_below_arm]) cylinder(d = tens_d, h = screw_below_arm + 4);
} }
module pincher() {   // local frame: origin at the mounting hole centre, Z along the plunger (nub end up), X across the holes, Y toward the open (lug) side
  ix = sol_across + pn_tol; iy = sol_in_plane + pn_tol;
  ox = ix / 2 + pn_wx; oy = iy / 2 + pn_wy;
  yb = oy + 5;                                  // clamp bolt axis (along X)
  nx0 = pn_slit / 2 + 1.4; nt = nut_t + nut_slack_t;    // nut tunnel in the +X lug (v20: more slack)
  naf = nut_af + nut_slack_w; nr = naf / 2 / cos(30);
  difference() {
    union() {
      translate([-ox, -oy, -pn_h / 2]) cube([2 * ox, 2 * oy, pn_h]);
      for (s = [0, 1]) translate([s == 1 ? pn_slit / 2 : -pn_slit / 2 - pn_lug_t, oy - 0.01, -pn_h / 2]) cube([pn_lug_t, pn_lug_l + 0.01, pn_h]);
    }
    translate([-ix / 2, -iy / 2, -pn_h / 2 - 1]) cube([ix, iy, pn_h + 2]);                       // body opening
    translate([-pn_slit / 2, 0, -pn_h / 2 - 1]) cube([pn_slit, oy + pn_lug_l + 1, pn_h + 2]);     // slit, opening to the lug tips
    translate([-pn_slit / 2 - pn_lug_t - 1, yb, 0]) rotate([0, 90, 0]) cylinder(d = 3.4, h = 2 * pn_lug_t + pn_slit + 2, $fn = 24);   // clamp bolt (M3)
    for (s = [-1, 1]) scale([s, 1, 1]) for (by = pn_by) {   // v18: bracket bolts through the thick side walls (M3 x 8 from outside), slide-in nut pockets opening to the front / back face
      translate([ix / 2 + 0.4, by, 0]) rotate([0, 90, 0]) cylinder(d = 3.4, h = pn_wx + 2, $fn = 24);
      translate([ix / 2 + 1.2, by, 0]) rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(d = naf / cos(30), h = nt, $fn = 6);
      translate([ix / 2 + 1.2, by < 0 ? -oy - 1 : by, -naf / 2]) cube([nt, (by < 0 ? by + oy + 1 : oy + 1 - by), naf]);
    }
    for (e = [-1, 1]) translate([-pn_wnotch_w / 2, 0, e > 0 ? pn_h / 2 - pn_wnotch_d : -pn_h / 2 - 1]) cube([pn_wnotch_w, oy + pn_lug_l + 1, pn_wnotch_d + 1]);   // v22: wire notch at both end faces
    if (pn_wire_d > 0) translate([-pn_wire_w / 2, -iy / 2 - pn_wire_d, -pn_h / 2 - 1]) cube([pn_wire_w, pn_wire_d + 0.01, pn_h + 2]);   // v20: wire groove, -Y wall
    translate([nx0, 0, 0]) {   // slide-in nut tunnel, open at the lug tip, hex end around the bolt
      translate([0, yb, 0]) rotate([90, 0, 90]) linear_extrude(height = nt) polygon([for (a = [0 : 60 : 300]) [nr * cos(a), nr * sin(a)]]);
      translate([0, yb, -naf / 2]) cube([nt, oy + pn_lug_l - yb + 1, naf]);
    }
  }
  if (pn_bumps) for (s = [-1, 1]) translate([s * (ix / 2 - 0.01), 0, 0]) rotate([0, -s * 90, 0]) { cylinder(d = pn_bump_d, h = pn_bump_h - 0.5); translate([0, 0, pn_bump_h - 0.5 - 0.01]) cylinder(d1 = pn_bump_d, d2 = pn_bump_d - 1, h = 0.5); }
}
// ---------- v18 mount: ring + two L-brackets ----------
// Frame "mech": origin on the spring axis at the solenoid mounting-hole height (nominal), X across, Y toward the back, Z up.
mech_z = dual ? 24 : z_T - nub_out - sol_hole2;   // D1: ring nominal height chosen on the body (the old mounting-hole height no longer matters, the bumps are gone)
brk_flange_z0 = dual ? (in_h - mech_z) : 12;   // flange underside = lid underside, relative to the ring centre (12 single, 16.5 D1)
module mech_in() { translate([sx, sy, mech_z]) children(); }
brk_ox = (sol_across + pn_tol) / 2 + pn_wx;           // ring outer face
brk_web_y0 = -(sol_in_plane + pn_tol) / 2 - pn_wy - 0.5;   // web starts just in front of the ring
brk_zk = in_h + lid_t - mech_z;                       // key base underside, relative
module lbracket() {   // +X bracket, assembled position
  top = brk_flange_z0 + brk_t;
  fl_x0 = post_dx - 3.5;
  fl_y0 = post_dy - 7.2;
  fl_y1 = post_dy + brk_slot_back + brk_slot_w / 2 + 1.5;   // v20
  difference() {
    union() {
      translate([brk_ox, brk_web_y0, brk_vz_lo - 5.5]) cube([brk_wt, 9 - brk_web_y0, top - brk_vz_lo + 5.5]);                       // web, ring end (v20: reaches down to the lower end of the channels)
      translate([brk_ox, fl_y0, top - brk_rail_h]) cube([brk_wt, brk_web_y0 - fl_y0 + 0.01, brk_rail_h]);                  // rail along the flange edge (v22: 10 tall, 4 thick)
      translate([fl_x0, fl_y0, brk_flange_z0]) cube([brk_ox + brk_wt - fl_x0, fl_y1 - fl_y0 + 0.01, brk_t]);   // flange with the stud slot (v20: runs a little past the web so the slot can go further back)
    }
    for (by = mnt_by) hull() for (z = [brk_vz_lo, brk_vz_hi]) translate([brk_ox - 1, by, z]) rotate([0, 90, 0]) cylinder(d = 3.4, h = brk_wt + 2, $fn = 24);   // vertical channels (plunger depth)
    hull() for (d = [-brk_slot_fwd, brk_slot_back]) translate([post_dx, post_dy + d, brk_flange_z0 - 1]) cylinder(d = brk_slot_w, h = brk_t + 2, $fn = 24);          // lengthways channel
  }
}
module pincher2() {   // D1: two single rings back to back along Y, sharing the 2.5 mm wall; slits and lugs point outward at both ends
  translate([0, d_pitch / 2, 0]) pincher();
  translate([0, -d_pitch / 2, 0]) mirror([0, 1, 0]) pincher();
}
module lbracket_d() {   // D1: longer plate for two bolt rows; the part above the lid underside stays inside the lid window
  top = brk_flange_z0 + brk_t;
  fl_x0 = post_dx - 3.5;
  fl_y0 = post_dy - 7.2;
  fl_y1 = post_dy + brk_slot_back + brk_slot_w / 2 + 1.5;
  y_hi = d_pitch / 2 + (sol_in_plane + pn_tol) / 2 + pn_wy + 0.5;
  win_back = win_y1 - 0.6;
  difference() {
    union() {
      translate([brk_ox, -y_hi, brk_vz_lo - 5.5]) cube([brk_wt, 2 * y_hi, brk_flange_z0 - (brk_vz_lo - 5.5)]);   // plate below the lid underside
      translate([brk_ox, fl_y0, top - brk_rail_h]) cube([brk_wt, win_back - fl_y0, brk_rail_h]);                           // rail up to the flange, inside the window
      translate([fl_x0, fl_y0, brk_flange_z0]) cube([brk_ox + brk_wt - fl_x0, fl_y1 - fl_y0 + 0.01, brk_t]);
    }
    for (by = mnt_by) hull() for (z = [brk_vz_lo, brk_vz_hi]) translate([brk_ox - 1, by, z]) rotate([0, 90, 0]) cylinder(d = 3.4, h = brk_wt + 2, $fn = 24);
    hull() for (d = [-brk_slot_fwd, brk_slot_back]) translate([post_dx, post_dy + d, brk_flange_z0 - 1]) cylinder(d = brk_slot_w, h = brk_t + 2, $fn = 24);
  }
}
module yoke() {   // D1: origin on the spring axis at the plunger faces (stud base), Z up. Plate on the two studs (nut on top of each), stem up through the key base hole
  stem_h = yk_top - (z_T - stud_l);
  difference() {
    union() {
      translate([-yk_w / 2, -yk_l / 2, 0]) cube([yk_w, yk_l, yk_t]);
      translate([-yk_rib_w / 2, -(d_pitch / 2 - 3.4), 0]) cube([yk_rib_w, 2 * (d_pitch / 2 - 3.4), yk_t + yk_rib_h]);
      cylinder(d = m3c_af / cos(30), h = stem_h, $fn = 6);
    }
    for (s = [-1, 1]) translate([0, s * d_pitch / 2, -1]) cylinder(d = yk_hole, h = yk_t + 2, $fn = 32);
    translate([0, 0, 9]) cylinder(d = m3c_bore, h = stem_h, $fn = 32);
  }
}
module m_ring() { translate([0, 0, ring_dz]) { if (dual) pincher2(); else pincher(); } }
module m_brackets() { if (dual) { lbracket_d(); mirror([1, 0, 0]) lbracket_d(); } else { lbracket(); mirror([1, 0, 0]) lbracket(); } }
module m_hardware() {   // M3 bolts and nuts, plus the studs, as stand-ins
  if (dual) for (s = [-1, 1]) translate([0, s * d_pitch / 2, z_T - stud_l + yk_t - mech_z]) cylinder(d = 5.5 / cos(30), h = nut_t, $fn = 6);   // D1: M3 nut on each stud, on top of the yoke plate
  for (s = [-1, 1]) {
    translate([s * post_dx, post_dy, brk_zk - stud_below]) cylinder(d = 3, h = stud_below, $fn = 16);                                  // key stud
    translate([s * post_dx, post_dy, brk_flange_z0 - 2.4]) cylinder(d = 5.5 / cos(30), h = 2.4, $fn = 6);                              // nut under the flange
    translate([s * post_dx, post_dy, brk_flange_z0 + brk_t]) cylinder(d = 5.5 / cos(30), h = 2.4, $fn = 6);                            // nut above the flange
    for (by = mnt_by) translate([s * (brk_ox + brk_wt), by, ring_dz]) rotate([0, s * 90, 0]) {                                          // M3 x 8 to 10 bolts (head outside)
      cylinder(d = 5.5 / cos(30), h = 2, $fn = 6);
      translate([0, 0, -10]) cylinder(d = 3, h = 10.01, $fn = 16);
    }
  }
}
module print_ring() { translate([0, 0, pn_h / 2]) { if (dual) pincher2(); else pincher(); } }
module print_bracket_r() { translate([0, 0, brk_ox + brk_wt]) rotate([0, 90, 0]) { if (dual) lbracket_d(); else lbracket(); } }
module print_bracket_l() { translate([0, 0, brk_ox + brk_wt]) rotate([0, -90, 0]) mirror([1, 0, 0]) { if (dual) lbracket_d(); else lbracket(); } }
module print_lid() { translate([0, out_l, lid_t]) rotate([180, 0, 0]) lid(); }
module link() { standoff_m(); screw_m(); }

// ---------- board and speaker stand-ins (each its own part) ----------
// Board frame: origin at the far-end, DAC-side bottom corner of the breadboard (x = bd_x, y = bd_y, z = pad_h).
// u runs from the solenoid-driver-side long edge across; v runs from the far end toward the USB end.
function bx(u) = board_w - u;
module on_board() { translate([bd_x, bd_y, pad_h]) children(); }
module bb_slab_placed() on_board() bb_slab();
module ubox(u0, u1, v0, v1, z0, h) { translate([bx(u1), v0, z0]) cube([u1 - u0, v1 - v0, h]); }

module bb_slab() {
  difference() {
    cube([board_w, board_l, bb_t]);
    for (y = bump_long) translate([board_w - bump, y, bb_t / 2 - bump_h / 2 - 0.01]) cube([bump + 0.1, bump_w, bump_h + 0.02]);   // slots, driver side
    for (x = bump_end) translate([x, board_l - bump, bb_t / 2 - bump_h / 2 - 0.01]) cube([bump_w, bump + 0.1, bump_h + 0.02]);   // slots, USB end
  }
}
module bb_bumps() {
  for (y = bump_long) translate([-bump, y, bb_t / 2 - bump_h / 2]) cube([bump + 0.01, bump_w, bump_h]);
  for (x = bump_end) translate([x, -bump, bb_t / 2 - bump_h / 2]) cube([bump_w, bump + 0.01, bump_h]);
}

module pico_placed() { translate([bd_x + bx(pico_u), bd_y + board_l - 25.5 + pico_flush, pad_h + bb_t + hdr_h]) children(); }
module pico_body() {
  if (pico_mesh) import("pico_w_full.stl");
  else { translate([-10.5, -25.5, 0]) cube([21, 51, 1]); translate([-4, 22, 0]) cube([8, 4.7, 3]); }
}
module pico_box() { translate([-10.5, -25.5, 0]) cube([21, 51, 1]); translate([-4, 22, 0]) cube([8, 4.7, 3.5]); }   // for collision checks
module pico_pins() pico_placed() {
  for (sd = [-1, 1]) {
    translate([sd * 8.89 - 1.27, -25.4, -hdr_h]) cube([2.54, 50.8, hdr_h]);
    for (i = [0 : 19]) translate([sd * 8.89 - 0.32, -24.13 + i * 2.54 - 0.32, -hdr_h]) cube([0.64, 0.64, hdr_h + 1 + pin_above]);
  }
}

module driver() on_board() {   // solenoid driver module: PCB (running out under the terminal blocks) and two MOSFETs
  ubox(-term_out, 27, 8, 8 + 2 * term_w, drv_z0, mod_t);
  ubox(5, 11, 11, 17, drv_z0 + mod_t, 2.5);
  ubox(5, 11, 18.5, 24.5, drv_z0 + mod_t, 2.5);
}
module terminals() on_board() {   // two screw terminal blocks, each 10 out from the edge, 9 along it, 11 high
  for (k = [0, 1]) ubox(-term_out, 0, 8 + k * term_w, 8 + (k + 1) * term_w, drv_z0 + mod_t, term_h);
}
module dac() on_board() {   // DAC module (black PCB with two header strips)
  ubox(30.5, 52.5, 1, 20, dac_z0, mod_t);
  ubox(30.5, 33, 1.5, 19.5, dac_z0 + mod_t, 2.5);
  ubox(50, 52.5, 1.5, 19.5, dac_z0 + mod_t, 2.5);
}
module jst() on_board() ubox(38, 46.5, -1.5, 6.5, dac_z0 + mod_t, 6);   // speaker JST socket, overhangs the far end by about 1.5 mm
module cap() on_board() translate([bx(4), 66.5, bb_t]) cylinder(d = 7, h = board_h_max - bb_t);   // electrolytic, upright, tops at board_h_max
module usb_plug() pico_placed() {   // v14: right-angle micro-USB plug, the cable leaves sideways to the right (+X), toward the clamp side
  translate([-3.75, 26.7, 1.85 - 1.3]) cube([7.5, 6, 2.6]);                   // metal shell in the Pico's port
  translate([-5, 26.7 + 6 - 0.01, 1.85 - 3.5]) cube([14, plug_len - 1.2 - 6 + 0.01, 7]);   // overmould with the elbow, 14 across, 7 high
  translate([8.99, 26.7 + 6 + (plug_len - 1.2 - 6) / 2, 1.85]) rotate([0, 90, 0]) cylinder(d = cable_d, h = 12);   // cable stub leaving to the right
}

spk_z0 = in_h - gasket - spk_rim_t;      // underside of the lip
spk_zb = in_h - gasket - spk_depth;      // bottom of the magnet
module spk_lip()  translate([spk_cx, spk_cy, spk_z0]) difference() {   // flange ring
  cylinder(d = spk_d, h = spk_rim_t);
  translate([0, 0, -0.01]) cylinder(d = spk_cone_d0, h = spk_rim_t + 0.02);
}
module spk_body() translate([spk_cx, spk_cy, 0]) {   // basket cone narrowing to the 40 mm pot
  z_neck = in_h - gasket - spk_neck_depth;
  z_pot = in_h - gasket - spk_pot_depth;
  translate([0, 0, z_neck]) cylinder(d1 = spk_body_d, d2 = spk_cone_d0, h = spk_z0 - z_neck);
  translate([0, 0, z_pot]) cylinder(d = spk_body_d, h = z_neck - z_pot + 0.01);
}
module spk_mag()  translate([spk_cx, spk_cy, spk_zb]) cylinder(d = spk_mag_d, h = mag_h + 0.01);   // reaches the full depth
module spk_env()  translate([spk_cx, spk_cy, spk_zb]) cylinder(d = spk_body_d, h = spk_depth);   // conservative keep-out: the old 40 mm cylinder
module spk_ghost() {   // conservative envelope for collision checks: the 40 mm body all the way down
  spk_lip();
  translate([spk_cx, spk_cy, spk_zb]) cylinder(d = spk_body_d, h = spk_depth - spk_rim_t + 0.01);
}
module board_all() {
  bb_slab_placed(); on_board() bb_bumps();   // (10 Dec: was bb_slab(), unplaced, so c_board carried a stray slab at the origin; the individual v_ parts were always right)
  pico_placed() pico_box(); pico_pins();
  driver(); terminals(); dac(); jst(); cap();
}
module ghosts() {
  color("lightgray", 0.5) { bb_slab(); bb_bumps(); }
  color("seagreen", 0.6) pico_placed() pico_body();
  color("black", 0.6) pico_pins();
  color("royalblue", 0.6) { driver(); terminals(); }
  color("dimgray", 0.6) { dac(); }
  color("white", 0.6) jst();
  color("darkgreen", 0.6) cap();
  color("gray", 0.5) usb_plug();
  color("green", 0.35) { spk_lip(); spk_body(); spk_mag(); sol_placed(); }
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
  if (g1) translate([wall, wall, floor_t]) { color("white") g_ret(); color("gold") g_link(); color("silver") g_hw(); color("red") g_stud(); }
  else if (f1) translate([wall, wall, floor_t]) { color("white") f_plate(); color("orange") f_sheaves_placed(); color("gold") f_tab(); color("silver") f_hw(); color("cyan") f_line(); }
  else translate([wall, wall, floor_t]) mech_in() { color("white") m_ring(); color("royalblue") m_brackets(); color("silver") m_hardware(); }
  if (show_key) translate([wall + kx0, wall + ky0, out_h + explode * 1.6]) { key_blue(); key_dark(); key_acc(); key_ivory(); }
}

// ---------- F1b: line mechanism hung from the lid (11 Dec rework of F1 after Caleb's test fit) ----------
// inner frame: x across, y from the front inner wall, z from the floor top; the lid underside is z = in_h.
// Path of the line: tab on the plunger's push (stud) end -> straight back along -X at the knob-leg y -> sheave B (turns it from horizontal to up) -> up the lid slot to the knob stud.
// The solenoid lies along X on the FRONT side of the line, its stud end pointing at the right wall. Energising pushes the stud end (and the tab) away from the body by the stroke, which pulls the knob down.
// The plate hangs 11 mm below the lid (long ears) so the whole assembly sits low in the box, under the speaker retainer ring; the plate top stays below the retainer screw heads.
f_ear_h = 11;                       // ears under the lid (nut pockets open downward, the plate closes them)
f_pt = 3;                           // plate thickness
f_pz1 = in_h - f_ear_h;             // plate top
f_pz0 = f_pz1 - f_pt;               // plate underside: the solenoid body top sits against it
f_zt = f_pz0 - sol_in_plane / 2;    // plunger axis height (the 13 mm side of the body is vertical)
f_rgB = 3.5; f_roB = 5;             // sheave B: groove core radius, flange radius
f_shw = 4.4;                        // sheave width
f_yl = stud_y;                      // the vertical leg of the line (stud position)
f_xl = sx;
f_off = 14.8;                       // plunger axis is this far in front of the line leg (so the body clears the sheave cheeks)
f_yp = f_yl - f_off;
f_xb0 = f_xl - 8;                   // solenoid body x start (stud end faces +X)
f_xe = f_xb0 + sol_l;               // body back face (stud side)
f_push = 0;                         // viewer / collision: 0 = rest, 10 = energised (plunger pushed out by the stroke)
f_ring = 4;                         // his M3 nut + black O-ring on the stud (measured 4 mm, 10 Dec), the tab sits against them
f_stud_tip = 7.5;                   // stud tip beyond the body face at rest, nut and O-ring on (measured 7.5 mm, 10 Dec)
f_plunger_l = 21 + sol_l + f_stud_tip;   // tail beyond the body at rest 21 mm (measured 10 Dec)
f_tab_l = 5;                        // tab length along X
f_xB = f_xl + f_rgB;                // sheave B centre (the line comes in from +X under it and leaves upward on its -X side, at the stud x)
f_zB = f_zt + f_rgB;
f_ear_xy = [[20, 24], [20, 38], [62, 38], [76, 38]];   // screw axes at least 7 mm from every wall; every head has a clear socket corridor (nothing hangs below the plate within 10 mm of a head)
f_ret_front = [spk_cx + r_s * cos(spk_ears[0]), spk_cy + r_s * sin(spk_ears[0])];   // front speaker-retainer screw (260 degrees in F1b so its socket clears the sheave screw head); its head is just above the plate, so the plate has a socket hole here
f_px0 = 14;  f_px1 = 81;  f_py0 = 3.4;  f_py1 = 43;
f_ck_t = 3.0;  f_ck_in = f_shw / 2 + 0.3;   // +Y cheek 3.0 thick, half gap between the cheeks 2.5 (sheave 4.4 wide)
f_ck_tm = 3.5;                                // -Y (body side) cheek: thicker, the M3 x 10 axle screw cuts its thread into it
f_bslide = 0;  // test hook: body slide inside the tie slots (-2 .. +2)
f_bdx = -3.6;   // body nominal offset from the old fixed position, toward -X: the plunger (held by the line and tab) stays put, so the body starts 3.6 mm further down the plunger = preloaded into the stroke. Slide the body +-f_tie_rng in the zip-tie slots to tune it
f_tie_rng = 3;
f_tieA_x0 = 27;   // left end of the long slot: 2.5 mm clear of the plate ear at x 20 (ear radius 4.5)
f_tie_x = [f_xb0 + f_bdx + 4, f_xb0 + f_bdx + 26];   // two ties, 4 mm in from each end of the body (22 mm apart). They cannot sit closer to the middle: the sheave cheeks fill x 44 to 55 right behind the body, so tie A lives left of them and tie B right of them
f_tie_y = f_yp + sol_across / 2 + 0.3;   // rear tie slots start here (the front tie runs outside the plate edge)

module f_plate() {
  difference() {
    union() {
      translate([f_px0, f_py0, f_pz0]) cube([f_px1 - f_px0, f_py1 - f_py0, f_pt]);
      translate([f_xB - 5.5, f_yl + f_ck_in, f_zB - 6.5]) cube([11, f_ck_t, f_pz0 - (f_zB - 6.5) + 0.01]);              // +Y cheek for sheave B (screw head side)
      translate([f_xB - 5.5, f_yl - f_ck_in - f_ck_tm, f_zB - 6.5]) cube([11, f_ck_tm, f_pz0 - (f_zB - 6.5) + 0.01]);   // -Y cheek (thread side)
    }
    translate([f_xB - f_roB - 0.8, f_yl - f_ck_in, f_pz0 - 1]) cube([2 * (f_roB + 0.8), 2 * f_ck_in, f_pt + 2]);          // window: sheave B and the vertical leg pass through the plate
    if (f_ret_front[1] - 5.25 < f_py1) {   // only if the front retainer screw is still under the plate
      translate([f_ret_front[0], f_ret_front[1], f_pz0 - 1]) cylinder(d = 10.5, h = f_pt + 2, $fn = 40);
      translate([f_ret_front[0] - 5.25, f_ret_front[1], f_pz0 - 1]) cube([(f_xB - 8.2) - (f_ret_front[0] - 5.25) + 0.5, f_py1 - f_ret_front[1] + 1, f_pt + 2]);   // joins the socket hole to the notch behind the cheek so no sliver of plate is left floating between them (found on the viewer, 10 Dec 22:27)
    }
    translate([f_xB - 8.2, f_yl + f_ck_in + f_ck_t + 0.05, f_pz0 - 1]) cube([16.4, f_py1 - (f_yl + f_ck_in + f_ck_t) + 1, f_pt + 2]);   // notch behind the +Y cheek: lets a socket reach the sheave axle screw head while the plate is still on the bench
    for (pp = post_pts) translate([pp[0], pp[1], f_pz0 - 1]) cylinder(d = post_d + 1.2, h = f_pt + 2, $fn = 48);            // clearance for the lid-screw posts
    for (p = f_ear_xy) translate([p[0], p[1], f_pz0 - 1]) cylinder(d = 3.4, h = f_pt + 2, $fn = 24);                      // screws up into the lid ears
    translate([f_tieA_x0, f_tie_y, f_pz0 - 1]) cube([f_tie_x[0] + f_tie_rng + 2.2 - f_tieA_x0, 2.2, f_pt + 2]);   // tie A slot, long: runs left as far as the lid ear allows so a second tie can go in it when the body is pulled well back
    translate([f_tie_x[1] - f_tie_rng - 2.2, f_tie_y, f_pz0 - 1]) cube([4.4 + 2 * f_tie_rng, 2.2, f_pt + 2]);   // tie B slot (right of the sheave cheeks)      // zip tie slots behind the body, long so the tie (and the body) can slide +-3 mm along the plunger to set the preload
    translate([f_xB, f_yl, f_zB]) rotate([-90, 0, 0]) cylinder(d = 3.4, h = 20, $fn = 24);                                   // axle hole of sheave B through the +Y cheek: the screw head sits on its outer face, reached from behind (+Y)
    translate([f_xB, f_yl - f_ck_in - f_ck_tm + 0.6, f_zB]) rotate([-90, 0, 0]) cylinder(d = 2.6, h = f_ck_tm + 1, $fn = 24);   // -Y cheek: the M3 x 10 screw cuts its own thread (blind, no nut on the body side, there is no room for a socket there)
  }
}
module f_sheave(ro, rg, w = f_shw) {   // axis along Z, from z = 0 to w
  rotate_extrude($fn = 48) polygon([[1.8, 0], [ro, 0], [ro, 0.6], [rg, 1.6], [rg, w - 1.6], [ro, w - 0.6], [ro, w], [1.8, w]]);
}
module f_sheaves_placed() {
  translate([f_xB, f_yl + f_shw / 2, f_zB]) rotate([90, 0, 0]) f_sheave(f_roB, f_rgB);
}
f_tab_x = f_xe + f_ring + f_push;     // tab inner face
module f_tab() {   // sits on the stud against the nut / O-ring; the line pulls it back onto them, so the thread only has to keep it in place
  translate([f_tab_x, 0, 0]) difference() {
    union() {
      translate([0, f_yp - 3.5, f_zt - 3]) cube([f_tab_l, 7, 6]);
      translate([0, f_yp - 3.5, f_zt - 2.5]) cube([f_tab_l, f_yl + 2.5 - (f_yp - 3.5), 5]);
    }
    translate([-1, f_yp, f_zt]) rotate([0, 90, 0]) cylinder(d = 2.8, h = 1 + f_stud_tip - f_ring + 0.4, $fn = 24);   // blind bore, the M3 stud cuts its own thread
    translate([-1, f_yl, f_zt]) rotate([0, 90, 0]) cylinder(d = 1.6, h = f_tab_l + 2, $fn = 16);                       // line hole
    translate([f_tab_l - 2.2, f_yl, f_zt]) rotate([0, 90, 0]) cylinder(d = 4, h = 3, $fn = 24);                        // recess for the knot
  }
}
module f_sol() {   // body + plunger (and the nut and O-ring stand-in)
  translate([f_xb0 + f_bdx + f_bslide, f_yp - sol_across / 2, f_pz0 - sol_in_plane]) cube([sol_l, sol_across, sol_in_plane]);
  translate([f_xe + f_stud_tip + f_push - f_plunger_l, f_yp, f_zt]) rotate([0, 90, 0]) cylinder(d = 6, h = f_plunger_l - (f_stud_tip - f_ring), $fn = 32);   // plunger rod, ends at the nut + O-ring face
  translate([f_xe + f_stud_tip + f_push - (f_stud_tip - f_ring) - 0.01, f_yp, f_zt]) rotate([0, 90, 0]) cylinder(d = 3, h = f_stud_tip - f_ring + 0.01, $fn = 16);   // M3 stud beyond the nut + O-ring (goes into the tab)
  translate([f_xe + f_push, f_yp, f_zt]) rotate([0, 90, 0]) cylinder(d = 7, h = f_ring, $fn = 24);
}
module f_hw() {   // screws, as stand-ins
  translate([f_xB, f_yl + f_ck_in + f_ck_t - 10, f_zB]) rotate([-90, 0, 0]) cylinder(d = 3, h = 10, $fn = 16);               // M3 x 10 axle screw, 2.5 mm into the -Y cheek
  translate([f_xB, f_yl + f_ck_in + f_ck_t, f_zB]) rotate([-90, 0, 0]) cylinder(d = 5.8, h = 2, $fn = 6);                    // its hex head
  for (p = f_ear_xy) translate([p[0], p[1], f_pz0 - 2.5]) cylinder(d = 3, h = 10, $fn = 16);
}
module seg(p, q, d = 0.6) { hull() { translate(p) sphere(d = d, $fn = 8); translate(q) sphere(d = d, $fn = 8); } }
module f_line() {   // the line, for the viewer
  zt = f_zt;
  seg([f_tab_x + f_tab_l - 1, f_yl, zt], [f_xB, f_yl, zt]);
  for (i = [0 : 5]) {   // quarter turn round sheave B: horizontal to vertical, on its -X side
    a0 = -90 - 90 * i / 6; a1 = -90 - 90 * (i + 1) / 6;
    seg([f_xB + f_rgB * cos(a0), f_yl, f_zB + f_rgB * sin(a0)], [f_xB + f_rgB * cos(a1), f_yl, f_zB + f_rgB * sin(a1)]);
  }
  seg([f_xl, f_yl, f_zB], [f_xl, f_yl, arm_under]);
}
module f1_ears() { for (p = f_ear_xy) translate([wall + p[0], wall + p[1], -f_ear_h]) cylinder(d = 9, h = f_ear_h + 0.01, $fn = 36); }
module f1_ear_pockets() {
  for (p = f_ear_xy) translate([wall + p[0], wall + p[1], 0]) {
    translate([0, 0, -f_ear_h - 0.01]) rotate([0, 0, 30]) cylinder(d = nut_pocket_d, h = nut_pocket_h + 0.01, $fn = 6);
    translate([0, 0, -f_ear_h]) cylinder(d = 3.4, h = f_ear_h + 1.8, $fn = 24);
  }
}
// sound: recess in the lid underside (4 deep, closed below by the speaker lip and the ring wall) reaching from the cone sideways under the exposed side strips, with slots through the 2 mm skin
f_rec_r = 44.5;  f_rec_dy = 28;  f_rec_x1 = 19;   // recess limits: radius from the speaker centre, +-y, inner x of the key base edge
f_slot_w = 4;  f_slot_l = 9;  f_slot_pitch = 11.5;  f_slot_cols = [4.5, 10.5, 16];   // columns: inner x from the side wall
function f_slot_ok(dx, dy) = norm([dx + f_slot_w / 2, abs(dy) + f_slot_l / 2]) <= f_rec_r - 1 && abs(dy) + f_slot_l / 2 <= f_rec_dy - 1;
// F1b: big window under the key base (saves filament and print time; the key base rests on a lip all round and on solid blocks at the four key-bolt nut traps).
// The lid stays solid in a ring around the speaker: the speaker lip is clamped against the lid underside at r 36 to 38 and the ring wall hangs from r 38.8 to 45.
f_win_lip = 6;        // lip under the key base edge, all round
f_win_corner = 12.5;  // solid square around each key-bolt hole and its nut pocket (hole 5.5 from the edges, pocket radius 3.5, wall 2.5)
f_win_keep_r = 34;    // inside this radius round the speaker centre the lid may be open; from here out to the ring wall it stays solid
module f1_window() {
  difference() {
    union() {
      intersection() {   // the round part, inside the speaker keep radius
        translate([wall + kx0 + f_win_lip, wall + ky0 + f_win_lip, -1]) cube([key_w - 2 * f_win_lip, key_l - 2 * f_win_lip, lid_t + 2]);
        translate([wall + spk_cx, wall + spk_cy, -2]) cylinder(r = f_win_keep_r, h = lid_t + 4, $fn = 96);
      }
    }
    for (cx = [0, 1], cy = [0, 1]) translate([wall + kx0 + cx * (key_w - f_win_corner), wall + ky0 + cy * (key_l - f_win_corner), -2]) cube([f_win_corner, f_win_corner, lid_t + 4]);
  }
}
module key_nuts_hw(nuts = true, bolts = true, tip = 1.1) {
  for (p = key_hole_pts) translate([wall + kx0 + p[0], wall + ky0 + p[1], 0]) {
    if (nuts) translate([0, 0, in_h]) rotate([0, 0, 30]) difference() { cylinder(d = nut_af / cos(30), h = nut_t, $fn = 6); translate([0, 0, -1]) cylinder(d = 3, h = nut_t + 2, $fn = 24); }
    if (bolts) translate([0, 0, in_h - tip]) cylinder(d = 3, h = tip + 1, $fn = 24);
  }
}
// bolt-tip clearance through the speaker ring wall where a key bolt comes down inside it (the two front bolts sit at r 39.8 from the speaker centre, the ring wall is r 38.8 to 45)
module key_tip_relief() {
  for (p = key_hole_pts) translate([wall + kx0 + p[0], wall + ky0 + p[1], -ring_h - 1]) cylinder(d = 3.8, h = ring_h + 1 + 2.0, $fn = 24);
}
f_tens_d = 10; f_tens_h = 4;
module f1_lid_cuts() {
  if (!g1) translate([wall + sx - 1.2, wall + stud_y - 6, -1]) cube([2.4, 12, lid_t + 2]);              // line slot under the knob stud (12 long so a stud 6 mm off still clears)
  // (F1b: no tensioner pocket any more: with the speaker moved back the lid window is open under the tensioner, the tip hangs into the opening)
  for (s = [-1, 1]) translate([wall + sx + s * post_dx, wall + sy + post_dy, -1]) cylinder(d = 8, h = lid_t + 2, $fn = 32);   // key studs (10 mm long, ASSUMED)
  translate([wall + kx0 + key_w / 2, wall + ky0 + key_l - 6, -1]) cylinder(d = key_wire_d, h = lid_t + 2, $fn = 32);        // key switch wires
  for (s = [0, 1]) {
    // recess arm
    intersection() {
      translate([wall + (s == 0 ? 3 : in_w - f_rec_x1), wall + spk_cy - f_rec_dy, -1]) cube([f_rec_x1 - 3, 2 * f_rec_dy, 5]);
      translate([wall + spk_cx, wall + spk_cy, -1]) cylinder(r = f_rec_r, h = 5, $fn = 96);
    }
    for (cx = f_slot_cols, k = [-3 : 3]) {
      dx = spk_cx - cx; dy = k * f_slot_pitch;
      if (f_slot_ok(dx, dy))
        translate([wall + (s == 0 ? cx : in_w - cx) - f_slot_w / 2, wall + spk_cy + dy - f_slot_l / 2, 3]) cube([f_slot_w, f_slot_l, lid_t]);
    }
  }
}
module print_f_plate() { translate([0, f_py1, f_pz1]) rotate([180, 0, 0]) f_plate(); }
module print_f_sheaves() { for (i = [0 : 1]) translate([8 + 16 * i, 8, 0]) f_sheave(f_roB, f_rgB); }
module print_f_tab() { for (i = [0 : 1]) translate([4, 4 + 9 * i - (f_yp - 3.5), -(f_zt - 3)]) f_tab_flat(); }
module f_tab_flat() { translate([-f_tab_x, 0, 0]) f_tab(); }

xn = "";   // for part = "x_lid": which model to intersect with the lid (in-module check; importing the lid STL into CGAL fails)
module xmod(n) {
  if (n == "key_blue") translate([wall + kx0, wall + ky0, out_h]) key_blue();
  else if (n == "key_dark") translate([wall + kx0, wall + ky0, out_h]) key_dark();
  else if (n == "key_acc") translate([wall + kx0, wall + ky0, out_h]) key_acc();
  else if (n == "key_ivory") translate([wall + kx0, wall + ky0, out_h]) key_ivory();
  else if (n == "g_sol") translate([wall, wall, floor_t]) g_sol();
  else if (n == "g_link") translate([wall, wall, floor_t]) g_link();
  else if (n == "g_ret") translate([wall, wall, floor_t]) g_ret();
  else if (n == "g_hw") translate([wall, wall, floor_t]) g_hw();
  else if (n == "g_stud") translate([wall, wall, floor_t]) g_stud();
  else if (n == "f_plate") translate([wall, wall, floor_t]) f_plate();
  else if (n == "f_sol") translate([wall, wall, floor_t]) f_sol();
  else if (n == "f_tab") translate([wall, wall, floor_t]) f_tab();
  else if (n == "f_sheaves") translate([wall, wall, floor_t]) f_sheaves_placed();
  else if (n == "f_hw") translate([wall, wall, floor_t]) f_hw();
  else if (n == "f_line") translate([wall, wall, floor_t]) f_line();
  else if (n == "retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
  else if (n == "clamp") translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z]) clamp_bar();
  else if (n == "spk_lip") translate([wall, wall, floor_t]) spk_lip();
  else if (n == "spk_body") translate([wall, wall, floor_t]) spk_body();
}

// ---------- G1: direct drive (11 Dec, branch of F1b) ----------
// The solenoid hangs vertically under the lid on the knob-stud axis (sx, stud_y), push (stud) end DOWN, tail (slotted) end UP through the lid.
// Energising pulls the plunger into the coil: the push end goes DOWN out of the body and the tail goes DOWN toward the body, so a bail that hangs from the tail pulls the knob stud down.
// The bail hooks under a nut on the knob stud (it pulls on the nut from above, so a hand press just takes the nut down and the plunger hangs along with it, nothing to knock).
// Everything the base depends on is unchanged: the box, in_h, the posts, the board, the key and the speaker stay where they are in F1b.
g_pk = 3.5;              // solenoid body top sits this far up into the lid (pocket ceiling 0.5 higher); lid skin above the pocket = lid_t - g_pk - 0.5 = 2.0
g_T = in_h + g_pk;       // body top, inner frame
g_bz0 = g_T - sol_l;     // body bottom
g_dn = 1.0;              // plunger hangs this far down from its rest limit (O-ring touching the body face), so the O-ring never hits the body at rest
g_push = 0;              // viewer / collision: extra plunger travel (the key arm gives about 4, the bare solenoid 10)
g_tail = 21;             // tail beyond the body at the rest limit (measured)
g_ring = 4;  g_stud_tip = 7.5;   // nut + O-ring thickness, stud tip beyond the body face with them on (measured)
g_tail_d = 6;            // ASSUMED plunger rod diameter (not measured)
g_slot_from_tip = 4;     // ASSUMED: centre of the slotted hole this far from the tail tip
g_slot_l = 6;  g_slot_w = 3.2;   // ASSUMED slot length along the rod, width across (the M3 pin goes through it)
g_tip = g_T + g_tail - g_dn - g_push;           // tail tip height
g_pin_z = g_tip - g_slot_from_tip;              // pin axis (along X)
g_bw_in = 9;  g_lt = 3.5;                       // bail: gap between the legs (M4 nut corner 8.1) and leg thickness
g_boss = 1.2;                                   // inward bosses at the pin hole: the legs close to 6.6 round the tail
g_bd = 12;                                      // bail depth (y)
g_bar_t = 3;                                    // bar thickness (z)
g_stud_below = 10;                              // ASSUMED: knob stud sticks out this far under the arm
g_nut_t = 3.2;  g_nut_af = 7;                   // M4 nut
g_arm_gap = 0.4;                                // bar top to the arm underside at rest
g_bar_top = arm_under - g_arm_gap - g_push;   // the bail, the nut and the arm travel together
g_bar0 = g_bar_top - g_bar_t;
g_leg0 = g_pin_z - 3.5;                         // leg lower end (the fork stops 3.5 below the pin)
module g_sol() {   // body, plunger, nut and O-ring stand-in (axis (sx, stud_y), hangs from the lid)
  translate([sx, stud_y, 0]) {
    translate([-sol_across / 2, -sol_in_plane / 2, g_bz0]) cube([sol_across, sol_in_plane, sol_l]);
    d = g_dn + g_push;
    difference() {   // rod with the slotted hole near the tail tip
      translate([0, 0, g_bz0 - d]) cylinder(d = g_tail_d, h = sol_l + g_tail - 0 + 0.0, $fn = 32);
      translate([-5, -g_slot_w / 2, g_pin_z - g_slot_l / 2]) cube([10, g_slot_w, g_slot_l]);
    }
    translate([0, 0, g_bz0 - d - g_ring]) cylinder(d = 7, h = g_ring, $fn = 24);
    translate([0, 0, g_bz0 - d - g_stud_tip]) cylinder(d = 3, h = g_stud_tip - g_ring + 0.01, $fn = 16);
  }
}
module g_stud() {  // knob stud under the arm and its nut (stand-ins; the nut is the tuning nut, its top touches the bar)
  translate([sx, stud_y, 0]) {
    translate([0, 0, arm_under - g_push - g_stud_below]) cylinder(d = 4, h = g_stud_below + 0.01, $fn = 24);
    translate([0, 0, g_bar0 - g_nut_t]) rotate([0, 0, 30]) difference() { cylinder(d = g_nut_af / cos(30), h = g_nut_t, $fn = 6); translate([0, 0, -1]) cylinder(d = 4, h = g_nut_t + 2, $fn = 24); }
  }
}
module g_link() {  // the bail: an upside-down U. Top bar with an open slot that slides on to the knob stud from the front (rests on the nut), two legs down either side of the tail, M3 pin through the slotted hole.
  translate([sx, stud_y, 0]) difference() {
    union() {
      translate([-(g_bw_in / 2 + g_lt), -g_bd / 2, g_bar0]) cube([g_bw_in + 2 * g_lt, g_bd, g_bar_t]);
      for (s = [-1, 1]) {
        translate([s > 0 ? g_bw_in / 2 : -(g_bw_in / 2 + g_lt), -g_bd / 2, g_leg0]) cube([g_lt, g_bd, g_bar0 - g_leg0 + 0.01]);
        translate([s * (g_bw_in / 2 - g_boss / 2), 0, g_pin_z]) rotate([0, 90, 0]) cylinder(d = 7, h = g_boss + 0.01, center = true, $fn = 32);
      }
    }
    translate([-g_stud_slot_w / 2, -g_bd, g_bar0 - 1]) cube([g_stud_slot_w, g_bd, g_bar_t + 2]);   // slot open to the front (-y), ends on the axis
    translate([0, 0, g_bar0 - 1]) cylinder(d = g_stud_slot_w, h = g_bar_t + 2, $fn = 24);
    translate([-(g_bw_in / 2 + g_lt + 1), 0, g_pin_z]) rotate([0, 90, 0]) cylinder(d = 3.4, h = g_bw_in + 2 * g_lt + 2, $fn = 24);   // pin hole
    translate([g_bw_in / 2 + g_lt - g_nut_pk, 0, g_pin_z]) rotate([0, 90, 0]) rotate([0, 0, 90]) cylinder(d = 5.8 / cos(30), h = g_nut_pk + 0.1, $fn = 6);   // M3 nut trap on the +x leg, flat down
  }
}
g_stud_slot_w = 4.6;  g_nut_pk = 2.7;
module g_hw() {   // M3 pin (head on -x), nut sits in the trap; and the two M3 x 10 screws of the solenoid retainer
  translate([sx, stud_y, 0]) {
    translate([-(g_bw_in / 2 + g_lt) - 1.9, 0, g_pin_z]) rotate([0, 90, 0]) cylinder(d = 5.5, h = 1.9, $fn = 24);                         // screw head
    translate([-(g_bw_in / 2 + g_lt), 0, g_pin_z]) rotate([0, 90, 0]) cylinder(d = 3, h = g_bw_in + 2 * g_lt + 0.8, $fn = 16);        // shank (to just past the +x face)
    for (s = [-1, 1]) translate([s * g_scr_x, 0, g_ret_z0]) cylinder(d = 3, h = 10, $fn = 16);       // retainer screws M3 x 10, up through the plate into the holster bosses
    for (s = [-1, 1]) translate([s * g_scr_x, 0, g_ret_z0 - 2]) cylinder(d = 5.5, h = 2, $fn = 24);
  }
}
// solenoid holster: a tube hanging from the lid underside, open at the bottom, closed by the retainer plate
g_hx = sol_across / 2 + 0.3;  g_hy = sol_in_plane / 2 + 0.3;   // cavity half sizes (0.3 clearance)
g_hw_t = 2.2;                                                // wall
g_scr_x = g_hx + g_hw_t + 1.2;                               // retainer screw x (inside bosses)
g_ret_t = 3;                                                 // retainer plate thickness
g_ret_z1 = g_bz0;                                            // plate top = body bottom = tube bottom
g_ret_z0 = g_ret_z1 - g_ret_t;
g_tail_hole = 8.5;
module g_holster_solid() {   // lid frame: z = 0 at the lid underside
  translate([wall + sx, wall + stud_y, 0]) {
    translate([-(g_hx + g_hw_t), -(g_hy + g_hw_t), g_ret_z1 - in_h]) cube([2 * (g_hx + g_hw_t), 2 * (g_hy + g_hw_t), in_h - g_ret_z1 + 0.01]);
    for (s = [-1, 1]) translate([s * g_scr_x, 0, g_ret_z1 - in_h]) cylinder(d = 7, h = in_h - g_ret_z1 + 0.01, $fn = 32);
  }
}
module g_holster_cuts() {
  translate([wall + sx, wall + stud_y, 0]) {
    translate([-g_hx, -g_hy, g_ret_z1 - in_h - 1]) cube([2 * g_hx, 2 * g_hy, (g_pk + 0.5) + in_h - g_ret_z1 + 1]);   // cavity up to the pocket ceiling
    translate([0, 0, g_pk]) cylinder(d = g_tail_hole, h = lid_t, $fn = 40);                                              // tail hole through the skin
    for (s = [-1, 1]) translate([s * g_scr_x, 0, g_ret_z1 - in_h - 1]) cylinder(d = 2.7, h = 1 + 9, $fn = 20);          // screw pilots in the bosses
    for (s = [-1, 1]) translate([-5, s > 0 ? g_hy - 1 : -(g_hy + g_hw_t + 1), g_ret_z1 - in_h - 1]) cube([10, g_hw_t + 2, 1 + 18]);              // wire windows in the front and back walls
  }
}
module g_ret() {   // retainer plate under the body: hole for the nut + O-ring, two screws into the holster bosses
  difference() {
    translate([-(g_scr_x + 4), -7.5, g_ret_z0]) translate([sx, stud_y, 0]) cube([2 * (g_scr_x + 4), 15, g_ret_t]);
    translate([sx, stud_y, g_ret_z0 - 1]) cylinder(d = 10.5, h = g_ret_t + 2, $fn = 40);
    for (s = [-1, 1]) translate([sx + s * g_scr_x, stud_y, g_ret_z0 - 1]) cylinder(d = 3.4, h = g_ret_t + 2, $fn = 24);
  }
}
module print_g_ret() { translate([g_scr_x + 4, 7.5, -g_ret_z0]) translate([-sx, -stud_y, 0]) g_ret(); }
module print_g_link() { translate([g_bw_in / 2 + g_lt, g_bar_top - g_leg0, g_bd / 2]) rotate([90, 0, 0]) translate([-sx, -stud_y, -g_leg0]) g_link(); }   // flat on the bed, depth (y) up, U opening toward -Y

// ---------- output ----------
if (part == "assembly") assembly();
else if (part == "base") base();
else if (part == "lid") translate([0, out_l, lid_t]) rotate([180, 0, 0]) lid();   // printed top-face down
else if (part == "clamp") translate([0, 0, bar_t]) rotate([180, 0, 0]) clamp_bar();
else if (part == "retainer") retainer();
else if (part == "coupler") coupler();
// v18 print parts
else if (part == "plate_mount") {   // ring + both brackets + coupler on one bed (about 1 h)
  translate([30, 30, 0]) print_ring(); translate([75, 50, 0]) print_bracket_r(); translate([120, 50, 0]) print_bracket_l(); translate([160, 30, 0]) coupler_m3(); translate([172, 30, 0]) coupler_m3();   // v20c: two couplers, one is a spare
}
else if (part == "coupler_m3") coupler_m3();
else if (part == "plate_all") {     // lid (turned 90 degrees) + ring + both brackets on one 220 x 220 bed
  translate([out_l + 10, 5, 0]) rotate([0, 0, 90]) print_lid();
  translate([40, 125, 0]) print_ring(); translate([85, 150, 0]) print_bracket_r(); translate([130, 150, 0]) print_bracket_l(); translate([170, 125, 0]) coupler_m3();
}
else if (part == "ring") print_ring();
else if (part == "yoke") yoke();
else if (part == "plate_d1") { translate([30, 35, 0]) print_ring(); translate([77, 40, 0]) print_bracket_r(); translate([122, 40, 0]) print_bracket_l(); translate([165, 35, 0]) yoke(); }   // D1: ring, both brackets and the yoke on one bed
else if (part == "plate_feet") { for (i = [0 : 3]) translate([10 + 18 * i, 10, 1]) { cylinder(d = 14, h = dual_foot_h); translate([0, 0, -1.0]) cylinder(d = feet_d - 0.4, h = 1.01); } }
else if (part == "foot") { cylinder(d = 14, h = dual_foot_h); translate([0, 0, -1.0]) cylinder(d = feet_d - 0.4, h = 1.01); }
else if (part == "base_d1") difference() { base(); for (s = [-1, 1]) translate([wall + sx, wall + sy + s * d_pitch / 2, -1]) cylinder(d = tail_hole_d, h = floor_t + 2); }
else if (part == "bracket_r") print_bracket_r();
else if (part == "bracket_l") print_bracket_l();
else if (part == "mech_exploded") { translate([0, 0, 0]) m_ring(); translate([34, 0, 6]) lbracket(); translate([-34, 0, 6]) mirror([1, 0, 0]) lbracket(); }
else if (part == "mech") { m_ring(); m_brackets(); m_hardware(); }
else if (part == "v_mech_ring") translate([wall, wall, floor_t]) mech_in() m_ring();
else if (part == "v_mech_brackets") translate([wall, wall, floor_t]) mech_in() m_brackets();
else if (part == "v_mech_hw") translate([wall, wall, floor_t]) mech_in() m_hardware();
else if (part == "c_mech_ring") translate([wall, wall, floor_t]) mech_in() m_ring();
else if (part == "c_mech_brackets") translate([wall, wall, floor_t]) mech_in() m_brackets();
else if (part == "pincher") translate([0, 0, pn_h / 2]) pincher();   // v17 draft, printed upright so the layers wrap the ring
// lid template: just the part of the lid under the key base (screw holes, nut pockets, seat ring, solenoid window), for a quick fit check against the real key base
else if (part == "lid_template") translate([0, out_l, lid_t]) rotate([180, 0, 0])
  intersection() { lid(); translate([wall + kx0 - 4, wall + ky0 - 4, 0]) cube([key_w + 8, key_l + 8, 30]); }
// pocket test: a piece of the floor around the cradle pocket, to check the plate fit before printing the base
else if (part == "pocket_test") difference() {
  translate([wall + sx - 26, wall + sy - 28, 0]) cube([52, 56, floor_t]);
  translate([wall, wall, floor_t]) cradle_pocket();
}
else if (part == "cradle_part") translate([-sx, -sy, plate_t]) { cradle(); cradle_plate(); }   // the cradle on its plate, print this and glue it into the floor pocket
else if (part == "cradle_solo") translate([-sx, -sy, 2]) { cradle(); cradle_plate(); }   // standalone test print
// assembled-position exports for the web viewer
else if (part == "v_base") base();
else if (part == "v_cradle") translate([wall, wall, floor_t]) { cradle(); if (cradle_separate) cradle_plate(); }
else if (part == "v_lid") translate([0, 0, floor_t + in_h]) lid();
else if (part == "v_clamp") translate([wall + usb_x, wall + (clamp_y0 + clamp_len / 2), floor_t + usb_z]) clamp_bar();
else if (part == "v_retainer") translate([wall + spk_cx, wall + spk_cy, floor_t + in_h - ring_h - 3]) retainer();
else if (part == "v_bb") translate([wall, wall, floor_t]) bb_slab_placed();
else if (part == "v_bb_bumps") translate([wall, wall, floor_t]) on_board() bb_bumps();
else if (part == "v_pico") translate([wall, wall, floor_t]) pico_placed() pico_body();
else if (part == "v_pico_pins") translate([wall, wall, floor_t]) pico_pins();
else if (part == "v_driver") translate([wall, wall, floor_t]) driver();
else if (part == "v_terminals") translate([wall, wall, floor_t]) terminals();
else if (part == "v_dac") translate([wall, wall, floor_t]) dac();
else if (part == "v_jst") translate([wall, wall, floor_t]) jst();
else if (part == "v_cap") translate([wall, wall, floor_t]) cap();
else if (part == "v_usb") translate([wall, wall, floor_t]) usb_plug();
else if (part == "v_spk_lip") translate([wall, wall, floor_t]) spk_lip();
else if (part == "v_spk_body") translate([wall, wall, floor_t]) spk_body();
else if (part == "v_spk_mag") translate([wall, wall, floor_t]) spk_mag();
else if (part == "v_spk_env") translate([wall, wall, floor_t]) spk_env();
else if (part == "v_f_plate") translate([wall, wall, floor_t]) f_plate();
else if (part == "v_f_tab") translate([wall, wall, floor_t]) f_tab();
else if (part == "c_f_tab") translate([wall, wall, floor_t]) f_tab();
else if (part == "f_tab") print_f_tab();
else if (part == "v_f_sheaves") translate([wall, wall, floor_t]) f_sheaves_placed();
else if (part == "g_link") print_g_link();
else if (part == "g_ret") print_g_ret();
else if (part == "g_test") intersection() { translate([0, out_l, lid_t]) rotate([180, 0, 0]) lid(); translate([wall + sx - 19, out_l - (wall + stud_y + 14), -1]) cube([38, 28, lid_t + 40]); }
else if (part == "v_g_sol") translate([wall, wall, floor_t]) g_sol();
else if (part == "c_g_sol") translate([wall, wall, floor_t]) g_sol();
else if (part == "v_g_ret") translate([wall, wall, floor_t]) g_ret();
else if (part == "c_g_ret") translate([wall, wall, floor_t]) g_ret();
else if (part == "v_g_link") translate([wall, wall, floor_t]) g_link();
else if (part == "c_g_link") translate([wall, wall, floor_t]) g_link();
else if (part == "v_g_hw") translate([wall, wall, floor_t]) g_hw();
else if (part == "c_g_hw") translate([wall, wall, floor_t]) g_hw();
else if (part == "v_g_stud") translate([wall, wall, floor_t]) g_stud();
else if (part == "c_g_stud") translate([wall, wall, floor_t]) g_stud();
else if (part == "x_lid") intersection() { translate([0, 0, floor_t + in_h]) lid(); xmod(xn); }
else if (part == "x_lid_keynuts") intersection() { translate([0, 0, floor_t + in_h]) lid(); translate([0, 0, floor_t]) key_nuts_hw(true, false); }
else if (part == "x_lid_keybolts") intersection() { translate([0, 0, floor_t + in_h]) lid(); translate([0, 0, floor_t]) key_nuts_hw(false, true); }
else if (part == "x_lid_spkenv") intersection() { translate([0, 0, floor_t + in_h]) lid(); translate([wall, wall, floor_t]) spk_env(); }
else if (part == "v_keynuts") translate([0, 0, floor_t]) key_nuts_hw(true, false);
else if (part == "c_keybolts") translate([0, 0, floor_t]) key_nuts_hw(false, true);
else if (part == "v_f_hw") translate([wall, wall, floor_t]) f_hw();
else if (part == "v_f_line") translate([wall, wall, floor_t]) f_line();
else if (part == "c_f_plate") translate([wall, wall, floor_t]) f_plate();
else if (part == "c_f_sheaves") translate([wall, wall, floor_t]) f_sheaves_placed();
else if (part == "c_f_sol") translate([wall, wall, floor_t]) f_sol();
else if (part == "f_plate") print_f_plate();
else if (part == "f_sheaves") print_f_sheaves();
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
else if (part == "c_pico") translate([wall, wall, floor_t]) pico_placed() pico_box();
else if (part == "c_board") translate([wall, wall, floor_t]) board_all();
else if (part == "c_spk") translate([wall, wall, floor_t]) spk_ghost();
// interior view without lid and key
else if (part == "inner") { base(); translate([wall, wall, floor_t]) ghosts(); }
// interior and section views for checking
else if (part == "inner") { base(); translate([wall, wall, floor_t]) ghosts(); }
else if (part == "section") difference() { assembly(); translate([-1, wall + sy, -1]) cube([300, 300, 300]); }
echo("F1b plate x", f_px0, f_px1, " xB", f_xB, " yp", f_yp, " zt", f_zt, " pz0", f_pz0, " xe", f_xe, " tab_x", f_tab_x);
