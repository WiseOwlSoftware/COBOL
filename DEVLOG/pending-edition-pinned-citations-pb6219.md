## Diagnostics cite the rule of the edition compiled at: every edition-pinned citation PB6219 named, and a drift test that fails a call passing another edition's rule

Wave 20262179 group A, one root (PB6219, the PB4950 rule): a diagnostic at one `--std` cited a rule of another edition because a call
wrote that rule as the argument for the edition in force.

**What the re-probes showed** (`run_probe.py`, each at 85, 2002, 2014 and 2023, on this branch's build). Before the change every site
printed its 2023 rule at every edition: `UniqueReferenceRule.Citation` (COBOL1639 at 2002 and 2014 printed `§2023:8.4.2.1`), the
RAISING phrase's COBOL0858 (`ISO §2023:14.2.2 SR7`), COBOL4211's `; GR1 b) 2.` and COBOL0717's `Table 13` (2002 and 2014 number the
exception-name table 14 and state the exception-object rule in EXIT PROGRAM's GR3 b), the REPOSITORY EXPANDS phrase's COBOL2240, `DataBinder`'s subscript rule, the PADDING CHARACTER external-file rule (`§2002:12.3.4.3 GR1h` printed at 2014 and 2023, where the clause was
removed), and PERFORM VARYING's SR5 b)/c) (the R2 finding: the 2023 text printed at `--std 85`, whose SR8 b/c states them).

**The fix, at the ONE mechanism (`EditionInfo`'s citation family).** Each site now passes each edition its own rule, derived and
`cite.py --check`ed per edition: `OoExpansion.ExpandsCitations` (SR4/SR7, GR1/GR5/GR8, §9.3.12/§9.3.13, the scope and the user-defined
words, in §2002:12.2.7.2/.3, §2014:12.3.7.2/.3 and §2023:12.3.8.3/.4), `UniqueReferenceRule.Citation` (§2002:8.4.1, §2014:8.4.1),
`EcRaiseSite.CurrentExceptionObjectRule` and `RaisingNotSpecifiedTable`, `RaisingPhrase`'s four messages (§2002:14.1.2, §2014:14.2.2),
`DataBinder` (§2002:8.4.1.2.2 SR2, §2014:8.4.1.2.2 SR2) and `ControlFlowBinder.CheckVaryingOperandRules` (`Sr` takes its 1985 rule as
a required parameter; SR5 b/c cite §1985:VI.6.21.3 SR8b/SR8c). The drift test's scan found 33 more calls than the note listed: a
COBOL-85 argument holding a `§2002:` rule (the PB6175 spelling by hand) moved to `CiteFrom2002` / `CiteRuleFrom2002`, a rule COBOL-2014
introduced to `CiteRuleFrom2014` (new `CiteFrom2014` beside it), and the PADDING CHARACTER and communication-facility rules, which
COBOL-2014 removed, to the new `CiteRuleRemoved2014(y1985, y2002, removedIn2014)` (`CiteRemoved2014`), which prints the 2014 text that
records the removal (`§2014:E.2 item 19`) at 2014 and 2023 instead of the 2002 rule as though it still governed.

**The net.** `CiteRuleArgumentDriftTests.NoCiteCall_PassesAnotherEditionsRuleAsAnEditionText` (RepoDrift) reads every `Cite`, `CiteRule`,
`CiteFrom*`, `CiteRule*` and `CiteRuleRemoved2014` call in `src/` and fails when a constant citation written for an edition begins with
another edition's prefix (named arguments by name); an 18-row theory pins the scan itself. The open 2002/2014 sweep ratchet
(`edition-citation-sweep.json`) lost the five codes the manifest no longer offends (COBOL0851, 0858, 2121, 2240, 4250); PB5922's own
omissions (a call with no `y2002`/`y2014` argument) are untouched. `EditionPinnedCitationTests` renders the changed messages at each
edition; `ParameterizedClassTests` now pin the 2002 rule at `--std 2002`, the default of its `ErrorsOf`.

**Rows.** None re-verdicted (`closes_rows: []`, the note says why). **Self-review.** Architecture: one helper per rule family, no
second spelling of a rule. Full code: every new citation was `cite.py --check`ed against its edition's text; the two GR numbers of
EXIT PROGRAM and GOBACK are the edition's own. Performance: strings built on refusal paths only. Duplication: the five
`CiteRule*` spellings share `Cite`. **Gate (run 000003-20261128T071935Z, after a red on the CITATIONS audit and one on four ParameterizedClassTests that pinned the 2023 text at 2002, both fixed):** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,507/29,507 ran · Unit up to date (43,107 cases) · RepoDrift 278/278 ran · Characterization 37 ===`. The 16 EditionPinnedCitationTests rows are `Passed` in that run's `Conformance.trx`.
