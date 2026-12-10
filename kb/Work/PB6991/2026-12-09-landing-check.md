## The landing check that closes the hole

`scripts/arch/edges_landing.py` refuses a change whose tolerated rows in
`docs/rearchitecture/architecture-edges.json` gain walked pairs, or which adds a row, while the file's `census` key is
unchanged (DESIGN-architecture-review §8.1 "The landing of a pair"). It runs as the eighth `enqueue.py checks` landing
check (the merged head's own copy, exit 6) and as the BASE_SCOPED gate audit EDGES LANDING. Replayed on PR #2617
(fadb3f69bc^1..fadb3f69bc) it refuses the three rows that landing grew (Bound->Procedure.Verbs 28->31, Lowering.Verbs->
Binding 40->42, Lowering.Emit->Binding 20->21); the census that PB2406/PB2407's landing recorded passes. The four rows
this note found were set to their census counts in that landing. The per-pair message the observer lacks stays a
convenience: the check now refuses at the change that adds the pair, which names its rows.
