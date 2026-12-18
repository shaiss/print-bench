# Print3D Fonts — vendored third-party fonts

This directory is **vendored upstream content**: 144 TrueType fonts in 16
families, engineered for FDM printing (strokes and counters tuned to a 0.4 mm
nozzle, every glyph B-Rep validated and slicer-simulated upstream). It is here
as *mere aggregation*, the same treatment `lib/BOSL2/` and `lib/NopSCADlib/`
get:

- **Never edit these files.** They are a byte-for-byte copy of upstream, kept
  so the provenance and the license notices below stay truthful. If a font has
  a bug, fix it upstream and re-vendor; do not patch in place.
  `scripts/print3d-fonts-check.sh` (run by `check.sh`) recomputes the digest
  recorded below and fails if any file here changed.
- **Use them through `lib/print3d-text.scad`**, not by naming a font string in
  a design. OpenSCAD resolves `text(font = "...")` through fontconfig and, when
  the name matches nothing, **silently** substitutes another face — no warning,
  exit 0, different geometry. The wrapper registers every file here and refuses
  any family/style outside the closed vocabulary, so a typo aborts the render
  instead of printing in the wrong font.

## What is here and what is not

Copied from [theosib/print3d-fonts](https://github.com/theosib/print3d-fonts) at:

| | |
|---|---|
| upstream | `https://github.com/theosib/print3d-fonts.git` |
| commit | `258df7c5e526c1fe840e176fad5d7362f635fb9c` |
| date | 2026-12-10 |
| digest | `1ea63a5afccd461ca7f58bddc54d2e89be0b70ed5e9929354018bd3c858b319a` |

The digest is `sha256` over `sha256sum` of every file in this directory except
this one, in `LC_ALL=C` sorted path order (the exact recipe is in
`scripts/print3d-fonts-check.sh`).

Upstream's layout is mirrored exactly — `dist/<Family>/<Font>-<Style>.ttf`,
the per-family `OFL.txt` files beside the nine OFL-derived families, and the
top-level `LICENSE`, `CREDITS.md` and `INSPIRATIONS.md` — so every relative
link in `CREDITS.md` still resolves inside this copy.

Deliberately **not** vendored — upstream's build tooling and showcase, not the
fonts:

| dropped | why |
|---|---|
| `src/`, `scripts/`, `tests/`, `profiles/`, `requirements.txt` | upstream's Python font-build pipeline, FreeCAD/OrcaSlicer validation harness and its slicer profiles (MIT) |
| `reports/` | specimen PNGs and the pipeline report (7.6 MB) |
| `README.md`, `CLAUDE.md` | upstream project docs (the measured floors this repo relies on are transcribed, with their source, in `lib/print3d-text.scad`) |
| `.git/`, `.gitignore` | version control metadata |

## The families

Each family ships nine styles: `ExtraLight`, `Light`, `Regular`, `Bold`,
`Black`, `Slanted`, `Italic`, `Outline` (hollow walls; upstream wants
≥ 10 mm cap height on a 0.4 mm nozzle) and `Background` (a thick closed-up
plaque face whose advance widths and kerning match `Regular`, for two-layer
or two-colour badges).

| family | kind | upstream source |
|---|---|---|
| Sans Round, Sans Square, Mono Round, Mono Square, Stencil, Techno, Runic | original parametric | — |
| Serif | OFL-derived | Source Serif 4 (Adobe) |
| Serif Mono | OFL-derived | Courier Prime |
| Slab | OFL-derived | Bitter |
| Humanist | OFL-derived | Atkinson Hyperlegible Next |
| Cartoon | OFL-derived | Baloo 2 |
| Fancy | OFL-derived | Fraunces |
| Gothic | OFL-derived | Grenze Gotisch |
| Celtic | OFL-derived | Uncial Antiqua |
| Fantasy | OFL-derived | Almendra |

`CREDITS.md` is the authoritative attribution table.

## License boundary (SIL OFL 1.1)

The fonts are **SIL Open Font License 1.1** (`LICENSE`; the seven parametric
families are additionally dual-available under CC0 1.0; each OFL-derived family
carries its upstream `OFL.txt`). The upstream build tooling is MIT, but none of
it is vendored here.

OFL is a copyleft for **the font software itself**, and only for it:

- **Documents made with the fonts are not covered.** OFL: *"The requirement for
  fonts to remain under this license does not apply to any document created
  using the Font Software."* An STL, a preview PNG or a printed part with
  Print3D lettering is a document created using the fonts — it stays under this
  repository's CC-BY-SA-4.0 like any other design output, with no OFL notice
  owed. A design using the fonts needs no disclosure on its product page (unlike
  the GPL opt-in for NopSCADlib).
- **Bundling with software is explicitly allowed** (OFL condition 2), provided
  each copy keeps the copyright notice and license — which is why this tree
  keeps `LICENSE`, `CREDITS.md` and every `OFL.txt` verbatim. So the shared
  first-party `lib/print3d-text.scad` may `use` these fonts: it registers them,
  it is not a modified font. This is why the fonts are not listed in
  `scripts/license-boundary-check.sh`'s `COPYLEFT_ROOTS` — the font copyleft
  cannot reach a design, a script or the site.
- **What the license does forbid**, and this repo never does: selling the fonts
  by themselves, distributing a *modified* font under another license, or
  reusing an upstream Reserved Font Name (e.g. "Bitter Pro", "Uncial Antiqua")
  for a modified version. Never edit, subset or convert these files.

See `docs/licensing.md` for where OFL sits beside BOSL2 (BSD-2-Clause) and
NopSCADlib (GPL-3.0).
