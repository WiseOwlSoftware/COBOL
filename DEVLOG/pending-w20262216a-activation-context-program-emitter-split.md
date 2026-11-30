## PB1754 group A: the activation's facts ride on its frame, ProgramEmitter in three owners, the values layer's raise contract decided, and two review findings answered

Wave 20262216 group A finishes the chain wave 20262184 group D began. It replays that group's eight commits onto main and merges train 20261129T021542Z. It answers that train's two review findings, lands PB6294 and PB6286, and decides PB6247's route. PB5900 stays under its owner hold: 2014 waits until the other editions are complete.

**The replay.** Main's SymbolTable decomposition (PB6481 to PB6485) moved `SymbolTable.ClassNames` into `Binding.NameTables.ObjectClassNames`. So PB6249's `AllPrototypes` walk and PB6293's `ClassSpecified` / `InterfaceSpecified` rule were re-applied there, and the drift test's message names the new owner. One sibling of PB6305 had landed on main since: `UncheckedAbortNamesNoConditionTests` built a parameterless engine, and it now builds over a `ModuleStack`.

**Review finding R1-2 (PB6207).** The summary of `AdmittedKinds.RelationalOperators` cited §2023:8.8.4.5, the simple condition-name condition. It now cites §2023:8.7.5, the relational operators (cite.py OK).

**Review finding R1-4 (PB6387).** The directive placement predicate treated the procedure division header's USING, RETURNING and RAISING phrases as clause boundaries. As a result, `>>PUSH ALL` written between USING and RETURNING drew no COBOL2344. The procedure division header is part of the procedure division and is not a statement, so a directive written inside it is not between two statements (§2023:7.3.22.3 SR3, §2023:7.3.15.3 SR1). Under the procedure division, `IsContainer` no longer counts any `...Clause` rule as a boundary. `InnermostContainer` returns the procedure division itself for a gap before the header's period. The gap after the period, before the first statement, is still allowed. `PushPopAllPlacementTests.ProcedureDivisionHeader_IsNoStatementBoundary` has three cases.

**PB6294: one activation context per frame.** Four facts belong to one activation: the nonfatal selector, the COBOL-85 edition answer, the activator's EC-EXTERNAL mask and the activator's EC-FLOW-APPLY-COMMIT checking. They were settable `ExceptionEngine` properties. `CallProgram` saved and restored all four by hand, `RunMain` two of them, the emitted method prologue the selector, and `DescribeAtMethodActivation` the mask. Now they form one `ActivationContext`, a readonly record struct, carried on each `ModuleStack` frame. The engine reads the running context through `IActivationIdentity.Running`.
- `RunMain` and `CallProgram` push the context with the frame they already pushed.
- A method's frame inherits the running context, and its prologue installs the method's own selector (`__ms.InstallSelector`).
- Every pop restores the activator's context.

The four settable properties, three facade members, the emitted `__nfM` save and restore, and the per-fact saves are deleted. The only writer that has no frame is `DescribeAtMethodActivation`, because §2023:14.9.23.4 GR7d precedes GR7e and the check runs before the method's frame exists. The new `ActivationContextTests` drift test names it as the one exception and fails on any other writer of the running context. The runtime pin was re-measured inside the branch's 35 -> 36 major.

**PB6286: ProgramEmitter has three new owners.** This is a behavior-neutral move. `ProgramEmitter` (915 -> 196 lines) keeps the orchestration. The other members move as follows:
- `ProgramClassEmitter`: the program class and the GLOBAL USE walk.
- `ActivatedFormalEmitter`: the activated half of the §2023:14.2.3 boundary. Its twin is CallEmitter's activating half, and both read `ActivationCrossing`.
- `ModuleRegistrarEmitter`: the registrar, `Main` and `MainUnit`. The registrar now takes the current unit's `CallEmitter` as an argument.

Callers, drift tests (LinkageCarrier, CloseSequence, EcRaiseSelection, InlineEditionComparison, name-comparisons), current docs and a new DESIGN-architecture-review §8.3 row all follow the move. 25 inventory rows were re-sited by `record_verdicts` batches with retirements: GAP stayed 0 -> 0 at 2023 and 1985 and 1123 -> 1123 at 2002, and `audit_witness_loss.py --check` is GREEN. The CodeGen -> Binding tolerated edge row now lists the same three uses as five pairs, admitted by hand in this change.

**PB6247: the route is decided and the count is held.** Deleting the static facade (PB2349) leaves 16 `Values/` files, with 54 uses, no way to reach the engine. §8.3 (7) now states the route. The values layer declares its own raise contract, the engine implements it, and the caller hands it down; the emitted call passes the engine through Cut 3's `RuntimeMembers` handle. `ValuesLayerRaiseDriftTests` holds each file to its measured count until then. The note stays open with `blocked_by: [PB2349]`.

Rows re-verdicted: none. Every note is `process_only`, and the PB6286 re-sites restate verdicts unchanged. The verdict lines of the targeted tests and the FIX gate are in the wave report.

**Review round 1 (finisher).** The review found the merged PB5918 unanswered on two points. D-SWK (a) and DOC-A.1-129
described the old settings readers (a sort limit that is not a size falling back to 128 MiB; the key check read in the
`FileRegistry` constructor); both now state the lazy read inside the activation boundary and the stop, as does `SortMemory`'s
summary. No test ran a program with an unreadable setting: `UnreadableSettingStopsTheRunTests` now runs one per moved reader
(sort memory, key check, the three collation settings) and checks status 1, the abnormal-termination report and no CLR
exception. A mutation that reads the sort limit eagerly fails it. Targeted runs: conformance 18/18 and 7/7, unit 106/106,
RepoDrift 270/270.
