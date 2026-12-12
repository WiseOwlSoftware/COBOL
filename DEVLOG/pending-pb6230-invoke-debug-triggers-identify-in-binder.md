## Item identification finishes moving into the bound tree: INVOKE, the debug triggers and INITIALIZE

PB6230 (the unify wave of DESIGN-architecture-review section 8.1 (1)) left three families on the emit-time path after its first slices: INVOKE and the property accessors, the debug
triggers (`DebugTriggerEmitter.IdentifiedOnce`, `IdentifiedAtStore`, `IdentifyAgain`) with INITIALIZE, and the receivers COBOL-85 identifies again at each store
(§1985:VI.6.19.4 GR2). Each moved in its own commit, proven by `python scripts/arch/compare_oracle.py --presentation` against `350130d9b2` (24,698 cases).

**INVOKE.** `OoBinder.Identified` hands the receiver, every identifier argument and the RETURNING item (the universal form: receiver, method source, arguments, RETURNING) to
`OperandIdentification` at each construction site of the statement forms and the inline invocation (§2023:14.9.23.4 GR7a, §2023:14.6.4 GR7); the step queues as a pre-op, so it
precedes the inline invocation's activation. An object-property accessor's GET and SET (`GetInvoke`, `OoWrapPropertyOps`) take `IdentifiedSteps`: the step sits ahead of the
accessor where it runs (a window's GET once per evaluation, the SET after the statement), and `OoWrapPropertyOps` stamps and counts no `BoundIdentify` as an operand evaluation,
the rule `OperandEvaluationWindow.OperandSteps` already holds. `OoEmitter.IdentifyOperands` (two overloads) is deleted. The oracle shows 114 cases differing, every one only in the
identification locals' names (`__identN` to `__idnN`), checked file by file with the names normalized.

**The debug triggers and INITIALIZE.** `DebugTriggerIdentification`, called from the one funnel `StatementBinder.BindStatement`, decides which references a debugging section describes
are identified (the predicate the emitter held: not a place a verb's own `BoundIdentify` identified, a loop phase, a phrase-guarded fire or a fire with no data place), mints one
`BoundIdentify` (`BoundDebugTriggered.Identify`) and records per reference a `DebugIdentification`: the place its store identifies it through (`AtStore`, each fragment an
`IdentifyingLocal` / `IdentifyingCell` over the statement local, now model types) and the step INITIALIZE's implicit statement runs (`Again`, a `BoundIdentify` whose new `Again`
flag makes it an assignment into the locals the first step declared). `DebugTriggerEmitter` renders the step (`PlaceIdentification.Declare`: node-built declarations where `PlaceTree`
builds the fragment, text otherwise, exactly as before) and looks the places up; it decides nothing. `PlaceIdentification.Freeze`, `Hoister`, `IdentifyInto`, `IdentifyAgain` and
`FreezeIntoLocals` and `NameAllocator.NextIdentTmp` are deleted. The oracle adds 4 cases (the 1985 debugging goldens), still names only: their declarations are still nodes, their
`INITIALIZE` re-identification comment is unchanged.

**Receivers identified again at each store.** The `AtStore` place is the generalization of `BoundCorresponding.PairIdentification` that DESIGN-binder-bound-tree.md section 3.10 asked
for. `PairIdentification` itself re-runs the pre-op steps a pair's group operands registered (a function-bearing subscript's temporary) and identifies no fragment into a statement
local, so it stays; `PlaceIdentification.SenderFirst` and `IdentifiesAtRunTime` callers are ordering, not identification, and stay.

**What is true now.** No verb identifies at emit time: every statement's identification is a `BoundIdentify` the binder built. Section 3.10, `OO_DESIGN.md` and `CONTROL_FLOW_DESIGN.md`
D20 say so. The note PB6230 is `landed`.

**Self-review.** Architecture: one mechanism (`OperandIdentification` over `ItemIdentification.Freeze`) for every family, the debugging wrapper's own policy in one binder class, no C# text in
a bound node (`IdentifyingLocal` is a position, spelled by `LocalNames`). Code: the three sibling arms of INVOKE (statement, inline, accessor) and both receiver arms (universal, typed) agree;
the accessor step is neither stamped nor counted as an operand evaluation. Performance: the debugging path allocates one dictionary per triggering statement at emit time, as before.
Duplication: `PlaceIdentification`'s text hoist and the emitter's second freeze are gone. Pins that named moved text (`ReceiverBracketDriftTests`, `MoveIdentificationNodesTests`) follow it.

**Registers.** Eight inventory rows named members the move deleted (`PlaceIdentification.Freeze`, `IdentifyInto`, `OoEmitter.IdentifyOperands`, `DebugTriggerEmitter.IdentifiedOnce`): two `record_verdicts` batches (2023 and `--edition 1985`, four rows each,
dry-run first) retire those witnesses and cite `OperandIdentification`, `DebugTriggerIdentification`, `OoBinder.Identified` and `ItemIdentification.Freeze` instead, restating the two rows' prose that named a deleted member
(`audit_witness_loss.py --check`: 0 unexcused, 11 retired). `UnconvertedCSharpSites.json` loses `PlaceIdentification.Hoister`; `architecture-edges.json` gains the pair `StatementBinder -> DebugTriggerIdentification` under PB2347
(the funnel is where a statement becomes a debug trigger; PB2347 moves `StatementBinder` into `Binding/Procedure` with its siblings), `walkUses` 13 to 14.

**Code read.** `1985-GR-IV.4.3.8.4.4-3` cited `PlaceIdentification.Freeze`; it was re-read (reader, then refuter) at the head and imported with `code_reads.py import --replace` (CONFORMS; the new code-locations are the binder's `OperandIdentification`, `ItemIdentification.Freeze`, `SendingValueTemp`, `PlaceIdentification.SenderFirst` and `Declare`). The refuter's probe `INITIALIZE K W(K:1) REPLACING ...` (identifier-1 identified at its own store) is the series-of-MOVEs reading of §1985:VI.6.17.4 GR2, unchanged by this branch; its reading is recorded in the refute record.
