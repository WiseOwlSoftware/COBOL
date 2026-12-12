## PB6230 landed (2026-12-11): INVOKE, the debug triggers and INITIALIZE identify in the binder; no family identifies at emit time

The retry the first-slices addendum named, in its order, each family one commit proven by `scripts/arch/compare_oracle.py --presentation` against `350130d9b2` (24,698 cases; the only
differences are the names of the identification locals, `__identN` to `__idnN`, in the C# text, checked file by file with the names normalized: 114 cases for INVOKE, 118 with the debug
triggers; diagnostics identical):

- INVOKE and universal INVOKE: `OoBinder.Identified` at the statement forms and the inline invocation (the step queues as a pre-op, ahead of the activation `OoBindInlineInvocation` adds
  after it), `OoBinder.IdentifiedSteps` at an object-property accessor's GET and SET (`GetInvoke`, `PropertyGet`, `OoWrapPropertyOps`): the step sits where the accessor runs, and is stamped
  and counted as no operand evaluation (the `OperandEvaluationWindow.OperandSteps` rule). `OoEmitter.IdentifyOperands` (both overloads) deleted.
- The debug triggers with INITIALIZE: `DebugTriggerIdentification` (called from the one funnel in `StatementBinder.BindStatement`) identifies the references a debugging section describes
  into `BoundDebugTriggered.Identify`, and builds per reference the place its store identifies it through (`DebugIdentification.AtStore`, over `IdentifyingLocal` / `IdentifyingCell`, now
  model types over a `StatementLocal`) and the step INITIALIZE's implicit statement runs (`DebugIdentification.Again`, a `BoundIdentify` with `Again`). `DebugTriggerEmitter` renders the step
  (node-built declarations where `PlaceTree` builds the fragment, as before) and looks the places up. `PlaceIdentification.Freeze`, `Hoister`, `IdentifyInto`, `IdentifyAgain` and
  `FreezeIntoLocals` are deleted; `NameAllocator.NextIdentTmp` with them.
- The receivers identified again at each store: the `AtStore` place is the generalization of `PairIdentification` section 3.10 asked for; `PairIdentification` itself re-runs an operand's
  own pre-op steps and identifies no fragment into a statement local, so it stays. `PlaceIdentification.SenderFirst` / `IdentifiesAtRunTime` callers stay (ordering, not identification).

`DESIGN-binder-bound-tree.md` section 3.10 states the final shape; `DESIGN-binder-bound-tree.md` and `OO_DESIGN.md`, `CONTROL_FLOW_DESIGN.md` D20 name the binder as the home. The
note's status is `landed`; no emit-time identification remains.
