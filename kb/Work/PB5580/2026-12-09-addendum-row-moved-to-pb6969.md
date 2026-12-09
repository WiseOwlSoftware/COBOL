# PB5580: the release condition met, row 2002-GR-11.2.3-2 moved to PB6969 (addendum, 2026-12-09)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision addendum to
`2026-12-09-decision-held-for-the-copy-redesign.md`.

**Why.** The branch review of train 20261209T190355Z (finding R1-1, `lane-review-train-20261209T190355Z-r1-536`) found that
the hold waited on a design note nothing would file: the request sat under the member report's "Request to the orchestrator",
which no lane reads (the enqueue unit's clerk files only "New defects" paragraphs and review LEAD lines), and a `blocked` note
leaves `work.py next`. A MAJOR rejects-legal-source debt would have left the planned worklist with nothing to wait on.

**What changed.** The finisher allocated the design note through the allocator (`alloc.py pb 1` → PB6969, kind `analysis`,
area compiler/oo, `rejects_legal_source: true`) and moved row 2002-GR-11.2.3-2 to its `inventory_rows`. That is the release
condition the decision named, so PB5580 goes to `landed` with its `closes_rows` as they stand, and the debt is live in
`work.py next` again under PB6969, which a planner sees as a design task rather than a FINISH of PB5580.
