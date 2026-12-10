## Entry 4579 — 2026-12-09 09:55 PST — NIST-85 crosswalk Stage 4: the Source Text Manipulation module and the tests NIST ships deleted; PB5580 finish re-probe: a carried class's ACTIVE-CLASS across assemblies, and the one shape left

### NIST-85 crosswalk Stage 4: the Source Text Manipulation module and the tests NIST ships deleted

PB4696's seventh Stage 4 step (wave 20262420, group A). The group carried PB4696 and the nine slices that wait on it (PB4683,
PB4685, PB4689, PB4686, PB4690, PB4687, PB4691, PB4692, PB4697); each of those is `blocked_by` PB4696 directly or through
another slice, so this landing advances PB4696 alone and leaves the nine as they were.

**Re-probe.** `crosswalk.py` on the base tree: 5,627 of 6,909 ISO-language units owed (mapped 2,413, ambiguous 2,402, unmapped
2,087, excluded 199), and 109 SM units open, 94 of them unmapped because no SM program sets an ANSI-REFERENCE outside SM208A and
SM206A's last tests.

**The reading.** A unit's test checks text a COPY or REPLACE statement placed. Its region is the CCVS paragraphs of its test
number in the program that moves its name (a chain file holds two programs), with the paragraphs they PERFORM. A COPY or REPLACE
in the region is its statement. So is a data or environment division COPY whose resulting text (the library text after
REPLACING, with the entry the COPY completes) holds a name the region uses. A SPECIAL-NAMES COPY of DECIMAL-POINT IS COMMA counts
when the region uses an item described with the comma. Copied procedure text that no test's region holds counts when it stores
into a name the region uses. For a test of a file that its chain's earlier program wrote, the statements of the writer's tests
that WRITE the file count. The rows are each statement's format and the general rules its phrases invoke (§1985:XII.2.4 for
COPY, §1985:XII.3.4 for REPLACE, §1985:XII.2.3 SR1 for OF/IN library-name), plus the rows the unit's own reference names. CCVS's
COPY WITHIN NOTE tests hold COPY only on comment lines and map to §1985:IV.7.2.4.

**A new exclusion reason.** Six SM units check nothing: three are TEST DELETED in their goldens (SM206A PST-TEST-008 and 11,
SM208A REP-TEST-7), and control never reaches the other three (SM206A PST-TEST-11-1 to 11-3). Neither existing reason fits, so
`crosswalk.EXCLUSIONS` gains `nist-deleted`, with design §6.3's list and a self-test case (23) holding the audit to the three
reasons. The sibling sweep over every golden found ten more whole units shipped deleted, and they take the same reason (IX216A,
NC105A, NC247A, RL117A, RL118A, RL205A). Four of them, in NC105A and NC247A, had been mapped to rows mechanically from the
reference of a test that never runs. NC174A's SWH-TEST-7 stays open, since an X-card selection of optional-code lines decides
whether it runs. Deleted sub-tests of units that otherwise run (SQ106A, IC227A) are not whole units.

**Refuter.** A second extraction shares no code with the adjudicator. It refutes a proposal whose rows differ and also one that
omits a statement its own reading ties to the unit. It checked 109 proposals and refuted none; on the sweep it checked 10 and
refuted none. In every control (rows swapped, one row dropped, one statement dropped or swapped for another program's, the unit
called deleted) it refuted 103 of 103.

**Result.** Mapped 2,413 to 2,512, ambiguous 2,402 to 2,383, unmapped 2,087 to 1,991, excluded 199 to 215. The NIST term fell
from 5,627 of 6,909 to 5,512 of 6,893. `--build` kept 1,591 adjudicated entries verbatim with 0 conflicts, and `--check` is
GREEN. The crosswalk self-test passes 25 cases and 109 expectations. Design §6.3 carries the step's paragraph, and kb/Work
PB4696 has the addendum `2026-12-09-source-text-manipulation-tranche.md`.

**Self-review.** Architecture: the one code change is a reason in the table the audit already reads, so no new mechanism
arrives; the adjudications are data under the existing `adjudicated:` contract. Full code: each basis names the statement, its
line and the clause of the reading that ties it. Duplication: the reason's meaning is written once in `EXCLUSIONS` and once in
the design's list, and the self-test holds the two together. No inventory row closes, because this is a suite-structure slice.

### PB5580 finish re-probe: a carried class's ACTIVE-CLASS across assemblies, and the one shape left

Wave 20262422 group A was dispatched to finish PB5580, the `half` note for multiple class inheritance at 2002, on main
de8746dff8, which already carries the w20262419a landing (the emitted base may be any class of the lineage).

**Re-probe.** Built 0/0. `ExternalRepositoryClassImportTests.TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable`
passes: a class that inherits two imported classes on two lineages is still refused COBOL8989. That is the one shape the
decision `kb/Work/PB5580/2026-12-05-decision-copy-of-no-source-class.md` keeps refused, and it alone keeps row
2002-GR-11.2.3-2 PARTIAL. Parametric polymorphism reaches no 2002 row, because 2002 has no method overloading.

**The lead closed.** The previous report left one lead: no cross-assembly witness reached an imported carried class whose
method returns ACTIVE-CLASS. The new Fact `AnImportedCarriedClassesMethodReturningActiveClass_IsTypedByTheInvokingReference`
is that witness (§2023:13.18.60.4 GR22e). It passed on its first run, so the import arm had no defect there.

**Not built, and why.** Copying an imported class needs its method bodies to run on another type's object with that
object's own data. The design that does this is relocatable bodies: each class keeps a data part, emits static bodies over
its class interface, and its virtual methods forward to them. That redesigns OO emission and the repository schema, so it
is not a finish of this note. The report recommends that a design note take row 2002-GR-11.2.3-2. Addendum:
`kb/Work/PB5580/2026-12-09-addendum-finish-reprobe-w20262422a.md`.

**Tests.** `ExternalRepositoryClassImportTests`: `Passed! - Failed: 0, Passed: 17`.

