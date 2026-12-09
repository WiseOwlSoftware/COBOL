## Entry 4114 — 2026-11-28 15:43 PST — A condition whose checking is not enabled no longer reaches an exception-checking PERFORM's WHEN phrases; An unexpanded parameterized class or interface is asked the OVERRIDE, IMPLEMENTS, conformance and parameter-name rules; A loud abort with checking off raises no condition, so no statement guard can select it; The review findings of PB6236, PB6260 and PB6298 answered: a formal-superclass skeleton is not asked IMPLEMENTS, RAISE with checking off names no condition; An intrinsic function result meets the reference-modification range screen, and more refusals cite their own edition's rule

### A condition whose checking is not enabled no longer reaches an exception-checking PERFORM's WHEN phrases

PB6260. The generated `__IoCheckEc` hook asked ExceptionState.RunTopFrame for a Format-3 PERFORM WHEN frame on its
unsuccessful arm with no enablement test, while its success arm (`if (!__en) return`), its SetIo and its USE tiers all
gated on `__en`. A READ past end of file under `>>TURN EC-I-O-INVALID-KEY CHECKING ON` ends with status 10, whose
condition EC-I-O-AT-END is not enabled; the frame still selected `WHEN OTHER`, and because the selection was no longer
NoHandler the USE declarative never ran. Re-probe at this tree before the fix: `OTHER-A` displayed and no `DECL-F 10`.

Fix: `__sel = __en ? ExceptionState.RunTopFrame(__ec!, __f) : DispatchResult.NoHandler;` (§2023:14.6.13.1.1: a condition
whose checking is not enabled is not raised; §2023:14.9.28.4 GR14, GR17). Sibling sweep of every other
`EcDispatchExpr`/`EmitSelection` raise site (size, search, call, messaging, conditions): each is already inside an
enabled-name test, so the I-O hook was the only arm without one.

Goldens: `pb6260_f3_when_other_skips_unenabled_io` (2023: not-enabled AT-END reaches only the USE declarative; enabled
AT-END selected by WHEN OTHER and by a specific WHEN) and its refusal below 2023,
`pb6260-f3-when-other-unenabled-io-below-2023`. No inventory row closes.

### An unexpanded parameterized class or interface is asked the OVERRIDE, IMPLEMENTS, conformance and parameter-name rules

A parameterized class or interface that nothing expands binds as itself (kb/Work PB2051), and every syntax rule of its text
governs it. Three leads (PB6235, PB6236, PB6237) found the post-bind passes still skipped it, one root: the passes iterated
the emitted lists, and the declaration-slot screen was a hand-written list.

**What the re-probe showed.** Nine programs, each a skeleton `CLASS-ID. P USING T` (or `INTERFACE-ID. P USING T`) that an
ordinary definition would be refused for, compiled clean on the unfixed build at `--std 2002` and `--std 2023`: OVERRIDE with
no superclass method, OVERRIDE of a FINAL method, a redefinition without OVERRIDE, a PROPERTY subject named like a superclass
property, an IMPLEMENTS of an interface with an unimplemented prototype, an override with a PIC 9(4) formal over a PIC X(4)
one, a GET RETURNING PIC 9(5) with a SET USING PIC X(3), an interface inheriting two nonconforming prototypes, and a
parameter-name written as an INDEXED BY index-name.

**The fix.** `OoClassTable.ClassDefinitions` and `InterfaceDefinitions` are the one enumeration of the definitions bound as
themselves (the emitted lists plus the unexpanded parameterized ones). `ResolveOverrides` (§2023:11.7.3 SR3 and SR4,
§2023:13.18.42.3 SR4) and the four `OoConformance` passes (§2023:11.6.3 SR5, §2023:11.7.3 SR9, §2023:8.4.3.9.3 SR7,
§2023:11.8.3 SR2) read it, as the interface SR4b loop, the IMPLEMENTS capture and `MethodAt` now do instead of each spelling
its own `Concat`. A skeleton whose superclass is a parameter-name is skipped by `ResolveOverrides` (its inherited method set
is each expansion's, §2023:9.3.8.2.4) and `ValidateImplements` returns no covariant adapter for a skeleton. The pairs that turn
on a parameter-name were already the most-favourable readings (`SetOperands`, `TurnsOnParameterName`), so no comparison was
added. `BinderDriver.Bind` now binds the skeletons before `ResolveOverrides`, because a PROPERTY clause's accessors are a fact
of the bound data.

The new goldens exposed one more defect, found by the 2014 leg: COBOL0838 cited §2023:11.7.3 SR3 at every edition. It now cites the edition in force (§2002:11.6.2 SR3, §2014:11.7.2 SR3, §2023:11.7.3 SR3, each through `cite.py --check`), and the code leaves the 2002 open sweep of `edition-citation-sweep.json`.

For PB6237 the screen's slot list became a table, `OoExpansion.DeclarationSlots`, with `IndexNameListContext` added (and the
cd-name and record-key-name rules). A sweep of every other declaring slot, in the class and in a method, found each already
refused; only the index-name list escaped, in the OBJECT, FACTORY and method elements, which are source elements of their own.
`OoExpansionDeclarationSlotDriftTests` holds the table total over every `def`-labelled name rule of the generated parser.

**Goldens.** Nine refusals, each at 2002, 2014 and 2023 with the code its ordinary twin draws (COBOL0838, 0839, 0837, 2563,
0841, 0829, 2727, 2762, 2239), and `pb6235_skeleton_rules_legal`, which proves a conforming skeleton (including a formal-typed
override over a class-typed base and a formal superclass) is still accepted.

**Rows.** Every rule involved was already OK for the ordinary definition, so no inventory row changed; the three notes carry
`closes_rows: []` with the reason. **Self-review** (architecture, full code, performance, duplication) found nothing further:
the one enumeration replaced three separate `Concat`s, and `IsSkeleton` is a linear `Contains` reached only on the rare
covariant-RETURNING path.

### A loud abort with checking off raises no condition, so no statement guard can select it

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

### The review findings of PB6236, PB6260 and PB6298 answered: a formal-superclass skeleton is not asked IMPLEMENTS, RAISE with checking off names no condition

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

### An intrinsic function result meets the reference-modification range screen, and more refusals cite their own edition's rule

**kb/Work PB6351** (under-rejects, binding). `MOVE FUNCTION UPPER-CASE (A) (20:5) TO B`, with A a PIC X(10) item, compiled with no
diagnostic. The re-probe also showed `(8:5)`, `FUNCTION CURRENT-DATE (22:1)` and `(1:22)` compiling. The one compile-time range
screen, `RefModBinder.LiteralRefModRangeViolation`, took a `DataItem`, so the intrinsic arm of `IntrinsicBinder.ResultRefMod` had
nothing to pass it. Its comment said the size "is screened where it is known", and that was false.

The fix makes the screen judge a size rather than an item. `RefModBinder.FixedPositionCount` gives the size of a data item (null for
a dynamic-length, ANY LENGTH or occurs-depending item). `IntrinsicBinder.WholeResultWidth` gives the size of an intrinsic result:
the catalog's `IntrinsicResultLength`, which is a fixed count or argument-1's static width. A user function's RETURNING item gives
the size of its result, as before. The CONTROL clause path of `ReportSectionBinder` asks `FixedPositionCount` too.

The four probes now draw COBOL2670 (§2023:8.4.3.3.4 GR5b/GR5c). The screen's citations were a two-arm `CiteRule`, and its 2023
locator `5) b)` was not a rule designator. They now name §2002:8.4.2.3.3 and §2014:8.4.2.3.3 GR5b/GR5c and §1985:IV.4.3.8.4.4
GR4a/GR4b. The goldens are in `cases/8.4.3.3-Reference-modification/`: two `pb6351-*` refusals and an accepted boundary test,
`pb6351_intrinsic_result_ref_mod_bounds`, each at all four editions. `DOC-A.1-69` names the function-result arm.

**kb/Work PB6220**, retired. The re-probe at `--std 2002` refuses `USAGE OBJECT REFERENCE` of an unexpanded parameterized class
with COBOL0813. That refusal is the recorded determination D-PARAMETERIZED-UNEXPANDED (kb/Work PB5625, 2026-11-15), and
`ParameterizedGround` already cites the 2002 text for it. The 2023 rule is not being applied at 2002. The same probe turned up the
rest of the note's sites, which cited 2023 rules at 2002 and 2014: COBOL2240 and every `OoExpansion.Expand` message, COBOL1761 and
COBOL0813's USAGE clause. Each now cites its edition's own rule.

**kb/Work PB6118 and PB5922** (the 2002 and 2014 direction of PB4950). The remaining literal 2023 rules in `IntrinsicBinder.cs`
now cite their edition's rule:
- COBOL2234, the function-pointer parentheses rule (a 2014 rule);
- COBOL1544, OMITTED as an intrinsic argument;
- COBOL1501's REPOSITORY hint;
- the bracket rule of the NUMVAL-C LOCALE alternatives;
- the report SUM rule.

The locale-name family follows the same shape: COBOL1664 for PICTURE LOCALE, ALPHABET IS LOCALE and CHARACTER CLASSIFICATION, and
COBOL1666, COBOL1667 and COBOL1668 for the SET LOCALE rules and formats.

Every locator went through `cite.py --check`, except the SET Format headings, which are syntax diagrams cite.py cannot quote and
were read on the page. Measured with `WISEOWL_COBOL_RECORD_CITATION_SWEEP`:
- 2002: the ratchet `edition-citation-sweep.json` went from 485 codes to 475 (2976 lines).
- 2014: it went from 498 codes to 487 (2746 lines).

COBOL1630 and COBOL2049 had already stopped offending on main. One refusal (`pb64t1-alphabet-locale-name-undeclared`) pinned the
2023 citation in its expected text at all three editions, so it now expects the edition-neutral part of the message. PB6118 and
PB5922 stay open on the rest of the sweep.

**Self-review.**
- One screen: there is no second range rule. The DataItem test moved into `FixedPositionCount`, and the four callers ask it.
- No edition conditional: the analyzer WOCA0001 refused a `Has(2002)` ternary, and the hint went back to the `Cite("", hint)` shape.
- No allocation on a hot path.
- The comment of `ResultRefMod` now states the rule it implements.

The gate's verdict is recorded in the wave report (E:/COBOL-coord/scratch/reports/w20262186c-PB5922-report.md).

