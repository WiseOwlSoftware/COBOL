## Entry 4270 — 2026-12-02 04:00 PST — A 2023 rule's citation at COBOL-85 is read from the rule lineage (kb/Work PB6385)

**The mechanism.** A diagnostic cites the rule of the edition in force (kb/Work PB4950). Each site wrote its 1985 counterpart
by hand beside its 2023 rule (`edition.CiteRule("§1985:VI.6.25.3 SR3", "§2023:14.9.43.3 SR4")`). `StringUnstringBinder.Sr`
went further: it kept a hand map of 13 STRING and UNSTRING numberings. Meanwhile the rule lineage already records which 1985
rule carries into which 2023 rule (each 1985 row's `next.to`), and nothing held the hand arms to it. So a renumbering repair
of the lineage would leave every hand arm stale with no warning.

**Re-probe (on be8b678b3a).** A measurement over `src/`: 892 `Cite*` calls, 353 with a literal 1985 arm and a literal 2023 arm.
137 of those agree with the 1985 row's record and 6 disagree; the rest are composite citations or wording. Compared against
the derived inverse: 71 hand pairs are exactly what the chain derives. Where several 1985 rules carry into one 2023 rule (641
such rules), the hand choice is the precise one. One example is `CONTROL` GR4, where the chain names GR1, GR3, GR4 and two
1985 Communication rules. So joining all of them would make the messages worse.

**The fix.** `scripts/spec/rule_chains.py --write` generates `src/WiseOwl.Cobol.Editions/RuleChains.g.cs`. The map holds
788 chains: each 2023 rule that exactly ONE 1985 rule carries into, mapped to that rule's citation. `EditionInfo.CiteByChain`
and `CiteRuleByChain` resolve a 2023 rule through `Cite` itself, so the edition is still chosen in one place. A NEW 2023 rule
keeps its 2023 citation. 72 hand pairs became chain calls: 71 `Cite`/`CiteRule` calls in 28 files and one `CiteAt` helper
pair in `CobolErrorStrategy`. `StringUnstringBinder.Sr` is deleted: 24 of its uses are chain calls. Two are hand pairs, each
with a comment saying why the lineage cannot give them. STRING SR3 is NEW by the lineage, yet 1985 refuses a zero-length
literal-2 through SR2 and the nonnumeric-literal length. UNSTRING SR8's record is 1985 GR2, but the 1985 rule that refuses a
literal sender is SR2.

**The audit.** RULE CHAINS (`rule_chains.py --check`) sits in `gate_audits.AUDITS`, the `lineage` group, and CI's lineage
leg. It holds the generated file equal to the lineage. It refuses a chain call whose argument is not one literal 2023 rule
that resolves. It refuses a hand pair whose 1985 arm is what the chain derives. And it turns red when another edition is
linked, because the chain does not compose through 2002 yet (PB5922). `--list` prints the 15 hand pairs that differ from
their chain. Three are the deliberate STRING/UNSTRING arms; 12 are leads in the report. Its cases live in
`scripts/selftests/spec/rule_chains/`.

**Design correction.** DESIGN-spec-conformance-review.md §10.2 said every per-edition citation is generated, never kept by
hand. The section "The citation chain, as built" now states what the chain decides (one predecessor) and what it does not:
several predecessors, a requirement carried under another subject's number, and wording. `EditionInfo.Cite`'s doc sends a
derivable arm to `CiteByChain`.

**The ratchet.** `TwoArmCiteRatchetDriftTests` now counts a chain call as a two-arm call, because it still gives 2002 and
2014 the 2023 clause. Its baseline rose from 663 to 689 with no new site: `Sr`'s one call had stood for 26 sites.

**Self-review.** Architecture: the generator in `scripts/spec/` reads the lineage only through `inventory_view` and cites
only through `citation.render` / `rule_designator`, and the C# holds a map with no chain logic in it, so the C# side does not
read the chains a second time (the PB4996 rule). Full code: every rewritten site was compared by machine, its derived text
equal to its old 1985 arm. Every `Sr` arm was checked against the table: SR6 and SR11 of STRING and SR10 of UNSTRING are NEW,
as `Sr`'s null arm was. Performance: a frozen map read only when a diagnostic is built. Duplication: the hand map is gone,
and the audit keeps a derivable pair from coming back.

**Tests.** Build 0 warnings / 0 errors; RepoDrift citation tests (TwoArmCiteRatchet, CiteRuleArgument,
StandardDesignation, InlineEditionComparison) Passed 34/34; `test_chains.py` GREEN; `rule_chains.py --check` GREEN; the
behavior-neutrality oracle `=== ARCH-ORACLE: IDENTICAL — 24064 cases (baseline be8b678b3a02, new 27b8fce829c2-dirty) ===`; the gate audits are quoted in the report.

