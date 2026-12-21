import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

import {
  missingMediaRefs,
  classifyMedia,
  designMedia,
  mediaLabel,
  stripReadmeMedia,
  isInlineMedia,
  INLINE_MEDIA,
  AI_MOTION_DISCLOSURE,
  AI_STILL_DISCLOSURE,
} from "../lib/media.mjs";
import { renderMarkdown } from "../lib/markdown.mjs";

test("classifyMedia knows the repo's filename conventions", () => {
  assert.deepEqual(classifyMedia("product-hero.png"), {
    kind: "Studio render",
    ai: false,
    motion: false,
  });
  assert.deepEqual(classifyMedia("turntable.gif"), {
    kind: "Turntable",
    ai: false,
    motion: true,
  });
  assert.deepEqual(classifyMedia("lifestyle-bench-calipers.png"), {
    kind: "AI-styled scene",
    ai: true,
    motion: false,
  });
  assert.deepEqual(classifyMedia("lifestyle-turntable.gif"), {
    kind: "AI motion clip",
    ai: true,
    motion: true,
  });
  assert.deepEqual(classifyMedia("product-still-hero.png"), {
    kind: "AI-styled scene",
    ai: true,
    motion: false,
  });
  assert.deepEqual(classifyMedia("contact-sheet.png"), {
    kind: "4-view contact sheet",
    ai: false,
    motion: false,
  });
  assert.equal(classifyMedia("cutaway.png").kind, "Detail");
  assert.equal(classifyMedia("shutter-slide.gif").kind, "Animation");
});

test("mediaLabel prettifies filenames and drops the lifestyle prefix", () => {
  assert.equal(mediaLabel("product-hero.png"), "Product Hero");
  assert.equal(mediaLabel("lifestyle-bench-calipers.png"), "Bench Calipers");
  assert.equal(mediaLabel("product-still-hero.png"), "Hero");
});

test("stripReadmeMedia lifts embeds and disclaimers, keeps everything else", () => {
  const md = [
    "# calibration-cube",
    "",
    "The pitch paragraph.",
    "",
    "![Product shot: the cube](previews/product-hero.png)",
    "",
    "![AI scene](previews/lifestyle-x.png)",
    "",
    "*AI-generated impression for general illustration only — geometry is approximate; see the STL.*",
    "",
    "## What you get",
    "",
    "- a cube",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  assert.equal(alts.get("product-hero.png"), "Product shot: the cube");
  assert.equal(alts.get("lifestyle-x.png"), "AI scene");
  assert.ok(!markdown.includes("!["), "image embeds removed");
  assert.ok(!markdown.includes("AI-generated"), "disclaimer removed");
  assert.ok(markdown.includes("# calibration-cube"), "H1 kept");
  assert.ok(markdown.includes("The pitch paragraph."), "prose kept");
  assert.ok(markdown.includes("## What you get"), "sections kept");
});

test("stripReadmeMedia negative control: ordinary italics survive", () => {
  const md = "*This part is deliberately ugly.*\n\nBody.";
  const { markdown } = stripReadmeMedia(md);
  assert.ok(markdown.includes("deliberately ugly"));
});

test("stripReadmeMedia lifts a product-still embed carrying a Markdown title", () => {
  // readme-gate.sh accepts a title attribute on an AI embed; the strip regex
  // must too, or the disclosure line is left in the served prose.
  const md = [
    '![AI-styled scene: bare part](previews/product-still-hero.png "Studio look")',
    "",
    "*AI-generated impression for general illustration only — geometry is approximate; see the STL.*",
    "",
    "Body.",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  assert.equal(alts.get("product-still-hero.png"), "AI-styled scene: bare part");
  assert.ok(!markdown.includes("!["), "titled embed removed");
  assert.ok(!markdown.includes("AI-generated"), "disclaimer after titled embed removed");
  assert.ok(markdown.includes("Body."), "prose kept");
});

test("designMedia orders hero first, contact sheet last, embeds in between", () => {
  const design = {
    title: "calibration-cube",
    previews: [
      "contact-sheet.png",
      "lifestyle-bench-calipers.png",
      "product-hero.png",
      "size-marker.png",
      "turntable.gif",
      "cameras.conf", // not media — must be filtered
    ],
  };
  const alts = new Map([
    ["product-hero.png", "hero alt"],
    ["lifestyle-bench-calipers.png", "scene alt"],
    ["size-marker.png", "marker alt"],
    ["turntable.gif", "turn alt"],
  ]);
  const media = designMedia(design, alts);
  assert.deepEqual(
    media.map((m) => m.file),
    [
      "product-hero.png",
      "lifestyle-bench-calipers.png",
      "size-marker.png",
      "turntable.gif",
      "contact-sheet.png",
    ]
  );
  assert.equal(media[0].alt, "hero alt");
});

test("designMedia carries the right disclosure per AI media", () => {
  const media = designMedia({
    title: "x",
    previews: ["lifestyle-a.png", "lifestyle-b.gif", "product-hero.png"],
  });
  const byFile = new Map(media.map((m) => [m.file, m]));
  assert.equal(byFile.get("lifestyle-a.png").disclosure, AI_STILL_DISCLOSURE);
  assert.equal(byFile.get("lifestyle-b.gif").disclosure, AI_MOTION_DISCLOSURE);
  assert.equal(byFile.get("product-hero.png").disclosure, null);
});

test("designMedia carries the AI still disclosure for a product still", () => {
  const media = designMedia({
    title: "x",
    previews: ["product-still-hero.png"],
  });
  assert.equal(media[0].ai, true);
  assert.equal(media[0].motion, false);
  assert.equal(media[0].disclosure, AI_STILL_DISCLOSURE);
});

test("designMedia falls back to a title-derived alt for unembedded previews", () => {
  const media = designMedia({ title: "Widget", previews: ["cutaway.png"] });
  assert.equal(media[0].alt, "Widget — Cutaway");
});

test("stripReadmeMedia keeps a disclaimer not preceded by an AI embed", () => {
  const md = [
    "![Studio shot](previews/product-hero.png)",
    "",
    "*AI-generated impression for general illustration only — geometry is approximate.*",
    "",
    "Body.",
  ].join("\n");
  const { markdown } = stripReadmeMedia(md);
  assert.ok(
    markdown.includes("AI-generated"),
    "a disclaimer after non-AI media is content, not a lifted disclosure"
  );
});

test("stripReadmeMedia strips the disclaimer only when an AI embed precedes it", () => {
  const md = [
    "![AI scene](previews/lifestyle-x.png)",
    "",
    "*AI-generated impression for general illustration only — geometry is approximate.*",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  assert.ok(alts.has("lifestyle-x.png"));
  assert.ok(!markdown.includes("AI-generated"));
});

test("stripReadmeMedia strips the disclaimer after a product-still embed too", () => {
  const md = [
    "![AI product still](previews/product-still-hero.png)",
    "",
    "*AI-generated impression for general illustration only — geometry is approximate.*",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  assert.ok(alts.has("product-still-hero.png"));
  assert.ok(!markdown.includes("AI-generated"));
});

test("stripReadmeMedia policy: an embed inside a table row stays in the prose", () => {
  const md = [
    "| Closed assembly | Cutaway |",
    "|---|---|",
    "| ![Assembly](previews/assembly.png) | ![Cutaway](previews/cutaway.png) |",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  assert.equal(alts.size, 0, "in-context embeds are not lifted");
  assert.ok(markdown.includes("previews/assembly.png"), "table structure survives intact");
});

test("missingMediaRefs flags lifted embeds naming absent previews", () => {
  const { alts } = stripReadmeMedia("![x](previews/gone.png)\n\n![y](previews/here.png)");
  assert.deepEqual(missingMediaRefs(alts, ["here.png"]), ["gone.png"]);
  assert.deepEqual(missingMediaRefs(alts, ["here.png", "gone.png"]), []);
});

test("stripReadmeMedia keeps assembly instructions in the prose, beside their steps", () => {
  const md = [
    "## Assembly & use",
    "",
    "![The guide](previews/assembly-guide.gif)",
    "",
    "Every step is also on one sheet:",
    "",
    '![All steps](previews/assembly-steps.png "Steps")',
    "",
    "![Exploded](previews/exploded.png)",
    "",
    "![Section](previews/section.png)",
    "",
    "1. First step.",
  ].join("\n");
  const { markdown, alts } = stripReadmeMedia(md);
  // Each stays where it was, linked to its full-size file (the title kept).
  assert.ok(markdown.includes("[![The guide](previews/assembly-guide.gif)](previews/assembly-guide.gif)"));
  assert.ok(markdown.includes('[![All steps](previews/assembly-steps.png "Steps")](previews/assembly-steps.png)'));
  assert.ok(markdown.includes("[![Exploded](previews/exploded.png)](previews/exploded.png)"));
  assert.ok(
    markdown.indexOf("assembly-guide.gif") < markdown.indexOf("Every step is also on one sheet:") &&
      markdown.indexOf("Every step is also on one sheet:") < markdown.indexOf("assembly-steps.png"),
    "in README order, beside the text that refers to them"
  );
  // Recorded all the same, so the stage keeps their alt text and README order.
  assert.equal(alts.get("assembly-guide.gif"), "The guide");
  assert.equal(alts.get("assembly-steps.png"), "All steps");
  assert.equal(alts.get("exploded.png"), "Exploded");
  // Negative control: an ordinary detail shot in the same section still lifts.
  assert.equal(alts.get("section.png"), "Section");
  assert.ok(!markdown.includes("previews/section.png"), "a detail shot still moves to the stage");
  assert.ok(markdown.includes("Every step is also on one sheet:"), "prose kept");
});

test("INLINE_MEDIA is the exploded view, the guide GIF and the step sheet", () => {
  assert.deepEqual([...INLINE_MEDIA].sort(), ["assembly-guide.gif", "assembly-steps.png", "exploded.png"]);
  assert.ok(isInlineMedia("assembly-guide.gif"));
  // Negative controls: a near name, a hero, a mechanism animation.
  assert.ok(!isInlineMedia("assembly.png"));
  assert.ok(!isInlineMedia("product-hero.png"));
  assert.ok(!isInlineMedia("shutter-slide.gif"));
  assert.ok(!isInlineMedia("lifestyle-assembly-guide.gif"));
});

test("stripReadmeMedia: a disclaimer after an inline assembly embed is prose, not a lifted disclosure", () => {
  const md = [
    "![AI scene](previews/lifestyle-x.png)",
    "",
    "![The guide](previews/assembly-guide.gif)",
    "",
    "*AI-generated impression for general illustration only — geometry is approximate.*",
  ].join("\n");
  const { markdown } = stripReadmeMedia(md);
  assert.ok(markdown.includes("AI-generated"), "only a disclaimer right after a lifted AI embed is stripped");
});

test("designMedia keeps inline assembly media on the stage with its README alt and order", () => {
  const { alts } = stripReadmeMedia(
    [
      "![Hero](previews/product-hero.png)",
      "![Cut](previews/cutter.png)",
      "![The guide](previews/assembly-guide.gif)",
      "![Sheet](previews/assembly-steps.png)",
      "![Section](previews/section.png)",
    ].join("\n\n")
  );
  const media = designMedia(
    {
      title: "x",
      previews: [
        "section.png",
        "assembly-steps.png",
        "contact-sheet.png",
        "assembly-guide.gif",
        "cutter.png",
        "product-hero.png",
      ],
    },
    alts
  );
  assert.deepEqual(
    media.map((m) => m.file),
    ["product-hero.png", "cutter.png", "assembly-guide.gif", "assembly-steps.png", "section.png", "contact-sheet.png"]
  );
  assert.equal(media.find((m) => m.file === "assembly-guide.gif").alt, "The guide");
});

test("site.css prints exactly the inline assembly media in colour", () => {
  const css = readFileSync(new URL("../assets/site.css", import.meta.url), "utf8");
  // Every `.prose img[src$="previews/<file>"]` selector in the stylesheet.
  const matches = [...css.matchAll(/\.prose img\[src\$="previews\/([^"]+)"\]/g)];
  const selected = matches.map((m) => m[1]);
  assert.deepEqual([...selected].sort(), [...INLINE_MEDIA].sort(), "one selector per INLINE_MEDIA file, no others");
  // ...and they form one rule that turns the grayscale filter off: from the
  // first selector to the rule's brace there is nothing but these selectors,
  // commas and whitespace. (Plain string work, no nested regex quantifier.)
  const start = matches[0].index;
  const open = css.indexOf("{", start);
  let between = css.slice(start, open);
  for (const m of matches) between = between.replace(m[0], "");
  assert.equal(between.replace(/[\s,]/g, ""), "", "the selectors form one rule");
  const body = css.slice(open + 1, css.indexOf("}", open));
  assert.match(body, /filter:\s*none/);
  // The house rule it overrides is still there (negative control on the premise).
  assert.ok(css.includes(".prose img, .card-media img { filter: grayscale(1)"));
});

test("missingMediaRefs leaves inline assembly media to the prose checker", () => {
  const { alts } = stripReadmeMedia("![g](previews/assembly-guide.gif)\n\n![y](previews/gone.png)");
  // The guide line stays in the prose, where renderMarkdown reports a missing
  // file; reporting it here too would print the same error twice.
  assert.deepEqual(missingMediaRefs(alts, []), ["gone.png"]);
});

test("site.css hides the looping guide from readers who asked for less motion", () => {
  const css = readFileSync(new URL("../assets/site.css", import.meta.url), "utf8");
  const block = /@media \(prefers-reduced-motion: reduce\) \{([\s\S]*?)\n\}/g;
  const hides = [...css.matchAll(block)].some(
    (m) => /img\[src\$="previews\/assembly-guide\.gif"\]\)\s*\{\s*display:\s*none/.test(m[1])
  );
  assert.ok(hides, "a reduced-motion rule hides the guide GIF");
});

// The selectors of every reduced-motion rule that hides the guide GIF.
// (Plain string work, no nested regex quantifier.)
function guideHides(css) {
  const selectors = [];
  for (const block of css.split("@media (prefers-reduced-motion: reduce) {").slice(1)) {
    for (const rule of block.slice(0, block.indexOf("\n}")).split("}")) {
      const [sel, body = ""] = rule.split("{");
      if (/display:\s*none/.test(body) && sel.includes('img[src$="previews/assembly-guide.gif"]'))
        selectors.push(...sel.split(",").map((s) => s.trim()));
    }
  }
  return selectors;
}

test("reduced motion hides only the guide's link, never text in its paragraph", () => {
  // A line written right before or after the embed, with no blank line
  // between, joins its paragraph. :only-child and :has() see elements, never
  // text, so a rule hiding "the paragraph whose only child is the guide's
  // link" hid that line too. Render the shapes the site really serves.
  const root = mkdtempSync(join(tmpdir(), "guide-"));
  try {
    mkdirSync(join(root, "previews"));
    writeFileSync(join(root, "previews", "assembly-guide.gif"), "");
    const render = (md) => {
      const errors = [];
      const { html } = renderMarkdown(stripReadmeMedia(md).markdown, {
        repoRoot: root,
        sourcePath: join(root, "README.md"),
        onAsset() {},
        onError: (e) => errors.push(e),
        githubBase: "https://example.invalid",
      });
      assert.deepEqual(errors, []);
      return html;
    };
    assert.match(
      render("It builds in 18 steps:\n![Guide](previews/assembly-guide.gif)\nThen follow them."),
      /<p>It builds in 18 steps:\s*<a href="previews\/assembly-guide\.gif"><img [^>]*><\/a>\s*Then follow them\.<\/p>/,
      "text before and after the embed shares the link's paragraph"
    );
    assert.match(
      render("![Guide](previews/assembly-guide.gif)\n\nThen follow them."),
      /<p><a href="previews\/assembly-guide\.gif"><img [^>]*><\/a><\/p>/,
      "...or the link, holding only the image, stands alone in one"
    );
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
  // So the rule hides that link and nothing that can hold text: an
  // image-only paragraph left empty has no height, and its margins collapse
  // into its neighbours'.
  const LINK = '.prose a:has(> img[src$="previews/assembly-guide.gif"])';
  const linkOnly = (selectors) => selectors.length > 0 && selectors.every((s) => s === LINK);
  const css = readFileSync(new URL("../assets/site.css", import.meta.url), "utf8");
  assert.ok(linkOnly(guideHides(css)), "only the guide's link is hidden");
  // Negative control: the paragraph rule this replaced fails the check.
  const paragraphRule = [
    "@media (prefers-reduced-motion: reduce) {",
    '  .prose p:has(> a:only-child > img[src$="previews/assembly-guide.gif"]),',
    `  ${LINK} { display: none; }`,
    "}",
  ].join("\n");
  assert.ok(!linkOnly(guideHides(paragraphRule)), "a rule hiding the paragraph is caught");
});
