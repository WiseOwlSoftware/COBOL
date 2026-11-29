# PB5658: the owner releases branch worktree-wf_3da4b722-0ee-2 (2026-11-29)

The branch of wave 20262150 group B had been held by the owner's 2002 freeze since 2026-11-27. On 2026-11-29 the owner
released it, verbatim: "Release this branch and land it before account 1 starts" (account 1 is about to restructure
`Binding/SymbolTable/`, kb/Work PB6258).

The branch lands PB5713, PB5711, PB5708 and PB5978. PB5658 and PB6038 were handed back by the implementer and STAY OPEN:
this landing closes neither. The next implementer starts from `kb/Work/PB5658/2026-11-23-the-operand-tables-question.md`.

The CONFLICT finisher merged main (94837ef50e) into the branch: `DialectBehavior.AnyLengthAdmitsValue` moved from 62 to 74
and its VCR row from 7.118 to 7.130 (main took 62 and 7.118 for `FlowGlobalExitIsNeverSet`, PB5715); the PB5978 citations
of `SetBinder.ScreenIndexAssignmentReceiver` and its sender arm moved with the code into `SetIndexBinder` (PB2314).
