# PB6488: slice S2 (statement validation) is done (2026-12-11, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: S3 to S7 have not started.

**Count.** `TwoArmCiteRatchetDriftTests.Baseline` 576 to **514**: the 62 two-arm calls of `Binding/Validation/*` (`StatementValidation.cs` 52,
`SearchAllFormat2Rules.cs` 8, `RecordAreaRule.cs` 2) each carry their 2002 and 2014 arms now (a scan of the three files for a two-arm
call: 0). 38 were `Cite` calls (message fragments), 17 `CiteRule`, 7 `CiteRuleByChain`.

**Shape.**
- A message fragment whose 2002, 2014 and 2023 words are alike (the SEARCH ALL rules, the PERFORM range, the declaratives boundary, SET Format 4,
  the relation rule) is one `const` or one method taking the clause, passed to the three arms, so the words are written once.
- `OpenTapePhraseRule` holds each rule as an `EditionCite` (1985, 2002, 2014, 2023 clauses); `CorrespondingOperandRule` carries `Clause2002` and
  `Clause2014`; `IoRule` takes the 2023, 2002 and 2014 rule as required arguments (its three callers in `KeyedIoBinder` too, which passed
  the 2023 rule for every later edition). A call that names fewer clauses does not compile.
- Where 2002 words the rule differently: SEARCH identifier-1 is one rule, SR1, in §2002:14.8.34.2 and §2014:14.9.34.2 (ban on a subscript, a
  reference modifier and the OCCURS-with-INDEXED requirement together); a paragraph-name reference's uniqueness text is §2002:8.4.1.1 with
  §2002:8.4.1.1.2 SR5 for the same-section excuse (2002 has no "rule 6" for it); the zero-length literal rule is §2014:14.9.34.2 SR11 and, at 2002,
  the alphanumeric literal's own §2002:8.3.1.2.1.2 SR1.
- The REVERSED row of `OpenTapePhraseRule` is reached at --std 85 only (COBOL2210 and COBOL2211 refuse the phrase from 2002 on); its later arms
  name the removal, §2002:F.1 item 1. `RecordAreaRule.Describe` is reached below 2014 only; its 2014 arm is the 2002 clause.
- Fixed in the same files: a citation that named the wrong designator for the relation rule now names GR6 (its entry leaves `cite-resolve-baseline.json`).

**Each locator** was checked with `scripts/spec/cite.py --check` in its own edition (the 2002 clause numbers differ from 2014's and from 2023's:
INSPECT 14.8.21 against 14.9.21 against 14.9.22, SEARCH 14.8.34 / 14.9.34 / 14.9.37, SR numbers shift by one or two from 2002 to 2023).

**Proof.** 31 refusals at --std 2002 (`pb6488-s2-*-2002`), each the 2002 counterpart of an existing refusal and expecting this edition's own clause;
`ProcedureRangeDeclarativesDriftTests` expects each edition's own PERFORM-range rule.

**Not in S2, seen:** `SortBinder.cs` passes its own 2023-only citation to `ScreenOmittedRequiredPhrase` for RETURN without AT END (S3's file), so
that message names §2023:14.9.34.4 GR3 and §2023:14.9.34.2 at --std 2002 beside this slice's §2002:5.1.5.1 (`pb6488-s2-return-no-at-end-2002`
expects the latter); plain message text of `StatementValidation.cs` names `§2023:8.3.2.2` (the SET Format 4 refusal of a data-name that is a
procedure-name) with no `Cite` call, which the ratchet cannot count and the closing net (`2026-12-10-net-is-the-last-slice.md`) will.
