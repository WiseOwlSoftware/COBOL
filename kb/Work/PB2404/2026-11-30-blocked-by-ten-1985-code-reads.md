# PB2404 addendum 2026-11-30: the move is done and builds, but ten stored 1985 code reads name the members it moves

**What wave 20262216 group C did.** Commit `dedc35551f` on branch `worktree-wf_34857d32-ea8-3` moves the three types to
`src/WiseOwl.Cobol.Compiler/Binding/IntegerOperandRules.cs` (new; namespace `WiseOwl.Cobol.Compiler.Binding`). The move:
- moves `IntegerSlotKind`, `IntegerSlot` and `IntegerOperandRules` unchanged; only the two `cref`s to
  `IntegerOperandPass` became `<c>Validation.IntegerOperandPass</c>`, so binding names no validation type;
- removes the `WiseOwl.Cobol.Compiler.Validation.` qualifier from every caller (ConstantEntryBinder, DataBinder,
  FileControlBinder.FileSection, ConditionBinder, IntrinsicBinder, RefModBinder, ReportSectionBinder, both
  SpecialNamesBinder partials and SubscriptBinder);
- adds `using WiseOwl.Cobol.Compiler.Binding` to `IntegerOperandSlotDriftTests`.

`dotnet build WiseOwl.Cobol.sln -c Debug` passed with 0 warnings and 0 errors. The next commit, `37611659a4`, reverts the
move, and the reason is below.

**Why it is reverted.** `python scripts/spec/code_read_landing.py --base origin/main` refused the move (exit 1). Ten
stored 1985 code reads name members it moves, through their `code-location` entries in
`src/WiseOwl.Cobol.Compiler/Validation/IntegerOperandPass.cs`:
- 1985-SR-VI.4.5.3-10 (`#HostValue`)
- 1985-SR-VI.5.8.3-5 (`#OccursBound`, `#Classify`)
- 1985-FMT-VII.2.9.2 (`#IntegerOperandRules.Slots`)
- 1985-GR-VII.2.9.3-1 (`#Classify`)
- 1985-FMT-VII.3.7.2 (`#IntegerOperandRules.Slots`)
- 1985-SR-VII.3.7.3-4 (`#IntegerOperandRules`)
- 1985-GR-VII.3.7.4-3 (`#ZeroMessage`)
- 1985-GR-VIII.2.3.4-5 (`#IntegerOperandRules.Classify`)
- 1985-GR-IX.2.3.4-6 (`#IntegerOperandRules.Slots`)
- 1985-SR-XIII.3.8.3-3 (`#Slots`)

The landing passes only when the branch carries the re-read of each row: a reader and an independent refuter read the
moved code against the rule text, then `code_reads.py import --replace`. An implementer has no subagent tool to run
that. Rewriting the records by hand is forbidden (kb/Work PB5863), and withdrawing them would put back ten code-read
terms of 1985 that `edition_status.py` counts. So the move needs a dispatch that carries the re-read lane. This is the
case kb/Work PB6510 describes (the planner offers a code-read-bound move to a plain implementer), the same as PB6502.

**To finish.** Do one of the following, on a dispatch that can run the reader and the refuter:
- `git cherry-pick dedc35551f`, then re-read the ten rows (`code_reads.py plan --edition 1985` lists them, from the
  pin of the move), import them with `import --replace`, ratchet `docs/rearchitecture/architecture-edges.json`, and
  record a census;
- or redo the move by hand.

The edges file's pairs whose only remover is PB2404 are, in the row `WiseOwl.Cobol.Compiler.Binding ->
WiseOwl.Cobol.Compiler.Validation`, the pairs from DataBinder, ReportSectionBinder, SpecialNamesBinder,
ConstantEntryBinder (two) and FileControlBinder. The ratchet removes them, together with the RefModBinder and
SubscriptBinder pairs (removers PB2320 and PB2404).

**Sites:** `src/WiseOwl.Cobol.Compiler/Validation/IntegerOperandPass.cs` (IntegerSlotKind, IntegerSlot, IntegerOperandRules),
`src/WiseOwl.Cobol.Compiler/Binding/IntegerOperandRules.cs` (new), `tests/WiseOwl.Cobol.Tests.Unit/IntegerOperandSlotDriftTests.cs`,
`tests/version-matrix/code-reads-1985/` (the ten records)
