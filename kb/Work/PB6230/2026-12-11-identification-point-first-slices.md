## PB6230 first slices landed (2026-12-11): STRING, UNSTRING, INSPECT, CALL and RECEIVE identify in the binder; the rest is still on the emit-time path

The decision of 2026-12-10 is taken in this order. The design is `DESIGN-binder-bound-tree.md` section 3.10 ("Identification points"): `IdentifiedFragment` anchors one
run-time address fragment on a `StatementLocal`, `BoundIdentify` is the pre-op step that evaluates the fragments in source order, `OperandIdentification` is the
binder's hoist over the walk `ItemIdentification.Freeze` already drives. `STRING_OPS_DESIGN.md` matches.

Moved, one family per commit, each proven by `scripts/arch/compare_oracle.py --presentation` against `52fe76447d` (the only differences are the names of the identification
locals and, where a lambda captures a hoisted cell, the display-class field that carries that name; diagnostics identical):

- STRING and UNSTRING: `StringUnstringBinder`; `StringEmitter.IdentifyOperands` (both overloads) deleted.
- INSPECT: `InspectBinder.BindPhrases`; `InspectEmitter.IdentifyOperands` deleted.
- CALL and a user-defined function's activation: `CallBinder.IdentifyAliasing`, called by `CallBinder` and `UdfBinder`; `CallEmitter.HoistOnceOnlyIdentification` deleted.
- RECEIVE: `CommunicationBinder.BindReceive`; the freeze in `CommunicationEmitter.EmitReceive` deleted.

Still on the emit-time path (`PlaceIdentification.Freeze`, `IdentifyInto`, `IdentifyAgain`, `Hoister`), so the note stays `half`:

- INVOKE and universal INVOKE: `OoEmitter.IdentifyOperands` (two overloads). `BoundInvoke` has eight construction sites in `OoBinder` (the statement forms at lines 853, 864, 1099 and
  1800, the inline invocation at 1061, the property SET at 114 and the property GET in `GetInvoke`, which a per-evaluation window drains), and the emitter identified every one at its own
  emission, so each site needs the step placed where its invoke runs (a window's GET once per evaluation; the SET after the statement). `ReceiverBracketDriftTests` pins the text of site 114.
- The debug triggers: `DebugTriggerEmitter.IdentifiedOnce`, `IdentifiedAtStore`, `IdentifyAgain` (§1985:IV.4.3.8, §1985:XV.3.2.4 GR14, GR24): the fire shares its locals with the statement's own
  store, and `BoundDebugTriggered` is planned after the statement is bound, so the planner must receive the statement's identification before this moves.
- INITIALIZE: it owns no identification of its own; its `Emit` asks `DebugTriggerEmitter.IdentifyAgain` for the debug section's re-identification (§2023:14.9.20.4 GR3), so it moves with the debug triggers.
- The receivers COBOL-85 identifies again at each store (§1985:VI.6.19.4 GR2), in `MoveBinder`/`BoundCorresponding.PairIdentification` (already bound) and through `DebugTriggerEmitter.IdentifiedAtStore`
  (MOVE, arithmetic, SET): the generalization of `PairIdentification` to the step in section 3.10.
- `PlaceIdentification.SenderFirst` / `IdentifiesAtRunTime` callers (`MoveEmitter`, `SetEmitter`, `ArithmeticEmitter`, `MoveBinder`) are the ordering of a sender and a receiver, not an identification
  point, and stay (the note's Sites list named them for the rule they share).
