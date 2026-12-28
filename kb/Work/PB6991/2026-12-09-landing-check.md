## The landing check closes the walked half; the census-only half stays open

`scripts/arch/edges_landing.py` refuses a change whose tolerated rows in
`docs/rearchitecture/architecture-edges.json` gain walked pairs, or which adds a row, while the file's `census` key is
unchanged (DESIGN-architecture-review §8.1 "The landing of a pair"). It runs as the eighth `enqueue.py checks` landing
check (the merged head's own copy, exit 6) and as the BASE_SCOPED gate audit EDGES LANDING. Replayed on merge 82c0d0d31c
(82c0d0d31c^1..82c0d0d31c) it refuses the three rows that landing grew (Bound->Procedure.Verbs 28->31, Lowering.Verbs->
Binding 40->42, Lowering.Emit->Binding 20->21); the census that PB2406/PB2407's landing recorded passes. The four rows
this note found were set to their census counts in that landing.

**What it does not see, so the note is `half`.** The check reads the edges file, and a census `uses` can grow while
the walked `pairs` do not: a use only the census sees (an inferred `var`, a const or enum constant, a `typeof`), or a
pair the walk already lists that the source starts to use where the census counts it. The note's fourth row is that
case: `Lowering.Roslyn -> Compiler.Binding` rose 9 -> 10 with PB6902's `ObjectComputerEmit -> AlphabetDef`, while its
walked pairs stayed 10 at 62489cd40c, a44cc83f99^1, 82c0d0d31c, 258747dfb8 and b2224257c0. Replayed on PB6902's
landing, `edges_landing.py --base 52d2e6ba79^1 --rev 52d2e6ba79` prints `EDGES LANDING: GREEN`, and over
`a44cc83f99^1..b2224257c0^1` it names only merge 82c0d0d31c's three rows (branch review R1-1, measured 2026-12-10). Such a
landing touches no edges file, and only a census measures it: a census is a solution build plus a Roslyn workspace
pass (the walk alone is 82 s of it, `census-growth/run-new.log`), too heavy for every gate or landing as they stand
(the gate's test phase is already over its growth limit).

**The remaining fix** is one of: (a) the landing records a census when its diff touches a source file declaring a type
on either side of a tolerated row, which bounds the cost to the changes that can move a row; or (b) the census record
carries its per-pair facts, so the census observer at the next recording names each grown pair and the commit that
introduced it (`git log -S` over its site), and the recording change admits it with that attribution instead of a
re-run with an instrumented host. Until one lands, a census-only growth is still found by the next change that records
a census.
