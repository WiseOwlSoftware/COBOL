## PB1754 wave 20262274 A: the report section's unit and context (PB6669 step 1, half), the access-blind member digest, MethodLocal reopened

Group A finished the branch of wave 20262246 A (PB6553, PB6264, PB6169, PB6252, cherry-picked onto main 5b8cd5d068) and merged
train-20261202T160442Z (PB6683, PB6641), then built the first step of the ReportSectionBinder decomposition
(DESIGN-architecture-review §8.3 (12)). Behavior-neutral by the §4 oracle over all of it:
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 5b8cd5d0684e, new e2064a4d7b9b-dirty) ===` (the dirty part was documents).

**Carried work, re-checked on main.** Main had grown two enum throw arms since PB6169 measured its pins
(`IntrinsicArgumentRules.Name`, `MetadataRepositoryProvider`'s RAISING import), so `ThrowArmRatchetDriftTests` was red; the pins
follow them. `ArchitectureEdgesDriftTests` was red on the carried PB6169 work itself: the closed `MethodLocal` (compiler.model)
names its codegen subtype `CSharpLocal`, a model -> codegen edge. `MethodLocal` is open by design (a backend derives its own
kind), so it is abstract again and `LocalNames` keeps its arm (pin 2); DESIGN §8.5 wave 2 and the PB6169 note say so.

**PB6669 step 1.** `Binding/ReportSection/` (namespace `WiseOwl.Cobol.Compiler.Binding.ReportSection`, in compiler.binding):
`ReportSectionPart`, the context the driver derives from, holds `_d`, `_scope`, `Edition`, `Since2002`, `NotInCobol85` and
`ExceedsThreeSignificantDigits85`; `ReportPageGeometry` (static) holds `RelativeFirstLineFloor` and the nominal horizontal walk with
its PRESENT WHEN sets. Every moved member keeps its text but its access. Twelve tests read the section through
`TestRepo.ReportSectionSources`/`ReportSectionText`, so later steps edit no test to follow a path. `ReportSectionDecompositionDriftTests`
pins the folder's file-per-type rule, the static geometry with no `EditionContext`, the driver's base, and a ratchet of the names
the driver declares (123; red at the planted 0).

**Two findings the step made.** (1) A move into a sibling type must widen a private member's access, and the re-site's text
digest counted the access modifier, so no step of the design could re-site a read. `code_location.member_digest` now leaves out
the accessibility words (the new `access` position of `scripts/csharp_modifiers.json`), with self-test case_34 and
DESIGN-spec-conformance-review 10.6.1; no stored re-site existed, so no recorded digest changed. (2) Nine stored 1985 reads name
`MinimumLastLine`, `RelativeGroupLowerLimit` and `GroupLimits` at a pin (d615406082) whose text main has since changed, so moving
them owes nine re-reads (`code_read_landing.py`: RE-READ 9 at the first cut). The vertical-limit chain, with
`Cobol85FinalLineCounter`, stays in the driver byte-identical to main until the 1985 lane redoes those reads; PB6669 is `half`.
After the cut-back the landing check named three pure moves (`RelativeFirstLineFloor`), re-sited with `code_reads.py resite`, and
prints `code_read_landing: no stored code read names code this change moves`. Twelve inventory rows took the new sites through
`record_verdicts` (4 at 2023, 8 at 1985; GAP 0 -> 0 both); two cite-resolve baseline entries were re-keyed by hand.

**What the audits found.** `gate.py --audits-only` was red three times before green: ARCH SUBSYSTEMS (the new folder was a hole in
the R2 partition: `r2_subsystems.py` puts `Binding/ReportSection/**` in data-binding, design block re-rendered), LINE ENDINGS (the
helper scripts wrote CRLF through Python's text mode; `line_endings.py --fix`) and RENDERED VIEWS (the drift-rule index could not
read `TestRepo.ReportSectionText`, and would have lost the twelve tests' claim on the report section: `drift_rules.test_repo` now
reads a no-argument helper naming a fixed set of sources, `SET_HELPER`, with a self-test check). Then
`=== GATE AUDITS: GREEN — the gate's 38 audit(s) (full lane, base 5b8cd5d0684e) in 404.5s; the whole population did NOT run ===`.

**PB6543** re-probed: Store still names `HostFile`, `FixedFileAttributes` and `KeySegment`; PB6520 and PB6519 are open, so the
open half waits as recorded. PB2622, PB3231, PB6234, PB3252 and PB3289 were not started.
