## Entry 4103 — 2026-11-28 11:22 PST — The image codec group: nine PB1754 review findings fixed at their roots

Wave 20262184 group E took nine R2 findings of the PB1754 architecture review, all in or around the data-division image
codec, and fixed each where its rule belongs. Every note was re-probed on this branch's build first.

**PB6263, the VarParts memo.** `GroupImageCodec.VarParts` classified a nested variable-length member by calling
`VarFixedWidth` and `VarComponentCount`, each of which reclassified the nested group, so one call at nesting depth D did
2^(D+1)-1 classifications. Re-probe: a chain of nested variable-length groups over a `PIC X DYNAMIC LENGTH` leaf compiled
in 6.1 s at D=17, 25.4 s at D=21 and 93.2 s at D=23. With a memo per group identity (every input is a declaration fact)
D=23 compiles in 2.2 s. `DeepNestingTests` counts the classifications through a new `GroupImageCodec.Observer`, one more
per added level. The test counts work and reads no clock.

**PB6281, CA1822.** Five emitter members that read no instance state are now static, and their callers use the type name.
`CSharpEmitter.EmitBound` stays an instance member because PB2290 deletes its class. A `latest-all` analysis build reports
no CA1822 in the five files except that one.

**PB6300, CA1720 in Repository/.** The external repository's schema names are persisted: attribute named arguments are
read back by name, and the enum members are pinned by `PublicAPI.Shipped.txt`. Renaming them would make a published
module read as unsigned at the same schema version. The runtime `.editorconfig` turns CA1720 off for `Repository/**.cs`,
and DESIGN-external-repository §6.2 says why. The six hits dropped to none.

**PB6248, the over-punch tables.** `OverlappingMove` kept its own copy of the IBM table and wrote the ASCII one as
arithmetic, branching on `SignEncoding.Ibm` by name. It now reads both tables through `ZonedSign`. libcob's two
dispositions for bytes the tables do not cover are chosen by the shape of the table: is the sign carried in the zone
nibble, or is the character translated? No convention is named. An old-vs-new differential over 2,464,000 random
overlapped operand pairs found 0 differences, and 19,685 when one disposition was mutated. A new drift test checks that
no runtime file except ZonedSign spells a table.

**PB6317, the communication category reader.** `CommunicationBinder` had a private copy of the category-alphanumeric
reader, and its group arm admitted a strongly-typed group. COBOL-2002 says "Both the class and the category of a
strongly-typed group item are the type-name" (§2002:8.5.2). So RECEIVE INTO such a group breaks §2002:A.2.5.2 SR2, and
the shared `ItemCategory` reader already refused it. Re-probe at `--std 2002`: EXIT 0 before the fix, then EXIT 65 with
COBOL6171. The private pair is deleted and `ItemCategory.IsAlphanumeric(Place, EditionInfo)` is the reader. Witness:
`pb6317-receive-into-strong-group` (refused at 2002).

**PB6288, the CALL crossing classifier.** The crossing form was decided three times: `CallEmitter.CrossingOf`,
`ProgramEmitter.FormalCrossing` and `HostEntryEmitter.Crossing`. `CallCrossing` now lives in the binding model with one
classifier, `ActivationCrossing.Of(DataItem, CrossingStorage)` and `Of(Place)`, which every caller asks. Each arm keeps
the old order and exclusions, and the ABI pin hash did not change. A new drift test checks that no other code produces a
crossing form.

**PB6262, an area's initial storage.** Eight places wrote `StrStore(ImageInitOf(...), width)` themselves, some with a
hand-built `StorageCell`: the Tier-B backing's declaration, static reset and method-local copy, the ADDRESS-OF cell's
declaration and its two re-seeds, an unbound formal, a fresh area and an EXTERNAL seed. They now ask
`ImageInitializer.AreaImage`, `NewCell` and `ReseedCell`, so the first activation and the state after a CANCEL start from
one composition (§2023:14.6.2.3.2). A drift test enforces it.

**PB6255, the VALUE recipe.** The record-struct lane and the image lane each dispatched the categories, in different
orders. The note's wrong answer, an edited VALUE ZERO in a Tier-B backing, no longer reproduced because PB6261 had fixed
that arm. Now `ValueInitializer.ElementaryValueSeed` is the one recipe, and the image lane adds only its storage
transform. A new drift test declares 21 members, covering every category, usage and figurative, in a plain group and in
a REDEFINES-shared group, and checks that each pair DISPLAYs alike. It goes red under a one-character mutation.

**PB6279, the declaration-only layout.** `PhysicalModel.Physical` carried each field's initializer. That forced
set-once `null!` back-edges between the layout and both initializers, and a memo keyed on four contexts. Now `Physical`
carries its source item, the memo is keyed by group identity alone, and the new `FieldInitializer` owns a field's
initializer. `FieldInit` and the member-wise `ComposedInit` moved there, and the slicer keeps the GR5 area arm.
`DataEmitter` builds everything in dependency order and assigns nothing back. A drift test checks that the layout names
no initializer. 23 inventory rows whose code-location named a moved or deleted member were re-sited by `record_verdicts`
batches. Every verdict and every GAP count is unchanged.

**Neutrality.** The §4 oracle (`scripts/arch/compare_oracle.py`, 23,764 cases) ran four times. From base `fa382278c6`
to the first five fixes it found 1 differing case, the added refusal case. The runs after PB6262 and after PB6255 were
IDENTICAL. After PB6279 it reported 88 cases DIFFERENT, all in emitted C#, none in output. All 88 are identical once the
occurrence-lambda parameter `__oN` is normalized (scratch `normdiff.py`: 88 raw, 88 identical after renaming, 0 left).
The old text named a nested table's lambda after whichever occurrence context first filled the context-blind memo, so
every level read `__o0`. Each level is now named for its true depth (`__o1`, `__o2`), and a table with no VALUE seeds
the same value either way. No diagnostic code was used (COBOL8245-8247 returned).

**Self-review and gate.** The self-review covered architecture (one mechanism per job, no back-edge, the model holds no
C# text), the full code (each arm against the old one and the cited rule), performance (the two memos, no recomputation
growing with depth: a 40-level variable-length chain compiles in about 5 s) and duplication (one classifier, one
composer, one recipe, one table). Gate runs 000001 and 000002 were RED on two audits: the new tree sweeps' `Sweep` trait
belongs on their classes, and the citation baseline had to shrink by the one entry the enum's move resolved. Run
000003-20261128T185809Z: `=== BUILD-LOCAL GATE: GREEN — Conformance 29,572/29,572 ran · Unit 43,121/43,121 ran ·
RepoDrift 260/260 ran · Characterization 37/37 ran (skipped 0) ... ===`.

