# PB6385 landed: a 2023 rule's citation at COBOL-85 is read from the rule lineage (wave 20262265 group B)

This file stands beside the note (CLAUDE.md rule 8).

**What landed.** `scripts/spec/rule_chains.py --write` generates `src/WiseOwl.Cobol.Editions/RuleChains.g.cs` from the
1985 change records: every 2023 rule with a numbered designator that exactly one 1985 rule's record names in `to` maps to
that 1985 rule's citation (788 of them). `EditionInfo.CiteByChain` / `CiteRuleByChain` resolve a 2023 rule through it at
COBOL-85; a 2023 rule no record names is NEW and keeps its 2023 citation. `StringUnstringBinder.Sr`, the hand map of 13
STRING / UNSTRING numberings, is deleted: 24 of its 26 uses are chain calls. 72 other hand two-arm pairs whose 1985 arm is
exactly what the chain derives became chain calls (71 `Cite` / `CiteRule`, one `CiteAt` helper in `CobolErrorStrategy`).
The RULE CHAINS gate audit (`rule_chains.py --check`, in `gate_audits.AUDITS` and CI's lineage leg) holds the generated
file equal to the lineage, refuses a chain call it cannot resolve, and refuses a hand pair the chain derives, so no hand
arm of that class can be written again.

**Decision: the target's "every hand arm deleted" is corrected, not deferred** (DESIGN-spec-conformance-review.md §10.2,
"The citation chain, as built"). Measured on the tree at be8b678b3a: 892 `Cite*` calls, of which 353 have a literal 1985
arm and a literal 2023 arm. The chain decides only where ONE 1985 rule carries into the 2023 rule. Where several do (641
2023 rules), the right 1985 rule is the diagnostic's own fact. The lineage joined them, but the site knows which one it
violates: the CONTROL clause's GR4 against GR1 and GR3, a PICTURE SR against GR5 and GR6. So those sites cite by hand,
and a derived "all of them" citation would mislead. The same holds where a 1985 rule refuses what a NEW 2023 rule refuses
under another subject's number. Here the 1985 rule is STRING SR2 and the 1985 nonnumeric-literal length for 2023's
zero-length rule SR3, and UNSTRING SR2 for 2023's SR8. The other `Cite` calls choose wording ("must not be" / "shall not
be") or compose citations, and the chain has nothing to say about either. So `Cite`'s hand arms remain for those three
classes, each a judgment, and the audit forbids the fourth class, a copy.

**Left for readers (`rule_chains.py --list`, 15 at landing).** Hand pairs whose 1985 arm differs from their chain: the three
STRING/UNSTRING sites above (deliberate: STRING SR3 once, UNSTRING SR8 twice), and 12 the report names as leads. Each one is either a code citation or a lineage
record to settle.

**PB5922** (the 2002 and 2014 directions) stays open. The lineage links no 2002 rule yet (kb/Work PB5256). The day it does,
`rule_chains.py --check` turns red naming the linked edition, and the generator is extended to compose through it. Until then a chain call
gives 2002 and 2014 the 2023 clause, as a two-arm hand call does. `TwoArmCiteRatchetDriftTests` counts both. Its baseline
went from 663 to 689 with no new site: `Sr`'s one call had stood for 26.
