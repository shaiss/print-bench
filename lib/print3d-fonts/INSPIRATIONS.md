# Typographic Inspirations & Open-Source References

Every typeface in the **Print3D Fonts** suite is either generated from original parametric geometry or adapted directly from a permissively licensed open-source font (SIL Open Font License 1.1). This file documents all royalty-free / open-source typographic references and historical lettering traditions that informed each family.

## Parametric Families (Original Geometry, SIL OFL 1.1 / CC0 1.0)

| Print3D Family | Open-Source / Public-Domain Inspirations | Design Notes |
| --- | --- | --- |
| **Print3D Sans Round** | DIN 1451 (German industrial public-domain standard), Nunito (SIL OFL 1.1), Quicksand (SIL OFL 1.1), Atkinson Hyperlegible (SIL OFL 1.1) | Built from mathematical centerline skeletons with high x-height (`550/700`), equalized black stroke / white gap at `Regular`, unmistakable `I`/`l`/`1` distinction, and round end caps. |
| **Print3D Sans Square** | DIN 1451 (public domain), Inter (SIL OFL 1.1), Eurostile / geometric grotesks | Same balanced mathematical centerline geometry rendered with flat perpendicular (`cap_style=2`) terminals and restrained `1.45` miter apexes for crisp flat baselines & caps. |
| **Print3D Mono Round** | JetBrains Mono (SIL OFL 1.1), Fira Code (SIL OFL 1.1), Inconsolata (SIL OFL 1.1) | Fixed-advance (`660` UPEM cell) tabular monospace with round caps and a diagonal-slashed `0` for CAD serial numbers, keycaps, and instrument panels. |
| **Print3D Mono Square** | JetBrains Mono (SIL OFL 1.1), IBM Plex Mono (SIL OFL 1.1), DIN 1451 Engschrift | Fixed-advance (`660` UPEM cell) square-end technical monospace with flat caps and crisp tabular alignment. |
| **Print3D Stencil** | MIL-STD-129 / U.S. military & industrial public-domain stencil lettering, Gunplay / Stardos Stencil (SIL OFL 1.1) | Topological zero-island bridge cutter applied to `Print3D Sans Square` across all 355 glyphs so through-cut FreeCAD pockets never leave detached counter islands. |
| **Print3D Techno** | Orbitron (SIL OFL 1.1), Chakra Petch (SIL OFL 1.1), Oxanium (SIL OFL 1.1), classic 45° chamfered aerospace/arcade lettering | Pure 45° octagonal chamfered frames avoiding tight curved pinch-points so even small 3D-printed labels stay sharp and geometric. |
| **Print3D Runic** | Historical Elder Futhark & Younger Futhark inscriptions (public domain), Norse / Viking carved-wood angular lettering traditions | Modern Latin alphabet styled with carved Nordic verticals and diagonal branches (`B`, `F`, `H`, `O`, `R`, `S`, `T`) while remaining immediately legible at print sizes. |

## OFL-Adapted & 3D-Print-Optimized Families (SIL OFL 1.1)

Each family below is derived directly from a vetted SIL Open Font License 1.1 upstream typeface (full copyright & license notices are in [CREDITS.md](CREDITS.md) and each family's `OFL.txt` file).

| Print3D Family | Upstream SIL OFL 1.1 Source | Upstream Author / Foundry | Key 3D-Print & FreeCAD Adaptations |
| --- | --- | --- | --- |
| **Print3D Serif** | [Source Serif 4](https://github.com/adobe-fonts/source-serif) | Adobe (Frank Grießhammer) | Instantiated at `opsz=8` (small-size optical master), self-overlaps removed, hairlines reinforced (`+11u`), missing Extended-A glyphs synthesized, Slanted/Outline/Background added. |
| **Print3D Serif Mono** | [Courier Prime](https://quoteunquoteapps.com/courierprime/) | Alan Dague-Greene / Quote-Unquote Apps | Fixed `640`-unit tabular monospace, self-overlaps stripped, hairlines boosted (`+14u`), ExtraLight/Light/Black/Slanted/Outline/Background generated. |
| **Print3D Slab** | [Bitter](https://github.com/solmatas/BitterPro) | Sol Matas / Huerta Tipográfica | Variable `wght` & True Italic masters cleaned of overlaps, counters balanced (`1.05:1` ratio at Regular), full 9-variant suite generated. |
| **Print3D Humanist** | [Atkinson Hyperlegible Next](https://github.com/googlefonts/atkinson-hyperlegible-next-font) | Braille Institute of America | High-legibility character forms (`0`, `1`, `I`, `l`, `Q`) cleaned for FreeCAD B-Rep, optimized across 9 variants including True Italic & registration-locked Background. |
| **Print3D Cartoon** | [Baloo 2](https://github.com/EkType/Baloo) | Ek Type | Playful rounded display letterforms normalized to zero self-overlap, counter-balanced (`0.86:1` at Regular), expanded to full ExtraLight–Black + Slanted/Italic/Outline/Background. |
| **Print3D Fancy** | [Fraunces](https://github.com/undercasetype/Fraunces) | Undercase Type | Instantiated at `opsz=9, SOFT=75, WONK=1` with True Italic master, hairlines reinforced (`+10u`), full FreeCAD B-Rep cleanup. |
| **Print3D Gothic** | [Grenze Gotisch](https://github.com/Omnibus-Type/Grenze-Gotisch) | Omnibus-Type | Variable blackletter/Fraktur (`100..900`) normalized for FreeCAD with reinforced thin strokes and widened Bold/Black counters. |
| **Print3D Celtic** | [Uncial Antiqua](https://github.com/google/fonts/tree/main/ofl/uncialantiqua) | Astigmatic | Historic Insular Uncial letterforms reinforced (`+15u` at Regular) for 0.4 mm printability, expanded to all 9 weights/styles and full 355 Extended Latin glyphs. |
| **Print3D Fantasy** | [Almendra](https://github.com/google/fonts/tree/main/ofl/almendra) | Ana Sanfelippo | Calligraphic medieval/fantasy Regular, Bold, and True Italic masters reinforced (`+12u`), cleaned of overlaps, and completed to 355 glyphs. |
