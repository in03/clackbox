# Designing the box

The case is 98 × 175 × 49.5 mm, printed in white PLA and drawn in [OpenSCAD](https://openscad.org). The key bolts to the
lid and everything else sits inside.

It took about 35 numbered revisions, from 1 to 22 December 2026. The box itself was the easy part. Most of the time went
on getting a small solenoid to move the key reliably, with a speaker and circuit board in the same space.

<p align="center">
  <a href="https://in03.github.io/clackbox/f1b.html"><img src="box-f1b.png" alt="The F1b box design, exploded: key, lid, solenoid line, board, speaker and base" width="520"></a>
  <br><sub>F1b, exploded. <a href="https://in03.github.io/clackbox/f1b.html"><b>Open the interactive 3D viewer</b></a>.</sub>
</p>

In the viewer, drag to rotate and scroll to zoom. **Explode** and **Section cut** under *View* show the inside, and the
*Parts* list hides or shows each piece. The key, board and speaker are simple shapes of about the right size.

## Versions

Each one opens in the 3D viewer. There is also a [page with all of them](https://in03.github.io/clackbox/).

| Version | Date | Idea | Result |
|---|---|---|---|
| [v2](https://in03.github.io/clackbox/v02.html) | 1 Dec | Low, flat prototype with a placeholder key | The key size and tail height were still guesses. |
| [v16](https://in03.github.io/clackbox/v16.html) | 5 Dec | Solenoid in a cradle, linked to the arm by a printed coupler | Too hard to fit together. There were too many linked parts, and the cradle was the weak one. |
| [v22](https://in03.github.io/clackbox/v22.html) | 7 Dec | Lid mount: solenoid in a printed ring, on brackets from the key's studs | Sounded good, but did not have the force to move the arm from that position. |
| [D1](https://in03.github.io/clackbox/d1.html) | 9 Dec | Two solenoids and one yoke, for more force | Never tested. The plunger tails were too long and poked through the base. |
| [F1b](https://in03.github.io/clackbox/f1b.html) | 10 Dec | One solenoid in the base, pulling the key with a fishing line over a sheave | Final design. |
| [G1](https://in03.github.io/clackbox/g1.html) | 11 Dec | Direct drive: solenoid upright in the lid, printed link to the key's knob stud | Sliced but never printed. Uses the F1b base. |
| [Mk2c](https://in03.github.io/clackbox/mk2c.html) | 22 Dec | Key printed from scratch, with the solenoid better placed | Not tested. It might become a fully printed version later. |

F1c and F1d are small fixes to F1b from its first print. They add a nut to the pulley axle and a knot post to the tab,
countersink the plate screws, and move the nuts so they cannot fall out.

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

## Problems along the way

| Problem | What happened next |
|---|---|
| Draft lids shifted 5 to 17 mm partway up the print. Re-slicing, rotating and slower travel did not fix it, but the base printed cleanly. | Later lids were printed solid and turned 90 degrees, and the F1b lid came out well. I never found the cause. |
| The first cradle test jammed on thin tabs after about 1,400 retractions. | Lower temperature and shorter retraction. |
| Press-fit nut traps were either so tight they needed a hammer, or loose enough to drop the nut. | Traps the nut slides into from the side, then plain hex pockets. |
| The v16 coupler worked, but the key, solenoid and cradle all had to line up within very small margins. | Mounted the solenoid straight to the key (v18). |
| The printed v18 mount was too tight, the linkage was clunky and the solenoid did not move the key. A bracket also snapped when tightened. | Thicker plates and a looser ring helped, but it still did not have the leverage. Replaced with fishing line. |
| The first fishing line test hit the box wall. The plunger's threaded end moves out when it fires, and the real tail was shorter than modelled. | Measured the part and modelled both ends of the travel. |
| Stiff twine and printed pulleys had so much friction that the solenoid barely moved. | Smooth braided line, with the plunger preloaded so the key uses the strong end of the stroke. |
| Nuts holding the plate could fall out of their pockets during assembly. | F1d clamps each nut against the lid. |
| Two tabs placed 9 mm apart on the print plate fused, because each was 20.8 mm long. | Check the parts are separate before slicing. |

## Files

OpenSCAD and STL files are in [`hardware/`](../hardware/). The 3D viewers are the HTML files in
[`site/box/`](../site/box/). They load three.js from a CDN, so they need an internet connection.
