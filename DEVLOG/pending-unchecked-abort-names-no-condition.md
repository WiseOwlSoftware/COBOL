## A loud abort with checking off raises no condition, so no statement guard can select it

kb/Work PB6298 (wrong answer, runtime/control). Four runtime sites cannot return a value when a violation occurs with checking not
enabled: a reference modification outside its item (`ExceptionEngine.RefModViolation`), a dereference of NULL and of an invalid
address (`CobolPtr.Deref`, four throws) and an ALL subscript over no occurrence (`CobolTable.RequireOccurrences`,
`CobolIntrinsics.RequireArguments`). Each called its checking-gated `…Error` helper and then threw
`CobolFatalException("EC-…", detail)` unconditionally. With checking off the helper returned, so the throw was the only thing
that happened, and it named the condition. §2023:14.6.13.1.1 says that if checking for an exception that occurs is not enabled,
no exception condition is raised. The emitted guard of an enclosing or activating statement that enables the name is
`catch (CobolFatalException e) when (!e.Dispatched && e.EcName == "…")`, so it caught the stop, set the last exception status
and ran the USE declarative for a condition no element raised.

**Re-probe (my build, Debug, 0 warnings / 0 errors).** A program with `>>TURN EC-BOUND-REF-MOD CHECKING ON`, a USE declarative
for the name and an `IF WS(1:N) = SPACES … ELSE >>TURN … CHECKING OFF / MOVE WS(Z:1) TO Y` (Z = 0) printed `USE RAN` and
`STATUS=EC-BOUND-REF-MOD` before the termination. After the change it prints neither: stdout is empty and stderr is
`abnormal run-unit termination: reference modification (0:1) out of range … ; checking for EC-BOUND-REF-MOD is not enabled,
so no exception condition is raised and the run unit is terminated (implementor-defined, ISO §2023:14.6.13.1.1)`.

**The fix, one shared path.** `ExceptionEngine.UncheckedAbort(ec, detail)` builds the one stop, a `CobolImplementorFatalException`
(the type that carries no EC name, already the COBOL-85 arm of `RefModViolation` and `ArgumentError`). The four sites reach it
through `RefModViolation`, `DataPtrNullViolation`, `BoundPtrViolation` and `ArgumentFunctionViolation`: each runs the existing
`…Error` helper first (checking on: set the condition and throw the named `CobolFatalException`), then ends with the stop that
names none. The three new helpers return the stop and the caller writes `throw`, so definite assignment after a `Deref` arm still
holds. Public API gains the six members in `PublicAPI.Unshipped.txt` (engine and static facade); the ABI pin was re-measured.

**Tests.** `UncheckedAbortNamesNoConditionTests` covers both arms of every site (unchecked: `CobolImplementorFatalException`,
`LastName` null; checked: `CobolFatalException` with the name, `LastName` set), the three callers through the ambient run unit,
and the drift test the note asked for: no runtime source constructs a named `CobolFatalException` except
`FatalIfEnabled` or a site listed with the rule that gates it. Existing asserts that expected a `CobolFatalException` from an
unchecked abort changed to the new stop (`CobolPtrTests`, `CobolStringPadTests`, `RuntimeMessageEditionDriftTests`). The
EC-ARGUMENT-FUNCTION source scan in `ArgumentBreachEditionTests` no longer needs its "straight after ArgumentError" exemption.
Golden `8.4.3.3-Reference-modification/pb6298_unchecked_abort_raises_no_condition` (accepted from 2002): MAIN enables
EC-BOUND-REF-MOD and CALLs a SUB that does not and violates 8.4.3.3.4 GR5; expected stdout is `BEFORE CALL` alone (neither the
declarative's `HANDLED` nor the `AFTER CALL` a RESUME would reach). Its below-edition refusal is
`wiseowl/diagnostics/pb6298_turn_checking_refused_at_85.json` (`>>TURN` is a 2002 directive).

**Siblings.** The sweep found EC-OO-NULL (`CobolObject.RequireNonNull`), EC-OO-METHOD (`CobolObject.__CobolInvoke`,
`ActivationStack.RequireForMethod`) with the same unconditional named throw; `EcEmitter` records them as `FLAG = null` rows, so
they are a separate decision and are listed in the drift test's allowance and registered in the report. Docs updated:
`CONDITIONS_EXCEPTIONS_DESIGN.md`, `docs/conformance/4/REFMOD-UNCHECKED.md`, `DESIGN-ec-oo-superbatch.md` (the "keep their
unconditional `CobolFatalException`" doctrine line).

**Gate.** The first gate was red at the public-API baseline order audit (the six new `Unshipped` lines were not in ordinal order; fixed with
`public_api_baselines.py --write`). The second ran the whole population and found nine tests that expected the named
`CobolFatalException` from an unchecked abort (`SlotImageRoundTripTests` x6, `OccurrenceTests` x2, `Cobol85EditionVocabularyTests`),
all updated to the stop that names no condition. The third, at `2f814539cb`: `=== BUILD-LOCAL GATE: GREEN — Conformance 29,467/29,467 ran ·
Unit 43,099/43,099 ran · RepoDrift 253/253 ran · Characterization up to date (37 cases) ===`; `semgrep/verify.py` PASS, no rule count up. The
new golden and refusal ran in that gate: `SuiteTest_IsNoWorseThanItsVerdictAllows(edition: "2002", id: "pb6298_unchecked_abort_raises_no_condition")`
Passed, and `WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic(id: "pb6298_turn_checking_refused_at_85", edition: "85")` Passed
(`TestResults/build-local/000003-20261128T060627Z/Conformance.trx`). Self-review (architecture, full code, performance, duplication): the
abort is one method (`UncheckedAbort`), the three new helpers carry no copy of the gate, the cold path allocates one string, and the old
`afterTheAnswer` exemption in `ArgumentBreachEditionTests` was removed rather than kept.
