# Contributing to print-bench

Two kinds of contribution land here, with different front doors:

- **Contributing to the platform** — the scripts, gates, CI, shared
  libraries, tools, site, and autonomy routines that everything else runs
  on. Start with **[docs/contributing/](docs/contributing/README.md)**:
  the full contributor guide, from environment setup to landing a PR.
- **Designing a part** — bringing an idea and co-designing a printable
  model. A dedicated creator guide is planned; until then the co-design
  workflow in [CLAUDE.md](CLAUDE.md) and the design-brief front door
  (`/intake`, or the *Design brief* issue form) are the path in.

## The short version (platform)

```bash
.claude/hooks/session-start.sh --force   # install the toolchain
./scripts/check.sh                       # the fast pre-commit check set
./scripts/gate.sh --slice                # what CI enforces on designs
./scripts/site.sh                        # site unit tests + the deploy's build
```

Before any push, run `/preflight` in a Claude Code session, or the local
check set the guide walks through in
[Getting started](docs/contributing/getting-started.md) — the commands
above are the core of it, scoped to what you changed. Open PRs as drafts.
Derived artifacts (previews, GIFs, product shots, assembly views, the
README gallery) are generator output you commit yourself, together with
each design's refreshed `.regen-stamp`: CI's `regen` job never pushes to
your branch; it fails the PR when a design the PR reaches carries a
committed `.regen-stamp` that no longer matches its inputs (an archived
design is reached only by a PR that edits its own files; [CI and the
gates](docs/contributing/ci-and-gates.md) has the commands).

Contributions are accepted under the repository's existing terms
(inbound = outbound): the first-party tree is CC-BY-SA-4.0 — see
[LICENSE](LICENSE) and [NOTICE](NOTICE) for the vendored-code boundary.

## These docs are AI-native

The platform docs are plain markdown in the repo, and the product site
serves them machine-readably — an [llms.txt](https://llmstxt.org/) index at
the site root, raw-markdown routes beside every rendered page. The serving
contract lives in one place: "How these docs work" in
[docs/contributing/](docs/contributing/README.md). Point an agent at the
site's `llms.txt` and it has the whole contributor guide without scraping
HTML.
