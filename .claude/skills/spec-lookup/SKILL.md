---
name: spec-lookup
description: Use BEFORE implementing, debugging, or adjudicating any COBOL semantics, syntax, output, or "is this a bug" question - derives the expected behavior from the ISO spec and produces a citable section/rule before any code is read or written.
---

> **Base skill:** `brent-tools:spec-oracle` (or `tools/claude-skills/skills/spec-oracle/SKILL.md` when the plugin is
> not loaded) holds the procedure: derive and cite before reading code. This overlay says where the COBOL standard and
> its tools live, and wins on conflict.

# Spec lookup

The usual mistake is to observe behavior from a repro instead of deriving the correct behavior from the spec. Start
from the clause, not from a failing diff.

## 1. Find the governing rule

`specs/ISO_COBOL_2023.md` — TRACKED in this repository. (The private `specs-private` submodule holds only the licensed
PDF, needed only to render a page.)

Rules live as **Syntax Rules (SR)** and **General Rules (GR)** per statement (§2023:14.9.x) and clause (§11/§12/§13.x),
plus §8 concepts (classes and categories §2023:8.5, conditions §2023:8.8.4, reference and ref-mod §2023:8.4, standard conversions
§2023:8.5.1, expressions §2023:8.8), §15 intrinsics, Annex A (required documented behavior), Annex E (edition deltas), and
Annex F (obsolete/archaic). `python scripts/spec/where.py <clause> [rule]` lists the code that already cites a rule.
Statement nesting, phrase ownership and scope (which statement a conditional phrase or an imperative-statement belongs to) are decided by §2023:14.5.3 Scope of statements, not by §2023:14.5.1's definitions (fuzz night 5, kb/Work PB3830).

## 2. If a general format (a DIAGRAM) is load-bearing

The OCR'd rule TEXT is faithful — do not "correct" apparent garbles, several are in the printed standard too. The
DIAGRAMS were lossy, and always in the direction of **falsely restrictive** syntax: legal source made to look
illegal.

1. Read the repaired `Figure notes` block under the diagram. A full re-render pass corrected those; they are
   authoritative and usually already answer the question.
2. Only to settle a genuine doubt, render the page: `python scripts/render-spec-page.py <page>` (anchor `page-N`
   equals PDF page N; needs `specs-private`) and LOOK at it.

A figure-reading question is answered by the diagram, not the owner. Do not derive a general format from prose
alone.

## 3. The citation, checked by the project's tool

The base's triple (citation · derived expectation · applicability) is what a golden's expected value is computed
from — never an oracle's output. Applicability here is the edition: does this differ across 85/2002/2014/2023?
Check Annex E. **Write the citation with its edition** — `§<edition>:<locator>[ <rule>]`, e.g. `§2023:14.9.25.3 SR1`,
`§1985:VI.5.3.4 GR3` (the Roman section, then that section's own paragraph); `scripts/spec/citation.py` is the format's
specification and its parser. **Check it:**
`python scripts/spec/cite.py --check "§2023:<clause>[ <rule>]" "<text>"`. A citation copied from a note without
re-deriving it is the usual failure. It checks every part in every edition: the
clause, the rule list of that kind, the ordinal, a sub-item path (`GR6c`, `GR6d.2`), and that the quotation (four real
words or more) lies inside that rule or sub-item; a FAIL names the part (`no-ordinal`, `text-not-in-rule`, ...) and the
designator the text really sits under. In an edition with no rule catalog yet (2014) it reads
rule boundaries from the printed labels and marks the verdict `[LABEL MODE ...]`.

## 4. Latitude and defects in the standard

- **Implementor latitude** follows the owner's precedence (`kb/Work/R13`): the ISO
  spec where it controls → otherwise GnuCOBOL → if GnuCOBOL has nothing, IBM Enterprise COBOL or Micro Focus. It
  settles latitude only, never GnuCOBOL's non-ISO extensions. Record the choice in `docs/conformance/`
  (a `D-<KEY>.md` file in `3/`, or the row file of its register; `docs/CONFORMANCE.md` is the rendered view, never edited).
- **A defect in the standard** is recorded in `docs/conformance/`, never silently coded around.
- A construct accepted as a common extension is called exactly that.
