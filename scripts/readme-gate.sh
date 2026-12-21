#!/usr/bin/env bash
# Product-page gate: every design directory must ship a README.md that
# works as a product page — the page a stranger reads to decide whether
# to print the design and how. CI runs this on every PR.
#   ./scripts/readme-gate.sh          # gate all designs under designs/
#   ./scripts/readme-gate.sh <name>   # gate one design
#
# A passing README.md must:
#   1. exist in designs/<name>/
#   2. open with an H1 title (# <design name>)
#   3. pitch the design in prose before the first ## section
#      (what it is, who it is for)
#   4. contain non-empty "## Print settings" and "## Parameters" sections
#      (### subheadings belong to their parent ## section; a section needs
#      at least one line of real content — prose, list, or table)
#   5. show at least one committed preview image — a local reference that
#      resolves relative to the design directory (remote http(s) images
#      are allowed but don't satisfy this); every local reference must
#      exist. Wherever a requirement below says "embed", it means an image
#      embed, `![alt](path)` (a title is allowed): a plain link
#      `[text](path)` shows nothing on the page and does not count
#   6. if the design ships an animations.conf (GIF previews, rendered by
#      scripts/animate.sh): every manifest entry must have its committed
#      previews/<name>.gif, the README must embed it, and each GIF must
#      stay within the size budget — GIFs live in git history forever
#   7. if the design ships a shots.conf (product shots, rendered by
#      scripts/product-shot.sh): every manifest entry must have its
#      committed previews/<name>.png, the README must embed it, and each
#      shot must stay within the size budget
#   8. if the design ships a derives.conf (it reuses another design's
#      geometry): the page must link every parent's design directory, so a
#      reader who arrives at the derivative can reach what it was built from.
#      Accepted targets, all of them sibling-relative because that is what
#      resolves from designs/<name>/README.md: ../<parent>, ../<parent>/ and
#      ../<parent>/README.md, written as a markdown link — ](...) — or as an
#      HTML <a href="...">, since a page that credits its base with a working
#      anchor has done the thing being asked for. A repo-root-relative
#      designs/<parent>/ does NOT count: from inside designs/<name>/ it
#      resolves to designs/<name>/designs/<parent>/ and 404s, and gating in a
#      dead link is worse than gating in none.
#   9. if the design ships one or more previews/lifestyle-*.png (an
#      AI-restyled lifestyle shot) or previews/lifestyle-*.gif (an AI motion
#      clip, issue #75 — cosmetic, and assumed geometrically approximate, so
#      neither is ever regenerated or geometry-checked): each must be within
#      its size budget (PNG: the product-shot budget; GIF: the animation-GIF
#      budget) and disclosed in CANONICAL form — embedded ONLY as inline
#      markdown images, every embed carrying an "AI-styled scene" alt label
#      and a "geometry is approximate" caption in the paragraph directly
#      below it (alt text is not shown on the rendered page). Canonical, not
#      prose-judged: a fixed phrase an author copies from
#      product-shots/SKILL.md, so a negated caption can't pass and the
#      disclosure can't hide in an <img> tag beside a compliant decoy. Unlike
#      the GIF and product-shot checks there is no manifest — the committed
#      file is the trigger, since an AI restyle cannot be regenerated from
#      source. The trigger is the filename, so an AI image committed under
#      some other name is out of this gate's reach; naming that masquerade is
#      the /jane-review and /drik-review disclosure rules' job, not bash's.
#  10. if the design ships an assembly.conf (assembly instructions, rendered by
#      scripts/assembly.sh, issue #157): the committed previews/exploded.png
#      must exist, be embedded in the README, and stay within the product-shot
#      budget. A manifest with guide-* lines (the LEGO-style assembly guide)
#      swaps that one PNG for two artifacts: the animated
#      previews/assembly-guide.gif (within the GIF budget) and the step sheet
#      previews/assembly-steps.png (within the product-shot budget), both
#      embedded, and the page may no longer show or link exploded.png, which
#      guide mode does not draw, whether inline, reference-style or in HTML.
#      Presence-only, like shots.conf — CI regenerates the artifacts, the
#      gate only checks they are there and visible.
#  11. GPL/copyleft disclosure (issue #184). A design that opts into a
#      GPL/copyleft library — today NopSCADlib (GPL-3.0), the one vendored
#      copyleft tree — is a GPL-3.0 combined work when it exports geometry
#      (LICENSE, docs/licensing.md), and must disclose that on its product page
#      — the design-layer obligation the licensing docs promise this gate
#      enforces. Two opt-in signals, both real: (a) the entry .scad pulls
#      NopSCADlib in directly (`include`/`use <NopSCADlib/...>`); or (b) the
#      design's assembly.conf declares a `vitamin:` — a bought-in part whose
#      geometry NopSCADlib supplies (scripts/assembly.sh emits the include only
#      then; a parts-only manifest stays GPL-free). Either makes the design
#      GPL-opted, and its README.md must then name the license — "GPL-3.0" — in
#      its content (the noise-stripper already dropped HTML comments, so a
#      comment can't satisfy it; the disclosure has to render). Presence-only,
#      the fixed-visible-marker idiom requirement 9 uses for lifestyle
#      disclosure: judging whether the note is HONEST is /jane-review and
#      /drik-review's job, not bash's — this gate closes the forgot-to-disclose
#      failure; the reviewers close the deceptive one. No design opts in yet, so
#      this is dormant until one does, and the selftest is the only thing that
#      proves it fires.
#  12. Mechanism preview honesty (the sweetheart-hamster fused-hinge lesson). A
#      MECHANISM design — one whose sliced (default, no -D) pose is not the
#      display pose — must embed its as-printed 4-view, previews/contact-sheet.png
#      (the bare `contact-sheet` cameras token renders the default .scad with no
#      override — exactly what CI slices), in the README. A flattering closed or
#      assembled hero (rendered with -D fold=90 / part="assembled") can then
#      never be the ONLY geometry-true view a stranger sees, because a posed
#      hero can hide a print-pose defect the way a fused hinge hid behind a
#      fold=90 render that could never expose the weld. Mechanism = ships
#      ci.fitchecks OR ci.fusecheck, OR the entry .scad `use`s/`include`s the
#      print-in-place library (<print-in-place.scad>). Presence + embed only,
#      like requirement 7: the honesty of WHICH angles sell the part stays the
#      design PM's call (they own the shot list and the freeze); this gate only
#      guarantees the as-printed pose is on the page at all, so the PM has an
#      honest baseline to curate against and a posed hero is never alone.
#
# Fenced code blocks and HTML comments are ignored throughout: an example
# snippet or commented-out line is not page content, so it neither
# satisfies a requirement nor trips one.
#
# templates/README.md is a skeleton that passes once filled in.
# NOTES.md remains the engineering log; README.md is the product page.
set -euo pipefail

# Absolute path to this script, captured before the cd below so `--selftest`
# can re-invoke the gate against throwaway fixture directories from any CWD.
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

cd "$(dirname "$0")/.."
# shellcheck source=scripts/preview-budget.sh
# defines MAX_GIF_BYTES (shared with animate.sh) and MAX_SHOT_BYTES (the
# product-shot budget, reused below for lifestyle shots)
. scripts/preview-budget.sh

# The design tree to gate. Overridable so `--selftest` can point the gate at a
# fixture tree without touching the real designs/; defaults to designs/.
ROOT="${READMEGATE_DESIGNS_DIR:-designs}"

# AI lifestyle imagery feature flag (issue #302). Requirement 9 below gates
# AI-styled embeds (previews/lifestyle-* and previews/product-still-*) only when
# the tier is ENABLED; when off, a committed AI image is neither required to be
# embedded nor rejected for how it is. The switch is the committed
# .github/ai-lifestyle.conf (`enabled: true`); off is fail-safe (a missing file,
# a blank value, or a typo all read as off) — Z.AI has no true image-to-image
# (seed) model, so the tier ships disabled. READMEGATE_AI_LIFESTYLE is a
# test-only override the --selftest sets to force the check on, so the
# requirement-9 fixtures still fire regardless of the repo's real flag;
# production never sets it. Tier-1 studio shots (requirement 7) are unaffected.
ai_lifestyle_enabled() {
  case "${READMEGATE_AI_LIFESTYLE:-}" in
    true)  return 0 ;;
    false) return 1 ;;
  esac
  local conf=".github/ai-lifestyle.conf"
  [[ -f "$conf" ]] || return 1
  grep -qE '^[[:space:]]*enabled[[:space:]]*:[[:space:]]*true[[:space:]]*(#.*)?$' "$conf"
}

fail=0

err() {
  echo "FAIL  $1: $2"
  fail=1
}

# Strip fenced code blocks and HTML comments so example snippets are not
# mistaken for real content (an image inside a ``` fence or <!-- --> comment
# neither renders on the page nor satisfies the gate).
strip_noise() {
  awk '
    BEGIN { fence = 0; incomment = 0 }
    {
      line = $0
      if (fence) {
        if (line ~ /^(```|~~~)/) fence = 0
        next
      }
      if (!incomment && line ~ /^(```|~~~)/) { fence = 1; next }
      out = ""
      rest = line
      while (length(rest) > 0) {
        if (incomment) {
          p = index(rest, "-->")
          if (p == 0) { rest = ""; break }
          rest = substr(rest, p + 3)
          incomment = 0
        } else {
          p = index(rest, "<!--")
          if (p == 0) { out = out rest; rest = ""; break }
          out = out substr(rest, 1, p - 1)
          rest = substr(rest, p + 4)
          incomment = 1
        }
      }
      print out
    }
  ' "$1"
}

# Strip CommonMark inline code spans from text on stdin. Within each paragraph
# (blank lines bound paragraphs), an opening run of N backticks matches the
# next exact run of N backticks; the span — including any newlines it wraps —
# is dropped. A run with no same-length closer in the paragraph stays literal,
# so it cannot swallow a later link or HTML tag on another line. Multi-backtick
# openers (``…``, ```…```) follow the same rule, so a single backtick inside a
# double-backtick span does not close it early.
strip_codespans() {
  awk '
    function strip_spans(s,    out, i, n, run, j, k, found) {
      out = ""
      i = 1
      n = length(s)
      while (i <= n) {
        if (substr(s, i, 1) != "`") {
          out = out substr(s, i, 1)
          i++
          continue
        }
        run = 0
        while (i + run <= n && substr(s, i + run, 1) == "`") run++
        found = 0
        j = i + run
        while (j <= n) {
          if (substr(s, j, 1) == "`") {
            k = 0
            while (j + k <= n && substr(s, j + k, 1) == "`") k++
            if (k == run) {
              found = 1
              i = j + k
              break
            }
            j += k
          } else {
            j++
          }
        }
        if (!found) {
          out = out substr(s, i, run)
          i += run
        }
      }
      return out
    }
    {
      if ($0 ~ /^[[:space:]]*$/) {
        if (para != "") {
          printf "%s\n", strip_spans(para)
          para = ""
        }
        print
        next
      }
      if (para != "") para = para "\n"
      para = para $0
    }
    END {
      if (para != "") printf "%s\n", strip_spans(para)
    }
  '
}

# Does the (noise-stripped) README have a "## <section>" heading
# (case-insensitive) with at least one non-blank line of content before the
# next same-or-higher-level heading? Nested ### subheadings count as content.
section_has_content() {
  local section="$1"
  awk -v want="$(tr '[:upper:]' '[:lower:]' <<<"$section")" '
    tolower($0) ~ ("^##[ \t]+" want "([ \t]|$)") { insec = 1; next }
    insec && /^##?[ \t]/                         { exit }
    insec && !/^[ \t]*$/                         { found = 1; exit }
    END                                          { exit !found }
  '
}

# Decide whether one committed lifestyle PNG is disclosed the way the gate
# requires. Reads the (noise-stripped) README on stdin; prints one verdict.
#
# This is a MECHANICAL, canonical-form check, not a judge of prose. The repo's
# own gate philosophy (see scripts/docs-check.sh) is that a check which tries
# to decide whether free text "means" a warning is flaky and gameable — a
# negated caption ("geometry is exact, not approximate") passes a token match,
# a synonym ("generative AI") fails one. So the gate demands a fixed, visible
# marker and leaves the judgment (is the note honest, is the shot masquerading
# as a photo of the print) to /jane-review and /drik-review. The verdicts:
#   OK             every inline embed of the PNG carries the "AI-styled scene"
#                  alt label and a caption containing the canonical phrase
#                  "geometry is approximate" in the paragraph directly below it
#   MISSING_EMBED  the committed PNG is never embedded
#   EXTRA_REF      the PNG path appears somewhere that is NOT a compliant inline
#                  markdown image — an <img> tag, a reference-style link, a bare
#                  link — where the disclosure scan can't see it. Lifestyle
#                  shots must be embedded ONLY as inline `![...](path)` so an
#                  undisclosed hero can't hide beside a disclosed decoy.
#   MISSING_LABEL  some inline embed's alt lacks the "AI-styled scene" label
#   MISSING_NOTE   some inline embed has no "geometry is approximate" caption
#                  directly below it (alt text isn't shown on the rendered page)
# The canonical caption phrase is fixed on purpose: an author copies it from
# product-shots/SKILL.md, so synonyms don't fool it and negations don't pass it.
lifestyle_disclosure() {
  local png="$1"
  awk -v png="$png" '
    BEGIN {
      pat = png
      gsub(/[][(){}.^$*+?|\\]/, "\\\\&", pat)   # escape regex metacharacters
      # ![alt](path) with the path terminated by ")", or by whitespace (the
      # space before an optional "title") — nothing else counts as an embed.
      embed = "!\\[[^]]*\\]\\(" pat "[) \t]"
    }
    {
      lines[NR] = $0
      s = $0                                     # count EVERY occurrence of the
      while ((q = index(s, png)) > 0) {          # path, to compare against the
        total++                                  # number of compliant embeds
        s = substr(s, q + length(png))
      }
    }
    END {
      inline = 0; miss_label = 0; miss_note = 0
      for (i = 1; i <= NR; i++) {
        if (lines[i] !~ embed) continue
        inline++
        a = index(lines[i], "![")
        rest = substr(lines[i], a + 2)
        rb = index(rest, "]")
        alt = tolower(substr(rest, 1, rb - 1))
        if (alt !~ /ai[- ]styled scene/) miss_label = 1
        para = ""; j = i + 1
        while (j <= NR && lines[j] ~ /^[ \t]*$/) j++    # skip blanks
        for (; j <= NR; j++) {
          if (lines[j] ~ /^[ \t]*$/) break              # end of paragraph
          if (lines[j] ~ /^[ \t]*#/) break              # a heading ends it
          if (lines[j] ~ /!\[/) break                   # next image ends it
          if (lines[j] ~ /^[ \t]*</) break              # an HTML block ends it
          para = para " " lines[j]
        }
        if (tolower(para) !~ /geometry is approximate/) miss_note = 1
      }
      if (inline == 0 && total == 0) { print "MISSING_EMBED"; exit }
      if (total > inline)            { print "EXTRA_REF"; exit }
      if (miss_label)                { print "MISSING_LABEL"; exit }
      if (miss_note)                 { print "MISSING_NOTE"; exit }
      print "OK"
    }
  '
}

check_one() {
  local name="$1"
  local dir="${ROOT}/${name}"
  local readme="${dir}/README.md"
  local ok=1

  if [[ ! -d "$dir" ]]; then
    echo "error: $dir not found" >&2
    fail=1
    return 0
  fi

  if [[ ! -f "$readme" ]]; then
    err "$name" "missing README.md — every design ships a product page (start from templates/README.md)"
    return 0
  fi

  # All content checks run on the noise-stripped text: fenced code blocks
  # and HTML comments don't render as page content, so they neither satisfy
  # a requirement nor trip one.
  local cleaned
  cleaned="$(strip_noise "$readme")"

  # Checks below are numbered to match the requirement list in the header
  # comment (requirement 1 — the README exists — is the early return above).

  # 2. Title: the first non-blank line must be an H1 with actual text
  #    ("# Name" — markdown requires the space, and a bare "#" is no title).
  local first
  first="$(grep -m1 -v '^[[:space:]]*$' <<<"$cleaned" || true)"
  if [[ ! "$first" =~ ^#[[:space:]]+[^[:space:]] ]]; then
    err "$name" "README.md must open with an H1 title (# <design name>)"
    ok=0
  fi

  # 3. Intro pitch: at least one line of prose (not a heading, image,
  #    or table row) before the first ## section.
  if ! awk '
      /^## /                                        { exit }
      !/^#/ && !/^!\[/ && !/^\|/ && !/^[ \t]*$/     { found = 1; exit }
      END                                           { exit !found }
    ' <<<"$cleaned"; then
    err "$name" "README.md needs an intro paragraph before the first ## section — pitch the design (what it is, who it is for)"
    ok=0
  fi

  # 4. Required sections, each non-empty.
  local section
  for section in "Print settings" "Parameters"; do
    if ! grep -qiE "^##[[:space:]]+${section}([[:space:]]|$)" <<<"$cleaned"; then
      err "$name" "README.md is missing a \"## ${section}\" section"
      ok=0
    elif ! section_has_content "$section" <<<"$cleaned"; then
      err "$name" "README.md \"## ${section}\" section is empty"
      ok=0
    fi
  done

  # 5. Images: at least one committed local preview, and every local
  #    reference must resolve. Remote http(s) images are allowed but don't
  #    satisfy the requirement — a dead URL is not a product page.
  local images has_local=0
  images="$(grep -oE '!\[[^]]*\]\([^)]+\)' <<<"$cleaned" \
            | sed -E 's/^!\[[^]]*\]\(([^) ]+).*$/\1/' || true)"
  if [[ -n "$images" ]]; then
    local img
    while IFS= read -r img; do
      [[ "$img" =~ ^https?:// ]] && continue
      has_local=1
      if [[ ! -f "${dir}/${img}" ]]; then
        err "$name" "README.md references a missing image: ${img}"
        ok=0
      fi
    done <<<"$images"
  fi
  if [[ "$has_local" == 0 ]]; then
    err "$name" "README.md needs at least one committed preview image (![...](previews/...)); remote URLs don't count"
    ok=0
  fi

  # 6. Animated previews: every animations.conf entry needs its committed
  #    GIF, embedded in the README, within the size budget (MAX_GIF_BYTES,
  #    shared with scripts/animate.sh via scripts/preview-budget.sh).
  local conf="${dir}/animations.conf"
  if [[ -f "$conf" ]]; then
    local anim gif bytes
    # `|| [[ -n ... ]]`: a final line without a trailing newline still makes
    # read populate the variable while returning nonzero — without the guard
    # that entry would silently escape the gate (false pass).
    while IFS= read -r anim || [[ -n "$anim" ]]; do
      anim="${anim%%#*}"
      anim="${anim%%|*}"
      anim="$(tr -d '[:space:]' <<<"$anim")"
      [[ -n "$anim" ]] || continue
      gif="previews/${anim}.gif"
      if [[ ! -f "${dir}/${gif}" ]]; then
        err "$name" "animations.conf lists \"${anim}\" but ${gif} is missing — run ./scripts/animate.sh ${name}"
        ok=0
        continue
      fi
      bytes="$(stat -c %s "${dir}/${gif}")"
      if (( bytes > MAX_GIF_BYTES )); then
        err "$name" "${gif} is $(( (bytes + 1023) / 1024 )) KiB, over the $((MAX_GIF_BYTES / 1024 / 1024)) MiB budget — fewer frames or a smaller size"
        ok=0
      fi
      # Embedded means an image (`![..](..)`, the targets requirement 5
      # parsed into $images), not any link: `[text](path)` shows nothing.
      if ! grep -qxF "$gif" <<<"$images"; then
        err "$name" "README.md doesn't embed ${gif} — an animation nobody sees isn't a product-page feature"
        ok=0
      fi
    done <"$conf"
  fi

  # 7. Product shots: every shots.conf entry needs its committed PNG,
  #    embedded in the README, within the size budget (MAX_SHOT_BYTES,
  #    shared with scripts/product-shot.sh via scripts/preview-budget.sh).
  local shotsconf="${dir}/shots.conf"
  if [[ -f "$shotsconf" ]]; then
    local shot png sbytes
    # same no-trailing-newline guard as the animations loop above
    while IFS= read -r shot || [[ -n "$shot" ]]; do
      shot="${shot%%#*}"
      shot="${shot%%|*}"
      shot="$(tr -d '[:space:]' <<<"$shot")"
      [[ -n "$shot" ]] || continue
      png="previews/${shot}.png"
      if [[ ! -f "${dir}/${png}" ]]; then
        err "$name" "shots.conf lists \"${shot}\" but ${png} is missing — run ./scripts/product-shot.sh ${name}"
        ok=0
        continue
      fi
      sbytes="$(stat -c %s "${dir}/${png}")"
      if (( sbytes > MAX_SHOT_BYTES )); then
        err "$name" "${png} is $(( (sbytes + 1023) / 1024 )) KiB, over the $((MAX_SHOT_BYTES / 1024 / 1024)) MiB budget — use a smaller size"
        ok=0
      fi
      if ! grep -qxF "$png" <<<"$images"; then
        err "$name" "README.md doesn't embed ${png} — a product shot nobody sees isn't a product page"
        ok=0
      fi
    done <"$shotsconf"
  fi

  # 10. Assembly instructions: if the design ships an assembly.conf
  #     (rendered by scripts/assembly.sh), its committed artifacts must exist,
  #     be embedded in the README, and stay within budget. A plain manifest
  #     produces one PNG, previews/exploded.png. A manifest with guide-* lines
  #     (the LEGO-style assembly guide) produces the animated
  #     previews/assembly-guide.gif (GIF budget) and the step sheet
  #     previews/assembly-steps.png (product-shot budget) instead.
  #     Presence-only — CI regenerates the artifact, the gate checks it is
  #     committed and visible (#69 lesson: a gate that judges content is
  #     fragile; one that checks presence is safe because CI owns the artifact).
  #     Guide mode is detected exactly as assembly.sh detects it: a
  #     comment-stripped line whose key starts with guide-.
  local asmconf="${dir}/assembly.conf"
  if [[ -f "$asmconf" ]]; then
    local aentries=() aentry apath acap abytes awhat
    if awk '
      { sub(/#.*/, "") }
      /^[[:space:]]*guide-[A-Za-z0-9-]*[[:space:]]*:/ { found = 1 }
      END { exit !found }
    ' "$asmconf"; then
      aentries=("previews/assembly-guide.gif|${MAX_GIF_BYTES}|an assembly guide nobody sees doesn't help anyone build it"
                "previews/assembly-steps.png|${MAX_SHOT_BYTES}|a step sheet nobody sees doesn't help anyone build it")
      # Guide mode never draws exploded.png, so nothing would ever refresh
      # one the page still shows: a manifest converted to a guide must drop
      # the old embed (and the file), or the page shows a stale picture.
      # A reference counts here in each of these spellings: an image or a
      # link, inline (titled, <angle-bracketed> or ./-prefixed), a reference
      # definition (also inside a quote or a list item), or an HTML src, href
      # or srcset candidate, the attribute name in any case. Code spans are
      # dropped first (strip_codespans), so prose that names the path in
      # backticks is no reference. That strip follows CommonMark across
      # lines within a paragraph: an opening run of N backticks closes at
      # the next exact run of N, a wrapped span cannot swallow the prose
      # after it, and an unmatched run stays literal. Inline images are
      # also read from requirement 5's list, taken before the strip, so one
      # of those is still caught (even inside a code span). Each match is
      # within one line of the stripped text, and it fails closed: code
      # the gate cannot tell from prose (an indented block, a fence in a
      # list) counts.
      local nocode
      nocode="$(strip_codespans <<<"$cleaned")"
      if grep -qxE '<?(\./)?previews/exploded\.png>?' <<<"$images" \
         || grep -qE "(\]\([[:space:]]*<?|^[[:space:]]*(>[[:space:]]*)*(([-*+]|[0-9]+[.)])[[:space:]]+)?\[[^]]+\]:[[:space:]]*<?|(^|[[:space:]\"'])([Ss][Rr][Cc]|[Hh][Rr][Ee][Ff])[[:space:]]*=[[:space:]]*[\"']?|(^|[[:space:]\"'])[Ss][Rr][Cc][Ss][Ee][Tt][[:space:]]*=[[:space:]]*[\"']?([^\"'>]*[,[:space:]])?)(\./)?previews/exploded\.png([[:space:]\"')>#?,]|\$)" <<<"$nocode"; then
        err "$name" "README.md still embeds previews/exploded.png, which a guide-mode assembly.conf no longer draws — drop the embed and delete the file"
        ok=0
      fi
    else
      aentries=("previews/exploded.png|${MAX_SHOT_BYTES}|an exploded view nobody sees isn't a product page")
    fi
    for aentry in "${aentries[@]}"; do
      IFS='|' read -r apath acap awhat <<<"$aentry"
      if [[ ! -f "${dir}/${apath}" ]]; then
        err "$name" "assembly.conf is present but ${apath} is missing — run ./scripts/assembly.sh ${name}"
        ok=0
        continue
      fi
      abytes="$(stat -c %s "${dir}/${apath}")"
      if (( abytes > acap )); then
        err "$name" "${apath} is $(( (abytes + 1023) / 1024 )) KiB, over the $((acap / 1024 / 1024)) MiB budget — use a smaller render"
        ok=0
      fi
      if ! grep -qxF "$apath" <<<"$images"; then
        err "$name" "README.md doesn't embed ${apath} — ${awhat}"
        ok=0
      fi
    done
  fi

  # 11. GPL/copyleft disclosure (issue #184) — see the header comment for the
  #     full rationale. A design opts into NopSCADlib (GPL-3.0) either by
  #     including it in its entry .scad or by declaring a `vitamin:` in its
  #     assembly.conf; either way the page must name "GPL-3.0". Parts-only
  #     manifests and designs that never touch NopSCADlib are unaffected.
  local gpl_opted=0 entry_scad="${dir}/${name}.scad"
  # (a) direct include/use of NopSCADlib in the entry .scad. `//` line comments
  #     are stripped first so a noted-but-unused include (a TODO in a comment)
  #     does not force a disclosure; <NopSCADlib/ is the OPENSCADPATH include
  #     path, the only form that resolves the vendored tree.
  if [[ -f "$entry_scad" ]] \
    && sed 's://.*$::' "$entry_scad" 2>/dev/null | grep -qF '<NopSCADlib/'; then
    gpl_opted=1
  fi
  # (b) a `vitamin:` in assembly.conf — the scripts/assembly.sh opt-in, which
  #     emits `include <NopSCADlib/...>` only when a vitamin is declared.
  #     Comment-stripped and case-sensitive to mirror assembly.sh's own parser
  #     exactly, so a parts-only manifest whose comments merely mention vitamins
  #     (sushi-battleship-tracker) does not opt in.
  if [[ -f "$asmconf" ]] && awk '
    { sub(/#.*/, "") }
    /^[[:space:]]*vitamin[[:space:]]*:/ { found = 1 }
    END { exit !found }
  ' "$asmconf"; then
    gpl_opted=1
  fi
  if [[ "$gpl_opted" == 1 ]] && ! grep -qF 'GPL-3.0' <<<"$cleaned"; then
    err "$name" "incorporates a GPL-3.0 part (NopSCADlib) but README.md doesn't disclose it — add a product-page note naming the GPL-3.0-licensed part (see docs/licensing.md)"
    ok=0
  fi

  # 12. Mechanism preview honesty (see the header comment). A design whose
  #     sliced pose differs from its display pose must show the as-printed
  #     4-view on the page, so a posed hero is never the only geometry-true
  #     proof. Three opt-in signals, all mechanical (entry_scad is set above in
  #     requirement 11; // comments stripped so a noted-but-inactive include
  #     does not trigger, mirroring that block).
  local mech=0
  if [[ -f "${dir}/ci.fitchecks" || -f "${dir}/ci.fusecheck" ]]; then
    mech=1
  elif [[ -f "$entry_scad" ]] \
    && sed 's://.*$::' "$entry_scad" 2>/dev/null \
       | grep -qE '^[[:space:]]*(use|include)[[:space:]]*<print-in-place\.scad>'; then
    mech=1
  fi
  if [[ "$mech" == 1 ]]; then
    local cspng="previews/contact-sheet.png"
    if [[ ! -f "${dir}/${cspng}" ]]; then
      err "$name" "is a mechanism design (ships ci.fitchecks/ci.fusecheck or includes print-in-place.scad) but ${cspng} is missing — render the as-printed 4-view with ./scripts/render.sh ${name} --previews (add a bare 'contact-sheet' line to previews/cameras.conf)"
      ok=0
    elif ! grep -qxF "$cspng" <<<"$images"; then
      err "$name" "README.md doesn't embed ${cspng} — a mechanism's product page must show the as-printed pose (the sliced 4-view), not only a posed hero that can hide a print-pose defect (the sweetheart-hamster fused hinge slipped behind a fold=90 render that could never expose the weld)"
      ok=0
    fi
  fi

  # 8. Lineage credit. A derivative's product page documents the delta and
  #    links its base — that link is the only durable form the lineage takes.
  #    The Thingiverse-remix failure this answers is not that people refuse to
  #    credit: it is that the credit lives in a creation-time gesture nobody
  #    can repair afterwards, so a page that ships without it never gets one.
  #    Here the parent list comes from derives.conf, which the design has to
  #    keep accurate anyway (the render gate re-gates every derivative when a
  #    parent changes), so the page and the machinery cannot disagree.
  #    Whether derives.conf is itself well-formed is not asked here — a
  #    retired key or a parent that does not exist is `lineage check`'s
  #    finding, and reporting it twice in two voices helps nobody. This gate
  #    asks one question: does the page link the parents the resolver reports?
  local derives="${dir}/derives.conf"
  if [[ -f "$derives" ]]; then
    local parents parent parent_re
    if ! parents="$(./scripts/lineage.sh parents "$name")"; then
      err "$name" "could not read the lineage of a design that ships a derives.conf — run ./scripts/lineage.sh check"
      ok=0
      parents=""
    fi
    while IFS= read -r parent; do
      [[ -n "$parent" ]] || continue
      # Escape dots so a name containing one can't match a neighbour's path.
      # The terminator class is what keeps the match honest: without it a page
      # linking ../sushi-battleship-tall/ would satisfy a claim to derive from
      # sushi-battleship, crediting the wrong design.
      parent_re="${parent//./\\.}"
      if ! grep -qE "(\]\(|href=\"|href=')\.\./${parent_re}(/|/README\.md)?[\"')# ]" <<<"$cleaned"; then
        err "$name" "README.md never links its base — add a link to ../${parent}/ (derives.conf says this design reuses ${parent}'s geometry; a page that doesn't send the reader there is a remix with the lineage left out)"
        ok=0
      fi
    done <<<"$parents"
  fi

  # 9. AI-styled images: lifestyle shots, motion clips, and product stills.
  #    Manifest-less on purpose: the presence of a committed
  #    previews/lifestyle-*.png (tier-2 scene still), previews/lifestyle-*.gif
  #    (tier-2 motion clip, issue #75), or previews/product-still-*.png
  #    (tier-1.5 bare-part still) IS the trigger, because an AI restyle cannot
  #    be regenerated from source. A product still is nominally image-to-image
  #    from a tier-1 render, but the provider does not treat the seed as a shape
  #    constraint (issue #302), so it is an AI repaint like the rest and carries
  #    the identical disclosure. All are
  #    cosmetic and assumed geometrically approximate, so the gate never
  #    checks geometry — it checks the DISCLOSURE, in canonical form, that
  #    keeps a cosmetic image off the page passing as a photo (or a working
  #    demo) of the real print: in budget (per format — a still against the
  #    product-shot budget, a clip against the animation-GIF budget), embedded
  #    ONLY as inline markdown images, each carrying an "AI-styled scene" alt
  #    label and a "geometry is approximate" caption directly below it. See
  #    product-shots/SKILL.md, tier 2.
  #
  #    Scope limit, stated honestly: the trigger is the FILENAME. An AI image
  #    committed under any other name (hero.png, scene.png) is invisible to
  #    this gate — a mechanical check cannot tell an AI render from a photo by
  #    its pixels. That masquerade is exactly what the /jane-review and
  #    /drik-review disclosure rules exist to catch; the gate closes the
  #    honest-author failure modes, the reviewers close the adversarial one.
  # Gated by the AI-lifestyle feature flag (issue #302): when the tier is off
  # (the committed default), a committed lifestyle-*/product-still- image is
  # neither required to be embedded nor rejected for how it is — so "hide the
  # existing AI imagery" passes whether a design keeps or drops its embeds. Flip
  # .github/ai-lifestyle.conf to `enabled: true` to re-arm the disclosure gate.
  if ai_lifestyle_enabled; then
  local lf lrel lbytes budget verdict
  # -iname: case-insensitive, so a stray .PNG can't slip the lowercase glob.
  while IFS= read -r lf; do
    [[ -n "$lf" ]] || continue
    lrel="previews/$(basename "$lf")"
    lbytes="$(stat -c %s "$lf")"
    # Budget per format: a motion clip is judged against the animation-GIF
    # budget (same ceiling as the deterministic turntables it sits beside),
    # a still against the product-shot budget. Lowercased so the .GIF the
    # -iname above admits gets the GIF budget, not the PNG one.
    case "$(basename "$lf" | tr '[:upper:]' '[:lower:]')" in
      *.gif) budget="$MAX_GIF_BYTES" ;;
      *)     budget="$MAX_SHOT_BYTES" ;;
    esac
    if (( lbytes > budget )); then
      err "$name" "${lrel} is $(( (lbytes + 1023) / 1024 )) KiB, over the $((budget / 1024 / 1024)) MiB budget — use a smaller image or clip"
      ok=0
    fi
    verdict="$(lifestyle_disclosure "$lrel" <<<"$cleaned")"
    case "$verdict" in
      OK) ;;
      MISSING_EMBED)
        err "$name" "commits ${lrel} but the README never shows it — embed it as an inline markdown image with the \"AI-styled scene\" label and a \"geometry is approximate\" caption, or drop the file"
        ok=0 ;;
      EXTRA_REF)
        err "$name" "${lrel} is referenced outside an inline markdown image (an <img> tag, a reference-style link, or a bare link) — a lifestyle shot or clip must appear ONLY as \`![AI-styled scene ...](${lrel})\` so an undisclosed copy can't hide beside a disclosed one"
        ok=0 ;;
      MISSING_LABEL)
        err "$name" "an embed of ${lrel} is missing the \"AI-styled scene\" alt label — every inline embed of a lifestyle shot or clip must carry it, so no copy reads as a photo or demo of the print"
        ok=0 ;;
      MISSING_NOTE)
        err "$name" "an embed of ${lrel} has no \"geometry is approximate\" caption directly below it — alt text isn't shown on the rendered page, so add the canonical disclosure line (see product-shots/SKILL.md)"
        ok=0 ;;
    esac
  done < <(find "${dir}/previews" -maxdepth 1 -type f \
             \( -iname 'lifestyle-*.png' -o -iname 'lifestyle-*.gif' \
                -o -iname 'product-still-*.png' \) 2>/dev/null | sort)
  fi

  if [[ "$ok" == 1 ]]; then
    echo "ok    ${name}"
  fi
}

# --selftest: prove every lifestyle-disclosure failure still fires. Builds a
# throwaway design tree, points the gate at it via READMEGATE_DESIGNS_DIR, and
# asserts the verdict on a good fixture and one fixture per failure mode. This
# is the half the per-design gate on the real tree cannot cover: no
# lifestyle-*.png or lifestyle-*.gif exists in designs/ yet, so without these
# fixtures the whole check could be weakened or deleted and every gate in the
# repo stays green. Mirrors scripts/lineage.sh selftest and
# scripts/guard-check.sh.
run_selftest() {
  local tmp
  tmp="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand $tmp now, when the trap is installed
  trap "rm -rf '$tmp'" RETURN

  # Write a README that passes every OTHER requirement, so the only thing a
  # fixture can trip is the lifestyle check being probed. Echoes the dir path.
  _fixture() {
    local n="$1" d="$tmp/$1"
    mkdir -p "$d/previews"
    : >"$d/previews/contact.png"          # a normal committed preview (req 5)
    {
      printf '# %s\n\n' "$n"
      printf 'A throwaway fixture for the readme-gate selftest.\n\n'
      printf '![contact sheet](previews/contact.png)\n\n'
      printf '## Print settings\n\n- layer height: 0.2 mm\n\n'
      printf '## Parameters\n\n- `wall` — wall thickness (mm)\n'
    } >"$d/README.md"
    printf '%s' "$d"
  }

  local pass=1
  # _check forces the AI-lifestyle flag ON (issue #302) so every requirement-9
  # fixture below exercises the disclosure gate regardless of the repo's real
  # (default-off) flag — otherwise disabling the tier would silently disarm the
  # only coverage requirement 9 has. _check_off is the mirror that proves the
  # flag actually switches the gate off.
  _check() {   # _check <name> <expected-rc> <needle>  (AI-lifestyle flag ON)
    local n="$1" want_rc="$2" needle="$3" out rc=0
    out="$(READMEGATE_DESIGNS_DIR="$tmp" READMEGATE_AI_LIFESTYLE=true bash "$SELF" "$n" 2>&1)" || rc=$?
    if [[ "$rc" != "$want_rc" ]]; then
      echo "SELFTEST FAIL  ${n}: expected exit ${want_rc}, got ${rc}"
      sed 's/^/    /' <<<"$out"
      pass=0
      return
    fi
    if [[ -n "$needle" ]] && ! grep -qF "$needle" <<<"$out"; then
      echo "SELFTEST FAIL  ${n}: output missing \"${needle}\""
      sed 's/^/    /' <<<"$out"
      pass=0
      return
    fi
    echo "selftest ok    ${n} (${needle:-passes clean})"
  }
  _check_off() {   # like _check but with the AI-lifestyle flag forced OFF
    local n="$1" want_rc="$2" needle="$3" out rc=0
    out="$(READMEGATE_DESIGNS_DIR="$tmp" READMEGATE_AI_LIFESTYLE=false bash "$SELF" "$n" 2>&1)" || rc=$?
    if [[ "$rc" != "$want_rc" ]]; then
      echo "SELFTEST FAIL  ${n} (flag off): expected exit ${want_rc}, got ${rc}"
      sed 's/^/    /' <<<"$out"
      pass=0
      return
    fi
    if [[ -n "$needle" ]] && ! grep -qF "$needle" <<<"$out"; then
      echo "SELFTEST FAIL  ${n} (flag off): output missing \"${needle}\""
      sed 's/^/    /' <<<"$out"
      pass=0
      return
    fi
    echo "selftest ok    ${n} (flag off; ${needle:-passes clean})"
  }

  local d
  # The canonical disclosure block a good fixture appends: inline embed with
  # the label, then the "geometry is approximate" caption directly below.
  _disclosed() {   # _disclosed <dir> [png-path]
    local dd="$1" p="${2:-previews/lifestyle-hero.png}"
    {
      printf '\n![AI-styled scene: the fixture on a desk](%s)\n\n' "$p"
      printf '*AI-generated impression for general illustration only — geometry is approximate and may not exactly match the printed part.*\n'
    } >>"$dd/README.md"
  }

  # good: embedded, labeled, canonical caption directly below -> passes
  d="$(_fixture good)"; : >"$d/previews/lifestyle-hero.png"; _disclosed "$d"
  _check good 0 ""

  # good with a markdown title attribute on the embed -> still passes (the
  # title must not hide the embed from the scanner). Regression: fb-title-attr.
  d="$(_fixture good-title)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n![AI-styled scene: on a desk](previews/lifestyle-hero.png "Studio look")\n\n'
    printf '*AI-generated impression — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check good-title 0 ""

  # missing-embed: committed PNG, never referenced -> MISSING_EMBED
  d="$(_fixture missing-embed)"; : >"$d/previews/lifestyle-hero.png"
  _check missing-embed 1 "never shows it"

  # over-budget: proper disclosure, but the PNG exceeds MAX_SHOT_BYTES
  d="$(_fixture over-budget)"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/lifestyle-hero.png"; _disclosed "$d"
  _check over-budget 1 "over the"

  # missing-label: canonical caption present, but no "AI-styled scene" label
  d="$(_fixture missing-label)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n![The fixture on a desk](previews/lifestyle-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check missing-label 1 "AI-styled scene"

  # missing-note: labeled embed, but the caption below lacks the canonical phrase
  d="$(_fixture missing-note)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n![AI-styled scene: on a desk](previews/lifestyle-hero.png)\n\n'
    printf 'Just some ordinary prose that discloses nothing.\n'
  } >>"$d/README.md"
  _check missing-note 1 "geometry is approximate"

  # negated-note: caption carries the tokens but negates them ("geometry is
  # exact, not approximate") -> the canonical phrase is absent -> MISSING_NOTE.
  # Regression for the semantic-gaming bypass (fo-negated-note).
  d="$(_fixture negated-note)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n![AI-styled scene: on a desk](previews/lifestyle-hero.png)\n\n'
    printf 'A genuine studio photograph, not an AI-generated render, and the geometry is exact, not approximate.\n'
  } >>"$d/README.md"
  _check negated-note 1 "geometry is approximate"

  # decoy: one disclosed embed and one undisclosed embed of the SAME png ->
  # every embed must be disclosed -> MISSING_LABEL. Regression: fo-dup-decoy /
  # disclosure-buried-on-second-embed (the "any embed OK" bypass).
  d="$(_fixture decoy)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n![Studio hero shot](previews/lifestyle-hero.png)\n\n'
    printf 'Straight off the print farm — exactly what you get.\n\n'
    printf '## Reference\n\n![AI-styled scene: on a shelf](previews/lifestyle-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check decoy 1 "AI-styled scene"

  # html-hero: an <img> hero (undisclosed) beside a compliant markdown decoy ->
  # the path appears outside an inline embed -> EXTRA_REF. Regression:
  # fo-html-hero-md-decoy (HTML embeds are invisible to the disclosure scan).
  d="$(_fixture html-hero)"; : >"$d/previews/lifestyle-hero.png"
  {
    printf '\n<img src="previews/lifestyle-hero.png" width="900" alt="on a desk">\n\n'
    printf 'The finished part, ready to mount.\n\n'
    printf '## Details\n\n![AI-styled scene: on a bench](previews/lifestyle-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check html-hero 1 "referenced outside an inline markdown image"

  # uppercase-ext: an undisclosed .PNG must still be caught (case-insensitive
  # trigger). Regression: fo-uppercase-ext.
  d="$(_fixture uppercase-ext)"; : >"$d/previews/lifestyle-hero.PNG"
  {
    printf '\n![The fixture in a camper van](previews/lifestyle-hero.PNG)\n\n'
    printf 'Ready to install straight off the bed.\n'
  } >>"$d/README.md"
  _check uppercase-ext 1 "AI-styled scene"

  # --- Motion clips (previews/lifestyle-*.gif, issue #75). Same disclosure
  # machinery, so one fixture per failure mode proves the .gif trigger and the
  # per-format budget dispatch — without these the whole motion extension
  # could be reverted and every gate in the repo would stay green.

  # motion-good: a disclosed clip -> passes
  d="$(_fixture motion-good)"; : >"$d/previews/lifestyle-turntable.gif"
  _disclosed "$d" previews/lifestyle-turntable.gif
  _check motion-good 0 ""

  # motion-missing-embed: committed clip, never referenced -> MISSING_EMBED
  d="$(_fixture motion-missing-embed)"; : >"$d/previews/lifestyle-turntable.gif"
  _check motion-missing-embed 1 "never shows it"

  # motion-over-budget: disclosed, but the clip exceeds MAX_GIF_BYTES
  d="$(_fixture motion-over-budget)"
  truncate -s "$((MAX_GIF_BYTES + 1))" "$d/previews/lifestyle-turntable.gif"
  _disclosed "$d" previews/lifestyle-turntable.gif
  _check motion-over-budget 1 "over the"

  # motion-gif-budget-not-png: a clip sized over the PNG budget but under the
  # GIF budget must PASS — the one fixture that pins the per-format budget
  # dispatch (a regression to a single MAX_SHOT_BYTES check fails here).
  d="$(_fixture motion-gif-budget-not-png)"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/lifestyle-turntable.gif"
  _disclosed "$d" previews/lifestyle-turntable.gif
  _check motion-gif-budget-not-png 0 ""

  # motion-missing-label: caption present, no "AI-styled scene" label
  d="$(_fixture motion-missing-label)"; : >"$d/previews/lifestyle-turntable.gif"
  {
    printf '\n![The shutter in motion](previews/lifestyle-turntable.gif)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check motion-missing-label 1 "AI-styled scene"

  # motion-missing-note: labeled clip, caption lacks the canonical phrase
  d="$(_fixture motion-missing-note)"; : >"$d/previews/lifestyle-turntable.gif"
  {
    printf '\n![AI-styled scene: the part in motion](previews/lifestyle-turntable.gif)\n\n'
    printf 'Watch it glide.\n'
  } >>"$d/README.md"
  _check motion-missing-note 1 "geometry is approximate"

  # motion-html-hero: an <img> clip beside a compliant markdown decoy -> EXTRA_REF
  d="$(_fixture motion-html-hero)"; : >"$d/previews/lifestyle-turntable.gif"
  {
    printf '\n<img src="previews/lifestyle-turntable.gif" width="900" alt="in motion">\n\n'
    printf 'See it work.\n\n'
    printf '## Details\n\n![AI-styled scene: in motion](previews/lifestyle-turntable.gif)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check motion-html-hero 1 "referenced outside an inline markdown image"

  # motion-uppercase-ext: an undisclosed .GIF must still be caught
  d="$(_fixture motion-uppercase-ext)"; : >"$d/previews/lifestyle-turntable.GIF"
  {
    printf '\n![The part in motion](previews/lifestyle-turntable.GIF)\n\n'
    printf 'Straight off the printer.\n'
  } >>"$d/README.md"
  _check motion-uppercase-ext 1 "AI-styled scene"

  # motion-uppercase-gif-budget: a disclosed .GIF over the PNG budget but
  # under the GIF budget must PASS — pins the lowercasing that routes an
  # uppercase extension to the GIF budget (dropping it would judge this
  # file against MAX_SHOT_BYTES and fail it).
  d="$(_fixture motion-uppercase-gif-budget)"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/lifestyle-turntable.GIF"
  _disclosed "$d" previews/lifestyle-turntable.GIF
  _check motion-uppercase-gif-budget 0 ""

  # --- Product stills (previews/product-still-*.png, tier 1.5). A bare-part AI
  # still is nominally image-to-image from a tier-1 render, but an AI repaint all
  # the same (the provider ignores the seed's shape, issue #302), so it carries
  # the IDENTICAL disclosure and reuses lifestyle_disclosure()
  # verbatim. No product-still-*.png exists in designs/ yet, so these fixtures
  # are the ONLY proof the product-still- trigger fires — without them the glob
  # branch could be dropped and every gate in the repo would stay green.

  # still-good: a disclosed product still -> passes
  d="$(_fixture still-good)"; : >"$d/previews/product-still-hero.png"
  _disclosed "$d" previews/product-still-hero.png
  _check still-good 0 ""

  # still-missing-embed: committed still, never referenced -> MISSING_EMBED
  d="$(_fixture still-missing-embed)"; : >"$d/previews/product-still-hero.png"
  _check still-missing-embed 1 "never shows it"

  # still-over-budget: disclosed, but the PNG exceeds MAX_SHOT_BYTES (product
  # stills take the product-shot budget, like lifestyle stills)
  d="$(_fixture still-over-budget)"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/product-still-hero.png"
  _disclosed "$d" previews/product-still-hero.png
  _check still-over-budget 1 "over the"

  # still-missing-label: canonical caption present, no "AI-styled scene" label
  d="$(_fixture still-missing-label)"; : >"$d/previews/product-still-hero.png"
  {
    printf '\n![The bare part on a white sweep](previews/product-still-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check still-missing-label 1 "AI-styled scene"

  # still-missing-note: labeled still, caption lacks the canonical phrase
  d="$(_fixture still-missing-note)"; : >"$d/previews/product-still-hero.png"
  {
    printf '\n![AI-styled scene: the bare part](previews/product-still-hero.png)\n\n'
    printf 'Just the part, nothing else around it.\n'
  } >>"$d/README.md"
  _check still-missing-note 1 "geometry is approximate"

  # still-decoy: one undisclosed and one disclosed embed of the SAME still ->
  # every embed must be disclosed -> MISSING_LABEL
  d="$(_fixture still-decoy)"; : >"$d/previews/product-still-hero.png"
  {
    printf '\n![Hero product still](previews/product-still-hero.png)\n\n'
    printf 'Straight off the print farm.\n\n'
    printf '## Reference\n\n![AI-styled scene: the bare part](previews/product-still-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check still-decoy 1 "AI-styled scene"

  # still-html-hero: an <img> still beside a compliant markdown decoy -> EXTRA_REF
  d="$(_fixture still-html-hero)"; : >"$d/previews/product-still-hero.png"
  {
    printf '\n<img src="previews/product-still-hero.png" width="900" alt="bare part">\n\n'
    printf 'The finished part.\n\n'
    printf '## Details\n\n![AI-styled scene: the bare part](previews/product-still-hero.png)\n\n'
    printf '*AI-generated — geometry is approximate and may not match the print.*\n'
  } >>"$d/README.md"
  _check still-html-hero 1 "referenced outside an inline markdown image"

  # still-uppercase-ext: an undisclosed .PNG must still be caught (case-insensitive)
  d="$(_fixture still-uppercase-ext)"; : >"$d/previews/product-still-hero.PNG"
  {
    printf '\n![The bare part](previews/product-still-hero.PNG)\n\n'
    printf 'Ready to print.\n'
  } >>"$d/README.md"
  _check still-uppercase-ext 1 "AI-styled scene"

  # --- AI-lifestyle feature flag (issue #302). Every fixture above runs with
  # READMEGATE_AI_LIFESTYLE=true (forced on by _check), so requirement 9 fires.
  # These pin the flag itself: the SAME undisclosed committed image FAILS when
  # the tier is on and PASSES when it is off — proving the gate both fires and
  # switches off, so "hide the existing AI imagery behind the flag" is honest.

  # flag-off-lifestyle: a committed lifestyle still, never embedded/disclosed.
  d="$(_fixture flag-off-lifestyle)"; : >"$d/previews/lifestyle-hero.png"
  _check flag-off-lifestyle 1 "never shows it"   # flag ON  -> MISSING_EMBED fails
  _check_off flag-off-lifestyle 0 ""             # flag OFF -> requirement 9 skipped, passes

  # flag-off-still: same for a product still, so the off-switch covers the whole
  # AI family, not just lifestyle-*.
  d="$(_fixture flag-off-still)"; : >"$d/previews/product-still-hero.png"
  _check flag-off-still 1 "never shows it"       # flag ON  -> fails
  _check_off flag-off-still 0 ""                 # flag OFF -> passes

  # --- Assembly (previews/exploded.png, issue #157). A design with an
  # assembly.conf must commit the exploded view, embed it, and stay in budget.
  # These fixtures pin the rule itself, so it cannot be weakened while the
  # designs that ship an assembly.conf happen to satisfy it anyway.

  # asm-good: assembly.conf present, exploded.png embedded in budget -> passes
  d="$(_fixture asm-good)"; : >"$d/previews/exploded.png"
  : >"$d/assembly.conf"
  printf '\n![Exploded view](previews/exploded.png)\n' >>"$d/README.md"
  _check asm-good 0 ""

  # asm-missing-png: assembly.conf present, exploded.png absent -> fails
  d="$(_fixture asm-missing-png)"; : >"$d/assembly.conf"
  _check asm-missing-png 1 "is missing"

  # asm-over-budget: embedded, but exploded.png exceeds MAX_SHOT_BYTES
  d="$(_fixture asm-over-budget)"; : >"$d/assembly.conf"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/exploded.png"
  printf '\n![Exploded view](previews/exploded.png)\n' >>"$d/README.md"
  _check asm-over-budget 1 "over the"

  # asm-unembedded: PNG present and in budget, but not in the README -> fails
  d="$(_fixture asm-unembedded)"
  : >"$d/previews/exploded.png"; : >"$d/assembly.conf"
  _check asm-unembedded 1 "doesn't embed"

  # --- Assembly guide (guide-* lines in assembly.conf): the animated GIF and
  # the step sheet replace exploded.png, each committed, embedded, in budget.
  # _guide_conf <dir> — a manifest in guide mode (one guide-* line is enough:
  # the gate only reads which mode it is in, never the guide itself).
  _guide_conf() {
    printf 'part: body() | 1 | the body\nguide-view: front | 0,0,0,55,0,25,140\n' >"$1/assembly.conf"
  }
  # _guide_art <dir> — commit and embed both guide artifacts.
  _guide_art() {
    : >"$1/previews/assembly-guide.gif"; : >"$1/previews/assembly-steps.png"
    printf '\n![Assembly guide](previews/assembly-guide.gif)\n\n![Steps](previews/assembly-steps.png)\n' >>"$1/README.md"
  }

  # asm-guide-good: guide mode, both artifacts embedded, no exploded.png -> passes
  d="$(_fixture asm-guide-good)"; _guide_conf "$d"; _guide_art "$d"
  _check asm-guide-good 0 ""

  # asm-guide-missing-sheet: the GIF but no step sheet -> fails
  d="$(_fixture asm-guide-missing-sheet)"; _guide_conf "$d"; _guide_art "$d"
  rm "$d/previews/assembly-steps.png"
  _check asm-guide-missing-sheet 1 "assembly-steps.png is missing"

  # asm-guide-over-budget: the GIF exceeds MAX_GIF_BYTES -> fails
  d="$(_fixture asm-guide-over-budget)"; _guide_conf "$d"; _guide_art "$d"
  truncate -s "$((MAX_GIF_BYTES + 1))" "$d/previews/assembly-guide.gif"
  _check asm-guide-over-budget 1 "over the"

  # asm-guide-sheet-over-budget: the step sheet exceeds MAX_SHOT_BYTES -> fails
  d="$(_fixture asm-guide-sheet-over-budget)"; _guide_conf "$d"; _guide_art "$d"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/assembly-steps.png"
  _check asm-guide-sheet-over-budget 1 "over the $((MAX_SHOT_BYTES / 1024 / 1024)) MiB"

  # asm-guide-missing-gif: the step sheet but no GIF -> fails
  d="$(_fixture asm-guide-missing-gif)"; _guide_conf "$d"; _guide_art "$d"
  rm "$d/previews/assembly-guide.gif"
  _check asm-guide-missing-gif 1 "assembly-guide.gif is missing"

  # asm-guide-gif-under-shot-cap: a GIF between the shot and GIF budgets is
  # fine — the GIF is held to MAX_GIF_BYTES, not MAX_SHOT_BYTES -> passes
  d="$(_fixture asm-guide-gif-budget)"; _guide_conf "$d"; _guide_art "$d"
  truncate -s "$((MAX_SHOT_BYTES + 1))" "$d/previews/assembly-guide.gif"
  _check asm-guide-gif-budget 0 ""

  # asm-guide-unembedded: both committed, the GIF not in the README -> fails
  d="$(_fixture asm-guide-unembedded)"; _guide_conf "$d"
  : >"$d/previews/assembly-guide.gif"; : >"$d/previews/assembly-steps.png"
  printf '\n![Steps](previews/assembly-steps.png)\n' >>"$d/README.md"
  _check asm-guide-unembedded 1 "doesn't embed previews/assembly-guide.gif"

  # asm-guide-sheet-unembedded: both committed, the sheet not in the README -> fails
  d="$(_fixture asm-guide-sheet-unembedded)"; _guide_conf "$d"
  : >"$d/previews/assembly-guide.gif"; : >"$d/previews/assembly-steps.png"
  printf '\n![Assembly guide](previews/assembly-guide.gif)\n' >>"$d/README.md"
  _check asm-guide-sheet-unembedded 1 "doesn't embed previews/assembly-steps.png"

  # asm-guide-linked: both committed, the GIF only LINKED ([text](path)) while
  # the sheet and another preview are images -> fails: a link shows nothing
  d="$(_fixture asm-guide-linked)"; _guide_conf "$d"
  : >"$d/previews/assembly-guide.gif"; : >"$d/previews/assembly-steps.png"
  printf '\n[Open the guide](previews/assembly-guide.gif)\n\n![Steps](previews/assembly-steps.png)\n' >>"$d/README.md"
  _check asm-guide-linked 1 "doesn't embed previews/assembly-guide.gif"

  # asm-guide-sheet-linked: the GIF an image, the step sheet only linked -> fails
  d="$(_fixture asm-guide-sheet-linked)"; _guide_conf "$d"
  : >"$d/previews/assembly-guide.gif"; : >"$d/previews/assembly-steps.png"
  printf '\n![Assembly guide](previews/assembly-guide.gif)\n\n[Step sheet](previews/assembly-steps.png)\n' >>"$d/README.md"
  _check asm-guide-sheet-linked 1 "doesn't embed previews/assembly-steps.png"

  # asm-guide-titled: both embedded as images with a title -> passes (a
  # title is still an image embed)
  d="$(_fixture asm-guide-titled)"; _guide_conf "$d"
  : >"$d/previews/assembly-guide.gif"; : >"$d/previews/assembly-steps.png"
  printf '\n![Assembly guide](previews/assembly-guide.gif "the build")\n\n![Steps](previews/assembly-steps.png "every step")\n' >>"$d/README.md"
  _check asm-guide-titled 0 ""

  # asm-linked: a plain manifest whose exploded view is only linked -> fails
  d="$(_fixture asm-linked)"
  printf 'part: body() | 1 | the body\n' >"$d/assembly.conf"
  : >"$d/previews/exploded.png"
  printf '\n[Exploded view](previews/exploded.png)\n' >>"$d/README.md"
  _check asm-linked 1 "doesn't embed previews/exploded.png"

  # asm-guide-stale-titled: the stale exploded view kept as a titled image
  # embed is still a stale picture -> fails
  d="$(_fixture asm-guide-stale-titled)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n![Exploded view](previews/exploded.png "old")\n' >>"$d/README.md"
  _check asm-guide-stale-titled 1 "still embeds previews/exploded.png"

  # asm-guide-stale-titled-link: the stale exploded view kept as a titled
  # LINK — not an image, and the title defeats a literal "](path)" -> fails
  d="$(_fixture asm-guide-stale-titled-link)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n[Old view](previews/exploded.png "Old view")\n' >>"$d/README.md"
  _check asm-guide-stale-titled-link 1 "still embeds previews/exploded.png"

  # asm-guide-stale-ref: a reference-style image whose definition names the
  # stale file -> fails
  d="$(_fixture asm-guide-stale-ref)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n![Exploded view][old]\n\n[old]: previews/exploded.png\n' >>"$d/README.md"
  _check asm-guide-stale-ref 1 "still embeds previews/exploded.png"

  # asm-guide-stale-angle: an <angle-bracketed>, ./-prefixed link -> fails
  d="$(_fixture asm-guide-stale-angle)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n[Old view](<./previews/exploded.png>)\n' >>"$d/README.md"
  _check asm-guide-stale-angle 1 "still embeds previews/exploded.png"

  # asm-guide-stale-html: an HTML <img src> of the stale file -> fails
  d="$(_fixture asm-guide-stale-html)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n<img src="previews/exploded.png" width="600" alt="old">\n' >>"$d/README.md"
  _check asm-guide-stale-html 1 "still embeds previews/exploded.png"

  # asm-guide-stale-wrapped: a code span wrapped across two lines, then a
  # stale LINK (not an image — $images would catch those) and another code
  # span on line 2. CommonMark closes the first span at `higher`; the link
  # must remain outside nocode -> fails
  d="$(_fixture asm-guide-stale-wrapped)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n%s\n%s\n' 'Set `base_w' 'higher` to widen the base; [Old view](previews/exploded.png) as in `base_l`.' >>"$d/README.md"
  _check asm-guide-stale-wrapped 1 "still embeds previews/exploded.png"

  # asm-guide-stale-unmatched-tick: a lone backtick on one line (no same-
  # length closer in the paragraph — the next span uses double backticks)
  # stays literal; the stale link on the next line is still a reference -> fails
  d="$(_fixture asm-guide-stale-unmatched-tick)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n%s\n%s\n' 'See `note' '[Old view](previews/exploded.png) as in ``base_l``.' >>"$d/README.md"
  _check asm-guide-stale-unmatched-tick 1 "still embeds previews/exploded.png"

  # asm-guide-stale-dbltick: a multi-backtick span (inner single backtick)
  # followed by a stale link — the span must not eat past its closer -> fails
  d="$(_fixture asm-guide-stale-dbltick)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n%s\n' 'See ``foo ` bar`` then [Old view](previews/exploded.png).' >>"$d/README.md"
  _check asm-guide-stale-dbltick 1 "still embeds previews/exploded.png"

  # asm-guide-codespan-wrapped-ok: the stale path lives only inside a valid
  # wrapped multi-line code span — naming it in backticks is no reference -> passes
  d="$(_fixture asm-guide-codespan-wrapped-ok)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n%s\n%s\n' 'The guide replaced `see' '[Old view](previews/exploded.png)` — do not re-link it.' >>"$d/README.md"
  _check asm-guide-codespan-wrapped-ok 0 ""

  # asm-guide-codespan-ok: a single-line code span naming the path is no
  # reference either -> passes
  d="$(_fixture asm-guide-codespan-ok)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n%s\n' 'The guide replaced `previews/exploded.png`; leave it out of the page.' >>"$d/README.md"
  _check asm-guide-codespan-ok 0 ""

  # asm-guide-stale-upper: HTML attribute names in upper case -> fails
  d="$(_fixture asm-guide-stale-upper)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n<IMG SRC="previews/exploded.png" ALT="old">\n' >>"$d/README.md"
  _check asm-guide-stale-upper 1 "still embeds previews/exploded.png"

  # asm-guide-stale-srcset: the stale file as a later srcset candidate -> fails
  d="$(_fixture asm-guide-stale-srcset)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n<img srcset="previews/assembly-steps.png 1x, previews/exploded.png 2x" alt="old">\n' >>"$d/README.md"
  _check asm-guide-stale-srcset 1 "still embeds previews/exploded.png"

  # asm-guide-stale-quoted-ref: a reference definition inside a blockquote,
  # which still defines the label the quoted image uses -> fails
  d="$(_fixture asm-guide-stale-quoted-ref)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n> ![Exploded view][old]\n>\n> [old]: previews/exploded.png\n' >>"$d/README.md"
  _check asm-guide-stale-quoted-ref 1 "still embeds previews/exploded.png"

  # asm-guide-stale-list-ref: a reference definition on a list item's
  # first line still defines the label the image uses -> fails
  d="$(_fixture asm-guide-stale-list-ref)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n![Exploded view][old]\n\n- [old]: previews/exploded.png\n' >>"$d/README.md"
  _check asm-guide-stale-list-ref 1 "still embeds previews/exploded.png"

  # asm-guide-stale-list-indent: a definition on a list item's continuation
  # line, indented four spaces under a "10." marker -> fails
  d="$(_fixture asm-guide-stale-list-indent)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n10. ![Exploded view][old]\n\n    [old]: previews/exploded.png\n' >>"$d/README.md"
  _check asm-guide-stale-list-indent 1 "still embeds previews/exploded.png"

  # asm-guide-stale-mentions: the file named in code spans, and an image of a
  # different file, are no reference to it -> passes (the control that keeps
  # the rows above from passing on a rule that refuses everything)
  d="$(_fixture asm-guide-stale-mentions)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"; : >"$d/previews/exploded.png-old.png"
  printf '\n%s\n\n%s\n' "The guide replaced \`previews/exploded.png\`; no \`[x](previews/exploded.png)\` is left." \
    '![Older render](previews/exploded.png-old.png "older")' >>"$d/README.md"
  _check asm-guide-stale-mentions 0 ""

  # asm-guide-stale-exploded: converted to a guide but still showing the old
  # exploded view, which guide mode never refreshes -> fails
  d="$(_fixture asm-guide-stale-exploded)"; _guide_conf "$d"; _guide_art "$d"
  : >"$d/previews/exploded.png"
  printf '\n![Exploded view](previews/exploded.png)\n' >>"$d/README.md"
  _check asm-guide-stale-exploded 1 "still embeds previews/exploded.png"

  # asm-guide-commented: a commented-out guide line is not guide mode, so the
  # plain manifest still owes exploded.png -> fails on exploded.png
  d="$(_fixture asm-guide-commented)"; _guide_art "$d"
  printf 'part: body() | 1 | the body\n# guide-view: front | 0,0,0,55,0,25,140\n' >"$d/assembly.conf"
  _check asm-guide-commented 1 "exploded.png is missing"

  # --- Animations and product shots: every animations.conf / shots.conf
  # entry must be EMBEDDED as an image, not merely linked.
  # anim-good: the GIF embedded -> passes
  d="$(_fixture anim-good)"; printf 'spin | turntable\n' >"$d/animations.conf"
  : >"$d/previews/spin.gif"; printf '\n![Spin](previews/spin.gif)\n' >>"$d/README.md"
  _check anim-good 0 ""

  # anim-linked: the GIF only linked -> fails
  d="$(_fixture anim-linked)"; printf 'spin | turntable\n' >"$d/animations.conf"
  : >"$d/previews/spin.gif"; printf '\n[Spin](previews/spin.gif)\n' >>"$d/README.md"
  _check anim-linked 1 "doesn't embed previews/spin.gif"

  # shot-good: the product shot embedded -> passes
  d="$(_fixture shot-good)"; printf 'hero | 0,0,0\n' >"$d/shots.conf"
  : >"$d/previews/hero.png"; printf '\n![Hero](previews/hero.png)\n' >>"$d/README.md"
  _check shot-good 0 ""

  # shot-linked: the product shot only linked -> fails
  d="$(_fixture shot-linked)"; printf 'hero | 0,0,0\n' >"$d/shots.conf"
  : >"$d/previews/hero.png"; printf '\n[Hero](previews/hero.png)\n' >>"$d/README.md"
  _check shot-linked 1 "doesn't embed previews/hero.png"

  # --- GPL/copyleft disclosure (issue #184). A design opts into NopSCADlib
  # (GPL-3.0) — becoming a GPL-3.0 combined work that must name "GPL-3.0" on its
  # product page — either by including NopSCADlib in its entry .scad or by
  # declaring a `vitamin:` in assembly.conf. No design opts in yet, so without
  # these fixtures the whole check could be weakened/deleted and every gate in
  # the repo stays green.

  # _opted_scad <dir> — entry .scad that pulls NopSCADlib in directly.
  _opted_scad() {
    local n; n="$(basename "$1")"
    printf 'include <NopSCADlib/core.scad>\nmodule body() cube([10,10,10]);\nbody();\n' >"$1/${n}.scad"
  }
  # _opted_asm <dir> — assembly.conf declaring a vitamin (the assembly.sh opt-in).
  _opted_asm() {
    printf 'part: body() | 1 | the body\nvitamin: screw(M3_cap_screw,16) | 4 | M3 cap screw\n' >"$1/assembly.conf"
  }
  # _asm_compliant <dir> — satisfy requirement 10 (exploded view committed +
  # embedded, in budget) so a vitamin fixture fails ONLY on the GPL check, not
  # on the assembly requirement as well.
  _asm_compliant() {
    : >"$1/previews/exploded.png"
    printf '\n![Exploded view](previews/exploded.png)\n' >>"$1/README.md"
  }
  # _disclose_gpl <dir> — append the canonical GPL-3.0 disclosure to the README.
  _disclose_gpl() {
    printf '\n## Licensing\n\nThis design incorporates NopSCADlib, a GPL-3.0-licensed part.\n' >>"$1/README.md"
  }

  # scad-good: .scad includes NopSCADlib, README discloses -> passes
  d="$(_fixture gpl-scad-good)"; _opted_scad "$d"; _disclose_gpl "$d"
  _check gpl-scad-good 0 ""

  # scad-missing: .scad includes NopSCADlib, no disclosure -> fails (GPL only)
  d="$(_fixture gpl-scad-missing)"; _opted_scad "$d"
  _check gpl-scad-missing 1 "doesn't disclose"

  # vitamin-good: vitamin declared, assembly satisfied, GPL disclosed -> passes
  d="$(_fixture gpl-vitamin-good)"; _opted_asm "$d"; _asm_compliant "$d"; _disclose_gpl "$d"
  _check gpl-vitamin-good 0 ""

  # vitamin-missing: vitamin declared, assembly satisfied, NO disclosure ->
  # fails on the GPL check only (requirement 10 passes).
  d="$(_fixture gpl-vitamin-missing)"; _opted_asm "$d"; _asm_compliant "$d"
  _check gpl-vitamin-missing 1 "doesn't disclose"

  # vitamin-comment-only: `vitamin:` appears ONLY in a comment (mirrors the real
  # parts-only sushi-battleship-tracker manifest) -> NOT opted, passes with no
  # disclosure. Regression for comment-stripping: a parts-only manifest whose
  # comments mention vitamins must not be forced to disclose.
  d="$(_fixture gpl-vitamin-comment)"; _asm_compliant "$d"
  printf '# vitamin: commented_out() | 1 | not a real vitamin\npart: body() | 1 | body\n' >"$d/assembly.conf"
  _check gpl-vitamin-comment 0 ""

  # scad-commented-include: the NopSCADlib include is commented out (//) so it
  # is not an active combination -> NOT opted, passes with no disclosure.
  # Regression for the // strip that keeps a noted-but-unused include from
  # forcing a disclosure.
  d="$(_fixture gpl-scad-commented)"
  printf '// TODO maybe: include <NopSCADlib/core.scad>\nmodule body() cube([10,10,10]);\nbody();\n' >"$d/$(basename "$d").scad"
  _check gpl-scad-commented 0 ""

  # not-opted: no NopSCADlib anywhere, no disclosure -> unaffected, passes
  d="$(_fixture gpl-not-opted)"
  _check gpl-not-opted 0 ""

  # --- Mechanism preview honesty (requirement 12, the sweetheart-hamster
  # fused-hinge lesson). A mechanism design must embed previews/contact-sheet.png
  # (the as-printed 4-view). The base _fixture is NOT a mechanism (no
  # ci.fitchecks/ci.fusecheck, no print-in-place include) and embeds
  # previews/contact.png, so requirement 12 is inert on every fixture above —
  # these are the only proof it fires, and the only proof it stays scoped to
  # mechanisms. Each of the three opt-in signals gets a fixture.

  # _mech_cs <dir> — commit + embed the as-printed 4-view, satisfying req 12.
  _mech_cs() {
    : >"$1/previews/contact-sheet.png"
    printf '\n![Print layout — the as-printed 4-view](previews/contact-sheet.png)\n' >>"$1/README.md"
  }

  # mech-good: ships ci.fitchecks and embeds the contact sheet -> passes
  d="$(_fixture mech-good)"; : >"$d/ci.fitchecks"; _mech_cs "$d"
  _check mech-good 0 ""

  # mech-missing-png: mechanism (ci.fitchecks), no contact-sheet.png at all -> fails
  d="$(_fixture mech-missing-png)"; : >"$d/ci.fitchecks"
  _check mech-missing-png 1 "render the as-printed 4-view"

  # mech-missing-embed: mechanism, PNG committed but never embedded -> fails
  d="$(_fixture mech-missing-embed)"; : >"$d/ci.fitchecks"
  : >"$d/previews/contact-sheet.png"
  _check mech-missing-embed 1 "must show the as-printed pose"

  # mech-linked: mechanism, the contact sheet only linked -> fails
  d="$(_fixture mech-linked)"; : >"$d/ci.fitchecks"
  : >"$d/previews/contact-sheet.png"
  printf '\n[As printed](previews/contact-sheet.png)\n' >>"$d/README.md"
  _check mech-linked 1 "must show the as-printed pose"

  # mech-fusecheck: the ci.fusecheck signal also triggers req 12 (no PNG) -> fails
  d="$(_fixture mech-fusecheck)"; : >"$d/ci.fusecheck"
  _check mech-fusecheck 1 "render the as-printed 4-view"

  # mech-piplib: the print-in-place include triggers req 12 (no PNG) -> fails.
  # _fixture writes no .scad, so write one that uses the pip library.
  d="$(_fixture mech-piplib)"
  printf 'use <print-in-place.scad>\nmodule m() cube([10,10,10]);\nm();\n' >"$d/mech-piplib.scad"
  _check mech-piplib 1 "render the as-printed 4-view"

  # mech-piplib-commented: the include is commented out (//) so it is NOT an
  # active mechanism -> requirement 12 does not fire, passes with no contact
  # sheet. Regression for the // strip (mirrors gpl-scad-commented).
  d="$(_fixture mech-piplib-commented)"
  printf '// TODO: use <print-in-place.scad>\nmodule m() cube([10,10,10]);\nm();\n' >"$d/mech-piplib-commented.scad"
  _check mech-piplib-commented 0 ""

  # mech-not-triggered: a plain design (no ci.fitchecks/ci.fusecheck, no pip
  # include) with NO contact-sheet.png must still PASS — proving req 12 is
  # scoped to mechanisms and does not force a 4-view on every design.
  d="$(_fixture mech-not-triggered)"
  _check mech-not-triggered 0 ""

  if [[ "$pass" == 1 ]]; then
    echo "ok    readme-gate --selftest: every lifestyle-disclosure, assembly, GPL-disclosure and mechanism-preview guard fires"
    return 0
  fi
  echo "FAIL  readme-gate --selftest: a guard did not fire"
  return 1
}

if [[ "${1:-}" == "--selftest" ]]; then
  run_selftest || fail=1
elif [[ $# -ge 1 ]]; then
  check_one "$1"
else
  found=0
  for dir in "${ROOT}"/*/; do
    [[ -d "$dir" ]] || continue
    found=1
    check_one "$(basename "$dir")"
  done
  if [[ "$found" -eq 0 ]]; then
    echo "no designs found under ${ROOT}/"
  fi
fi

exit "$fail"
