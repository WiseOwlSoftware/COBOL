## A program-pointer CALL reaches the outermost program; ProgramTable and PagedFile split into their engines

Wave 20262252 group B (kb/Work PB6608, PB6607, PB6609, PB6611), one root each in the run-unit program table and the keyed
store's page layer.

**PB6608, the defect.** A CALL through a program-pointer resolved the held name through the activator's scope. Re-probed on
the base: in a program that contains a `PTRWORK` while an outermost `PTRWORK` follows, `SET P TO ENTRY "PTRWORK"` then
`CALL P` printed `CONTAINED PTRWORK`. ISO §2023:13.18.60.4 GR24 ("For a COBOL program, the address is for an outermost
program") and §2023:8.4.3.13.4 GR2 make the pointer's content an outermost program, and §2023:14.9.4.4 GR3 makes it "the
location of the program being called", so the scope rules of §2023:8.4.6.3 (SR1, a contained program visible in its container)
have no say. The fix is at the one place: `ProgramTable.Activate` takes a SCOPE path, null locating an outermost unit alone
(the host boundary's resolution), and both pointer entries pass null. The function-pointer arm is fixed the same way.
Goldens `14.9.4-CALL/pb6608_pointer_call_outermost` (2002) and its refusal at 85; the two rows the defect sat under stay
CONFORMS and gain the witnesses (batch `w20262252b-pb6608-pointer-call-outermost`, GAP 0 → 0). The runtime's
"§2023:8.4.6.3 rule 4" labels became SR3.

**PB6611, one flush.** `StatementLanding.Flush` is the one loop that flushes a statement's edited trees and sets their meta
roots; `StatementLanding.Complete`, the retirement (and the COMMIT's reversal) and `KeyedStore.RollBack` call it, and
`PagedFile.FlushRestored` is gone. `TreeChange` is the one edited-tree shape (`IRestoringTrees.Edited` returns it, its own
`PrimeRoot` constant deleted) and `PageStatement.SetRoot` the one reader of the root code. `KeyedStore.RollBack` keeps its own
begin and completion: it answers '30' for a refused flush where `Complete` answers the completion's status.

**PB6609, PagedFile.** The store keeps its state and the changing statement (`Begin`, `Complete`, `Reserve`) and owns four
engines: `PageIo` (medium, cache, counters, every refusal), `StoreMints`, `StorePromotion` (the coherent entry and the restart
rule, promotion and retirement, CHECKPOINT, CLOSE, COMMIT, the UNACKNOWLEDGED rollback) and `StoreOpening` (creation with its
undo, OPEN with the adoption rule and the fence). The ten small types of the old file each have their own. PagedFile's public
operations stay the callers' entries.

**PB6607, ProgramTable.** `ProgramCatalog` (registration and lookups), `ProgramNode`, `SiblingModuleProbe` (the one reader of
the dynamic-probe switch and the one reflection), `ActivationConformance` (GR3d's admission and GR9/GR10's landing) and
`CodeLoadFaults` leave it: 1,203 lines to 849.

**What could not move, and why.** About thirty stored 1985 code reads name `ProgramTable.cs#Activate`, `#CancelNode`,
`#RunModule` and their siblings, and one names `PagedFile.cs#Reserve`; `code_read_landing.py` refuses a landing that moves a
member a read names until the read is redone. So the activation boundary, CANCEL and the run-unit entries stay in
ProgramTable, and the reservation in PagedFile; the remaining extraction is a lead paired with that re-read. The check on this
branch: "no stored code read names code this change moves".

**Self-review.** Architecture: each new type is one engine with its state; the facades keep the shipped and caller-facing
entries. Full code: Create and Open count the same reads (the three meta pages through `PageIo.TryReadRaw`), the mints keep
their order of updates, `StorePromotion` is the old code with its fields. Duplication: the three probe-then-lookup repeats are
one; the two prime-root constants and the two flush loops are one. Performance: no new allocation on a hot path (the engines
are made once per store or run unit).

**Tests.** Unit, the programs/CALL/CANCEL/probe/registry/run-unit/host/store/keyed/commit/rollback/drift population: 32893/32893
passed. Conformance, the NIST IC/IX/RL programs and the call, cancel, pointer, commit, rollback, indexed, relative, program
and module cases with the two new ones: 4027/4027. RepoDrift: 269/269 (after the re-sites of the moved members'
code-locations: `ActivationConformance.cs#LandArguments`, `ProgramCatalog.cs#OutermostName`, `PageIo.cs#TryWrite`). The
DESIGN-architecture-review §4 oracle against the base: `=== ARCH-ORACLE: DIFFERENT — 2 of 24064 cases differ` — the two
ADDED cases are this landing's goldens; every existing case's C# and diagnostics are identical. The Linux gate (WSL, HEAD
da97d9f08): unit 43716/43716 and conformance 29943/29943 GREEN; its one red is the `selftests` leg's
`scripts/hooks/test_forbidden_commands.py` (398/400, the two `[unit] git push https://github.com/WiseOwlSoftware/COBOL` cases),
a script this landing does not touch, reported as a lead.
