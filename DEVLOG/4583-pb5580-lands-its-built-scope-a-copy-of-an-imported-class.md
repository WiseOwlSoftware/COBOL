## Entry 4583 — 2026-12-09 12:12 PST — PB5580 lands its built scope; a copy of an imported class moves to design note PB6969

Wave 20262425 group A was the third FINISH-FIRST dispatch of PB5580 (`status: half`) on 2026-12-09. It re-probed the note on
main 2fe0d5dea5, built 0/0. `ExternalRepositoryClassImportTests` passed 17 of 17, among them
`TwoImportedClassesOnTwoLineages_AreRefusedAsAnInheritedCopyUnavailable`. So two imported classes on two lineages are still
refused COBOL8989. That is the one open shape, and the 2026-12-05 decision already records it as debt on row 2002-GR-11.2.3-2
(PARTIAL).

The shape cannot be built in a finish slice. A copy of an imported class must run that class's bodies on another type's
object, against that object's own data (§2002:9.3.9). The only routes are relocatable class bodies, or a repository that
carries the bound unit. Either one changes the emission of every OO program and the repository schema. That is a redesign,
and it needs its own design note. While the note stayed `half`, the loop planned it as a FINISH every wave, and three
implementers spent a dispatch each without changing a line of the compiler.

The fix is to the register: PB5580 now carries `status: blocked`, the hold `waiting_on` reads. The decision addendum
`kb/Work/PB5580/2026-12-09-decision-held-for-the-copy-redesign.md` records why, and when the hold lifts: once a design note
owns row 2002-GR-11.2.3-2, PB5580 lands with its `closes_rows` as they stand. No code, golden or inventory row changed.
`work.py check`: `✓ 5960 work items, all well-formed`.

The branch review (finding R1-1) found that hold waiting on a design note nothing would file: the request sat in a report
section no lane reads, and a `blocked` note leaves `work.py next`. So the finisher filed the note itself. PB6969 (kind
`analysis`, allocated by `alloc.py`) owns row 2002-GR-11.2.3-2 and the redesign, and PB5580 goes to `landed` with its
`closes_rows` as they stand (addendum `kb/Work/PB5580/2026-12-09-addendum-row-moved-to-pb6969.md`). The debt is back in
`work.py next`, as a design task this time instead of a FINISH of PB5580.

