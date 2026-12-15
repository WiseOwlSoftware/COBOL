# PB6488: slice S4, part two (the rest of Binding/Procedure, all but 14 parameterized sites) is done (2026-12-14, account 1, w20262488a)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: 14 sites of `Binding/Procedure` and S5 to S7 remain.

**Count.** `TwoArmCiteRatchetDriftTests.Baseline` 407 to **328** (79 calls). `Binding/Procedure` went from 93 two-arm calls to 14.

**How each site was filled.**
- A rule or clause citation takes `y2002:` and `y2014:` arms. Each map was found by matching the 2023 rule's text against the 2002 and 2014
  rule books, then checked with `scripts/spec/cite.py --check` in all three editions, quoting the run of words the three rules share. Where
  2023 added a "General" subclause (8.5.2.1, 8.8.1.1, 8.8.4.1, 8.8.4.2.1, 8.8.4.12.1, 14.4.1), the 2002 and 2014 citation is the parent clause
  that holds the same text. Note 2002's and 2014's 8.5.2.1 is "Alphabetic category": 2023's Table 2 there is their 8.5.2 Table 3.
- Rule numbers that differ by edition, each checked: REWRITE (2002 numbers SR1 as SR2 and so on: §2002:14.8.33.2 SR2/SR3/SR11, §2014:14.9.33.2
  SR1/SR2/SR10); READ KEY (§2002:14.8.29.2 SR10, §2014:14.9.29.2 SR9); index data item (§2002:13.16.58.2 SR9, §2014:13.18.60.2 SR10); numeric
  function (§2002:8.4.2.2.2 SR9, §2014:8.4.2.2.2 SR11); INITIALIZE REPLACING (§2002:14.8.19.2 SR3, §2014:14.9.19.2 SR3); SEARCH
  (§2002:14.8.34.2 SR3, §2014:14.9.34.2 SR3); MOVE's de-editing grant (§2002:14.8.24.3 GR4b, §2014:14.9.24.3 GR6d.1); DISPLAY's class rule
  (§2002:14.8.10.2 SR1, §2014:14.9.10.2 SR1, which name no message-tag class) and INITIALIZE's SR1 list (no message-tag before 2023).
- A choice of words with no citation, or whose 2023 arm is already edition-aware (`CallSyntaxRules.Rule`, `IntrinsicCitations.Rule`),
  is `EditionInfo.Choose`, not `Cite`: CallBinder (CANCEL's category words, the program-name literal words, the CALL target screen),
  IntrinsicBinder (2036, 2581, 3142, 2455), OperandClassScreen's category word.
- `SequentialIoBinder.BindFileFormat`'s `statementRule2002` printed the 2023 rule with the 2002 one in parentheses at every edition from
  2002; it is now one four-arm citation per verb. `SetPointerBinder.DataPointerSetRule` names Format 7 in each edition's SET general format.
- Fixed with it: ExpressionBinder's symbolic-character message wrote `GR11 a)` and `SR1 a)`, designators the citation parser cannot read
  (two `cite-resolve-baseline` entries); they are `GR11a`, `SR1a`, and the baseline lost the two entries.

**The 14 left, each a parameter the call site receives, not a literal:** `StatementPosition.SequenceRule.CiteIn`/`ShallIn` (the rows),
`OperandClassScreen.Report` (`OperandPosition.Rule`), `SetFormatSelection` (`r.Brace`, `r.Rule` rows), `AcceptDisplayBinder.MnemonicDevice` (three
calls over `sr2`; 2002's ACCEPT SR2 has other words than 2023's), `CallBinder.ProgramName` (`clause`), `ControlFlowBinder.PerformVarying`
(`later`), `ControlFlowBinder` (`later`), `KeyedIoBinder` START (`rule2023`), `IntrinsicBinder` 740 (`hint`), `SequentialIoBinder` 516
(`MnemonicNameSlot.SuffixMessage`'s two-arm lambda, a Frontend type, S7). Each needs its row or parameter to carry the 2002 and 2014 rule.

**Goldens.** `pb6488-s4-linage-counter-receiving-2002`, `pb6488-s4-cancel-numeric-target-2014`, `pb6488-s4-perform-varying-literal-2002` pin the
edition's own clause.
