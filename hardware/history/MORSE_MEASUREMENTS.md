# Morse Pi box: measurements and design decisions

Single source of truth for real-world numbers. The `.scad` files hold the working values, but this file keeps the
measured figures, what is only a guess, and why the design is the way it is, so none of it is lost between sessions.

Status tags: **[M]** measured by Caleb, **[E]** estimate (hard to measure), **[A]** assumed by Claude, needs checking,
**[D]** derived from the model.

Last updated: 6 Dec 2026, late night (rev 13: results of the printed v18 mount, v20 ring, bracket channels and M3 coupler; rev 12: v19 side-insert nut traps in the base posts, cable clamp, retainer ears and key-bolt nuts; rev 11: v18b longer, wider stud slot in the brackets; rev 10: v18 direct solenoid mount, ring + L-brackets, big lid window; earlier rev 9: tensioner screw M4, plunger stud M3 x 5, key recess 12 mm deep, key terminals measured, hex-head bolts, printed coupler), for `morse_box_v20.scad` (needs `pico_w_full.stl` beside it, the full-resolution Pico STEP mesh, or set `pico_mesh = false`; `pico_w_light.stl` is no longer used).

## Printer and constraints
- Anycubic Kobra Go, 220 x 220 mm bed, not well tuned [M]
- Jaycar-only shopping, small budget (details are in memory, not repeated here)
- Gift for Christmas, so keep the design printable first time

## Key (vintage Soviet key)
| Item | Value | Status |
|---|---|---|
| Base footprint | 54 x 109 mm | [M] |
| Base height | 18 mm | [M] |
| Base mounting holes | 4 mm, countersunk 7 mm, 5.5 mm in from each edge | [M] |
| Arm pivot pin | 48 mm from the back edge, runs along X | [M] |
| Tensioner / spring axis | **30 mm** from the back edge (v14; was 35; the key moved forward so the axis stays at y = 124) | [M] 5 Dec: with the real key on the printed lid, the tube hole sat about 5 mm toward the back of the lid cutout (photo estimate 4 to 5 mm); check again on a clean lid |
| Spring hole in base, under the arm | about 9 mm diameter | [E] guess, not confirmed without disassembly |
| Arm underside above base top, at the tensioner | 19.8 mm | [M] |
| Arm thickness / width | 8 / 13 mm | [A] placeholder |
| Contact screw | 86 mm from the back edge (38 mm in front of the pivot) | [A] |
| Knob overhang past front edge | 25 mm | [M] |
| Knob flange diameter | 42 mm | [A] placeholder |
| Contact closes after | about 0.3 to 1 mm of arm travel | [E] |
| Recess in base underside around the spring hole | 20 x 18 x 6 mm deep | [A] **not measured**: please measure width, length, depth and what is inside the "hollow pylon" |

Key spring will be removed; the solenoid's own spring replaces it. The link therefore has to push AND pull (hard link).

## Solenoid (JF-0530B, 6 V version run on 5 V, open frame, push-pull)
| Item | Value | Status |
|---|---|---|
| Body | 30 long x 16 x 13 mm. The **16 mm side is the one between the cheeks** (the mounting holes are on the two 16 mm-apart faces); the 13 mm side is in the tilt plane | [M] (3 Dec, corrected by the first test print: the cradle was built with 13 mm between the cheeks) |
| Plunger total length | 58 mm | [M] |
| Stroke | 10 mm | [M] |
| Push end | threaded stud, thread size unknown | [A] M3 x 5 mm assumed |
| Pull end | cross hole | [M] |
| Stud beyond body, plunger fully out | about 3 mm | [M] |
| Pre-extension at rest | 8 mm into the stroke (mostly extended) | [A] design choice |
| Mounting holes | 6 mm and 22 mm from the push end | [M] |
| Mounting hole diameter | 3 mm | [M] (2 Dec) |
| Mounting hole depth | 2 mm, stops short of the coil: do not drill the new hole deeper than 2 mm | [M] (2 Dec) |
| Holes are on **one face only**, not threaded | | [M] (2 Dec) |
| Other face | no hole; Caleb will drill a matching one at the 22 mm position | plan |
| Lead length | 16 cm | [M] |
| Wires leave from the push end, on a face **next to** the holed face | | [M] (2 Dec) |

## Tensioner screw and linkage
| Item | Value | Status |
|---|---|---|
| Tensioner screw thread | **M4**, 24 mm long overall | [M] (5 Dec) |
| Tensioner screw protrusion below the arm | about 20 mm (earlier reading 18) | [M] (5 Dec) |
| Plunger stud | **M3, 5 mm long** | [M] (5 Dec) |
| Key base underside recess depth | **12 mm** (width and length still assumed 20 x 18); Caleb says the tensioner shaft is 3 to 4 mm proud of the recess depth, which does not square with 20 mm below the arm (see 12o) | [M] (5 Dec) |
| Spring hole in the key base | about 9 mm | [M] "I think" (5 Dec) |
| Key terminals | two, measured 22 mm and 65 mm from the tensioner hole (taken as toward the front, along the key's length) | [M] (5 Dec) |
| Link | printed coupler, M3 nut trap on the stud (bottom), M4 nut trap for the screw (top) | [D] v16 |

## Board (breadboard with Pico W and driver)
| Item | Value | Status |
|---|---|---|
| Footprint | 80 x 55 mm | [M] |
| **Maximum height** | **22 mm**, varying around the edges, e.g. the solenoid driver terminals | [M] (2 Dec, corrects an earlier 19 mm) |
| **Lowest point** | the **centre** of the board | [M] (2 Dec) |
| Height at the centre | **16 mm** | [M] (2 Dec, corrects an earlier 13 mm) |
| Terminal overhang | about 10 mm past one long edge, the edge furthest from the Pico's USB port | [M] (2 Dec) |
| Room needed at the wall for the speaker JST plug | at least 5 mm | [M] |
| Pico USB faces | the back of the box | design choice |

### Snap bumps and corner holders (3 Dec)
| Item | Value | Status |
|---|---|---|
| Snap bumps stand proud of the board edge by | **1 mm** | [M] |
| Edges with bumps | DAC-side long edge, and the far end (opposite the Pico USB), three bumps on the far end | [M] |
| Edges with slots | solenoid-driver-side long edge, and the Pico USB end | [M] |
| No bumps on the DAC-side edge within | 10 mm of the USB end | [M] |
| Corner holder legs | at least 8 mm on both edges; the DAC-side leg at the USB end no more than 10 mm | [M] rule |
| Model | legs 9 mm, wall 2 mm, 9 mm tall; the DAC-side and far-end walls stand 1 mm further back (gap 1.4 mm, the others 0.4 mm) | [D] |
| DAC-side long edge | **two** bumps, 3 mm wide, each 12 mm from its nearest corner, about 50 mm between them (modelled at 12 and 65 mm from the far end) | [M] (3 Dec) |
| Far end | **three** bumps, 3 mm wide, outer ones about 3 mm from the corners, 19 mm between neighbours; modelled at 3.5, 26 and 48.5 mm from the DAC-side corner (his two readings differ by 1 mm, split between them) | [M] (3 Dec) |
| Slots | same positions on the driver-side edge and the USB end | [A] |
| Bump height | 4 mm | [A] guess |

### Board layout (3 Dec, from photos, all [E] unless noted). u is measured from the driver-side long edge, v from the far end.
| Part | Position / size | Notes |
|---|---|---|
| Breadboard | 55 x 80 [M]; thickness 9.5 | thickness derived: 16 - 2.54 header - 1 Pico - 3 pin tips [A] |
| Pico W | centreline at u = 24 (USB about 31 mm from the DAC-side edge), PCB end flush with the board end, USB connector sticks out 1.2 mm | real STEP geometry |
| Solenoid driver | PCB u -10 to 27, v 8 to 26, sitting on the breadboard; two MOSFETs; two terminal blocks, each 10 mm out from the edge x 9 mm along it x **11 mm high** [M], hole pitch 9 mm [M]; tops at 22 mm | block run along the edge is my reading of "1 cm wide" and "9 mm between holes"; terminals start between about 4 and 10 mm from the far end depending on the photo: **please measure** |
| DAC module | u 30.5 to 52.5, v 1 to 20, header strips along both long sides, top about 16 mm | height [A] |
| JST speaker socket | u 38 to 46.5, v -1.5 to 6.5, 6 mm tall | overhangs the far end about 1.5 mm |
| Capacitor | upright, d 7, at u 4, v 66.5, top 22 mm | |
| Module height above the breadboard | driver PCB sits on the board (1.6 + 11 gives the measured 22); DAC PCB sits 2.5 mm up on header plastic | [A] |
| USB plug | 10 x 7 mm, plug_len 22 mm from the board end | [A] length |

The model assumes everything under a 46 mm circle (the speaker body plus a margin) is no taller than 16 mm, and that the 22 mm parts are outside it. If any part taller than 16 mm falls inside that circle, the speaker has to move or the box gets taller. **Please confirm or give a height map.**

## Speaker
| Item | Value | Status |
|---|---|---|
| Diameter | 76 mm | [M] |
| Total depth including magnet | about 22 mm | [E] |
| Body diameter below the lip | 40 mm | [M], interpretation unconfirmed |
| Magnet diameter | 32 mm | [M] |
| Lip | 2.5 mm thick, 3 mm wide | [M] |
| Mounting holes | none: held by the lip (retainer plate + foam gasket) | [M] |
| Lead length | 8 cm, JST plug at the speaker port | [M] |
| Profile from the side photos (3 Dec), depths below the top of the lip | lip 0 to 2.5 mm (d 76); basket cone narrows to the 40 mm pot at 8 mm; pot ends at 12 mm; 32 mm magnet and back plate run to 22 mm | [E] from photos, scaled so the bottom is the full 22 mm |
| Cone inner edge | about 66 mm | [E] |

## Box (derived, v9)
| Item | Value |
|---|---|
| Outer size | 98 x 173 x 49.5 mm |
| Walls / floor / lid | 3 / 3 / 6 mm |
| Inner height | 40.5 mm, set by the stack: board centre 16 (foam base on the floor, no pads) + 1 gap + speaker 22 + gasket 1.5 |
| Solenoid body above lid top | 4 mm (key recess assumed to allow about 5 mm) |
| Wall to board, front / left / right | 8 / 18.5 / 18.5 mm |
| Lid cutout for the solenoid | 18.5 x 20 mm (X x Y), centred on the spring axis (unchanged in v14) |
| Cable | Pico USB to a clamp in the back-right corner, out through a 16 x 11 mm hole in the back wall |

## Design decisions worth remembering
1. **Kinematics.** The arm tilts about the **X axis** (front to back), so the solenoid must rock about X too. Cheeks are on the left and right (+-X). v6 and v7 pivoted about Y by mistake.
2. **Float.** The arm tilts the linkage by roughly 1 to 4 degrees. With the pivot about 56 mm below the arm attachment, the body pivot must be able to move sideways (Y) by about 0.6 to 4 mm, or the stiff M3 chain binds. v8 gets +-0.6 mm from pins (1.8 mm) in 3 mm holes. **This is the main thing the standalone test cradle must check.** If it is not enough: bigger holes or smaller pins, or a flexible element in the link.
3. **Hard link.** Without the key spring, gravity or the knob would close the contact, so the link must push and pull.
4. **Height.** A vertical solenoid needs the body top at least 48 mm above the floor with the tail 1 mm off the floor, unless the body can rise into the key base. The recess under the key base gives that room. Right now the speaker over the board sets the box height, not the solenoid.
5. **Cradle.** Each cheek has a thin flexing tab with a pin. Body height is fixed by the pins; the tensioner screw is the adjustment.
6. **Printing.** Cradle can be printed alone with `part = "cradle_solo"`.

7. **Nut traps (v9).** No screw cuts its own thread in plastic any more. Hex pockets for M3 nuts: four lid-screw posts (nut dropped in from above, the lid closes it in), two cable clamp screws (nut dropped into the block top, the bar closes it in), three speaker retainer ears (nut pressed into the lid underside, the retainer closes it in), and the four key screws (already had lid-underside pockets). Pocket is 5.8 mm across flats, 2.8 mm deep.
8. **Hardware list (v13).** M3 nuts x 13 (lid posts 4, cable clamp 2, speaker retainer 3, key screws 4). Lid corners: 4 x M3 x 10, countersunk ideally (pan head also works, the head sits about 1 mm proud). Cable clamp: 2 x M3 x 10 pan head. Speaker retainer: 3 x M3 x 10 pan head, **no longer than 10 mm**: the pilot holes in the lid stop at about 10.5 mm from the retainer face. Key screws: 4 x M3 x 25 (18 mm key base + 5.4 mm of lid, with the 0.6 mm seat recess, = 23.4 mm to the underside of the lid; 4 mm holes, 7 mm countersinks). Cable: a **right-angle micro-USB cable** (the cable leaves the plug sideways, flat, not up or down; drawn leaving to the right, toward the clamp side). Link: one female-female M3 standoff, 15 mm (thread of the plunger stud still unknown, see below). Jaycar codes: HP0425 M3 nuts (25), HP0403 M3 x 10 steel screws (25), HP0414 M3 x 25 steel screws (25); check actual screw lengths against the pack, reviews report mismatches.
9. **Board mounting.** The board sits on its own foam base straight on the floor, held by four L-shaped corner holders (9 mm tall, legs 9 mm). The earlier 3 mm raised pads were removed (`pad_h = 0`) on 2 Dec. In v10 the holders at the DAC-side long edge and the far end stand back an extra 1 mm for the snap bumps; the other two sit 0.4 mm from the board.
10. **Ways to win more height back (not applied).** Sink the speaker lip into a pocket in the lid underside: about 3 mm, but it needs tighter tolerances and a rebuilt speaker mount, so deferred; start with the simple build first. Trim gasket (1.5) and gap (1): about 1 mm.

11. **Parts for the viewer (v10).** Every stand-in is a separate part (`v_bb`, `v_bb_bumps`, `v_pico`, `v_pico_pins`, `v_driver`, `v_terminals`, `v_dac`, `v_jst`, `v_cap`, `v_usb`, `v_spk_lip`, `v_spk_body`, `v_spk_mag`), each with a viewer toggle. Speaker is split into lip (ring), cone and 40 mm pot, and 32 mm magnet, built from the side photos; the magnet bottom is the full 22 mm depth. `v_spk_env` is the old solid 40 x 22 cylinder, still used for clearance checks (off by default in the viewer). Because only the 32 mm magnet reaches the lowest 10 mm, the 46 mm keep-out circle for tall board parts is conservative: it only needs to clear about 32 mm plus margin below 12 mm depth.
12. **USB cable path (open problem).** With the Pico at u = 24 its USB connector is about 49.5 mm from the left wall, directly in line with the solenoid cradle (cradle foot x 34 to 58 mm, starting 22 mm behind the board). A straight plug ends exactly at the cradle. The cable clamp and back-wall hole (x = 78 mm) still assume the earlier guess. Options: right-angle plug leaving toward the driver side, move the clamp and hole, or shift the Pico on the breadboard.

12b. **Cradle test print 1 (3 Dec, v10).** Printed on the Kobra Go (PLA). The flexing tabs came out, but the gap between the cheeks was 13.4 mm and the solenoid is 16 mm across, so it did not fit. v11 swaps the model's body size to 13 (in plane) x 16 (across, between cheeks): cheek gap is now 16.4 mm (16 + 0.4 tolerance). The tab slot is widened from 1.2 to 1.5 mm because ooze bridged it. Test print 2 is `morse_cradle_test_v11.stl`.
12c. **Slicing (3 Dec).** First print jammed at the thin tabs under Orca defaults for the Kobra preset (220 C, 6 mm retraction, about 1,400 retractions, about 10 per layer in the tab region against about 9 mm of filament). The re-slice uses 205 C, 4 mm retraction, minimum travel before retract 12 mm (about 470 retractions in total) and 60 mm/s infill.

12d. **Cradle test 2 (4 Dec, v11): works.** The solenoid fits between the 16.4 mm cheeks and the pins hold it. One of the pin holes did not exist on the solenoid body, so Caleb drilled an extra hole by hand to take the tab pin; it sits slightly out of alignment, and the +-0.6 mm float absorbs that. So the body's pin holes cannot be assumed to be on both faces: check the real solenoid before relying on the model's second hole.
12e. **Cradle is a separate part (v12).** `morse_box_v12.scad` has `cradle_separate = true`: the base has a pocket in the floor (35.0 x 38.6 mm, 2 mm deep, 0.3 mm clear each side of the 34.4 x 38 x 2 mm plate, leaving 1 mm of floor underneath) and the cradle prints on its own plate (`part = "cradle_part"`, identical to the printed v11 test cradle). Glue the plate into the pocket with CA gel or two-part epoxy after roughing both faces. The plate top sits flush with the floor, so the solenoid geometry is unchanged. Set `cradle_separate = false` to print it as part of the base again. The base is about 14 h; the cradle is about 1.5 h.
12f. **Test prints (4 Dec).** Plate 1 = speaker retainer + cable clamp (about 1 h). `lid_template` = the lid region under the key base (holes, nut pockets, seat ring, solenoid window) for checking against the real key base. Full lid is about 7 h and the full base about 14 h at the current slow settings.

12g. **Test prints 4 Dec (retainer, pocket test).** Retainer fits the speaker but touched the sloped shoulder behind the lip, so v13 widens the bore from 70 to 72 mm (`spk_lip_w` 3 -> 2: the lip is now bitten by 2 mm). Pocket test: plate drops in with a bit of slack at 0.3 mm each side; v13 uses `pocket_clear = 0.2`; double-sided tape will take up the rest. Keep the tape thin (0.2 mm or less) or the plate stands proud of the floor.
12i. **Key moved 5 mm forward instead of the cradle (5 Dec).** Placing the real key on the printed draft lid showed the spring tube hole about 5 mm toward the back of the solenoid cutout, with the four key screw holes lining up. The base was already printing, so v14 moves the KEY instead: `spring_u` 35 -> 30 and `spk_over` 4 -> -1, which puts the spring axis back at y = 124 (inner frame) exactly as in v13, so the cutout, cradle, floor pocket and base are unchanged (base and cradle STLs verified identical to v13). `in_l` is pinned to its v13 value so the box length stays 173. Cost: the key base now starts 5 mm further forward, and the grille drops its rearmost holes (22 -> 15 of 37 holes kept). Collision check of the stand-ins against base, lid, cradle, clamp and retainer: no overlap; key vs lid touches only (as designed). The cutout itself printed at its designed 18.5 x 20, so this was a measurement error in `spring_u`, not a layer shift. Re-check the tube position on a clean lid.
12k. **Right-angle USB plug (5 Dec).** The straight plug stood 22 mm past the Pico and looked likely to hit the clamp and cradle. The model now shows a right-angle micro-USB plug: 14 mm past the Pico end, 14 mm wide at the elbow, 7 mm high, the cable leaving to the right (+X) at z about 18 and running on to the clamp. `plug_len` 22 -> 14. No collision with the cradle, clamp, base or lid. The real plug's size and which way its cable leaves are not known yet: if the cable you buy leaves to the left, tell me and I will mirror it. Printed parts are unchanged (plug_len only feeds the clamp-distance assert).
12l. **Draft base printed and validated (5 Dec, evening).** The v13 draft base printed clean in about 7 hours (old G-code: 120 mm/s travel, no lift), so the earlier lid shifts are specific to the lid, not a general fault. Box is sturdy even as a draft. The solenoid cradle fits very well in its pocket, the posts and holes line up on an old lid, the solenoid cutout fits and the solenoid seats. The key base holes did not line up with the posts on the old lid because of the 5 mm layer shift; moving the key 5 mm forward (12i) was the right move.
12m. **Board is 83.5 mm long, not 80 (5 Dec).** The corner holders on the solenoid (USB) side were 3 to 4 mm too short for the breadboard lengthways. v15: `board_l` 80 -> 83.5 with the far (JST) end fixed, so the USB-end holders and the Pico move 3.5 mm toward the solenoid; the front holders and the JST room are untouched. Right-angle USB plug now ends at y = 108.5 against the cradle cheeks at 121.5 at plug height (13 mm to spare); a straight plug would not fit. **For the printed v13 base:** cut off the two USB-end (solenoid-side) corner holders and glue them 3.5 mm closer to the solenoid, or reprint the base from v15 (the base STL differs only in those holders). The rest of the base is identical.
12n. **Key wire hole (5 Dec).** v15 adds a 6 mm through hole in the lid, centred left to right (x = 46 inner), midway between the back edge of the key base and the back wall (y = 162 inner), for the key's switch wires (Morse to text). Position is a guess: the key's terminal location is not known yet. If the terminals are somewhere awkward, drill a second hole or tell me.
12j. **Draft lid failures and the plan (5 Dec).** The v13 draft lid shifted in Y twice, reproducibly: about 5 mm at the first sparse-infill layers (z 1.4 to 1.7, 1 h 10 in) and about 17 mm near the top solid layers. The draft base ran clean past 2 h 20. Suspects: long 120 mm/s travels with no lift in the G-code (up to 180 mm per layer), infill flow of about 8 mm^3/s with the fan at 100%, or a Y-axis fault. Tests: (1) `morse_lid_v13_DRAFT_v3_zhop_kobrago_PLA.gcode`: 0.6 mm lift on travel, 80 mm/s travel, travel accel 500, 5 mm brim, infill 60 mm/s; (2) rotate the lid 90 degrees: if the shift moves to X with the part it is G-code or geometry, if it stays in Y it is the printer. Also try slicing the same STL in Orca. Printer leveling (G29) fails even from the machine, so it is left out; the saved mesh after a power cycle seems to work (first layers much better).
12h. **Plunger thread (resolved 5 Dec: M3 x 5, see 12o).** The plunger's threaded stud is finer and smaller than the key's tensioner screw, so a plain female-female M3 standoff will not join them. Measure the stud's major diameter with calipers and its pitch by counting crests over 5 mm (M2 x 0.4 = 12.5, M2.5 x 0.45 = 11, M3 x 0.5 = 10), and try it in any standoff or nut he already owns. Update 5 Dec: the key tensioner screw is 23 mm long, caliper reads about 3 mm but it is clearly thicker than M3, with about 8 crests per 5 mm, so it is probably M4 (0.7 mm pitch, about 7 crests per 5 mm); test with an M4 nut. Soviet hardware is normally metric. Coupler plan: the key end is a captured nut (M4: 7 mm across flats, 3.2 mm thick), the plunger end is a reversible split clamp with an M3 screw and nut, not epoxy (Caleb does not want a permanent bond). If it stays unknown: a printed coupler whose bottom is a blind hole epoxied onto the stud, with an M3 or key-screw nut trap at the top, needs no knowledge of the stud's thread.

12o. **v16: coupler, hex bolts, wire hole, recess depth (5 Dec, late).** Caleb measured: plunger stud M3 x 5; tensioner screw M4, 24 mm, about 20 mm below the arm; key recess 12 mm deep; spring hole about 9 mm; the two key terminals 22 mm and 65 mm from the tensioner hole. The key tensioner shaft is "3 to 4 mm proud of the recess depth", which does not match 20 mm below the arm (that puts the tip about level with the key base top, not below the recess ceiling): re-measure. `coupler` (part name; viewer part id "standoff") is a printed link, 8.4 mm round neck through the 9 mm hole, 11.6 mm head, local frame origin at the plunger face: floor 1.0, M3 nut trap 2.6 (slot opens +X), roof 1.2, stud hole 3.4, screw cavity 4.6, M4 nut trap 3.5 at 12 mm above the plunger face (slot opens -X), roof 1.2, total about 16.7 mm. The M3 nut engages 2.4 mm of the 5 mm stud, so it is for a light spring load: tighten the coupler down on the stud first, then wind the key screw into the M4 nut. Screw tip in the model is at 64.3 (z), the stud tip at 61.5. Coupler vs key base, lid, screw, stud, cradle: no overlap; it touches the plunger face by design. Lid wire hole: terminal 2 (65 mm) is over the speaker ring, so v16 has one 6 mm hole beside the key base (v16, wrong: it has to be inside the key footprint). **v16b (6 Dec): the hole is at the centre of the key base footprint**, 54.5 mm from the spring axis, between the two terminals; both wires drop through it. The old guessed hole behind the key is gone.
12p. **Hex-head bolts (5 Dec, late).** All of Caleb's fasteners are hex-head bolts, not countersunk screws. `lid_bolt_style = "recess"` (default) puts a round 10 mm counterbore 3.4 mm deep at each lid corner so a 5.5 mm socket or spanner fits and the head sits about 1.4 mm below the lid; `"proud"` leaves the plain 3.4 mm hole (head stands about 2 mm proud). Key bolts: the key base's own 7 mm countersinks seat the hex heads only partly; a plain M3 washer under each head spreads the load. M3 x 25 hex bolts: tip ends about 1.2 mm past the lid underside, through the nut: fine. Cable clamp and speaker retainer use plain through holes, so hex heads fit as they are.

12q. **v17 pincher and v18 direct mount (6 Dec).** The cradle and its friction fit are replaced. Caleb's idea (chat "Solenoid mount design"): a square pincher ring clamps the solenoid body, with bumps locating in the two 3 mm holes; rigid L-brackets with channels hang the ring from the key's two exposed terminal studs. The coupler stays. Numbers used:
- Key studs: **20 mm from the tensioner tunnel, 8.5 mm either side of the axis [M]**; the direction (toward the knob) is [A]. Stud diameter and thread [A] M3, length below the key base [A] 10 mm (please measure). The brackets need about 8.5 mm below the key base for a nut on each side of the flange.
- Ring (`part = "ring"`): opening 16.2 x 13.2 (body + 0.2), 12 mm tall, walls 5.5 (sides, bolts) and 2.5 (front/back), bumps 2.6 mm x 1.5 mm, 1.6 mm slit with an M3 clamp bolt and a slide-in nut tunnel, lug 8 mm. Four M3 x 8 side bolts (two per side, 10 mm apart) go through the brackets into slide-in nut pockets in the ring walls. [D]
- Brackets (`bracket_l`, `bracket_r`): 3 mm walls. Lengthways channel in the flange at the stud (v18: 3.6 mm wide, +-4 mm; **v18b: 4.6 mm wide, 4 mm toward the knob and 6 mm toward the ring**, so the stud can sit 16 to 24 mm from the axis and the ring can shift about +-0.8 mm sideways). Two vertical channels in each web (3.4 mm wide, +-4 mm of plunger depth travel). Flange sits 12 to 15 mm above the ring centre, between two nuts on the stud. [D]
- Lid window (`win_hw`, `win_y0`, `win_y1`): 36.4 x 47.7 mm, centred on the spring axis, front edge 28.7 mm ahead of the axis (the speaker retainer ear sits 1.1 mm further on), back edge 19 mm behind it. Rails under the key base are 8.8 mm each side. The old solenoid cutout and the wire hole are inside it. Back edge leaves 1.8 mm to the nut pockets of the back key bolts. [D]
- Collision checks (v18, nominal and ring_dz = +-4): no overlap with base, lid, board, speaker, solenoid, coupler, screw, retainer, clamp, USB, key. Ring and brackets touch where the webs meet the ring walls, by design.
- Body top stands 4 mm above the lid; the key recess allows 11 (12 deep, 1 mm margin), so +4 mm of travel is fine.
- Open: wire exit for the solenoid wires (ring has none yet), real stud length, stud direction, recess width and length, whether the lid prints cleanly (solid, rotated 90 degrees, about 6 h 7 min).

12r. **v19 side-insert nut traps (6 Dec).** Tunnel 5.8 wide x 2.8 high (`ns_w`, `nut_pocket_h`), hex end with corners on the tunnel axis. Floor `ns_floor` and roof `ns_roof` 1.2 mm. Base posts: nut at in_h - 4.0 to in_h - 1.2, tunnel to the inside of the box (+X for the left posts, -X for the right). Clamp: nut at usb_z - 4.0 to usb_z - 1.2, tunnel -Y to the block front face. Retainer ears: nut at -2.8 to 0 relative to the lid underside, tunnels 90 / 270 / 270 degrees. Key nuts: nut at 1.2 to 4.0 above the lid underside, tunnel along X, 28.5 mm to the nearest lid side face. Hardware lengths unchanged (screws M3 x 10, key bolts M3 x 25); every screw still passes its nut.

12s. **Printed v18 mount on the key (6 Dec, Caleb).** [M] The key stand-offs fit perfectly and the arms match. [M] The solenoid wires leave the **push (threaded) end**. [M] With the tape on the wires, and even without it, the ring (opening 16.2 x 13.2) was too tight: both locating bumps were shaved off, and the clamp alone then holds the solenoid snugly. [M] The nut tunnels (5.8 x 2.6) were too tight; forcing a nut in split the ring. [M] To fit the wires the solenoid sat **12 mm proud of the clamp** with the bracket travel maxed (+-4 mm vertical, 4 forward / 6 back lengthways), which was not enough. [M] With the key linked up, the mount binds: no actuation from the program, weak and clunky by hand. The old tensioner loosened a lot felt light and clicky.
12s2. **More test notes (6 Dec, 23:22, Caleb).** [M] Longest M3 screws on hand: 25 mm. [M] The solenoid pulls with decent force against a finger. [M] The solenoid return spring alone cannot lift the arm at the spring axis, but can slightly further toward the knob end of the arm, so it is marginal. [A] The original tensioner and spring probably carried part of the weight of the heavy knob end, which would explain the sag and bind once removed.
12s3. **Original spring and tensioner (Caleb, 6 Dec, 23:36).** [M] The original spring is an **extension spring** looped through a hole in the M4 screw; tightening the nut increases the spring length and tension. [M] The solenoid through hole is the only usable one, so the tensioner was removed. [M] The old spring is too small and stiff to reuse with the solenoid. [A] Arm thickness at the screw hole about 4 mm (from the M4 screw: 24 mm long, about 20 mm below the arm).
12s4. **Coupler in the tunnel (Caleb, 7 Dec).** [M] The v20b 7 mm hex looked too big in the key tensioner tunnel; wants maximum wiggle room. [A] Tunnel diameter 9 mm is a guess (`spring_hole_d`); measure it.
12s5. **Printed v20 ring (Caleb, 7 Dec, 21:04).** [M] The original v18 clamp was better; the v20 ring with the wire groove felt weak and not bigger. [M] The ring was so tight it felt like it would snap, held the solenoid by friction alone without tightening the clamp screw, and deformed the coil pack and wires a little. [D] v21 opening 18.3 x 15.3 (1 mm more each side), slit 3.6, no groove, lid window half-width 19.7.
12s6. **Printed v20 mount with photos (Caleb, 7 Dec, 21:47).** [M] Coil is 5 V. [M] Plunger rests about 5 mm extended. [M] Channel bolts were at the lower end of the slots. [M] A bracket plate snapped at its root during tightening (torsion); thin plates flex and let the solenoid wobble. [M] The self-threading M3 coupler works and needed a hex shape; only a 5 mm bolt was needed with the solenoid top flush with the tunnel. [M] The solenoid cannot be moved along the arm; the return spring is too weak to lift the arm and needs replacing with a stronger one. [D] v22: plate 4.0, rail 10, wire notch 7.0 x 2.6, channels -12 to +6.
12s9. **F1 answers (Caleb, 9 Dec 20:59).** [M] Knob stud 125 mm from the back edge of the key base (so 16 mm past the 109 mm base front edge, 77 mm from the pivot [D]). [M] Stud thread M4, hard to start a nut on (socket, not spanner). [M] Arm travel at the stud about 4 mm, can be reduced. [E] Pull force at the stud under 100 g with the tensioner removed. [M] About 4.5 (read as cm) free from the stud to the front of the box, directly over the speaker grille. [?] Knob flange diameter still the 42 mm placeholder; knob overhang 25 mm past the base front edge would only fit a knob about 18 mm across if the stud is at its centre: please measure the knob.
12s11. **F1 test fit (Caleb, 10 Dec 14:57).** [M] With the F1 plate printed and the solenoid taped on, the plunger hits the box wall both fully retracted and fully forward; the solenoid face hits the sheave mount; the tail spring jams against the wall. [M] No clamp on the solenoid is visible (it is held by zip ties and rails on the plate, not a clamp; the 3 mm mounting holes are 2 mm deep, one face only). [M] Hex heads are wider than the studs: holes right at a wall edge do not work (keep screw axes at least 7 mm from walls). [E] From his photos the tail beyond the body is 24 to 25 mm at rest (F1 assumed 35); the Ø10 spring and washer sit on the tail. [E] Push (stud) end moves out by the stroke when energised: 3 mm bare / about 7 mm with his nut and O-ring at rest, up to 13 / 17 mm energised. [D] F1b: ears 11 mm, plate under the retainer ring, line tied to the stud end by a printed tab, solenoid 14.8 mm in front of the line, post moved to y 36. [M] (10 Dec, 21:35) Stud tip 7.5 mm beyond the body at rest with nut and O-ring, nut plus O-ring about 4 mm, tail 21 mm at rest (so about 11 mm fully pulled).
12s12. **Socket room (Caleb, 10 Dec 21:48).** [M] The F1 sheave axle was too close to the plate for a socket. [D] F1b: every fastener needs a 10 mm socket corridor; plate screws at (20,24), (20,38), (62,38), (76,38) with the solenoid fitted; sheave axle screw M3 x 10 from the +Y side reached through a plate notch (tighten before the plate goes on the lid); front retainer screw ear at 260 degrees with a 10.5 mm hole in the plate. [D] Lid window under the key base done (10 Dec 22:05): 6 mm lip all round, 12.5 mm solid blocks at the four key bolts, solid annulus r 34 to 46.5 round the speaker centre (46,81) for the speaker lip and ring wall; about 23 g and 1 h saved. [?] Does more sound get out? Only if the window also opens past the key base edges (optional variant, not done); the base covers the window as it is.
12s10. **F1 modelled (9 Dec, 21:47).** [M] Knob flange 40 mm; pivot 50 mm and tensioner/spring axis 30 mm, read as from the back edge of the key base [?]. [E] Box 98 x 175 x 49.5, inner length 169; speaker and board moved back 35 mm; solenoid under the lid, front right; line 0.3 mm mono via two printed sheaves. Still to measure or confirm: [?] the 125 mm stud position again (the older model had 134), [?] which end of the plunger is the rest state and the real tail length, [?] spring hole size and key-base recess (20 x 18 assumed), [?] coil resistance, [?] the sound arms (listening test), [?] solenoid wire reach.
12s8. **Branch F1 (planned, 9 Dec).** To measure when Caleb is at the bench: [?] knob stud position along the arm and its distance past the box front edge, [?] arm travel at the stud from rest to contact, [?] knob stud thread, [?] force to lift the arm at the stud, [?] free interior space at the front of the box, [?] coil resistance. Decisions so far: line is clear nylon mono, single strand; solenoid horizontal under the lid with a bearing pulley; original tensioner spring back in.
12s7. **Dual solenoid branch D1 (9 Dec).** [D] Two bodies at 17.8 mm plunger spacing along Y, ring nominal height 24 mm, bodies 35.5 mm top, stud tip 46.5, yoke plate 41.5 to 43.5, stem top 78.5. [C] Plunger tail tip 11.5 mm below the floor top at rest (needs holes and 14 mm feet or shortened tails). [?] Coil resistance, key base hollow size, plunger rest position still unmeasured.
12t. **v20 numbers.** Ring opening 16.3 x 13.3 (`pn_tol` 0.3), side walls 6.0, no bumps, wire groove 6 x 1.2 in the -Y wall. Nut tunnels 6.1 x 3.0 (`nut_slack_w` and `nut_slack_t` 0.6). Bracket vertical channels -10 to +6 mm, stud slot 4.5 mm forward and 8 mm back of the nominal 20 mm. M3 coupler: hex 5.6 AF x 22 mm from v20c (7 AF in v20 and v20b, 16 mm long in v20), 2.8 mm bore; the screw is M3 x 25 with its head on top of the arm. All of this is [D] (design), untested.

## Open questions
- Coil voltage on the JF-0530B label; where the plunger rests in its stroke; how the long M3 screw attaches at the key arm (head or nuts) and what it does to the key spring; which wall the solenoid wires run along (v20 groove is on the -Y wall, a guess)
- Terminal blocks: distance from the far end of the board to the first block, and block size
- Heights above the breadboard top of the DAC and its JST; breadboard thickness including the foam; plug type and length for the Pico USB
- Exact snap bump positions and sizes
- Stud length below the key base (10 mm assumed) and which way they lie from the tensioner (toward the knob assumed), plus the solenoid wire exit position (v18)
- Key base underside recess width and length (20 x 18 assumed), what is inside the hollow pylon, and the real tip position of the tensioner screw relative to the recess ceiling (12o)
- Whether the wires from both terminals reach the central wire hole (v16b); only matters if the terminals are on the far side of the base
- Is anything taller than 16 mm inside the middle 46 mm circle of the board (under the speaker body)?
- Which long edge has the 10 mm terminal overhang (both sides have 18.5 mm of free wall, so either works)
12s13. **Zip ties, spring, tensioner pocket, key nuts (Caleb, 10 Dec 22:11 and 22:19).** [M] The 16 mm lid-top pocket at the tensioner position looked pointless; then [M] the key's tensioner spring is the return force, so the tensioner stays. [D] Pocket back at 10 x 4 mm. [?] Tensioner tip protrusion below the key base unmeasured. [M] Use plain nuts for the key bolts, no long channels (they jam, cannot be pried out). [D] Hex recess open to the underside, nut-thick, flush with the underside; two front bolts get a tip-clearance hole through the speaker ring wall. [M] No hard posts around the solenoid body; two small zip ties, not at the ends and not both near the middle, margin to tune the preload. [D] Ties 5 mm in from each body end, slots +-2 mm. [M] Remove the solenoid's own spring. [M] A test with stiff woven twine and two sheaves barely moved the solenoid, even with no load. [?] Does smooth braided line over one sheave move the key 4 mm? Test with the plate and tab on the bench (about 100 g on the line).
12s14. **Zip-tie slots (Caleb, 10 Dec 22:51).** [M] Slots look too close to the body ends and show no preload; wants them closer together or multiple slots. [D] Ties 22 mm apart, 4 mm from each end, continuous slots, +-3 mm slide; cannot go nearer the middle because of the sheave cheeks.
12s15. **Speaker move and tie slot (Caleb, 10 Dec 23:38).** [M] Preload does not feel like much; extend the other slot a good deal so two ties fit. [M] The key-bolt holes run through the retainer zone and have no nut traps; move the speaker, grille and retainer further along so they do not meet the mount holes, but not too far from the middle of the board; nothing is needed at the far end of the board any more. [D] Speaker +11 mm toward the back (centre y 92), key bolts 49 mm or more from the speaker centre, plain recessed nuts; tie slot A runs x 27 to 43.6. [?] Which 'elusive cut out' is meant (assumed the tensioner pocket, removed).
12s16. **Direct-drive fallback (Caleb, 11 Dec 17:36).** [M] Wants to keep a vertical, lid-mounted, no-line direct drive open as an option while printing the base now. [C] Possible without base changes at the knob stud (46, 26) with the body 2.5 mm up in a lid pocket; not at the tensioner axis (y 121). [?] Plunger tail-end attachment, arm height at the knob stud, link length about 20 mm.
12s17. **Direct-drive branch (Caleb, 11 Dec 17:46).** [M] Make a branch variant where the lid takes the solenoid in a pocket, maybe with a little simple retainer, direct drive, and a linkage to the slotted hole end of the solenoid. Pulling is easy so some slop is fine, but pressing the knob and arm by hand must not feel clunky against the linkage. Minimal and elegant, linkage strong and simple, iterate since printing it is cheap. New branch, new idea; the base is about to be printed so it must not change. [C] G1: vertical solenoid at the knob stud (46, 26), holster tube hanging from the lid, flat retainer plate with two self-tapping M3 screws, printed bail hooked under a nut on the knob stud and pinned through the slotted hole; base identical to F1b. [D] Bail rests on the nut so a hand press carries the plunger along (no lost-motion gap to knock). [?] Slot size and orientation, tail diameter, how far the knob stud sticks out under the arm, arm height at the knob stud, plunger weight.
12s18. **F1b first print (Caleb, 12 Dec 15:39).** [M] Printed the F1b lid and plate. Unclear how the nuts and bolts fit the lid standoffs and plate; only the M3 shafts show. [M] The sheave axle has no end nut and the printed thread is not a friction fit; suggests a nut on one cheek and the bolt head on the other so the sheave turns freely between them. Unsure he has M3 bolts that length. [M] The tab is far too long, longer than the viewer shows. [M] Would rather tie a fishing knot round a groove in the tab. [M] Wants countersunk plate screws so heads do not sit proud and catch the tab. [C] Tab length: print file put two tabs 9 mm apart so they fused (one is 20.8 mm). [D] F1c: nut sunk in the -Y cheek, M3 x 10 axle, grooved knot post, countersunk plate screws, ears explained in the changelog. [?] Whether Jaycar sells countersunk M3 x 10; which M3 lengths he actually has (notes say 10 and 25, hex-head).
12s19. **Ear nut flaw (Caleb, 12 Dec 17:50).** [M] Asked how the lid ears and plate connect and whether gravity makes the nut and bolt slide straight out. [C] He is right: in F1b and F1c the nut sits in a pocket at the PLATE end of each ear (open toward the plate) with the screw head on the far side of the plate, so the screw squeezes the plate between head and nut and never clamps the ear; nothing holds the nut up, so plate, nut and screw can drop out of the ears. The sheave-cheek nut, lid corner posts and key bolts are not affected (the structure is between head and nut). [D] Fixes: (a) epoxy or CA the four ear nuts into their pockets (no reprint); (b) F1d lid with the nut pocket at the TOP of each ear under a roof (reprint, about 7 h). [?] Which one he wants.
12s20. **Hardware on hand (Caleb, 12 Dec 18:29).** [M] Bunnings round-head Phillips M3 bolt-and-nut packs, no countersunk found: lengths 10, 15, 20 and 35 mm (corrects the earlier note that all his fasteners are hex-head from Jaycar; he has none from Jaycar). [D] Plate screws: M3 x 15 round head is right for F1d (heads stand about 1.7 mm proud, clear of the tab in plan). Key bolts need about 24 to 25 mm under the head: 20 is too short, 35 too long unless cut to 24 to 25 mm (hacksaw, nut threaded on first, deburr) or replaced by M3 x 25 countersunk. M3 x 10 round heads cover lid corners, cable clamp, speaker retainer (max 10) and the sheave axle.

## Mk2 concept (22 Dec 2026)

Separate from the box above. Nothing here has been measured on a real part.

- [A] DS-0420S solenoid, from retailer listings: frame 21 x 12.3 x 11.2, overall 32.5, stroke 3.5, plunger 4 dia,
  0.4 N, 420 mA at 5 V. The 5 / 6.5 mm split of the overall length above and below the frame is assumed. Mounting holes unknown.
- [A] CDM-20008 speaker (datasheet page): 20 dia x 3.1. ESP32-C3-MINI-1 16.6 x 13.2.
- [D] Footprint 52 x 110. Plate top 31 above the tray underside (feet add 2.2), tallest screw head 59.
- [D] Pivot 66 from the front, knob 12, contacts 36, spring 50, stop screw 86, tail screw and solenoid 100.
- [D] Contact gap 1.25 gives 2.25 travel at the knob and 1.42 stroke at the solenoid. Arm and knob weigh about 7 to 12 g.
- [D] 0.4 N at 34 behind the pivot is about 0.25 N at the knob, before the spring. Return force needs to be near 0.1 N.

## Mk2b concept (22 Dec 2026)

- [D] Bell crank 12 input, 6 output: plunger 2.83 for 1.42 at the key tail; crank turns 13.5 degrees.
- [D] Rest position 4 mm short of fully in (stud 9 beyond body plus 1 for a dome nut, tail 19 beyond body).
- [A] Force of the JF-0530B at that position and 5 V is not known. Sellers quote only 5 N at the end of travel at 6 V.
- [A] Plunger tail diameter 6. EC11 encoder body 12 x 13.2 x 7, M7 bushing, 6 mm shaft 20 mm above the board.

## Mk2c concept (22 Dec 2026)

- [D] Arm screw seats above the plate top: tail 13.3, spring 16.4, return stop 14.8. Insert holes 4.0 x 4.5.
- [D] Spring cap 6.8 flange, 4 spigot, in a 7.4 pocket under the arm. Spring about 6 OD x 11.
- [D] Contact recess under the plate 2.3 deep; contact tip 37.8 above the tray underside, gap 1.2.
- [D] Weight washers: two M12 (24 x 2.5) at (15, 54) and (36.5, 65).
- [A] Heat-set insert OD 4.2, length 4. M3 nut 5.5 across flats, 2.4 high. Encoder nut and bush are M7.
- [A] Key lead plug is JST SH (1 mm pitch) so it fits the 4.5 mm gap above the board.
