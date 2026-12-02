# PB6541: a finisher's targeted filter also skips BinderMemberReaders and RepoDrift's inventory code-location test (train 20261202T170841Z lead)

PB6705 was allocated for this lead; it is not filed, because this note (the member-signature half) and PB6635 (the
reflection-sweep half) already name the mechanism. This is the third and widest instance.

**New evidence.** Reports `w20262268a-PB6388-report.md` and `w20262273a-PB6388-report.md` (E:/COBOL-coord/scratch/reports/):
three reds on PB6388's one branch, each passing the finisher's targeted run and failing the train's whole-population
preflight:
- `BinderMemberReadersDriftTests` and `NameTableOwnershipDriftTests` (`Sweep=tree` pictures that follow member signatures
  and readers) when the diff touched `src/WiseOwl.Cobol.Compiler/Binding/` (two trains, report 2268a).
- `RepoDrift` `SpecTraceabilityInventoryDriftTests.EveryCodeLocation_ResolvesInTheTree` (train 20261202T130428Z): the refactor
  deleted `FlagConformancePass.cs#ResolveItem`, and inventory row GR-7.3.14.4-4 still named it as a witness (report 2273a).

**Mechanism.** The targeted filter (P12 of MANDATORY-PRACTICES; chosen by the author in `.claude/agents/cobol-implementer.md`,
`.claude/skills/workstream/templates/dispatch-spec-implementer.md` and `finisher-brief.md`) is derived from the touched code
and its direct tests. The drift tests whose pictures follow member signatures, and the inventory code-location resolution
(which reads every row's `file#member` witness), have no link from the touched file, so a member deletion or rename passes
the targeted run and fails the whole-population preflight.

**Two remedies the reports propose.**
1. A P12 rule: when a diff deletes or renames a member under `src/`, add `SpecTraceabilityInventoryDriftTests` and, under
   `Binding/`, `BinderMemberReadersDriftTests` and `NameTableOwnershipDriftTests` to the filter.
2. Make the audits-only lane (the gate's cheap lane, which every finisher gate already runs) resolve the inventory code
   locations, a cheap check.

**Preferred: remedy 2 for the inventory half, and a derived list (PB6635's direction) for the sweeps.** A prose P12 rule
relies on each author remembering it, and this class has recurred in five notes (PB6458, PB6541, PB6635, and these three
reds). A gate stage that runs the check without being asked makes the next case automatic; where a sweep is too heavy
for the audits lane, the filter should come from a mapping in `scripts/build_targets.json` with a self-test arm, not from
prose.
