## Entry 4408 — 2026-12-05 05:43 PST — PB5456 pilot: the carve is one function of every edition, the importer reads 2002, and slice 02u-01 of the 2002 campaign is decided by hand

kb/Work PB5456 completes the 2002 rule catalog: a disposition for each of 2002's 1,771 pending units of unnumbered text and
each of its 89 pending clauses, refuted, then minted in one landing. The owner's 2002 plan is measure first (done,
PB6775), complete the catalog, pilot end to end, then scale. This change is the pilot and the tooling it needs.

**The carve.** A margin paragraph, printed at a rule block's margin after a rule, is a unit of its own; while pending its
words also stay in the rule's text. Once decided, they must leave the rule, or they are counted twice. 1985's mint had
that carve; the ISO reader refused any decided margin paragraph until one was built (decision PB6779 point 5). It is now
one function, `text_units.carved_lines`: the decided margin units' lines, each on the span its reader gives. 1985 passes
its `_spans` and parses again; the ISO extraction passes each unit's own lines and rebuilds the text of each rule that
held one from the lines its scan kept (`row_lines`, one `rule_text` with the scan). So 2002 carves now and 2023 will once
its paragraphs after a rule are measured. On the real 2002 text, deciding §2002:8.8.1.3.1.3 p2 in memory takes exactly
that paragraph out of `2002-GR-8.8.1.3.1.3-3` and makes it `2002-GR-8.8.1.3.1.3-p2`; the self-test's two carve cases fail
with the carve disabled.

**The importer** (`import_dispositions.py`) read only 1985's units. It now reads every edition through
`extract_rule_catalog.manifest_units`: the units keyed as that edition's manifest keys a clause (1985 `§1985:IV.1`, 2002
the bare `6.2.4`), the row id a unit takes, and the block digests only 1985's reader keeps (so `--blocks` stays 1985's).

**Byte-identical where it should be.** A write run of the 1985, 2002 and 2023 catalogs left every catalog and manifest
unchanged; the last 1985 import (`--slices 85e-01,...,85e-04 --write`) printed its recorded `19 units disposed (1501
earlier entries stand): GR 3, not-a-rule (lead-in) 5, restates 11` and changed nothing. `--held --check` GREEN and 2002's
prose holes 2,091, before and after.

**The pilot.** A campaign harness modeled on 1985's (`E:/COBOL-coord/scratch/pb5456/`: `build.py` on the repository's
own 2002 reader with each unit's 2023 candidate derived at build time, 40 slices, adapted reader and refuter briefs,
`check.py` on the repository's own tests and cite.py, shown to catch four planted errors). Slice 02u-01 (§2002:6 to
6.2.5) was decided by hand: 34 rows (3 held), 3 lead-ins, 1 repair, and the 3 pending clauses of its range disposed
`rules`. The author's own refutation upheld 13 and overturned 1 (a pointer to a figure, held until the figure's caption,
segmented as a paragraph, is repaired and the clause's labels settle). What it changed in the briefs: the SR/GR test for
unnumbered text is the 2002 text's own §2002:5.5; a NOTE inside a unit never decides it; a caption is a repair; a
`restates` never names a label in a clause awaiting a repair; a table continued across a page under an empty header is
held; pending clauses are decided in the same slice.

**Nothing imported.** An ISO regeneration mints a decided unit at once and the importer refuses a unit with no record,
so 2002 imports its whole campaign in one mint landing (decision PB6790). A report-mode import of the pilot disposed its
38 units and refused exactly the 1,733 units outside it. The scale plan (Opus readers, Sonnet refuters, measured on 1985's
agents) is PB5456's addendum of this day.

