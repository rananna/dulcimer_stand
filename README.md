# Appalachian Mountain Dulcimer Stand (v12.0)

[![Launch 3D Configurator](https://img.shields.io/badge/Launch%203D%20Configurator-GitHub%20Pages-6b3618?style=for-the-badge)](https://rananna.github.io/dulcimer_stand/)
[![View on MakerWorld](https://img.shields.io/badge/MakerWorld-Model%20Page-16a34a?style=for-the-badge)](https://makerworld.com/en/models/YOUR-MODEL-ID)

A sturdy, snap-together 3D-printed display stand for Appalachian mountain dulcimers. **No screws, no glue, no metal weights, and no print supports.**

It fits an **Applecreek ACD200K** right out of the box and takes less than a minute to resize for almost any hourglass, teardrop, elliptical, or flat-bottom dulcimer.

---

## Choose Your Path

* **Printing for an Applecreek ACD200K?** Download the ready-to-print Bambu Studio `.3mf` profile on MakerWorld and hit **Print**.
* **Printing for a different dulcimer (or adding custom text / motifs)?** Open the **[Live 3D Configurator](https://rananna.github.io/dulcimer_stand/)** in your browser, enter your measurements, and download your custom `.scad` file.

---

## What You Need

* **PETG filament:** ~1 spool (1 kg) of your main color (matte dark walnut or cherry looks like hardwood) + optional ~30 g accent color for inlays.
* **Self-adhesive cork tape:** ~55 cm (22") of 8 mm (5/16") wide, 1.5–2 mm thick natural cork to cushion the instrument.
* **5 stick-on silicone feet:** 20 mm (3/4") round dots for the bottom of the base (size is adjustable in the configurator).

---

## Quick Start (4 Steps)

1. **Customize (Optional):** Open **[https://rananna.github.io/dulcimer_stand/](https://rananna.github.io/dulcimer_stand/)**, pick a preset or enter your dulcimer size, and click **Download OpenSCAD (.scad)**.
2. **Export Print Plates:** On Windows, double-click **`EXPORT_STLS_WINDOWS.bat`** (or run `./export_stls.sh` on macOS/Linux) — it finds your newest downloaded `.scad` automatically and exports all plates into a clean folder. *(Requires free [OpenSCAD](https://openscad.org/) 2021.01+.)*
3. **Test Fit First (14 min):** Print `rail_and_latch_test.stl` first to check how smoothly the snap-together joints fit on your printer before printing the full stand.
4. **Print & Snap Together:** Slice the 5 plates in Bambu Studio (**0.20 mm layers, 4 walls, 0 supports**), stick on the feet and cork strips, and snap the stand together in under 10 minutes.

---

## Simple 5-Plate Print Settings (256 × 256 mm Beds, PETG)

| Plate | What's on It | Infill | Top Ironing | Est. Time |
| :--- | :--- | :--- | :--- | :--- |
| **Test** | `rail_and_latch_test` (print first!) | 25% Gyroid | Off | ~14 min |
| **Tool** | `cork_cut_template` (cork cutting guide) | 100% Solid | Off | ~6 min |
| **Plate 1** | Base *(+ optional base inlays)* | **80% Gyroid** *(adds weight)* | On | ~7h 30m |
| **Plate 2** | Back spine + locking clips & wedges | 20% Gyroid *(4 walls = solid clips)* | On | ~2h 10m |
| **Plate 3** | Upper riser + waist yoke | 20% Gyroid | On | ~2h 20m |
| **Plate 4** | Left side wall *(+ optional inlay)* | 15% Gyroid | Off *(face-down)* | ~1h 55m |
| **Plate 5** | Right side wall *(+ optional inlay)* | 15% Gyroid | Off *(face-down)* | ~1h 55m |

---

## Guides in `docs/`

* [`docs/BILL_OF_MATERIALS.txt`](docs/BILL_OF_MATERIALS.txt) — Simple shopping list
* [`docs/ASSEMBLY_AND_FINISHING_GUIDE.txt`](docs/ASSEMBLY_AND_FINISHING_GUIDE.txt) — Plain-English step-by-step assembly
* [`docs/BAMBU_STUDIO_SLICER_AND_AMS_GUIDE.txt`](docs/BAMBU_STUDIO_SLICER_AND_AMS_GUIDE.txt) — Bambu Studio & AMS multi-color setup
* [`docs/PARAMETRIC_CUSTOMIZER_GUIDE.txt`](docs/PARAMETRIC_CUSTOMIZER_GUIDE.txt) — How to measure your dulcimer
* [`docs/QUICK_REFERENCE_BOM_AND_CUT_LIST.txt`](docs/QUICK_REFERENCE_BOM_AND_CUT_LIST.txt) — 1-page printable workbench cheat sheet
* [`docs/CHANGELOG_AND_ENGINEERING_SPECS.txt`](docs/CHANGELOG_AND_ENGINEERING_SPECS.txt) — Full engineering specs & version history

---

## Licensing

* **Web Configurator & Scripts (`index.html`, `.bat`, `.sh`, `.py`):** MIT License — see [`LICENSE`](LICENSE).
* **3D-Printable Stand Model (`.scad`, `.3mf`, `.stl`):** CC BY-NC-SA 4.0 — see [`LICENSE-MODEL.txt`](LICENSE-MODEL.txt).
