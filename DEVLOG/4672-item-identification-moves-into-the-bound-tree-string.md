## Entry 4672 — 2026-12-11 06:54 PST — Item identification moves into the bound tree: STRING, UNSTRING, INSPECT, CALL and RECEIVE identify in the binder

kb/Work PB6230 found item identification decided by two mechanisms: CORRESPONDING carried it as bound structure (`CorrespondingHoist`,
`BoundCorresponding.PairIdentification`) while STRING, UNSTRING, INSPECT, INITIALIZE, INVOKE, CALL, RECEIVE and the debug triggers froze their operands
at emit time (`PlaceIdentification.Freeze` and the `IdentifyOperands` of each emitter). This entry is the design slice and the first code slices.

**Design.** `DESIGN-binder-bound-tree.md` section 3.10 designs the bound identification point: `IdentifiedFragment(MethodLocal, Position?, RootFieldSegment?)`
anchors one run-time address fragment on a `StatementLocal` (the generalization of `CorrespondingHoist`), and `BoundIdentify` is the pre-op step that evaluates the
fragments in source order (§2023:14.6.4 GR7; INSPECT §2023:14.9.22.4 GR6; CALL §2023:14.9.4.4 GR3a; RECEIVE X3.23-1985 IV.4.3.8). The COBOL-85 re-identification before each store
(§1985:VI.6.19.4 GR2) is the same step repeated, which `PairIdentification` already is for MOVE CORRESPONDING. `STRING_OPS_DESIGN.md` matches.

**Mechanism.** `OperandIdentification` (binder) drives the walk `ItemIdentification.Freeze` already had, hoisting each fragment into a `StatementLocal` of the new role
`IdentifiedOperand`, and queues one `BoundIdentify` before the statement; the verb's node carries the identified places. The backend renders the step
(`PlaceIdentification.Emit`, local named by `LocalNames`: `__idn<serial>`). `OperandEvaluationWindow.OperandSteps` does not stamp a `BoundIdentify` as an
operand evaluation: the first oracle run showed that stamping gave each statement an activation landing (`catch (RaiseResumeSignal ...)`) it never had.

**Slices, one commit each, each run through `compare_oracle.py --presentation` against 52fe76447d:**
- STRING and UNSTRING (`StringUnstringBinder`; `StringEmitter.IdentifyOperands` deleted): 13 of 24571 cases differ, all by the hoisted local's name.
- INSPECT (`InspectBinder.BindPhrases`; `InspectEmitter.IdentifyOperands` deleted): 13 more, all by name.
- CALL and the user-defined function activation (`CallBinder.IdentifyAliasing`; `CallEmitter.HoistOnceOnlyIdentification` deleted) and RECEIVE
  (`CommunicationBinder.BindReceive`): 374 cases in all, every one with C# text identical once `__identN`/`__idnN` are ignored, diagnostics identical; the IL differs
  in 349 only where a lambda captures a hoisted cell, by the display-class field's name.
The names differ because the binder numbers the locals per unit and the emitter numbered them in emission order across every family; the numbering equalizes when the last family moves.

**Still on the emit-time path** (kb/Work PB6230 stays `half`; its addendum of 2026-12-11 lists them): INVOKE and universal INVOKE (eight `BoundInvoke` construction sites),
the debug triggers, INITIALIZE (which asks the debug triggers), and the 1985 per-store re-identification of MOVE, arithmetic and SET receivers.

**Re-records.** The characterization snapshot `char_call.85.g.cs.txt` names a hoisted local; its re-record is the intended rename.

**1985 code reads.** Six stored reads named `InspectEmitter#IdentifyOperands` and `StringEmitter#IdentifyOperands`; their text moved to the binder, so a pure re-site is refused
and each was re-read (reader and refuter) and replaced at the branch's pin.

**Preflight corrections.** An identified place is a new instance, so `EntryStore.Relink` gives it the original's occurrence link: the listing's cross-reference keeps STRING's INTO as written and POINTER as modified (`ListingCrossReferenceTests`). `PlaceIdentification.Declarations` returns the lines and `StatementEmitter` writes them, so no raw-text member joins the ratchet. Re-recorded, all intended: `char_call.85.g.cs.txt` (`__ident0` to `__idn0`), `RuntimeAbi.pin` (a rename of the boundary fixture's locals), `binder-member-readers.json` (`OperandIdentification` reads `DataBinder.Procedure` and `Symbols`), and five inventory rows (`GR-14.6.4-7`, `GR-14.9.22.4-6`, `-19`, `1985-GR-VI.6.18.4-5`, `-17`) through `record_verdicts`.

