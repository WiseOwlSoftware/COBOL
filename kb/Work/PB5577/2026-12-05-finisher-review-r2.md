**2026-12-05, review finisher of train-20261205T013911Z: review round 2 (R2-1) answered; the round-1 refusal is lifted, one narrower refusal recorded (decision).**

R2-1: a contained program's VALIDATE of its container's GLOBAL record looked the container's DEFAULT and DESTINATION operands up in the
contained program's own scope. A container's non-global DEFAULT item, legal because §2002:13.16.16.2 has only SR1 and SR2 (SR3 of
§2002:13.16.17.2 governs a DESTINATION identifier only), was a false COBOL1639 (`defnl.cob`). Root fix: a clause's operands are
references written in the source element that declares the entry, so that element binds them, once, in its own scope
(`ValidateBinder.ScreenClauses` records them in `ValidationClauseBindings`), and every contained program's stage two moves through those
bound operands; it never resolves the clause's words again. The roots the operands reach are bridged and placed in every contained
program (`DataBinder.GlobalOperandRoots`, the one list it shares with a GLOBAL file's clause operands, kb/Work PB4454), and their member
names are reserved there, so a contained program's own item of the same spelling takes another C# name.

**The round-1 decision is withdrawn.** The COBOL7363 refusal of a container's clause whose operand a nearer declaration hides in the
contained program (2026-12-05-finisher-review-r1.md) needed a depth-bounded lookup; binding in the declaring element needs none, so the
refusal and `ValidateBinder.NearerDeclaration` are deleted. Golden `pb5577-destination-contained-hidden` now prints `INNER B=5` /
`OUTER B=7` (§2023:8.4.6.2.1 GR3a reads a reference in the element that writes it). New goldens: `pb5577-default-contained-local` (the
review's shape, `OUTER 5`), `pb5577-default-contained-subscripted` (a local subscripted DEFAULT through an intermediate program and an
innermost one that re-declare D, J and T: `INNER 79`, `OUTER 004`), `pb5577-destination-contained-index` (a global index-name subscript).

**Decision: one recorded refusal of legal source remains (CLAUDE.md rule 3).** A container's DEFAULT or DESTINATION operand whose
resolution stages an evaluation at each use (a function or a method in a subscript or reference modifier) is refused by name, COBOL7363,
in the contained program's VALIDATE (golden `pb5577-destination-contained-function`). The staged evaluation is a statement of the
container, over the container's temporaries; carrying it into a contained program would need those temporaries bridged and the
evaluation re-bound per statement. The container's own VALIDATE statements are unaffected (each resolves the operands itself). The
refusal is loud; a silent alternative would move to an occurrence computed by nothing.
