## Entry 4783 — 2026-12-14 23:52 PST — VALIDATE checks relation after a content function once; Binding/Procedure cites each edition's own clause

**PB5577 (VALIDATE, S4 in part): the relation check of an element whose content check activates a function.** The re-probe on the base
refused such an element with COBOL7363 (`ValidateBinder.TryRelationOf`): stage four asked the content check again to learn whether the
indicator was still valid (§2023:13.18.31.4 GR2), which would activate the WHEN phrase's function a second time (§2023:8.4.3.2.4 GR1).
The fix is in the emitter. Stage four now reads stage three's answer and does not ask the check again. An element outside every loop reads
its own indicator (`ind == Valid`). An element of a table records each occurrence's answer in walk order in a per-statement list, which
stage four reads back by a cursor (§2023:14.9.50.4 GR5: "internal indicators are assigned independently to each occurrence of the data
item"). Stage three also runs whenever stage four reads its answer, so it runs in full before stage four (GR4). Before this change, with
EC-VALIDATE-CONTENT off, stage four asked the content check inline, element by element. The refusal is gone.
Golden: `14.9.50-VALIDATE/pb5577-validate-relation-after-content-function` (2002, 2014, 2023). It has four runs: all valid, invalid on
relation, invalid on format and content, and content checking off. Each run prints every function activation in order. Its refusal below
2002 is the INVALID clause's existing one. No rows were re-verdicted; the module stays Not claimed until S5. Design doc sections 3 and 4
and `docs/conformance/4/VALIDATE.md` were updated.

**PB6488 (S4, part two): Binding/Procedure's two-arm Cite calls.** 79 of the 93 two-arm calls left in `Binding/Procedure` now name their
2002 and 2014 clauses, and `TwoArmCiteRatchetDriftTests.Baseline` went from 407 to 328. Each map was found by matching rule text across the
three rule books and then checked with `cite.py --check` in all three editions. Clause-level maps were matched by heading. Where 2023
added a "General" subclause, the older editions' parent clause holds the same text; 2002 and 2014's 8.5.2.1 is "Alphabetic category", so
2023's 8.5.2.1 Table 2 is their 8.5.2 Table 3. Words with no citation, and calls whose 2023 arm is already edition-aware
(`CallSyntaxRules.Rule`, `IntrinsicCitations.Rule`), are `EditionInfo.Choose`. Other fixes in the same files:
- `SequentialIoBinder.BindFileFormat` printed the 2023 rule with the 2002 one in parentheses at every edition.
- ExpressionBinder wrote `GR11 a)` and `SR1 a)`, designators the citation parser cannot read; two `cite-resolve-baseline` entries are gone.
- `SetPointerBinder.DataPointerSetRule` now names Format 7 in each edition's general format.

14 parameterized sites remain (rows and parameters that carry only a 2023 rule); `kb/Work/PB6488/2026-12-14-s4-procedure-verbs-b-part-two.md`
lists them. Three new refusals pin the edition's own clause: `pb6488-s4-linage-counter-receiving-2002`, `pb6488-s4-cancel-numeric-target-2014`
and `pb6488-s4-perform-varying-literal-2002`.

Self-review: both stages walk the same loops over the same counts, so the list and cursor stay aligned, and the cursor read comes first
so short-circuiting cannot skip it. Stage five still raises EC-VALIDATE-CONTENT only when it is enabled.

Targeted tests:
- Conformance `DisplayName~validate|VALIDATE|DeclinedFacilityTests`: Passed 168/168.
- RepoDrift `TwoArmCiteRatchetDriftTests|CiteRuleArgumentDriftTests`: Passed 44/44.
- Conformance `WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic`: Passed 13045/13045.
- `DisplayName~pb6488-s4`: Passed 9/9.
- Three Conformance classes pinned the 2023 clause at 2002 and 2014 (`ArithmeticOperandClassTests`, `FileControlKeyRuleSpecTests`,
  `SequentialFileIoSpecTests`); they now expect each edition's own clause: Passed 165/165.

