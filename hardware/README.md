# The box, in 3D

OpenSCAD source and STL files for each design. Each folder has the latest version of that
design, and older revisions are in [`history/`](history/).

To print one, use [`f1-line-drive/`](f1-line-drive/). It is the final design.

| Folder | Version | How it moves the key | Status |
| --- | --- | --- | --- |
| [`f1-line-drive/`](f1-line-drive/) | F1b mechanism, F1c / F1d fixes | Solenoid in the base pulls braided fishing line over a pulley | **Final.** F1c and F1d are small fixes to F1b |
| [`g1-direct-drive/`](g1-direct-drive/) | G1 | Solenoid upright in the lid, pushing the arm directly | Sliced, never printed |
| [`d1-dual-solenoid/`](d1-dual-solenoid/) | D1 | Two solenoids | Never tested. The tails were too long and stuck out through the base |
| [`v22-lid-mount/`](v22-lid-mount/) | v22 | Solenoid in a printed ring, on brackets from the key's studs | Not enough force where it met the arm |
| [`v16-cradle/`](v16-cradle/) | v16b | Solenoid in a cradle, linked to the arm through a coupler | Too hard to fit together, and weak at the cradle |
| [`mk2-concept/`](mk2-concept/) | Mk2c | Key printed from scratch, with the solenoid better placed | Not tested. Might become a fully printed version later |

You can look at them in the browser with the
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
They are working notes, so file paths in them point to the
original working folder.
