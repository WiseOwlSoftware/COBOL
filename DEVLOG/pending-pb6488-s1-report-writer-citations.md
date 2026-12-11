## PB6488 slice S1: the report writer's two-arm Cite calls name the 2002 and 2014 clauses

**Re-probe.** The note's mechanism holds at this tree for the report writer: at `--std 2002` and `--std 2014` a page limit of 10000
printed `ISO §2023:13.18.39.3 SR5`, a repeated GLOBAL clause `ISO §2023:13.14.2`, a NEXT PAGE in a page heading `ISO §2023:13.18.35.3 SR8`
(each from a two-arm `EditionInfo.Cite` / `CiteRule` / `CiteRuleByChain` call). The ratchet counted 86 such calls in
`Binding/ReportSectionBinder.cs` (78) and `Procedure/Verbs/ReportWriterBinder.cs` (8).

**Fix.** Each call carries its 2002 and 2014 arms, every locator checked with `scripts/spec/cite.py --check` in its own edition (76 rules, rule items and
formats; the editions number differently, 2002 CONTROL is 13.16.15 and 2014 is 13.18.16, and inside 2002's SUM clause 2023's SR4/SR5/SR7/SR8 are
SR3/SR4/SR6/SR7). A chain call (18 of them) keeps its derived 1985 arm: `CiteByChain` and `CiteRuleByChain` take `y2002` and `y2014`, and the RULE CHAINS audit
reads a chain call that carries them. A message fragment that spells its clause carries the same fragment per edition; where an edition words the rule
differently (the CONTROL operand's subscript rule: 2002 "may be qualified", 2014 "shall not be subscripted"; the UPON operand's qualifier; the 2023 NOTE of
8.4.3.3.3 SR5, absent from 2002 and 2014) the fragment says what that edition says. `ReportNameVerb` carries SR1 of INITIATE and TERMINATE per edition, and
`ReportOccursDependingRule` cites §2014:13.18.38.2 SR10 at 2014 (it cited the 2023 clause). `ReportEntryReferenceRefused` builds its section rule per edition
and the two column-placement messages share `ColumnPresentWhenRule`.

**Baseline.** `TwoArmCiteRatchetDriftTests.Baseline` 662 to 576, exactly the 86 calls removed. `ReportSectionDecompositionDriftTests.DriverMembers` 102 to 101 (two identical constants became one method).

**Goldens.** Eight refusals at their edition, each expecting its own clause: `pb6488-s1-page-limit-over-9999-{2002,2014}`, `pb6488-s1-global-clause-repeated-{2002,2014}`,
`pb6488-s1-next-page-in-page-heading-{2002,2014}`, `pb6488-s1-code-national-constant-{2002,2014}`. `pb780-code-national-constant` expected the 2023 clause at 2002 and 2014 and is the
2023 refusal now.

**Self-review.** Architecture: one mechanism, the call's own arms; no wrapper. Full code: every 2002 and 2014 arm was produced by substituting each §2023 key by its checked
counterpart, then the sites whose wording differs were written by hand; no §2023 clause remains in a 2002 or 2014 arm of these files. Duplication: `ColumnPresentWhenRule`
replaced two copies. Not in S1 (`kb/Work/PB6488/2026-12-10-s1-report-writer-done.md`): plain message text naming §2023 with no Cite call.
