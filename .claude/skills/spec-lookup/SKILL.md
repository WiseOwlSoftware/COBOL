---
name: spec-lookup
description: Deriving the expected behavior of any COBOL semantics, syntax, output, or "is this a bug" question from the ISO spec, with a checked section/rule citation - for implementing, debugging or adjudicating Wise Owl COBOL.
---

> **Base skill:** `brent-tools:spec-oracle` (or `tools/claude-skills/skills/spec-oracle/SKILL.md` when the plugin is
> not loaded) covers deriving and citing from a standard in general. This overlay says where the COBOL standard and
> its tools live.

# Spec lookup

The spec defines correct behavior; a repro shows only what the compiler does now. The expected result is derived from
the clause, not from a failing diff, and the usual mistake is the reverse.

## Finding the governing rule

`specs/ISO_COBOL_2023.md` is tracked in this repository. (The private `specs-private` submodule holds only the licensed
PDF, needed only to render a page.)

Rules live as **Syntax Rules (SR)** and **General Rules (GR)** per statement (§2023:14.9.x) and clause (§11/§12/§13.x),
plus §8 concepts (classes and categories §2023:8.5, conditions §2023:8.8.4, reference and ref-mod §2023:8.4, standard conversions
§2023:8.5.1, expressions §2023:8.8), §15 intrinsics, Annex A (required documented behavior), Annex E (edition deltas), and
Annex F (obsolete/archaic). `python scripts/spec/where.py <clause> [rule]` lists the code that already cites a rule.
Statement nesting, phrase ownership and scope (which statement a conditional phrase or an imperative-statement belongs to) are decided by §2023:14.5.3 Scope of statements, not by §2023:14.5.1's definitions.

## When a general format (a diagram) is load-bearing

The OCR'd rule text is faithful: apparent garbles are often in the printed standard too, and are left as printed. The
diagrams were lossy, and always in the direction of falsely restrictive syntax: legal source made to look illegal.

- The repaired `Figure notes` block under a diagram was corrected by a full re-render pass; it is authoritative and
  usually answers the question.
- `python scripts/render-spec-page.py <page>` renders the printed page (anchor `page-N` equals PDF page N; needs
  `specs-private`) to settle a remaining doubt by looking at it.

A figure-reading question is answered by the diagram, not the owner. A general format is not derived from prose alone.

## The citation, checked by the project's tool

The base's triple (citation · derived expectation · applicability) is what a golden's expected value is computed
from, not an oracle's output. Applicability here is the edition: does this differ across 85/2002/2014/2023? Annex E
says. A citation carries its edition: `§<edition>:<locator>[ <rule>]`, e.g. `§2023:14.9.25.3 SR1`,
`§1985:VI.5.3.4 GR3` (the Roman section, then that section's own paragraph); `scripts/spec/citation.py` is the format's
specification and its parser.
`python scripts/spec/cite.py --check "§2023:<clause>[ <rule>]" "<text>"` checks it. A citation copied from a note
without re-deriving it is the usual failure. The check covers every part in every edition: the
clause, the rule list of that kind, the ordinal, a sub-item path (`GR6c`, `GR6d.2`), and that the quotation (four real
words or more) lies inside that rule or sub-item; a FAIL names the part (`no-ordinal`, `text-not-in-rule`, ...) and the
designator the text really sits under. In an edition with no rule catalog yet (2014) it reads
rule boundaries from the printed labels and marks the verdict `[LABEL MODE ...]`.

## Latitude and defects in the standard

- **Implementor latitude**: where the ISO spec leaves something to the implementor, choose a reasonable definition.
  Weigh users' expectations, existing programs of GnuCOBOL, IBM and Micro Focus, the fit with .NET and our design, and
  consistency with our other choices. Consider aligning with GnuCOBOL; it is no absolute rule. This settles latitude
  only, not another compiler's non-ISO extensions. The choice and its reason are recorded in `docs/conformance/`
  (a `D-<KEY>.md` file in `3/`, or the row file of its register; `docs/CONFORMANCE.md` is the rendered view, generated
  rather than edited).
- **A defect in the standard** is recorded in `docs/conformance/`, not silently coded around.
- A construct accepted as a common extension is called exactly that.
