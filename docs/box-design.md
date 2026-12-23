# Designing the box

The case is 3D printed in white PLA and modelled in [OpenSCAD](https://openscad.org). It is **98 × 175 × 49.5 mm**,
with a vintage telegraph key bolted to the lid and everything else (Pico W, amplifier, speaker, solenoid) inside.

It took **about 35 numbered revisions in three weeks** (1 to 22 December 2026) to get there. Most of the trouble was
not the box. It was getting a small solenoid to move a real key lever reliably, in a space that also had to hold a
speaker and a circuit board.

<p align="center">
  <a href="https://clackbox.trevatt.co/box/f1b"><img src="box-f1b.png" alt="The F1b box design, assembled and exploded: lid, base, key, board and speaker" width="100%"></a>
  <br><sub>F1b, assembled and exploded. <a href="https://clackbox.trevatt.co/box/f1b"><b>Open the interactive 3D viewer</b></a>.</sub>
</p>

In the viewer, drag to orbit, scroll to zoom, and use **Explode** and **Section cut** under *View* to look inside.
The *Parts* list shows or hides each piece. The key, board and speaker are stand-ins: simple shapes of the right size.

## Variants you can look at

Each one opens in the same 3D viewer. There is also a [gallery page](https://clackbox.trevatt.co/box/).

| Variant | Date | The idea | What happened |
|---|---|---|---|
| [v2](https://clackbox.trevatt.co/box/v02) | 1 Dec | Low, flat prototype with a placeholder key | Fine for a first look. The key's size and the tail height were guesses. |
| [v9](https://clackbox.trevatt.co/box/v09) | 2 Dec | Real key, measured board and solenoid holes, a nut trap on every screw | Its descendant, the v13 base, printed clean (about 7 hours) and held up. |
| [v22](https://clackbox.trevatt.co/box/v22) | 7 Dec | Solenoid clamped in a printed ring, bolted straight to the key's studs | Printed in earlier forms: too tight, the bracket snapped, the linkage bound. v22 stiffened it, but this approach was superseded. |
| [D1](https://clackbox.trevatt.co/box/d1) | 9 Dec | Two solenoids and one yoke, for more force | Parked. Two solenoid bodies would not fit under the key, and the plunger tails would have poked through the floor. |
| [**F1b**](https://clackbox.trevatt.co/box/f1b) | 10 Dec | One solenoid hidden under the lid, pulling the key through a fishing line | The design the later work built on. Its lid and plate were printed and test-fitted. |
| [G1](https://clackbox.trevatt.co/box/g1) | 11 Dec | Direct drive: solenoid vertical in the lid, printed link to the key's knob stud | Modelled and sliced, not printed. Side branch of F1b with the same base. |
| [Mk2c](https://clackbox.trevatt.co/box/mk2c) | 22 Dec | A smaller, slimmer concept with every fastener modelled | Concept only: not printed or bench tested. |

F1b was followed by F1c (after the first print: a nut on the sheave axle, a knot post on the tab, countersunk plate
screws) and F1d (nuts moved to the top of each lid ear so they cannot fall out). They are small refinements, so only
F1b is hosted.

```mermaid
flowchart LR
  v2["v2: first prototype"] --> v9["v9: measured parts, nut traps"]
  v9 --> v13["v13: first clean base"]
  v13 --> v16["v16: printed coupler"]
  v16 --> v22["v18 to v22: ring and brackets"]
  v22 --> D1["D1: two solenoids (parked)"]
  v22 --> F1["F1: hidden line"]
  F1 --> F1b["F1b: after test fit"]
  F1b --> F1c["F1c, F1d: after first print"]
  F1b --> G1["G1: direct drive"]
  F1b -.-> Mk2["Mk2: slimmer concept"]
```

## What went wrong

| Problem | What it taught |
|---|---|
| **Layer shifts on the lid.** Several draft lids shifted layers by 5 to 17 mm partway up. A re-slice, a 90 degree rotation and slower travel did not cure it, and the base ran 7 hours clean. | Later lids were printed 100% solid and rotated 90 degrees, and the F1b lid came out well. The root cause was never pinned down. |
| **Slicer defaults.** The first cradle test jammed on thin tabs after about 1,400 retractions. | Lower the temperature and shorten retraction before blaming the design. |
| **Press-fit nut traps.** One was so tight it needed a hammer, and others fell out when the part was turned over. | Side-insert traps, then plain hex pockets nut-thick and open to the underside. |
| **A coupler that locked everything together.** The v16 coupler worked, but it tied the key, solenoid and cradle into one alignment problem with tiny margins. | Mount the solenoid directly to the key instead (v18). |
| **The direct mount, printed.** The ring was far too tight, the nut tunnels too tight, the linkage clunky, and the solenoid did not move the key. Later a bracket plate snapped at the root when tightened. | Thicker plates and a roomier ring helped, but the whole approach was later swapped for a line. |
| **Forgetting where the plunger goes.** The first F1 test fit failed: the push-pull plunger's stud end moves *out* by its stroke, so it hit the box wall at rest and when pulled. The model also assumed a 35 mm tail (the real one is about 21 to 25 mm). | Model every moving part at both ends of its travel, and measure the real part. |
| **Friction.** A test with stiff twine and printed pulleys barely moved the solenoid, even unloaded. | A solenoid is weakest at the start of its stroke. Use smooth braided line and preload the plunger so the key uses the strong end. |
| **Loose nuts.** In F1b and F1c the nuts holding the plate sat in pockets where gravity could drop plate, nuts and screws together. | F1d clamps each nut against the lid itself. |
| **A silent checker.** Importing the lid mesh into the overlap checker failed quietly, so every earlier lid check had reported "no collision" without testing anything. | Run collision checks inside the CAD file, and make sure a check can fail. |
| **A print file that fused two parts.** Two tabs were placed 9 mm apart but each was 20.8 mm long. | Check each print plate as a set of separate bodies before slicing. |

## Where the files are

The OpenSCAD source and print files for the box are not in this repository yet. The viewers above are
self-contained HTML files kept in [`site/box/`](../site/box/); they load the three.js library from a CDN, so
they need an internet connection the first time.
