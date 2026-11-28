## The review findings of PB6236, PB6260 and PB6298 answered: a formal-superclass skeleton is not asked IMPLEMENTS, RAISE with checking off names no condition

This finisher merged three unlanded branches (PB6260, the PB6235/6236/6237 OO skeleton rules, and PB6298) and answered the one
blocking finding each branch review returned. It also moved the PB6237 drift test to the generated parser's new namespace
(`WiseOwl.Cobol.Frontend.Parsing`). Main had renamed that namespace after the branch was cut, so the merged tree did not build.

**PB6236 R1-1 (a legal class library was refused).** `OoConformance.ValidateImplements` now walks every class definition,
unexpanded parameterized ones included. So it asked a skeleton whose superclass is a parameter-name
(`CLASS-ID. S INHERITS FROM B USING B`, `IMPLEMENTS I`) for the methods its interface needs. Its `Base` is null, so a
prototype the actual superclass supplies was reported missing (COBOL0841). The review probe exited 65. Per §2023:9.3.8.2.4,
the actual is substituted for the parameter, so the inherited set belongs to each expansion, and `ResolveOverrides` already
skips this class on `FormalBaseName` for that reason. The missing-method question now skips it too. The answer is the same for
the instance and the factory rosters. The legal control `pb6235_skeleton_rules_legal` now gives P6235LF an OBJECT and a FACTORY
`IMPLEMENTS P6235LI` without SPEAK, and it stays accepted (the review probe now exits 0).

**PB6260 R1-1 (test coverage).** The new golden `14.9.28-PERFORM/pb6260_f3_when_other_skips_unenabled_fatal_and_invalid_key`
(2023) covers the arms the first golden did not: an INVALID KEY status 23 and a permanent-error status 35 whose checking is not
enabled, with no USE declarative. Each continues past the END-PERFORM, and WHEN OTHER does not run (§2023:14.6.13.1.1,
§2023:14.9.28.4 GR14). Each has an enabled control. The fatal control ends the run unit after its WHEN statement
(§2023:14.6.13.1.3 GR4).

**PB6298 R1-1 (the emitted sibling).** `EcEmitter.EmitRaise` emitted `throw new CobolFatalException(name, …)` for a RAISE of a
fatal name with checking off. An activating CALL that enabled the name therefore ran its USE declarative and resumed. The review
probe printed `HANDLED EC-BOUND-REF-MOD` / `AFTER CALL`. The RAISE now emits `throw ExceptionState.RaiseNotEnabled(name)`. That
is the runtime's one unchecked abort (`ExceptionEngine.UncheckedAbort`, now internal), a `CobolImplementorFatalException` that
names no condition. The run unit ends after `BEFORE CALL` (golden `14.9.29-RAISE/pb6298_raise_fatal_unchecked_raises_no_condition`,
refused at 85 by `pb6298-raise-fatal-unchecked-below-2002`, COBOL0876). `UncheckedAbortNamesNoConditionTests` now also checks
the code generator. It lists every emitted `new CobolFatalException(` site: two are pre-marked Dispatched, one sits behind the
GR7c gate, and one is the unconditional EC-OO-UNIVERSAL of SET TO EXCEPTION-OBJECT. That last one belongs to the same family
as the EC-OO-NULL and EC-OO-METHOD rows, which are filed as a lead. The doc comment's wrong test name (R1-2) is corrected.
