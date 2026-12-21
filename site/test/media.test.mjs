import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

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
    (m) =>
      /a:has\(>\s*img\[src\$="previews\/assembly-guide\.gif"\]\)\s*\{\s*display:\s*none/.test(
        m[1]
      )
  );
  assert.ok(hides, "a reduced-motion rule hides the guide GIF link");
});

test("reduced-motion hides the guide image, not adjacent instruction text", async () => {
  const { Marked } = await import("marked");
  const css = readFileSync(new URL("../assets/site.css", import.meta.url), "utf8");
  // Markdown without a blank line puts the embed and the next sentence in ONE
  // paragraph. stripReadmeMedia wraps the guide in a link; Marked then emits
  // <p><a><img></a>\nKeep the base upright.</p> — the anchor is the only
  // element child, so a p:has(> a:only-child > img) rule would hide the text.
  const { markdown } = stripReadmeMedia(
    "![Guide](previews/assembly-guide.gif)\nKeep the base upright."
  );
  const html = new Marked({ gfm: true }).parse(markdown);
  assert.match(html, /<p>[\s\S]*assembly-guide\.gif[\s\S]*Keep the base upright\.[\s\S]*<\/p>/);
  assert.match(html, /<a[^>]*>\s*<img[^>]*assembly-guide\.gif[^>]*>\s*<\/a>/);
  // The hide rule must target the guide's link wrapper, never that paragraph
  // shape (which :only-child matches even when instruction text is present).
  assert.doesNotMatch(
    css,
    /\.prose p:has\(>\s*a:only-child\s*>\s*img\[src\$="previews\/assembly-guide\.gif"\]\)/
  );
  const reduce = [...css.matchAll(/@media \(prefers-reduced-motion: reduce\) \{([\s\S]*?)\n\}/g)]
    .map((m) => m[1])
    .join("\n");
  assert.match(
    reduce,
    /\.prose a:has\(>\s*img\[src\$="previews\/assembly-guide\.gif"\]\)\s*\{\s*display:\s*none/
  );
  // Standalone guide (blank line after) is still only an <a><img></a> in its
  // paragraph — hiding the anchor is enough; the empty <p> is harmless.
  const alone = stripReadmeMedia("![Guide](previews/assembly-guide.gif)\n\nNext.\n");
  const aloneHtml = new Marked({ gfm: true }).parse(alone.markdown);
  assert.match(aloneHtml, /<p>\s*<a[^>]*>\s*<img[^>]*assembly-guide\.gif[^>]*>\s*<\/a>\s*<\/p>/);
  assert.match(aloneHtml, /<p>\s*Next\.\s*<\/p>/);
});
