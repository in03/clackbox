# The box, in 3D

Every design that was tried, with its OpenSCAD source and STL files. About 35 numbered
revisions happened between 1 and 22 December 2026. Only the latest of each family gets a
folder; the earlier revisions are in [`history/`](history/).

**Printing one? Use [`f1-line-drive/`](f1-line-drive/).** It's the final design.

| Folder | Latest | How the key is worked | Status |
| --- | --- | --- | --- |
| [`f1-line-drive/`](f1-line-drive/) | F1b mechanism, F1c / F1d fixes | Solenoid flat in the base pulls a braided fishing line over a sheave | **Final.** F1b was the final variant; F1c and F1d fix its print file, nuts and screws |
| [`g1-direct-drive/`](g1-direct-drive/) | G1 | Solenoid upright in the lid, pushing the arm directly | Modelled and sliced, **never printed** |
| [`d1-dual-solenoid/`](d1-dual-solenoid/) | D1 | Two solenoids | **Never tested.** The tails were too long and poked through the base |
| [`v22-lid-mount/`](v22-lid-mount/) | v22 | Solenoid in a printed ring, on brackets from the key's studs | Good in theory, **not enough force**: where it met the arm, leverage worked against it |
| [`v16-cradle/`](v16-cradle/) | v16b | Solenoid in a cradle, linked to the arm through a coupler | **Dropped.** Too hard to integrate, and the long mechanical chain was too weak at the cradle |
| [`mk2-concept/`](mk2-concept/) | Mk2c | All-printed key; reuses the lid-mount idea with a better placement | **Concept only, untested.** Might become a fully 3D printed variant one day |

To look around them without installing anything, use the
[3D viewers](https://in03.github.io/clackbox/).

## Using the files

- **`.stl`** files are ready to slice. There's no G-code, since it depends on your printer.
- **`.scad`** files are the source ([OpenSCAD](https://openscad.org/)). Set `part = "..."`
  near the top to render one piece.
- `pico_mesh = false` draws the Pico as a plain box. It only affects the preview, not the
  printed parts.
- A folder only has the parts that differ or were exported. Render anything else from
  its `.scad`.
- The box was designed around one particular key and a JF-0530B solenoid. Measure yours
  before printing.

## History

[`history/`](history/) holds the earlier `.scad` revisions, the
[changelog](history/CHANGELOG.md) and the [measurements](history/MORSE_MEASUREMENTS.md).
These are working notes written as things happened, so file paths in them refer to the
original working folder.
