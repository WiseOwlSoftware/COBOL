## Entry 4785 — 2026-12-15 00:46 PST — The program class's APPLY COMMIT and CD members as emit-tree nodes, and the instance method group

**PB6977.** `ProgramClassEmitter.EmitProgramClass` handed its `CodeWriter` to `TransactionEmitter.EmitMembers`, `EmitRetire` and
`EmitActivation` and to `CommunicationEmitter.EmitMembers` and `EmitActivation`, five members on the hatch ratchet. The re-probe on
this tree found all five still on `UnconvertedCSharpSites.json` and still writing lines. They now return nodes of the
MessagingAndTransactions family:

- the clause's flag and image fields, `__CommitSave`, `__CommitRestore` and `__CommitStatus` (member nodes the class writes where the text stood);
- `EndStorage`'s retirement (`if (__applyCommitActive) CobolFile.RetireApplyCommit(this)`), a statement the method's node takes;
- each CD's `CdActivation` field and the INITIAL CD flag;
- the activation statements of `__Activate`, which `DispatchEmitter` now adds itself, so the dispatcher's `Activation` door is gone.

Two mechanisms were missing.

- **A method group bound to an object.** `CobolFile.ActivateApplyCommit(this, …, __CommitSave, __CommitRestore, __CommitStatus)` passes
  three instance methods as delegates, and `MethodGroup` could bind only a static method (B5 refused an instance one). It now takes an
  optional receiver. B5 holds an instance group to a non-virtual method of a module type with a receiver of that type, and a static
  one to no receiver. It also refuses an instance group whose method belongs to an object class the module writes as text (`EmitModule.OoTypes`): such a method may be virtual, which needs `ldvirtftn`. The C# printer prints a `this` receiver as the bare name, as the text did. The IL printer emits the receiver,
  then `ldftn` and the delegate's constructor (ECMA-335 II.14.6), which is what Roslyn emits for the text.
- **The sending record-area image as an operand.** `__CommitSave` and the INITIAL CD's `MessageControl.InitialArea` call take the item's
  storage image. `RecordAreaImage.TryNode` builds it where `PlaceTree` builds the place. A REDEFINES view's window, a level-66 alias,
  a pointer record's token and the other refused forms still need text. `RecordAreaImage.Expr` is the one place that text crosses
  the hatch's expression door. It is the sending twin of `SequentialIoEmitter.EmitImageInto`, which already owns the receiving door,
  so neither converted member states a door. `Expr` is the one member that joins the ratchet, and the five converted members leave it.

**Proof.** `compare_oracle.py --conversion` against the base capture (5dc2f0d5fc75): `=== ARCH-ORACLE: CONVERSION — 9930 of 25033
cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical`. In 410 cases (the APPLY COMMIT
and CD programs) the C# moved: the two callback methods' comments are now on their own lines (a multi-line member takes no end-of-line
comment), `this` is passed as `(object)(this)` (the reference conversion the tree states, rule B2), and the retirement's `if` takes braces. In the other 9520 only the tree dump moved, and only in ProgramShell nodes: every
`MethodGroup` the registrar builds now dumps its null receiver. No case changed IL or a diagnostic. With `--families MessagingAndTransactions`
alone, those 9520 are `NOFAMILY`. That is why the families named are `MessagingAndTransactions,ProgramShell`.

**Tests.** New B5 planted defects: `B5d` (a static group bound to a receiver), `B5e` (an instance group of a runtime type) and `EmitTreeCheckerTests.AnInstanceMethodGroupOfAnObjectType_IsRefused`. The clean
module now holds an instance group bound to `this`. `CSharpExprPrinterTests.AMethodGroup_PrintsItsReceiver_UnlessItIsThis` is new, and
`IlPrinterTests.PrintedModule_Verifies_AndComputesWhatTheTreeSays` now also builds a `Counter` class whose `Bind()` returns its own
`Seven` as a `Func<int>`. ILVerify passes and the delegate returns 7 under both writers.

Targeted verdicts:
- Unit: `Passed! - Failed: 0, Passed: 335`.
- RepoDrift ratchet and families: `Passed! - Failed: 0, Passed: 3`.
- Conformance (ApplyCommit, Communication, and the commit, rollback and CD suite cases): `Passed! - Failed: 0, Passed: 305`.

**PB6979, measured and not started.** `ActivatedFormalEmitter.EmitCallMethod` still writes runs of text. Its structure has every node it
needs. Its place-dependent reads and stores do not: a formal may be a REDEFINES view's window or a variable-length group in a cell,
and `PlaceTree` builds neither, so each read and store needs a text fallback that no converted member may hold. The addendum
`kb/Work/PB6979/2026-12-14-w20262488c-boundary-primitives.md` states the prerequisite. The call boundary needs node primitives on
the record-area pattern, with one expression door and one statement door. PB6979 and PB6978 both convert onto them, so they should
be built in a group of their own.

