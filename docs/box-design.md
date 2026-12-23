# Designing the box

The case is 3D printed in white PLA and modelled in [OpenSCAD](https://openscad.org). It is **98 × 175 × 49.5 mm**,
with a vintage telegraph key bolted to the lid and everything else (Pico W, amplifier, speaker, solenoid) inside.

It took **about 35 numbered revisions in three weeks** (1 to 22 December 2026) to get there. Most of the trouble was
not the box. It was getting a small solenoid to move a real key lever reliably, in a space that also had to hold a
speaker and a circuit board.

<p align="center">
  <a href="https://in03.github.io/clackbox/f1b.html"><img src="box-f1b.png" alt="The F1b box design, exploded: key, lid, solenoid line, board, speaker and base" width="520"></a>
  <br><sub>F1b, the final design, exploded. <a href="https://in03.github.io/clackbox/f1b.html"><b>Open the interactive 3D viewer</b></a>.</sub>
</p>

In the viewer, drag to orbit, scroll to zoom, and use **Explode** and **Section cut** under *View* to look inside.
The *Parts* list shows or hides each piece. The key, board and speaker are stand-ins: simple shapes of the right size.

## Variants you can look at

Each one opens in the same 3D viewer. There is also a [gallery page](https://in03.github.io/clackbox/).

| Variant | Date | The idea | What happened |
|---|---|---|---|
| [v2](https://in03.github.io/clackbox/v02.html) | 1 Dec | Low, flat prototype with a placeholder key | Fine for a first look. The key's size and the tail height were guesses. |
| [v16](https://in03.github.io/clackbox/v16.html) | 5 Dec | Solenoid in a cradle, linked to the arm by a printed coupler | Far too hard to integrate. The mechanical chain was long and complex, and too weak at the cradle. |
| [v22](https://in03.github.io/clackbox/v22.html) | 7 Dec | Lid mount: solenoid in a printed ring, on brackets from the key's studs | Good in theory. In practice it could not move the arm: where it acted, leverage worked against it. |
| [D1](https://in03.github.io/clackbox/d1.html) | 9 Dec | Two solenoids and one yoke, for more force | Never tested. The plunger tails were too long and poked through the base. |
| [**F1b**](https://in03.github.io/clackbox/f1b.html) | 10 Dec | One solenoid in the base, pulling the key with a fishing line over a sheave | **The final design.** |
| [G1](https://in03.github.io/clackbox/g1.html) | 11 Dec | Direct drive: solenoid upright in the lid, printed link to the key's knob stud | Modelled and sliced, never printed. A side branch of F1b with the same base. |
| [Mk2c](https://in03.github.io/clackbox/mk2c.html) | 22 Dec | All-printed key, reusing the lid mount with a better placement | Untested concept. Could become a fully 3D printed variant one day. |

F1c and F1d are small fixes to F1b from its first print: a nut on the sheave axle, a knot post on the tab,
countersunk plate screws, and nuts moved to the top of each lid ear so they cannot fall out.

```mermaid
flowchart LR
  v2["v2: first prototype"] --> v13["v13: first clean base"]
  v13 --> v16["v16: cradle and coupler"]
  v16 --> v22["v18 to v22: lid mount"]
  v22 --> D1["D1: two solenoids (never tested)"]
  v22 --> F1["F1: fishing line"]
  F1 --> F1b["F1b: final"]
  F1b --> F1c["F1c, F1d: print fixes"]
  F1b --> G1["G1: direct drive (never printed)"]
  v22 -.-> Mk2["Mk2: all-printed concept"]
```

## What went wrong

| Problem | What it taught |
|---|---|
| **Layer shifts on the lid.** Several draft lids shifted layers by 5 to 17 mm partway up. A re-slice, a 90 degree rotation and slower travel did not cure it, and the base ran 7 hours clean. | Later lids were printed 100% solid and rotated 90 degrees, and the F1b lid came out well. The root cause was never pinned down. |
| **Slicer defaults.** The first cradle test jammed on thin tabs after about 1,400 retractions. | Lower the temperature and shorten retraction before blaming the design. |
| **Press-fit nut traps.** One was so tight it needed a hammer, and others fell out when the part was turned over. | Side-insert traps, then plain hex pockets nut-thick and open to the underside. |
| **A coupler that locked everything together.** The v16 coupler worked, but it tied the key, solenoid and cradle into one alignment problem with tiny margins. | Mount the solenoid directly to the key instead (v18). |
| **The direct mount, printed.** The ring was far too tight, the nut tunnels too tight, the linkage clunky, and the solenoid did not move the key. Later a bracket plate snapped at the root when tightened. | Thicker plates and a roomier ring helped, but it still lacked leverage where it met the arm, so a line replaced it. |
| **Forgetting where the plunger goes.** The first F1 test fit failed: the push-pull plunger's stud end moves *out* by its stroke, so it hit the box wall at rest and when pulled. The model also assumed a 35 mm tail (the real one is about 21 to 25 mm). | Model every moving part at both ends of its travel, and measure the real part. |
| **Friction.** A test with stiff twine and printed pulleys barely moved the solenoid, even unloaded. | A solenoid is weakest at the start of its stroke. Use smooth braided line and preload the plunger so the key uses the strong end. |
| **Loose nuts.** In F1b and F1c the nuts holding the plate sat in pockets where gravity could drop plate, nuts and screws together. | F1d clamps each nut against the lid itself. |
| **A silent checker.** Importing the lid mesh into the overlap checker failed quietly, so every earlier lid check had reported "no collision" without testing anything. | Run collision checks inside the CAD file, and make sure a check can fail. |
| **A print file that fused two parts.** Two tabs were placed 9 mm apart but each was 20.8 mm long. | Check each print plate as a set of separate bodies before slicing. |

## Where the files are

The OpenSCAD source and STL files are in [`hardware/`](../hardware/), with print settings for the final design.
The 3D viewers are self-contained HTML files in [`site/box/`](../site/box/), published with GitHub Pages. They load
the three.js library from a CDN, so they need an internet connection.
