# PB6488: slice S1 (the report writer) is done (2026-12-10, account 1)

This file stands beside the note (CLAUDE.md rule 8). Kind: decision. The note stays open: S2 to S7 have not started.

**Count.** `TwoArmCiteRatchetDriftTests.Baseline` 662 to **576**: the 86 two-arm calls of `Binding/ReportSectionBinder.cs` (78) and
`Procedure/Verbs/ReportWriterBinder.cs` (8) each carry their 2002 and 2014 arms now (`grep` of the two files for a two-arm call: 0).
Of the 86, 18 were `CiteByChain` / `CiteRuleByChain` calls (one argument, the 1985 arm derived from the lineage), 40 `CiteRule`
and 28 `Cite` calls.

**Shape.**
- `EditionInfo.CiteByChain(rule2023, y2002, y2014)` and `CiteRuleByChain(...)` take the 2002 and 2014 rules as optional arguments, so a
  chain site names the two rules the lineage does not link (kb/Work PB5256) and keeps its 1985 arm derived. The RULE CHAINS audit
  (`scripts/spec/rule_chains.py`, `CHAIN_LITERAL`) reads a chain call that carries them; its self-test has a planted case for each form.
- A message fragment that spells its own clause (a two-argument `Cite` whose arms are sentences with a clause in parentheses) carries the
  same fragment with the clause of each edition. Where 2002 or 2014 words the rule differently the fragment says so: the CONTROL operand's subscript rule is "Data-name-1
  may be qualified" in 2002 (§2002:13.16.15.2 SR3, which `SubscriptedClauseOperand.Control` reads as admitting a subscript, so that arm
  is not reached at 2002) and "shall not be subscripted" in 2014 (§2014:13.18.16.2 SR3); the UPON operand's report-name qualifier is
  "may be qualified" in 2002 (§2002:13.16.52.2 SR6); the NOTE of §2023:8.4.3.3.3 SR5 has no 2002 or 2014 counterpart, so those
  arms cite SR5 itself (§2002:8.4.2.3.2 SR5, §2014:8.4.2.3.2 SR5), which states the reference-modification rule the NOTE restates.
- The one 1985-only citation (the message for a report group entry before any 01 entry, whose 1985 arm quotes the format-1 first-entry
  rule) names nothing at 2002 and 2014: both arms are empty, as the 2023 arm was.
- `ReportNameVerb` (INITIATE, TERMINATE) carries SR1 of its own clause per edition (§2002:14.8.20.2, §2014:14.9.20.2 and
  §2002:14.8.42.2, §2014:14.9.42.2); it said the 2002 and 2014 statements carry the 2023 wording and cited the 2023 clause.
- Found and fixed in the same files: `ReportOccursDependingRule` cited §2023:13.18.38.3 SR10 at 2014 (a four-argument call, not a
  ratchet site): it cites §2014:13.18.38.2 SR10 now.
- `ReportEntryReferenceRefused` built its section rule as one §2023 string for every edition; it builds it per edition now
  (`SectionRule`), and the two column-placement rules share one `ColumnPresentWhenRule` (two identical constants before).

**Each locator** was checked with `scripts/spec/cite.py --check` in its own edition, 76 rules, rule items and formats, each in its three editions; the
2002 numbering is not the 2014 one (CONTROL is 13.16.15 against 13.18.16, the REPORT clause 13.16.44 against 13.18.46, GROUP INDICATE
13.16.26 against 13.18.28), and 2002's rule numbers can differ from 2023's inside a clause (SUM: 2023 SR4 is 2002 SR3, SR5 is SR4, SR7 is SR6,
SR8 is SR7).

**Proof.** Eight refusals at their edition, each expecting the edition's own clause: `pb6488-s1-page-limit-over-9999-{2002,2014}`
(`Cite`), `pb6488-s1-global-clause-repeated-{2002,2014}` (`CiteRule`, a format), `pb6488-s1-next-page-in-page-heading-{2002,2014}`
(`CiteRuleByChain`), `pb6488-s1-code-national-constant-{2002,2014}` (the CODE clause's chain call and the constant entry's GR1).
`pb780-code-national-constant` named the 2023 clause at 2002 and 2014; it is the 2023 refusal now and the two new ones are its 2002 and
2014.

**Not in S1, seen:** `UnrepeatedElements.AtMostOnce` prints `§2023:5.2.6.2, §2023:5.2.7` after the report description's format citation at
every edition (S5 or S7 by its file), and plain message text in `ReportSectionBinder` names §2023 clauses with no `Cite` call
(`§2023:13.18.35.3 SR9`, `§2023:13.18.35.4 GR5b.4`, `§2023:8.4.3.3.3 SR3`, `§2023:8.5.1.12.1`, `§2023:13.8.6.2.3` in the
LINE/OCCURS messages): the ratchet cannot count them; the closing net (`2026-12-10-net-is-the-last-slice.md`) will.
