# BrainFuck

Hyprland + Quickshell. A desk for code, evidence and the human body.

## Install

Already wired into this repo: `modules/desktop/brainfuck.nix` (system) and
`home/desktop/brainfuck/default.nix` (user). Rebuild, reboot, then pick Hyprland
on the login screen. Edit the files here and rebuild, `~/.config` is read-only.

If something does not appear, run `qs -c brainfuck` in a terminal and read the log.
If the atlas says `module "QtQuick3D" is not installed`, the Quick 3D package is missing
or not on QML2_IMPORT_PATH.

## Keys

| Key | Opens |
| --- | --- |
| Super D | App runner (`=` math, `>` command, `:` panel) |
| Super Tab | Anatomy atlas: Explore, Name it, Find it |
| Super I | Case files |
| Super M | Morgue: time-of-death lab |
| Super B | Bench: Brainfuck and resistor drills |
| Super W | Wallpapers: Wallhaven, saved, local |
| Super V | Clipboard |
| Super Shift C | Colour picker |
| Super A | Control centre |
| Super / | Every shortcut |

## Design notes

- Colour is built in OKLCH: tinted neutrals, a warm ivory text ramp, one accent. All text colours pass WCAG AA on panels.
- The default theme is operating-theatre green, the complement of blood red, so tissue reads clearly.
- The morgue is a simplified teaching model of lividity, rigor and cooling. Real estimates vary widely.

## Credits

- Anatomy: BodyParts3D, (c) The Database Center for Life Science, CC BY 4.0.
  Meshes merged and simplified; lungs exist in the source only as airways and vessels.
- Cholera map data: the HistData package (digitised from John Snow's 1854 map).
- Fingerprint cards and the Therac code listing are training reconstructions.
