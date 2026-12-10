## Entry 4614 — 2026-12-10 04:12 PST — A landing that adds a pair to a tolerated edges row records a census (PB6991)

PB2406/PB2407's census found four tolerated rows of docs/rearchitecture/architecture-edges.json whose census `uses` had
fallen behind the code while every gate stayed green: PR #2617's class splits and PB6902 added walked pairs (each with
its remover, by hand), and nothing re-measured the census count, which only a recorded census can. The next change to
record one (PB2406/PB2407's) went red for growth it did not make.

New landing check `scripts/arch/edges_landing.py`, run by `enqueue.py checks` from the merged head's own tree and by
the gate as the BASE_SCOPED audit EDGES LANDING: between `--base` and `--rev`, a tolerated row that is new or whose
walked pair count grew is refused while the file's `census` key is unchanged; a rename keeps the count and passes, a
fall passes (the ratchet's), a recorded census passes. Replayed on PR #2617 (fadb3f69bc^1..fadb3f69bc) it refuses
exactly the three rows that landing grew. Self-tests: scripts/selftests/arch/edges_landing (planted files and a scratch
repository read as committed), gate/test_driver (BASE_SCOPED), enqueue.py --self-test (the eighth check, its exit 6).
DESIGN-architecture-review §8.1 gains "The landing of a pair".

It closes the walked half only, so PB6991 is `half`: a census `uses` that grows while the walked pairs stay (a use only
the census sees, or a listed pair the source starts to use where the census counts it) needs a census to measure, and
the note's fourth row is that case (`Lowering.Roslyn -> Compiler.Binding` 9 -> 10, PB6902's
`ObjectComputerEmit -> AlphabetDef`): the check replayed on PB6902's landing passes. The branch review found it (R1-1);
the note's addendum names the two shapes the remaining fix can take.

