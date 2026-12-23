# Morse Pi box: changelog

What we changed, why, what we printed, and what did not work. Newest first inside each section.
`MORSE_MEASUREMENTS.md` stays the source of truth for real-world numbers; this file is the story.

Reconstructed on 6 Dec 2026 from the measurements file, the version headers in the .scad files, file dates and the
chat. Versions v1 and v10 to v13 are thinner than the rest because their notes were partly lost to context
compaction. If something here is wrong, tell me and I will fix it.

Viewer artifacts (one per version, where I still have the link):
v11 `HCUcwenVWxXkfNYtCBBWBG` · v12 `XTFCXBU2eNvD4VoWcwCTZD` · v13 `PZE3Xxd2M8vwpx1igFyXrD` ·
v14 `EN52tz2KnkfPrUeSQKZfc8` · v15 `YCrSyWeVZU49aMLotjGJ8f` · v16 `JTYDpUT3dZJXR2LNr6YWkz` · v18 `MaVa6zVzVCArLegGoWb7VV` · v18b `6FHGcsS4FNwraN1m2Fsv7q` · v19 `1JmapN3ZCSWxnQ2beGY5yU` · v20 `X4Ene3UNRztadxr6Vzc91G` · v20b `5hurgYmZpyfuhq2Jkz753N` · v20c `CvMhGsRDsgAu82SWBVNnTR` · v21 `Xa7TP9g5LE4t7wteRMd2po` · v22 `EKGPM4BkB1dowJsVy6bFFh` · D1 `5kiEMjNS7UhgmtbGVnhyH3` · F1 `SiA8PaaeywcV5qWPHzU9tp` · F1b `VzEEvy8PZxCtFtqfNNy5fW`
(all at claude.ai/artifact/<id>).

Every version's source, interactive viewer and preview images are archived in `history/vNN/` (see `history/README.md`).

---

## Where things stand (6 Dec 2026)

- **Printed and tested (6 Dec, late): the v18 mount.** Key stand-off fit and the arms matching the key: perfect. Ring holds the solenoid well, but it was far too tight and the nut tunnels were too tight. Linkage is clunky and the solenoid does not actuate. See "Test results" under v20 below. **v20 fixes the print problems; the linkage question is open.**
- **Print plan:** `plate_mount` **v22 STRONG** (roomier ring with wire notch, 4 mm bracket plates, two slim 22 mm M3 couplers, about 1 h 26 min) first; hold the lid and base (lid v21 is current). Ring clamp bolt M3 x 16 to 20; bracket-to-ring bolts M3 x 10 (M3 x 8 only just reaches). Do not reprint the base or lid until the solenoid adapter is settled (see v20).
- **Printed and validated:** the v13 draft base (about 7 h, clean). Cradle fits its pocket very well. The solenoid
  cutout fits and the solenoid seats. Box is sturdy even as a draft.
- **Not working yet:** the lid. Every draft lid has shifted layers toward the front of the printer, including a lid
  rotated 90 degrees, so it is not the slicing or the part's direction. See "Lid layer shifts" below.
- **Coupler (v16) works but is hard to tune** and hard-links key, solenoid and cradle (see 6 Dec).
- **v19 designed, not printed:** side-insert nut traps everywhere the bolt is the turned part (base, lid, cable clamp), on top of the v18b mount. Needs a base and lid reprint. The mount plate (v18b) is unchanged and still the first thing to print.
- **v18b designed, not printed:** direct mount (ring + L-brackets on the key studs) and a big lid window. v18b = v18 with a longer, wider stud slot in the brackets. Print `plate_mount` (ring + both brackets, about 1 h) first; the lid waits until the mount fits.
- **Still open:** slide-in nut traps in the base, countersunk lid screws instead of hex bolts.

---

## Version history

### Mk2c concept (22 Dec, evening) every fastener and fitting modelled: MODELLED only, not sliced or printed

`morse_mk2c.scad`, viewer claude.ai/artifact/SbiJteS6ztkSoumnBdFWjX. Mk2b is kept as it was. Full parts list with
prices is in the parts sheet (claude.ai/artifact/CUt4YpxSxC3BVGxCZ3DQC6).

- **Why (Caleb, 19:10):** account for all fasteners and hardware needed to build it, in the 3D view and the spreadsheet.
- **Arm and knob:** M3 x 4 heat-set inserts (3 arm, 1 knob), flat seats and a jam nut on each adjuster.
  Screws: knob M3 x 8, tail M3 x 16, return stop M3 x 20, spring preload M3 x 12.
- **Fixed:** the preload screw would have gone inside the spring without touching it. A printed spring cap now sits
  between them, in a pocket under the arm.
- **Fixed:** the three weight washers collided with each other and the encoder area. Now two M12 washers (optional).
- **Contacts:** brass M3 x 12 from below, clamp nut on top, solder lug underneath with a slot for its tail.
- **Added:** M3 dome nut on the plunger stud, encoder nut, wiring (2-pin JST SH key lead so the key unplugs, solenoid
  leads soldered), stand-alone key extras (second terminal, lugs, wires).
- **Arm material:** CNC aluminium arm is a later option (about 19 g against 9 g printed, adds about 1 g at the knob,
  M3 tapped directly, no inserts). Keeping the printed arm for prototyping. Bell crank stays printed.

### Mk2b concept (22 Dec, afternoon) flat JF-0530B, 2:1 bell crank, volume knob: MODELLED only, not sliced or printed

`morse_mk2b.scad`, viewer claude.ai/artifact/6mVtK1pnmvUnyCSxepXowa (has a slider that works the linkage). Mk2 is kept as it was.

- **Why (Caleb, 15:14):** about 25 g at the knob from the DS-0420S is too light. He asked what a bell crank version
  would look like, and about a volume encoder under the right-hand terminal knob.
- The owned JF-0530B lies flat on the tray floor under the board. Its push stud (with a dome nut) presses a printed
  crank, 12 down and 6 back, which lifts a printed pushrod under the key's tail screw. A stop screw behind the plunger
  tail, adjusted through the front wall, sets where the stroke starts. Same footprint and height as Mk2.
- EC11 encoder on the board under the right-hand knob. The key-only product keeps both terminals.
- Checked in OpenSCAD at rest and fully pulled: only expected overlaps (spring compresses, plunger moves into body).
- **Next test:** JF-0530B on 5 V, plunger 4 mm short of fully in, pushing on kitchen scales. About 80 g or more is
  plenty (knob gets about 1.25 x the reading, before friction).

- **Viewer update (22 Dec, 15:30):** added a "See-through base" tick box; the stop screw is now purple and labelled
  as separate from the plunger. Model unchanged.

### Mk2 concept (22 Dec) camelback key that works on its own, on a slim electronics tray: MODELLED only, not sliced or printed

A new design line for a possible production version, separate from the Soviet-key box. `morse_mk2.scad`, viewer
claude.ai/artifact/3XCNqXTKhVarFZgKMsuFLb, parts prices claude.ai/artifact/CUt4YpxSxC3BVGxCZ3DQC6.

- Key plate (52 x 110 x 7) doubles as the tray lid. Camelback arm on 2 x MR63ZZ and a 3 mm pin, contact bridge to two
  brass screws, two terminals, spring, return stop screw through the arm tail.
- Tray 24 mm deep with four snap clips, a DS-0420S solenoid upright under the arm tail, a custom ESP32-C3 board
  (outline only, no schematic), 20 mm speaker under a grille in the plate.
- Checked in OpenSCAD: overlaps between parts at rest and with the contact closed. Only negligible or expected ones.
- **Main risk:** the DS-0420S is rated 0.4 N, about 25 g at the knob, so the key has to be very light to tap when the
  solenoid drives it. Test one solenoid before printing anything else. The owned JF-0530B is stronger but needs to lie
  flat with a bell crank, or a taller box.

### Branch F1d (12 Dec, evening) F1c with the ear nuts moved to the top of each ear: new lid MODELLED, sliced, not printed
- **Why:** Caleb asked whether gravity would just let the nuts and bolts slide out of the ears (12 Dec 17:49). He was right. In F1b and F1c the nut sat in a pocket at the plate end of each ear, with the screw head on the far side of the plate, so the screw only squeezed the plate between head and nut and never clamped the ear; plate, nuts and screws could have dropped out together. (My earlier explanation of the ears was wrong.)
- **Fix (lid only):** each ear now has a round 6.6 mm bore from the open end up to a hex pocket under the lid underside; the lid itself is the roof. The nut is dropped down the bore (lid upside down, so gravity seats it) and the screw pulls it up against the roof, which clamps the plate to the ear. A blind 3.4 mm relief above the nut takes the screw tip (2 mm of lid skin left on top).
- **Screws:** plate screws are now **M3 x 16 countersunk Phillips (16 to 18 mm; no longer than 18)**, four of them; the F1c plate (countersinks, 3.4 mm holes) is unchanged and fits. Nuts: four M3.
- **Assembly:** lid upside down, drop a nut into each ear (wiggle it into the hex), put the plate on the ear ends, screw in from the plate side (heads flush on the plate underside). Tighten the sheave axle screw before the plate goes on.
- **Checks (all passed):** base, retainer and plate vertex sets identical to F1c; lid x screws/nuts none; lid x solenoid at rest and pushed out, tab, sheaves, line: none; lid x plate touches only (0.0); screws x plate 0.0 (touch), sheaves, solenoid, line, base, retainer, tab: none. Section render through an ear confirms nut, bore and relief. Viewer loads with no JS errors.
- **Files:** `morse_F1d_lid.stl`, `morse_F1d_lid_ROTATED90_SOLID_kobrago_PLA.gcode` (5 h 50 m, 84.6 cm3 about 105 g), `morse_box_f1d.scad`, `morse_box_F1d_viewer.html`. Viewer: https://claude.ai/artifact/V2po2YWWhge1LWn1jc8f2P
- **Stopgap without the new lid:** epoxy the four nuts into the F1c ear pockets.

### Branch F1c (12 Dec, afternoon) F1b after the first print: nutted sheave axle, knot post on the tab, countersunk plate screws: MODELLED, sliced, not printed

Caleb printed the F1b lid and plate (12 Dec). Lid, base and speaker retainer are **unchanged and still good** (geometry compared with F1b: identical). Only the plate, tab and sheave change. File: `morse_box_f1c.scad` (`history/F1c/`). The G1 direct-drive branch is separate and untouched.

- **How the ears connect (it was unclear in the model):** each of the four lid ears has a hex pocket in its free end and a blind screw hole above it. Assembly with the lid upside down: drop an M3 nut into each ear pocket, lay the plate on the ear ends, put an M3 countersunk screw up through the plate into each nut. The plate holds the nuts in. The viewer now shows the nuts and screws.
- **Plate screws are now countersunk** (Caleb: heads proud of the plate could catch the tab): 90 degree countersinks 6.6 across on the plate underside, 4 x M3 x 10 countersunk screws (4 M3 nuts in the ears as before). He owns hex-head screws only, so these need buying (Altronics H3127A M3 x 10 countersunk pozi pack of 25 is one source; Jaycar countersunk not confirmed). M3 x 8 also works.
- **Sheave axle with a nut (Caleb's idea, accepted):** the M3 x 10 screw head stays on the +Y cheek (reached through the plate notch), the screw goes through the sheave and the -Y cheek, and an M3 nut sits in a hex pocket sunk flush in the outer face of the -Y cheek (the body side, 0.9 mm clear of the body). The sheave turns freely between the cheeks; no extra distance needed. Cheek stack made 2.5 + 4.8 gap + 3.5 = 10.8 (was 3.0 + 5.0 + 3.5) so an M3 x 10 still reaches 1.8 mm into the nut (about 3 threads; the axle carries almost no axial load). Tighten finger-snug, not hard, so the cheeks do not squeeze the sheave. The old self-tapping blind hole is gone. Only M3 x 10 is needed (he had M3 x 10 and M3 x 25 hex-head from Jaycar HP0403 / HP0414 according to the notes).
- **Tab: the print file was wrong, not the tab.** `print_f_tab` placed two tabs only 9 mm apart in Y, but one tab is 20.8 mm long, so they fused into one piece 29.8 mm long (the 'far too long' tab). A single tab is 20.8 long (5 wide, 6 high): the plunger axis is 14.8 mm in front of the line leg so the solenoid body clears the sheave cheeks, and the tab bridges that offset. New print file: a tab plus a spare, 24 mm apart (verified two separate bodies).
- **Knot post instead of a hole:** the line hole and knot recess are replaced by a 5 mm round post at the end of the arm with a 1.8 mm groove (3 mm core) all round it. Tie a clinch or uni knot round the groove; the line leaves toward the sheave. The arm is now 6 mm tall like the stud boss so it prints flat on the bed (F1b's 5 mm arm hung 0.5 mm in the air).
- **Checks:** tab vs plate, sheaves, board, line: none (stud in the tab bore 2.8 mm3 as before); plate vs base, key arm, sheaves: none; plate on the solenoid body touches only; screws and nuts vs lid, base, retainer, plate: none; plate and tab are single watertight bodies.
- **Slices (Kobra Go, STRONG):** plate 45 m, 7.6 cm3 (9.4 g); tab plus spare 10 m, 1.3 cm3 (1.7 g); sheaves 6 m, 0.65 cm3 (0.8 g, unchanged shape).
- **Hardware for F1c:** 4 x M3 countersunk x 10 + 4 M3 nuts (ears), 1 x M3 x 10 hex-head + 1 M3 nut (sheave axle), zip ties, line, a washer for the stud.

### Branch G1 (11 Dec, evening) direct drive: solenoid in a lid pocket, printed bail to the knob stud: MODELLED, sliced, not printed

Asked for after the F1b line mechanism started to feel like integration hell (twine test barely moved the solenoid): a new branch of F1b with the solenoid mounted vertically in the lid and no line. **The base is identical to F1b** (same triangles, verified), so the F1b base print is not affected. Only the lid changes, plus three small parts. File: `morse_box_g1.scad` (F1b with `g1 = true`; `history/G1/`).

**Layout.** Solenoid on the knob-stud axis (inner x 46, y 26), push (stud) end DOWN, tail (slotted end) UP through the lid. Energising pulls the plunger into the coil: the push end goes down out of the body and the tail goes down toward the body, so something hanging from the tail pulls the knob stud down. The front strip of the box is empty floor, so nothing else moves.
- **Lid pocket and holster.** The body top sits 3.5 mm up into the lid (pocket ceiling 4.0 above the underside, so the skin over it is 2.0 mm). Below the lid a tube hangs from the underside (cavity 16.6 x 13.6, walls 2.2) down to 14.0 mm above the floor top, i.e. the bottom of the body. Wire windows (10 wide, 18 high) in both long walls for the leads. Tail hole 8.5 through the skin. The old F1b ears, plate and line slot are gone from the lid. It prints top-face-down like before, with no new overhangs (the holster just rises from the bed).
- **Retainer (the little simple one).** A flat plate 31.4 x 15 x 3 under the body (body sits on it) with a 10.5 hole for the nut + O-ring, held by two M3 x 10 screws that cut their own thread into Ø2.7 pilot holes in two bosses on the holster (x +-11.7). No nuts. Reaction load from pulling goes up into the pocket ceiling, so the plate only has to hold the weight.
- **Heights.** Plunger hangs 1.0 mm down from its rest limit (O-ring never bangs the body at rest). Tail tip 64.0 above the floor top (17.5 above the lid top), stud tip 5.5 above the floor at rest, 1.5 at the key's 4 mm of travel. The bare solenoid's full 10 mm stroke would bottom on the floor (52 mm3 overlap) and on the lid top (the bail), so use it on the key (4 mm), not free-running on the bench with the lid on.
- **Bail (printed link).** An upside-down U, 16 wide x 12 deep x 27.4 tall, 3.5 thick legs 9 apart (6.6 at the pin bosses). Top bar 3 thick with a 4.6 slot open to the front: the bail slides on to the knob stud from the front and sits on a nut under the arm. Pulling down pushes the nut down; a hand press just takes the nut down and the plunger hangs along with it, so no lost-motion clunk (the plunger is about the weight of a few coins). The legs straddle the tail and an M3 x 16 pin goes through both legs and the plunger slot, nut in a trap on the +X leg. The nut height on the stud is the preload / rest-position tuner, like the line was.
- **Why not a rigid hook with slop.** A stiff link would have to be fitted around the nut, and the plunger weight keeps the bail on the nut anyway, so one nut and one slot already give the slop he wanted.

**Slices (Kobra Go, white PLA, same profiles as F1b):** lid 6 h 02 m, 87.5 cm3 (about 108 g, SOLID, rotated 90); bail 14 m, 2.7 cm3 (3.4 g, STRONG, printed flat); retainer plate 10 m, 1.3 cm3 (1.7 g); fit-test coupon (holster + pocket + tail hole only) 56 m, 10.4 cm3 (13 g). Print the bail, the plate and the coupon first (about 1 h 20 m together), check the solenoid and bail fit, then the lid.

**Checks (OpenSCAD).** Solenoid at rest and at 4 mm vs base, board, Pico, speaker lip/body/magnet, retainer, clamp, USB: none. In-lid checks (done inside OpenSCAD): body none, bail none at rest and at 4 mm (touches the lid top only at the bare 10 mm), plate touching only, M3 screws interfere 17.6 mm3 in the pilots on purpose (thread cutting). Bail vs key base, arm, knob, nut, solenoid: none.

**Not measured, assumed (all parameters at the top of the G1 section):** plunger rod diameter 6, slot centre 4 mm from the tail tip, slot 3.2 wide x 6 long, which way the slot faces (the plunger can turn, the pin runs along X), knob stud sticking out 10 mm under the arm, arm height at the knob stud 84.3 (as at the tensioner), M4 nut 7 AF x 3.2, plunger weight. If the slot is narrower than 3, file it or drop to a 2.5 mm pin.

### Branch F1b (10 Dec, afternoon) F1 reworked after the first test fit: MODELLED, sliced, not printed
**What Caleb found (printed F1 plate, solenoid taped in, 10 Dec 14:57):** the plunger hit the box wall at rest and fully pulled; the solenoid face hit the sheave mount so it could not move forward; the spring jammed against the wall; no clamp was visible; hex heads are wider than the studs, so holes at the very edge of a wall do not work. He suggested letting the plate overlap the speaker retainer ring and making the lid stand-offs deeper.
**Why F1 failed (my errors):** I forgot that the push-pull plunger's stud end moves OUT by the stroke when energised (3 mm bare, 7 mm with his nut and O-ring, up to 17 mm), so with the body 2 mm from the wall it hit in both states; I assumed a 35 mm tail (the photos show 24 to 25 mm); the Ø10 spring and washer on the tail ran into the sheave B cheek; and the screw holes sat 5 mm from the walls.
**What F1b does (all modelled in `morse_box_f1b.scad`, collision-checked at rest and fully energised against base, lid, retainer, clamp, board, speaker and key: no overlaps):**
- Lid stand-offs 11 mm tall (were 5), plate underside z 26.5, top 29.5, so the whole mechanism sits low and the plate passes under the speaker retainer ring and its screw heads (about 1 mm to spare). M3 x 10 plate screws.
- The line is tied to the plunger's STUD end instead of the tail: a printed tab on the stud (against his nut and O-ring) carries the line back along the solenoid side to sheave B and up through the lid slot. Energising pushes the stud end 10 mm away from the body, which pulls the knob down. No sheave A, no line on the tail, so the tail and spring are free.
- Solenoid on the front side of the line, 14.8 mm off the knob line, body x 38 to 68, so the body and the tail clear the sheave B cheeks. Stud end and tab stay about 4 mm from the right wall at full stroke.
- The solenoid is held by two zip ties (through slots behind the body, around the front edge of the plate and under the body), two small stops at the back face and one at the front, and the sheave cheek. (It never had a clamp: the 3 mm holes in the body are only 2 mm deep, one face only.)
- All plate screws at least 7 mm from every wall: (20, 24), (20, 38), (76, 7), (76, 38).
- Front-right lid-screw post moved from y 31.5 to y 36 so the tab clears it. This changes the base (not yet printed).
**Socket pass (10 Dec, 21:50, after Caleb asked whether every fastener has socket room):** checked every fastener's socket corridor against the model. Found and fixed: (1) the sheave axle screw sat inside the solenoid body on the -Y side (no room for a head or socket there) and, as in F1, only 3 mm below the plate; now one M3 x 10 hex-head screw from the +Y side (head on the 3 mm +Y cheek, reached through a notch in the plate behind it), cutting its own thread 2.5 mm into a 3.5 mm -Y cheek, no nut; tighten it with the plate on the bench BEFORE fitting the plate to the lid (the speaker body blocks a long tool afterwards). Cheek gap is 5.0 (sheave 4.4). (2) A plate screw at (76, 7) sat directly above the tab: moved; plate screws are now (20,24), (20,38), (62,38), (76,38), each with a clear 10 mm socket corridor from below with the solenoid and tab fitted, at rest and fully energised. (3) The front speaker-retainer screw's head sits 1 mm above the plate and its socket would have hit the sheave screw head: the ear moved from 270 to 260 degrees (retainer and lid changed) and the plate has a 10.5 mm socket hole under it. Hardware for the plate: 4 x M3 hex-head x 8 or 10 (heads under the plate), 4 M3 nuts (lid ear pockets), 1 x M3 x 10 axle screw, 2 zip ties. Print files re-sliced: lid 6 h 39 m, plate 48 min, retainer 38 min (F1b base and tab unchanged).
**Printed or not:** nothing yet. Sheave B from F1 is unchanged and can be reused. The F1 lid, plate and sheave A are superseded.
**Lid window (10 Dec, 22:05, Caleb 21:48 and 21:58: "the lid is solid underneath the key, it doesn't need to be"):** the lid under the key base is now mostly open. Kept solid: a 6 mm lip under the base edge all round, a 12.5 mm square block around each of the four key-bolt holes and their nut pockets (side nut tunnels intact), and an annulus r 34 to 46.5 mm round the speaker centre, because the speaker lip clamps against the lid at r 36 to 38 and the speaker ring wall hangs from it at r 38.8 to 45. So the window is a disc segment (r < 34 round the speaker) plus a rear rectangle (y about 127 to 145, minus the corner blocks), not one pure rectangle. Lid volume 97.9 to 78.9 cm3: **about 23 g and 1 h saved (6 h 39 m to 5 h 41 m, about 98 g)**. Collision-checked against key parts, retainer, plate, solenoid (rest and energised), tab, hardware, line, speaker keep-out and clamp: none. Sound: a window under the key base is covered by the base, so it adds no sound exit by itself; the saving is mostly print time and filament. An optional variant could make the window wider than the base so sound escapes along its long edges (not done unless asked). Only the lid file changed in this step.
**Evening pass 2 (10 Dec, 22:11 to 22:35, Caleb's three points):**
- **Lid-top pocket at the tensioner position:** Caleb asked what the 16 mm round pocket in the lid top over the speaker ring was for (it was for the tip of the key's own tensioner screw, kept from F1). It cut 4 of the 6 mm of lid where the speaker lip clamps. He then said the key's tensioner spring is the return force, so the tensioner IS in use: the pocket is back but smaller, 10 x 4 mm (`f_tens_d`, `f_tens_h`). [?] How far the tensioner tip sticks out below the key base is not measured; if it is under about 2 mm the pocket can go again.
- **Key-bolt nuts, no more side tunnels:** each of the four key-bolt nuts now sits in a plain hex recess open to the lid underside, exactly nut-thick (2.4 mm, pocket 2.8), so the nut bottom is flush with the underside. No channel, nothing to jam, and it can be poked out from below. The two front bolts sit inside the speaker ring wall (r 39.8, wall r 38.8 to 45), so a nut hanging below the underside would have hit the speaker lip and gasket; recessing it solves that, and those two bolts get a 3.8 mm tip-clearance hole through the ring wall (`key_tip_relief`). M3 x 25 with a washer ends about 1.1 mm past the underside, through the whole recessed nut: fine. Nut traps elsewhere (base posts, clamp, retainer ears, plate ears) are unchanged.
- **Collision-check gap found and fixed:** importing the lid STL into the overlap checker fails silently (CGAL error), so every earlier lid-versus-X check had reported 'none' without testing. Lid checks are now done inside OpenSCAD (`part=x_lid`, `xn=<model>`, `xl.sh`). The first real run showed the plate ear at (62, 38) hanging through the speaker retainer's plane and sitting 3.6 mm into its rim (63.6 mm3). The retainer now has a 9.8 mm round notch at that ear (retainer reprint, 37 min). Re-run result: lid versus key base, key parts, retainer, plate, hardware, speaker lip and body, solenoid, tab, sheave and line: none (touching only); key nuts and bolts versus lid: none.
- **Solenoid held by two zip ties only (Caleb, 22:19):** the stops at the body's -X and +X faces are gone. Two ties sit 5 mm in from each end of the 30 mm body (20 mm apart), through long slots (4.4 + 4 mm) so the body can slide +-2 mm along the plunger. The plunger is held by the line and tab, so sliding the body sets how far into its 10 mm stroke the plunger starts: the body starts 3.6 mm further toward -X than before (stud 11.1 mm beyond the body face at rest, 6.4 mm of stroke left), adjustable from 8.4 mm to 4.4 mm of stroke left. The key needs about 4 mm. Collision-checked at rest, fully energised and at both slide limits: none.
- **Solenoid's own spring to be removed (Caleb, 22:19):** the key tensioner spring is the return force, so the solenoid spring is only extra resistance. Not modelled (no spring in the model); a physical change. Free tail then has no spring seat.
- **Caleb's worry (22:19):** a test with stiff woven twine and two sheaves barely moved the solenoid, even unloaded; he wants as much force as possible at the knob. Likely causes: twine stiffness plus friction of printed sheaves at the start of stroke, where a solenoid is weakest. Planned: smooth braided fishing line, one sheave, and the preload above so the key's 4 mm uses the strong end of the stroke. Fit-test the plate and tab (45 min) with a weight on the line before printing the 5 h 43 m lid.
- **Floating sliver on the plate (Caleb, 22:27, from the viewer):** the 10.5 mm socket hole under the front retainer screw and the notch behind the sheave cheek overlapped and left a 1.4 x 0.7 mm island of plate (a separate body, 1.2 mm3) at the back edge. The two cuts are now joined into one slot open to the back edge; the plate is one solid body (checked by splitting every F1b print STL into bodies: lid, retainer, tab and base are single bodies, the two sheaves are separate by design). Plate re-sliced: 45 min, about 9.5 g.
- **Zip-tie range widened (Caleb, 22:51: slots too close to the body ends, looked like no preload):** ties now 4 mm in from each body end (22 mm apart) in continuous slots, so the body slides +-3 mm (6 mm total) instead of +-2. Nominal body position unchanged (stud 11.1 mm beyond the face at rest, 6.4 mm of stroke left); range 8.1 to 14.1 mm beyond the face, i.e. 7.9 down to 1.9 mm of stroke left. The ties cannot move toward the middle: the sheave cheeks fill x 44 to 55 directly behind the body, so tie A lives left of them (slot x 33.2 to 43.6) and tie B right (x 55.2 to 65.6); closeness limit b - a >= 15.8 + slide range. Collision-checked at rest, energised and both slide limits: none. A second tuning handle: line length at the knob-stud nut. Plate re-sliced: 45 min, about 9.4 g.
- **Speaker, ring, retainer and sound recess moved 11 mm toward the back (Caleb, 23:38):** new `spk_dy = 11`, speaker centre y 81 to 92 (board unchanged, so the speaker is about 7 mm from the board's middle, was about 4). The two front key bolts were 39.8 mm from the speaker centre, inside the ring wall (r 38.8 to 45); now every key bolt is at least 49 mm out (49.4 front, 57.7 rear), so no bolt, nut recess or tip hole touches the ring or speaker lip, and the nuts can be plain. The key-bolt centre limits are 47 mm from the speaker centre, i.e. speaker centre y 89 to 104. Side effects, all checked: the retainer no longer overlaps the plate (retainer front edge y 47, plate ends y 43), so the plate has no socket hole or notch for the front retainer screw and the retainer needs no notch for the plate ear; the front retainer ear now sits at y 49. Speaker, lip, body, magnet and ring versus board, Pico, pins, driver, terminals, DAC, JST, capacitor, USB plug, clamp, base, plate, solenoid, tab, sheave, line and key: none. Lid versus key, retainer, plate, hardware, speaker lip and body: touching only. Window is now the speaker-round part only (a rear strip and front slivers were dropped as pointless). The tensioner pocket is gone again: the tensioner (y 121) is now 29 mm from the speaker centre, inside the open window, so the tip hangs into the opening. Lid 5 h 53 m, about 106 g; plate 46 min; retainer 38 min; base and tab unchanged.
- **Zip-tie slot A lengthened (Caleb, 23:38):** it now runs from x 27 to 43.6 (ends 2.5 mm clear of the plate ear at x 20), long enough for two ties when the body is pulled well back, with tie B (right of the sheave cheeks) dropped. The plunger's limit sets how far back the body can go: with the stud 17.5 mm beyond the face the plunger is fully out, i.e. body start x about 28, 6.4 mm further back than the nominal 34.4. At that limit the body is collision-checked clear of everything. [?] Caleb's 'elusive cut out' at the far end of the board is read as the tensioner pocket (now gone); the base has no other cut-out for the old cradle in F1b. Confirm.
- **Direct-drive fallback and the base (Caleb, 11 Dec 17:36: 'could I avoid changes to the base?'):** checked, not built. A vertical solenoid hung from the lid at the knob stud (inner x 46, y 26), push end down, pull (tail) end up to the arm, sits in the empty front strip (body footprint x 38 to 54, y 19.5 to 32.5): no overlap with the base, board parts, Pico, speaker ring or clamp. The F1b base is only walls, four corner posts, board pads, clamp block with cable hole and foot recesses, so it does not depend on the mechanism. Condition: the body must sit about 2.5 mm up in a pocket in the lid underside (3 mm skin left), because the push end then stays 5.5 mm above the floor at rest and 1.5 mm at 4 mm of key travel; hung flush it would go 1 mm into the floor at 4 mm of travel (a bare 10 mm stroke would bottom on the floor either way). Everything the base depends on must stay as in F1b: box size, in_h 40.5, post positions (front-right post at y 36), board position (stack_dy 35), key position, clamp and cable hole. Not possible without base changes: direct drive at the key's tensioner axis (y 121), because the board and Pico are under it. Open: tail-end attachment of the plunger (unmeasured), arm height at the knob stud (assumed 84.3, as at the tensioner), a roughly 20 mm rigid link from the tail tip to the arm. Check model: `direct_drive_check.scad`.
- **Checker fix:** the `c_board` collision part had its breadboard slab unplaced (at the origin), so board checks through it were not testing the real slab; the individual placed board parts were always right. Fixed in the scad; the speaker, ring and retainer (after the 11 mm move), plate, solenoid and direct-drive model were re-checked against the placed parts: no overlaps.
**Print files:** `morse_F1b_lid_ROTATED90_SOLID` (5 h 53 m, about 106 g, with the window, flush key nuts and the speaker moved back, below), `morse_F1b_plate_STRONG` (45 min, about 9.5 g, zip-tie mount below), `morse_F1b_tab_STRONG` (6 min, two tabs, about 1 g), `morse_F1b_base_DRAFT` (6 h 56 m, about 101 g). Retainer is unchanged from F1.
**Confirmed by Caleb (10 Dec, 21:35):** stud tip 7.5 mm beyond the body with nut and O-ring on, nut plus O-ring about 4 mm, tail 21 mm at rest. The model now uses these (tab bore 0.5 mm deeper, plunger 58.5 mm long). At full stroke the plunger spans x 27 to 85.5 and the tab reaches x 87, 5 mm from the right wall (inner width 92). Viewer: https://claude.ai/artifact/VzEEvy8PZxCtFtqfNNy5fW

### Branch F1 (9 Dec, 21:47) single solenoid, hidden nylon line: MODELLED, sliced, not printed
Distinct branch off D1 (`morse_box_f1.scad`, `f1 = true`; D1 and v22 code paths are still in the file). Viewer `SiA8PaaeywcV5qWPHzU9tp`.
- **Caleb (21:24):** "Lets model it. Knob is 40 mm. Pivot is at 50 mm from far end of knob edge, tensioner tunnel at 30 mm." Read as: pivot 50 mm and spring/tensioner axis 30 mm from the back edge of the key base [?, please confirm the reading]. Knob flange 40 mm (was a 42 placeholder).
- **Layout:** the solenoid is hidden under the lid in the front-right corner, lying along X with the pull end (cross hole) pointing at the middle of the box. The line leaves the plunger cross hole, goes round **sheave A** (vertical axle, 180 degree turn), runs along X to **sheave B** (horizontal axle, quarter turn) and then straight up through a 2.4 x 12 mm slot in the lid to the knob stud. Energising pulls the plunger into the body and drags the knob down. The key spring returns the plunger through the line (it only pulls). Line tied permanently to the knob stud (M4, hard to get a nut onto: tie it under a washer, nut finger tight, or a drop of superglue) and to the plunger cross hole.
- **Everything hangs from the lid on one printed plate** (3 mm, screws up into four 5 mm ears under the lid, M3 nuts in the ears). The plate carries the solenoid body (rails and two zip-tie slots), sheave A's axle (boss) and two cheeks for sheave B. Nothing in the base holds the mechanism, so tuning is done with the lid off the box: change where the line is tied, or the zip ties.
- **Speaker and board slid back 35 mm** (`stack_dy`) so the whole stack sits under the key base and the front strip (about 45 mm deep) is free for the solenoid and pulleys. Inner length 169 (box 98 x 175 x 49.5). The lid has no speaker window and no grille any more: sound goes through four recess arms on the underside of the lid (4 mm deep, closed below by the speaker lip and ring wall) with 4 x 9 mm slots through the 2 mm skin, either side of the key base. **Acoustics unproven**, needs a listening test: tape over the slots and compare.
- **Lid-screw post moved:** the front-right post is now at y 31.5 (was 5) because the solenoid and plate use the corner. The plate is notched around every post. The speaker retainer ears are rotated (270, 30, 150 degrees) because of the new tensioner pocket.
- **Lid cuts:** line slot at the stud, tensioner pocket (16 mm dia, 4 deep, lid top at the spring axis) for the original tensioner back in, 8 mm key stud holes (key studs back on the lid with nuts), a 6 mm key wire hole at the back of the key base.
- **Collision checked (mesh intersections):** plate, sheaves, solenoid and line vs base, lid, retainer, clamp, speaker, Pico and every board part, and the key (base, arm, hardware, knob): only intended contacts (plate on the solenoid body, line on the sheaves and stud). Found and fixed two overlaps with the front lid-screw posts (post moved, plate notched). The full c_board union overlaps the base by the same amount as in D1 (board bumps and holders; each board part checked on its own is clean).
- **Dimensions used [E unless noted]:** pivot 50 mm [M], spring axis 30 mm [M], knob 40 mm [M], stud 125 mm from the back edge [M] (the old model had the knob 134 mm out: please re-measure, the lid slot is 12 mm long to forgive 5 mm either way), stud 26 mm from the front inner wall, line 0.3 mm mono. Solenoid JF-0530B 58 mm plunger, tail beyond the body 25 to 35 mm [E, depends on which end is the rest state].
- **Lever:** the stud is 77 mm from the pivot and the old spring axis 18 mm on the other side, ratio 4.3. About 1/4.3 of the force the tail position needed; with under 100 g at the stud there is margin.
- **Print (draft profile, Kobra Go):** `morse_F1_base_DRAFT` 6 h 56 m (long bridging warning, same as D1), `morse_F1_lid_ROTATED90_SOLID` 6 h 28 m (100% rectilinear, 2 perimeters, rotated 90 degrees on the bed, same as the earlier solid lids; slicer warns of stability issues, check the first layers). **Do not print `morse_F1_lid_DRAFT` (10% gyroid): it was sliced by mistake and is superseded**, `morse_F1_plate_STRONG` 51 m, `morse_F1_retainer_STRONG` 38 m, `morse_F1_sheaves_STRONG` 16 m (2 x A, 2 x B; two spare). Base and lid are both reprints (about a day).
- **Hardware:** 4 x M3 x 8 (plate to ears), 4 M3 nuts in the ears, M3 x 12 + nut (sheave A axle), M3 x 16 + nut (sheave B axle), zip ties, 0.3 mm clear mono, a washer for the stud. Sheaves are printed; no bearings needed (a printed sheave on a M3 screw is what the model assumes).
- **Not checked / untested:** line friction and stretch (mono stretches: preload and re-tie), the 3 mm plate and 5 mm ears under repeated pulls, the sound arms, tail length and rest state of the plunger, solenoid wire reach to the driver terminals (16 cm leads, right front), and the viewer was not looked at in a browser (cannot render it here). Preview image `history/F1/F1_mechanism_from_below.png`.

#### Earlier F1 notes (planned stage, 9 Dec, 20:20 and 20:59)
- **Caleb:** D1 is parked ("put a pin in this"); the push approach looked elegant, but two bodies cannot enter the key base. New branch: one solenoid pulls the knob end down with clear nylon fishing line, hidden. Line tied tight to the plunger and secured under a nut on the knob stud (the knob has a stud sticking through the arm; thread not yet known, he will check). The original tensioner spring goes back in on the other side, and the plunger should still be preloaded. If the line does not work, the stud gives a solid linkage instead. Wants the solenoid hidden: mounted sideways with a small pulley, mounted to the box lid rather than the key base. Worry: tuning and tightening, because the solenoid is no longer part of the lid design. "String is easier to reason about." Goal: seamless and elegant, no giant solenoid under the knob.
- **Caleb, 9 Dec 20:59 (answers):** stud is 12.5 cm from the far (back) end of the key base; thread is M4 and hard to get a nut onto (needs a socket, not a spanner), so the line should stay on the knob end when the lid comes off; arm travel about 4 mm and easy to reduce; pull force at the stud under 100 g with the tensioner out (he is right, it is a pull force, not a lift); about 4.5 (cm, as read) free to the front of the box, but directly over the speaker grille, so the speaker and solenoid positions have to change and the lid and base probably need reprinting. Asked how important the speaker holes are, and whether a speaker cavity in the lid with channels around the key base would save lid area. Short on time and cannot order parts in, so local shops only.
- **Lever check [D]:** pivot 48 mm and stud 125 mm from the back edge, so the stud is 77 mm from the pivot; the old spring axis (30 mm) is 18 mm the other side. Pulling at the stud needs about 1/4.3 of the force the old tail position needed.
- **Open before modelling (some now answered above):** where the knob stud sits (the knob overhangs the front edge by 25 mm, so a vertical line from the stud lands outside the box), arm travel at the stud, stud thread, box interior free space for an 80 to 90 mm horizontal solenoid, coil resistance.

### Branch D1 (9 Dec) dual solenoid: two solenoids, one yoke, same lid window (PARKED 9 Dec 20:20)
Distinct branch off v22 (`morse_box_d1.scad`, `dual = true`; `dual = false` gives the v22 single mount back). Lid unchanged (v21). Viewer `5kiEMjNS7UhgmtbGVnhyH3`.
- **Caleb (9 Dec, 13:31):** take a shot at two solenoids that work in the same lid window: the clamp supports two, and the coupler joins both plungers. A distinct branch, trying something different. Also wants versions of the artifacts saved so he can download and compare visuals across the whole project.
- **What it is:** a double ring (two v22 rings back to back along Y, sharing a 2.5 mm wall, each with its own slit, clamp bolt and wire notch, slits pointing out at both ends); plunger axes 17.8 mm apart along Y. Longer bracket plates (4 mm) with one bolt row per pocket (two per side, 17.8 mm apart). A **yoke**: a 2 mm plate that sits on both plunger studs (M3 nut on top of each, stud holes oversize 4.2 mm so the yoke lines the plungers up before the clamps are tightened), with a 5.6 mm hex stem rising from its middle through the 9 mm key base hole to the arm, where the same 25 mm M3 screw as before threads into it (15 mm of bite). Both plungers pull one stem, so pull and return spring force both double.
- **Why it hangs so low:** a 58 mm plunger, a 40.5 mm box and the key base hollow (assumed 20 x 18 mm, unmeasured) leave no room for two bodies to rise into the key base. The bodies would also hit the bracket flanges that hold the key studs. So the bodies hang entirely under the lid (top 35.5 mm above the inner floor, 11 mm below the lid top), only the yoke (inside the lid window, z 41.5 to 43.5) and the stem go up. The key base needs no change at all.
- **The cost: the plunger tails.** The tails then end 11.5 mm below the floor top at rest and 3 mm lower when pulled in, so the base needs two 9 mm holes through the floor (`base_d1`, the floor-pocket remnant is gone) and the box needs **14 mm feet** (`plate_feet`, glue into the existing 12 mm foot pockets) so the tails clear the table. Or shorten the tails by about 12 mm (hacksaw or Dremel; irreversible).
- **Collision checked:** double ring vs brackets at -2, 0 and +6 mm, brackets, ring, bodies, yoke and studs vs base_d1, lid, board, Pico, speaker and the key (base, arm, accessories): only the intended touching contacts, plus the screw threading into the stem bore (11.7 mm3, by design).
- **Slots:** ring nominal height 24 mm above the floor, channel travel -10 to +6. The bodies slide in the rings, so set the plunger rest height by where you clamp them.
- **Assembly order (important):** fit the yoke on both studs first with the clamps loose and the nuts finger tight, then tighten the nuts, then the ring clamp bolts. The yoke lines the two plungers up.
- **Hardware:** 2 x M3 nuts (yoke), 2 x M3 x 16 to 20 (ring clamps), 4 x M3 x 10 (bracket bolts, two per side; M3 x 8 only just reaches), the long M3 screw, 4 feet 14 mm tall.
- **Electrical (not checked, needs your multimeter):** two coils in parallel on the one driver, a flyback diode across each, and a supply that can feed both. Coil current is 5 V divided by the coil resistance; double it. Check it against the driver's rating and the USB supply.
- **G-code (draft profile):** `morse_D1_plate_mount_STRONG` (double ring, both brackets, yoke; 4 perimeters, 100 % infill) 2 h 10 m; `morse_D1_feet` 29 min; `morse_D1_base_DRAFT` (tail holes) 6 h 56 m. The yoke is a 37 mm tall hex stem printed upright on its plate.
- **Untested guesses:** the yoke strength, the 4.2 mm hole fit, and whether two solenoids really double the force at your gap. Run the weight test on one solenoid first.

### v22 (7 Dec, night) stiffer bracket plates, wire notch, longer channels
- **Caleb (7 Dec, 21:47), printed v20 ring + brackets (photos):** the channel bolts had bottomed out at the lower end of the slots, partly because the clamp could not go higher on the solenoid body where the wires are; widening the gap where the clamp bolt goes would give the wires a natural channel. The bracket plates the clamp mounts to are too thin: he snapped one off cleanly at the root during tightening (torsion, not compression), and the thin plates flex and let the solenoid wobble, so it misaligns and binds. The second set of bolts is not in yet because this was still the old tight ring. The self-threading coupler works (hex shape was needed); only a 5 mm bolt was needed because the solenoid top is flush with the key tensioner tunnel. It binds less than before. **Coil is 5 V. The plunger rests about 5 mm extended**; mounting the clamp higher on the body would let him tune that. The return spring is still too weak to lift the arm, and the solenoid cannot be moved along the arm for more leverage, so he wants a stronger spring that is cheap and quick to get.
- **Bracket plate (web and rail) 4.0 mm thick** (`brk_wt`, was 3.0). About 2.4 times stiffer in bending. 4.0 is the most the lid window allows: outer face 19.15 from the axis against the 19.7 half-width window (the key screw holes sit at 21.5, so the window cannot grow). Flange stays 3.0 (the key stud nuts need it). **Rail 10 mm tall** (was 8), a longer joint between the plate and the flange where the snap happened.
- **Wire notch in the ring:** a 7.0 mm wide, 2.6 mm deep notch at both end faces, opening up the slit (`pn_wnotch_w`, `pn_wnotch_d`). The wires can sit in it with the clamp closed (about 4 mm of notch is left after closing the slit 3 mm). Both ends have it, so the ring can go either way up. The nut tunnel is untouched (it starts 3.05 from the middle, the notch 3.4).
- **Channel travel -12 to +6** (was -10 to +6), 2 mm more at the lower end where it bottomed out.
- **Hardware:** M3 x 8 still reaches the ring nut (about 2.2 mm of the 2.4 mm nut) but only just; M3 x 10 is better. Ring clamp bolt M3 x 16 to 20 as in v21.
- Lid unchanged from v21 (window 19.7). Everything else as v21.
- Collision checked with the ring at -12, nominal and +6: only the intended ring-to-bracket contact; nothing touches the base, lid, board, Pico, speaker, solenoid, stud, screw or coupler.
- G-code (draft profile): ring 30 min, brackets 17 min each, plate_mount 1 h 15 m. **`_STRONG` versions use 4 perimeters and 100 % infill** (brackets 20 min, plate 1 h 26 m); print the brackets from those. Plate layers lie flat along the plate, so the plate-to-flange bend is the weak line; the 4 mm plate and the taller rail are the fix, and an angled bend or a different print orientation is the next thing to try if it snaps again.
- Viewer: `EKGPM4BkB1dowJsVy6bFFh`.

### v21 (7 Dec, evening) roomier ring, no wire groove, wider slit, wider lid window
- **Caleb (7 Dec, 21:04), printed v20 ring:** the original (v18) clamp was better. The v20 one with the wire channel feels too weak and does not actually seem bigger (it was only 0.1 mm bigger). Asked for the clamp to be **1 mm bigger on all sides**. It is so tight it feels like it will snap, and it holds without tightening the clamp screw because of the friction. It is clamping the coil pack and the wires too tightly and deforming them a little. An image of the mount was to follow.
- **Opening 1 mm bigger on every side** (`pn_grow` 1.0): 18.3 x 15.3 mm, was 16.3 x 13.3. About 1.15 mm of clearance per side around the 16 x 13 body, so the wires and tape have room and nothing is squeezed.
- **Wire groove removed** (`pn_wire_d = 0`). It cut the -Y wall, which is the hinge the clamp bends on, from 2.5 to 1.3 mm, which is why the v20 ring felt weak. Side walls stay 6.0 mm (the nut tunnels need them).
- **Slit 3.6 mm wide** (was 1.6) so the clamp bolt can still take up the extra slack. Rough estimate, not tested: each side wall moves in about 0.35 mm per mm the slit closes, so closing it about 3 mm grips, while an untightened ring is a loose fit that does not squeeze the coil. **Needs a longer clamp bolt: M3 x 16 to 20** (the old slit needed about M3 x 12). If you only have M3 x 25, it still works but sticks out of the nut side by about 5 mm.
- **Lid window half-width 19.7 mm** (was 18.2): the bigger ring puts the bracket webs at 18.15 mm from the axis, so the old window would leave about 0.05 mm. The window front, back and the nut tunnels in the lid are unaffected. **If the lid with the 18.2 window is already printed, the brackets will rub on it**; the lid v21 G-code is ready, but hold the lid until the solenoid adapter is settled.
- Everything else as v20c (slim 22 mm coupler, long channels, no bumps, 0.6 mm nut tunnel slack).
- Collision checked with the ring at nominal, -10 and +6: only the intended ring-to-bracket contact; nothing touches the base, lid, board, speaker, solenoid, key, retainer, clamp or USB plug.
- G-code (draft profile, no G29): ring 32 min, brackets 15 min each, `plate_mount_v21` (ring, both brackets, two couplers) 1 h 16 m, lid solid rotated 90 degrees 6 h 3 m.
- Files committed to the morse_box folder and `history/v21` (scad, viewer HTML, ring top preview).

### v20c (7 Dec, early morning) slimmer coupler, two on the mount plate
- **Caleb (7 Dec, 06:23):** the coupler still looks quite large in the key tensioner tunnel; wants as much wiggle room as possible, so thinner. Also wants the coupler on the same print as the solenoid mount plate (he will reprint those parts).
- Coupler hex **5.6 mm across flats (6.5 across corners), was 7 (8.1)**; bore 2.8 (was 2.7) so the 1.4 mm wall at the flats does not split when the screw cuts its thread. In a 9 mm hole that leaves about 1.25 mm all round (was 0.45). **The 9 mm tunnel diameter is a guess**; please measure it.
- Everything else as v20b (22 mm long, 25 mm screw, head on top). The v20b `plate_mount` already carried one coupler at its right end; v20c carries **two** (one spare in case a thread strips). Plate fits the bed (about 160 mm wide).
- The coupler touches only the solenoid, the stud and the screw. G-code: coupler 6 min, `plate_mount_v20c` (ring, both brackets, 2 couplers) 1 h 14 m. Use these in place of the v20b ones.
- If 5.6 is too thin to hold its thread: raise `m3c_af` to 6.2, or print with 4 perimeters. A metal M3 coupling nut (about 10 mm) would be slimmer still.

### v20b (6 Dec, 23:50) coupler lengthened for 25 mm screws
- Only the M3 coupler changes: **22 mm long** (was 16), `m3c_h`. Screw head on top of the arm, thread hanging down into the coupler. With a 25 mm screw, an assumed 4 mm arm and a washer, the screw tip sits about 20 mm below the arm underside, so about 15 mm of it threads into the coupler. If the arm is 8 mm thick, still about 11 mm.
- The coupler top (about 78.5 mm) stays 2.9 mm under a nut on the arm underside. The coupler and screw touch nothing but each other, the stud and the solenoid; the screw ends 4 mm into the arm by design in the model.
- Because the screw threads into the coupler by a variable amount, the screw depth adjusts the plunger rest height, which takes some load off the long vertical channels.
- G-code: `morse_coupler_m3_v20b` 12 min; `morse_plate_mount_v20b` (ring, both brackets, coupler) 1 h 13 m. The v20 plate has the 16 mm coupler; use the v20b one.
- **Caleb's answers (23:36):** the original tensioner was removed because the solenoid's through hole is the only usable one. The original spring is an **extension spring looped through a hole in the M4 screw; tightening the nut increases its length and tension**. The old spring is too small and stiff to reuse here. The solenoid's own spring was meant to replace it. Screw head goes on top. Caleb is intrigued by cutting the head off and using a nut like the original design.
- Spring advice given: preload with a spacer washer first (reversible, same effect as stretching); stretching a compression spring raises its force at a given length but not its rate and cannot be undone; a second identical spring cannot nest with the first and would have to sit on its own axis; check the spring does not coil-bind at the end of the stroke.
- Head-off idea: with a slot cut in the top and a nut and washer above the arm, the screw can be driven from above and locked, so the rest height adjusts without reaching into the box. Not designed; a plain head over a washer, with a nut and washer under the arm, is the simplest first try.

### v20 (6 Dec, late night) fixes from the printed v18 mount, M3-to-M3 coupler
**Test results from Caleb (printed v18 / v18b mount on the key, 6 Dec, 22:58):**
- The mount holds the solenoid in place pretty well.
- The solenoid wires exit the **push side** (the threaded end). Caleb taped them against the body, which makes the fit tighter. Even without the tape the ring was **way too tight**: both locating bumps had to be shaved off to get it on without breaking it. With the snug fit the clamp alone works fine, so **no bumps**.
- The slide-in nut tunnels were **too tight on the ring part that meets the arm channels**; pushing a nut in **split the print** a little. They need extra margin.
- **Key stand-offs work perfectly. The arms match very nicely.**
- Because of where the wires are, the solenoid has to be mounted **taller in the clamp** and it barely fits. The channels need to be **much longer**. Travel is maxed out just to make it fit. The solenoid top face sits **12 mm proud** of the clamp.
- The whole system is so tight that it binds. With the old tensioner loosened a lot, the key was very light and clicky. The mount has none of that clean feel: no actuation at all from the program, and even pressing the key by hand feels weak and clunky. It needs a lot more clean travel.
- Caleb's proposal: lose the coupler to the M4 screw and use a thin, long M3 thread instead. He has no way to join the solenoid's M3 thread to another M3 (could print an M3-to-M3 coupler), and wonders whether the nuts are a problem in general.

**More results from Caleb (6 Dec, 23:22):**
- The longest M3 screws he has are **25 mm**. The long-screw link needs roughly 30 to 40 mm as drawn (about 24 mm from the plunger face to the arm underside, plus engagement), so either buy longer screws or make the coupler taller.
- The solenoid has **decent force against a finger**.
- Everything felt tight and bound up as mounted. His guess: the original tensioner took some of the weight of the heavier knob end off.
- Spring test: the solenoid's own return spring, pushing the arm at the spot where the solenoid mounts (the spring axis), **lacks the force to lift the arm**. A tiny bit further toward the far (knob) end of the arm it **has enough**. So the spring is only marginally short: it needs a bit more force or a bit more leverage. He asked whether to add a bigger spring or strengthen this one.

**What v20 changes (ring, brackets, coupler, nut tunnels; the base and lid only pick up the tunnel slack):**
- **Ring:** locating bumps removed (`pn_bumps = false`). Opening +0.1 mm (`pn_tol` 0.3). A 6 x 1.2 mm **wire relief groove** in the inside of the -Y wall (`pn_wire_w`, `pn_wire_d`); it is a guess which wall the wires run along, so move it if they run on another. Side walls 5.5 to 6.0 mm so the tunnel keeps a 1.2 mm inner web and a 1.8 mm outer wall.
- **Nut tunnels, everywhere:** `nut_slack_w` and `nut_slack_t` of 0.6 mm (tunnel 6.1 wide x 3.0 high for a 5.5 x 2.4 nut). Was 5.8 x 2.6 on the ring and 5.8 x 2.8 in v19. This applies to the ring side bolts, the ring clamp bolt, and every v19 tunnel (base posts, clamp block, retainer ears, key-bolt nuts). v19 base and lid G-code are superseded by v20; the v19 tunnels had only 0.3/0.4 mm of slack.
- **Bracket channels:** vertical channels now **-10 to +6 mm** around the nominal ring height (was +-4); lengthways stud slot **4.5 mm forward, 8 mm back** (was 4 and 6). The flange runs a little past the web to carry the longer slot. The web reaches down to match. Forward travel stops at the lid window and the retainer ear; backward is limited by the ring (keep the ring raised no more than about 3 to 6 mm when the stud is at the far back).
- Collision checked with the ring at nominal, -10 and +6: only the intended ring-to-bracket contact; nothing touches the base, lid, board, speaker, solenoid, key, retainer, clamp or USB plug.
- **New `coupler_m3`:** hex 7 mm across flats (8.1 mm corners, passes the 9 mm spring hole), 16 mm long, one 2.7 mm through bore. The plunger stud (5 mm) screws into the bottom, a long M3 screw into the top, and both cut their own thread into the plastic, so **no nut sits in the load path**. Drill the bore out to 2.5 if too tight, 2.9 if too loose. `link_style = "m3"` shows it with a placeholder 8 mm engagement and a screw up to the key arm (viewer only); `link_style = "m4"` brings back the v16 coupler.
- G-code (draft profile, no G29): ring 33 min, brackets 14 min each, coupler 9 min, `plate_mount` (ring + brackets + coupler) 1 h 9 m; base 6 h 56 m; lid solid rotated 90 degrees 6 h 5 m. No `plate_all` this time (it would carry the lid).

**Thoughts on the linkage (not decided, not printed):**
- Agreed that nuts in printed traps are a problem for the linkage. Each nut sits in a pocket with a little slack, plus thread backlash, so every captured nut adds lost motion; with a stroke this short, that is the clunk. The ring and base nuts are static loads and are fine.
- A long thin screw also bends a little, so it forgives the small sideways error between the solenoid axis and the key arm's arc, instead of binding like a rigid coupler through the 9 mm hole. Also removes the M4 coupler head's rubbing on the hole.
- Metal alternative if the printed thread is not good enough: an M3 coupling nut or M3 female-female standoff (10 to 15 mm) from a hardware or electronics shop.
- **Spring options (not built):** (1) keep the key's own spring and tensioner in the loop, since it already balances the knob and is adjustable (needs knowing how the spring and the M4 screw are arranged); (2) a stiffer spring in parallel with the solenoid's own, for example a compression spring around the exposed plunger between the body top and a printed flange on the coupler (needs the spring size, and the wires leave that end); (3) strengthen the solenoid's own spring, if it sits outside the coil, with a stiffer spring of the same size or a spacer washer for preload; (4) a little more leverage by attaching slightly further toward the knob, which would mean drilling the key base, so not recommended. 25 mm screws: a taller coupler (parameter `m3c_h`) can make them reach, once the attachment at the arm is known.
- **Not yet known and needed:** how the long M3 screw attaches at the key arm (head on top with a washer, or a nut either side) and what it does to the key's spring (the M4 screw sets its tension). Screw length is about M3 x 30 to 40 mm (about 24 mm from the plunger face to the arm underside plus engagement); not confirmed.
- **Worth ruling out before more printing:** (1) the coil voltage printed on the JF-0530B (these come in 5, 12 and 24 V versions; at 3.3 or 5 V on a 12 V coil the pull is a fraction of its rating); (2) where the plunger rests in its stroke (pull force rises sharply as the gap closes, so at rest the plunger should be only a few mm from the end of its stroke, not at the far end); (3) a bench test: coil powered, mount off the key, does the plunger pull in with a finger load?
- **Reprints:** hold the base and lid until the adapter is settled. The window and the ring and bracket envelope depend on it, and the lid is a 6 h print. The base's nut traps and the empty cradle pocket can wait for one reprint covering everything.

### v19 (6 Dec, night) side-insert nut traps throughout, no glue
- Every nut that used to drop in from one face (and fall out again) now slides in sideways along a tunnel with a roof or floor, so it stays put with the bolt out. Tunnel width 5.8 mm (nut 5.5 across flats), height 2.8 mm, hex end with its corners on the tunnel axis so the nut cannot spin.
  - **Base lid-screw posts (4):** tunnel toward the inside of the box, 1.2 mm roof under the lid. Lid screws now go through the roof.
  - **Cable clamp block (2):** tunnel to the front face of the block, 1.2 mm roof under the bar.
  - **Speaker retainer ears in the lid (3):** tunnel through the ear, 1.2 mm floor under the nut (the retainer plate closes it). The ear at 90 degrees points outward (+Y), the ears at 210 and 330 degrees point at the front (-Y), because outward they face the walls with no room for a nut.
  - **Key bolt nuts in the lid (4):** tunnel along X to the nearest side face of the lid (28.5 mm long), 1.2 mm floor. **A 5.8 x 2.8 mm slit shows on each side of the lid.** `key_nut_style = "press"` brings back the old drop-in pockets (no slits, nuts need a dab of glue).
  - Already side-loaded: the ring (side bolts, clamp bolt) and the coupler (both nuts). Not changed: key stud nuts (the studs are fixed to the key, so a captured nut cannot be turned).
- Because the nut sits 1.2 mm deeper, screw reach was checked: lid screws M3 x 10 and clamp screws M3 x 10 still pass the whole nut; retainer screws still max 10 mm; key bolts M3 x 25 still go through the whole nut (tip 1.6 mm below the lid underside).
- Geometry checked by slicing the model at the tunnel height (images in `history/v19/`). Only material was removed, so collisions cannot get worse. The lid is 1.8% lighter.
- Print notes: roofs and floors bridge a 5.8 mm tunnel, nothing needs support. Push a nut in with a flat tool or a spare bolt. If a nut slides back out when the part is tilted, a drop of glue at the mouth or a bit of tape fixes it.
- G-code (draft profile, no G29): `base_v19_DRAFT` 6 h 55 m (2 perimeters, 10% gyroid), `lid_v19_ROTATED90_SOLID` 6 h 5 m, `plate_all_v19_SOLID` 7 h 1 m (lid + ring + both v18b brackets).

### v18b (6 Dec, night) longer, wider stud slot in the brackets
- Only the two brackets change (ring, lid, base unchanged). Stud slot was 3.6 mm wide, +-4 mm. Now **4.6 mm wide, 4 mm toward the knob and 6 mm toward the ring**
  (stud range 16 to 24 mm from the spring axis). Forward is limited by the lid window front edge and the speaker retainer ear, backward by the web and ring.
- Width: 1.6 mm wider than the stud, so the ring can shift about +-0.8 mm sideways. The 5.5 mm nut still bears on both slot edges.
- Collision check: brackets touch the ring (by design) and nothing else. Bracket volume 1756 mm3.
- G-code (draft profile, 0.3 mm layers, 3 perimeters, 30% gyroid, no G29): brackets about 14 min each, `plate_mount` 59 min, `plate_all` solid 7 h 17 min (lid + mount parts).
- The v18 G-code files for the brackets and `plate_all` have the old slot; use the v18b ones. `ring` and `lid` v18 files are still current.
- Nut-trap status: only the ring has slide-in nut traps (side bolts, clamp bolt). The base, lid posts, cable clamp, speaker retainer and key nuts are still press-fit.
  Converting the base needs a reprint (Caleb already agreed to redo it). The key nuts cannot be side-inserted, they sit inside the lid.

### v18 (6 Dec, evening) direct solenoid mount: ring, L-brackets, big lid window
- The cradle is gone. The v17 pincher grows into a **ring** that clamps the solenoid body, hung from the key's two terminal studs by two rigid **L-brackets**.
  Rigid and adjustable instead of flexible: one lengthways channel in each flange (stud end) and two vertical channels in each web, with M3 bolts
  into slide-in nut pockets in the ring walls. The vertical channels set the plunger depth (+-4 mm), the flange channel the position along the key (+-4 mm).
- Why: the flexible-arm idea (v17 chat) would let the solenoid's reaction force eat stroke. Meccano-style slots keep it stiff and still tunable. Nut traps
  cannot be used at the stud end, because the studs are fixed to the key and a captured nut cannot be turned, so each stud has a loose nut either side of the flange.
- Lid: one **window** (36.4 x 47.7 mm) under the key base replaces the old solenoid cutout and the wire hole. The key base covers it, rails 8.8 mm either side
  stay under the key. The lid is printed solid, so it stays stiff. The lid is about 9% less volume and about 6 h 7 min solid (it was 7 h 38).
- Ring changes from the v17 fit-test: side walls 3 to 5.5 mm, lug 10 to 8 mm (so the ring passes through the window).
- Caught on the way: the first window front edge cut through one ear of the speaker retainer ring on the underside of the lid. Moved back 4.3 mm, flange shortened to match.
- New parts: `ring`, `bracket_l`, `bracket_r` (print flat on the web face). Base, coupler, retainer, clamp unchanged. The base still has the cradle pocket; it is just empty now.
- Not decided: wire exit for the solenoid wires, stud length (10 mm assumed), recess width and length.
- G-code (no G29): ring 31 min, brackets 15 min each, lid solid rotated 90 degrees 6 h 7 min.
- One-bed plates (added later the same evening): `plate_mount` (ring + both brackets, about 1 h) and `plate_all` (lid turned 90 degrees + ring + both brackets, solid, about 7 h 18 min, 40 layers because the small parts are 12 mm tall). Combining saves handling, not time: the lid alone is 6 h 7 min.

### v17 (6 Dec, draft) pincher fit-test, direct-mount idea begins
- Caleb's idea (from the "Solenoid mount design" chat): drop the cradle and coupler; clamp the solenoid with a small
  printed **pincher** and hang it from the key base directly, so the key, solenoid and cradle are no longer one
  alignment chain. The attachment point is about 18 mm from the arm pivot, so the swing costs under 0.1 mm sideways.
- First step only: `part = "pincher"`, a fit-test ring that clamps the 16 x 13 mm solenoid body at the mounting-hole
  height. Two locating bumps (2.6 mm, 1.5 mm tall) go into the 3 mm holes, opening 0.2 mm over the body, a 1.6 mm slit
  with an M3 clamp bolt and a **slide-in nut tunnel** (open at the lug tip) closes it. 22 x 28 x 12 mm, prints upright, about 17 min.
- Not done yet: arms and plate that join the pincher to the key studs (needs stud size and thread), slide-in nut traps in
  the base, countersunk lid corners. Base, lid and coupler are unchanged from v16b.

### v16b (6 Dec) wire hole moved into the key footprint
- The 6 mm wire hole was beside the key base, outside its footprint, which is wrong (the hole has to be under the base).
  It is now at the centre of the key base footprint, midway between the two pairs of key bolts. That is 54.5 mm from
  the spring axis, between the two terminals (22 and 65 mm).
- Lid only. Base, cradle, coupler and everything else are identical to v16. No new viewer; the viewer for v16 is
  otherwise accurate apart from this hole.
- Caught on the way: my first edit silently put the hole at the front edge (a variable used before it was defined,
  which OpenSCAD treats as zero). The lid volume gave it away, so I checked the top view before sending anything.

### v16 (5 Dec, late) coupler, hex-bolt recesses, wire hole
- Plunger stud confirmed M3 x 5; tensioner screw confirmed M4, 24 mm, about 20 mm below the arm; key base recess
  12 mm deep (width and length still assumed 20 x 18); spring hole about 9 mm; key terminals 22 mm and 65 mm from the
  tensioner hole.
- New printed **coupler** replaces the 15 mm female-female M3 standoff: round neck 8.4 mm through the 9 mm hole, 11.6 mm
  head, side-loaded M3 nut trap (bottom, on the stud) and M4 nut trap (top, for the screw). `part = "coupler"`.
- Lid corners get a 10 mm round counterbore, 3.4 mm deep, for hex-head bolts (`lid_bolt_style = "recess"`).
- Wire hole moved: one 6 mm hole in the right margin beside the key base, level with the first terminal. The second
  terminal (65 mm) is over the speaker, so no hole there. **Wrong: it was outside the key footprint; fixed in v16b.**
- Why: Caleb bought bolts and nuts, not screws, and the standoff could not join an M3 stud to an M4 screw.
- Base STL identical to v15.
- **Outcome (6 Dec):** the coupler works but is hard to tune; the recess is too narrow for a driver. Both are being
  reconsidered (see below).

### v15 (5 Dec, evening) board length, wire hole
- `board_l` 80 to 83.5. The real breadboard is 3 to 4 mm longer than the corner holders allowed. The far (JST) end stays
  put; the two USB-end holders move 3.5 mm toward the solenoid.
- First wire hole (6 mm, behind the key base). It was a guess and was replaced in v16.
- Base differs from v13 only in those two holders. Caleb can cut and re-glue them on the printed base or reprint.
- Right-angle USB plug clears the cradle cheeks by about 13 mm (plug end y 108.5, cheeks y 121.5).

### v14 (5 Dec) key moved, right-angle USB
- With the real key on the printed lid, the spring tube sat about 5 mm toward the back of the solenoid cutout. The base
  was already printing, so the **key moved**, not the cradle: `spring_u` 35 to 30, `spk_over` 4 to -1, `in_l` pinned so
  the box stays 173 mm long. Base, cradle and box size unchanged. Cost: the grille loses its rearmost holes (22 to 15
  of 37 kept).
- USB plug redrawn as right-angle (`plug_len` 22 to 14), cable leaving to the right toward the clamp.
- First attempt moved the cradle instead, which would have meant reprinting the half-printed base. Caught and redone.
- The cutout itself had printed at its designed size, so this was a `spring_u` measurement error, not a layer shift.

### v13 (4 Dec) hardware list, retainer bore
- Speaker retainer bore widened (`spk_lip_w` 3 to 2: the lip is bitten by 2 mm). The 70 mm bore touched the sloped
  shoulder behind the lip.
- `pocket_clear` 0.3 to 0.2 after the pocket test (plate dropped in with slack).
- Hardware list written down (M3 nuts x 13, lid bolts, key screws M3 x 25, Jaycar codes).
- This is the version of the **base that was printed**.

### v12 (4 Dec) cradle becomes its own part
- The cradle prints on a 2 mm plate and is glued into a pocket in the floor (`cradle_separate = true`). Makes the base
  printable without the cradle and lets the cradle be reprinted alone. Cradle is identical to the printed v11 test.

### v11 (4 Dec) cradle fixes
- Cheek gap 13.4 to 16.4 mm (solenoid is 16 mm across); tab slot 1.2 to 1.5 mm (ooze bridged the gap on test 1).
- Cradle test 2 worked: the solenoid fits and the pins hold it. One pin hole did not exist on the real solenoid, so
  Caleb drilled it by hand.

### v10 (3 Dec) measured board details
- Breadboard snap bumps (1 mm, DAC-side edge and the far end), corner holders with 9 mm legs, real terminal blocks.
- Every stand-in is its own viewer part with a toggle; Pico W is the real STEP mesh.
- Cradle test 1 printed. The flexing tabs came out, but the gap was too narrow (see v11).

### v9 (2 Dec) nut traps everywhere
- No screw cuts its own thread in plastic any more: hex nut pockets in the four lid posts, two cable clamp screws,
  three speaker retainer ears and the four key screws.
- Measured: solenoid holes 3 mm and 2 mm deep; board 16 mm at the centre, 22 mm at the edges. Box 49.5 mm tall.

### v8 (2 Dec) pivot axis fixed
- The key arm tilts about X, so the solenoid has to rock about X. v6 and v7 pivoted about Y by mistake. Cheeks moved to
  the left and right, each with a thin flexing tab and a small pin. Pins are smaller than the holes so the body floats
  about +-0.6 mm.

### v7 (2 Dec) split linkage
- Standoff 15 mm (tensioner screw about 18 mm below the arm). Linkage split into stud, standoff and screw parts.
- Solenoid assumed to have holes on one face only (turned out wrong, see v8).

### v6 (2 Dec) solenoid through the lid
- Full rectangular hole in the lid so the solenoid body rises into a recess in the key base underside. No rod: one
  standoff joins stud and tensioner screw.

### v5 (2 Dec) direct vertical drive
- Solenoid stands upright under the spring hole, hard link up to the arm. No tilt, sliding pin or guide.
- Board centred with 14+ mm of free wall; speaker 76 mm lip-clamped by a retainer.

### v4 (2 Dec) real key measured
- Speaker moved to the knob end, cable leaves through the back wall, clamp built into the back-right corner.
- Tilted solenoid with a sliding pin was tried and dropped in v5.

### v3 (2 Dec) real key dimensions
- Key base 109 x 54 x 18, hole pattern 98 x 43, countersunk 4 / 7 mm; M3 x 25 key screws into nuts under a 6 mm lid.

### v2 (1 Dec) low-profile prototype
- 45 mm tall rounded box with a speaker strip, chamfered edges. Key dimensions were placeholders.

---

## What did not work (and why)

| When | What | Why / lesson |
|---|---|---|
| 3 Dec | First cradle test jammed at the thin tabs | Orca defaults for the Kobra preset: 220 C, 6 mm retraction, about 1,400 retractions. Re-sliced with 205 C, 4 mm retraction, 12 mm minimum travel before retract. |
| 3 Dec | Cradle test 1 did not fit the solenoid | Cheek gap 13.4 mm vs 16 mm solenoid. Fixed in v11. |
| 4 Dec | Retainer touched the speaker shoulder | Bore too tight (70 mm). Widened in v13. |
| 4 to 5 Dec | Auto-level (G29) fails on the machine | Left out of the G-code; the saved mesh after a power cycle works. A failed run does not overwrite the saved mesh; only M500 writes it. |
| 5 Dec | Press-fit nut traps are inconsistent | One was too tight (needed a hammer), the others fell out when inverted. Idea: slide-in traps (under discussion). |
| 5 Dec | First v14 attempt moved the cradle | Would have forced a base reprint. Moved the key instead. |
| 5 Dec | Draft lid layer shifts, repeatedly | See below. |
| 6 Dec | Coupler works but is fiddly | Margins are tiny (M4 nut vs 9 mm hole and 12 mm recess), and the coupler locks key, solenoid and cradle into one alignment problem. |

### Lid layer shifts (open)
- v13 draft lid (old G-code, 120 mm/s travel, no lift): shifted about 5 mm at 1 h 10 (z 1.4 to 1.7, first sparse-infill
  layers) and about 17 mm near the top solid layers (z 5.3 to 5.9). Failed again in the same place on a second try.
- Re-sliced with 0.6 mm lift, 80 mm/s travel, 500 mm/s2 travel acceleration, 5 mm brim, 60 mm/s infill: still failed.
- Rotated the lid 90 degrees (v14, v15, v16 G-code): shift stayed toward the front of the printer, so it is **not** the
  slicing or the part's direction. The first rotated attempt was bigger, about 3 cm.
- The base ran 7 h clean over a similar range of bed travel, and has the same bottom chamfer, so it is not a plain
  mechanical Y-axis fault and not the chamfer.
- What the lid has that the base does not: large sparse (10% gyroid) layers and a solid roof over them.
- Next test: `morse_lid_v16_ROTATED90_SOLID_kobrago_PLA.gcode` (100% rectilinear, about 7 h 38 m). If that also shifts
  at the same height, the printer's Y axis is the suspect.

---

## Printing and settings log

- Printer: Anycubic Kobra Go, 220 mm bed, Bowden, cached auto-leveling (G29 left out), Anycubic white PLA.
- Slicing: PrusaSlicer 2.7.2 CLI with settings copied from Caleb's Orca start/end G-code (no G29). Draft overrides:
  0.3 mm layers, 0.2 first layer, 2 perimeters, 10% gyroid, 3 top and 3 bottom layers.
- Old settings (base print): 120 mm/s travel, no lift, no brim. v3 settings: travel 80, lift 0.6 mm, retract before
  travel 4 mm, travel acceleration 500, 5 mm brim.
- Printed so far: cradle tests v10 and v11, retainer, cable clamp, pocket test, v13 base (clean), several draft lids
  (all shifted), v16 coupler (works, hard to tune).

---

## Decisions pending

1. ~~Mount the solenoid directly to the key base~~ done in v18 (ring + L-brackets); needs a print test and the stud length.
2. ~~Slide-in nut traps where there is a free face~~ done in v19, slack increased in v20 (needs the base and lid reprint, on hold). Decide whether the slits on the lid sides are acceptable (or switch the key nuts back to press-fit).
2b. **Solenoid link (open):** M3 coupler plus long M3 screw vs the M4 tensioner. Needs the arm-end attachment, coil voltage, and plunger rest position (see v20).
3. Lid corners: switch to countersunk screws (Caleb to buy) and drop the recess; optional plugs.
4. Key terminals: which side of the key base they face, to place the wire hole properly.
5. Key recess width and length (20 x 18 mm assumed) and the real tip position of the tensioner screw.
6. Reprint the base from v15 or cut and re-glue the two USB-end holders.
