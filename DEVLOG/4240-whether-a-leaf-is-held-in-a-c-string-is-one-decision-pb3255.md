## Entry 4240 — 2026-12-01 09:41 PST — Whether a leaf is held in a C# string is one decision (PB3255)

**The mechanism.** The fact "this elementary item is held in a C# `string`" had one producer, `PicInfo.ClrType`, and its
category list (alphanumeric, numeric-edited, national, boolean) was hand-copied, with the `StoreAsImage` arm where
needed, at `DataItem.IsCharacterImage`, `DataItem.ElementImageCapable`, `ActivationCrossing.StringCarried` (the INVOKE and
CALL crossing form; `CallEmitter.CallPlaceIsString` reads it), `GroupValueSlicer.MemberFromSlice` and, found by the
sweep, `HostSurface.TypeOf`. The storage-level OO harmonize asked a seventh question of its own (`IsGroup || Storage is
CharImage`). Changing a carrier (the packed boolean `PicCategory.Boolean` keeps open) would have changed `ClrType` and
left every copy answering "string".

**The re-probe.** The tree had moved since the R2 pin: `OoClassTable.StringCarried` is now `ActivationCrossing.StringCarried`
(kb/Work PB2403) and `CallPlaceIsString` already reads it, so the copy count was five, plus HostSurface. The f2 half
("`StorageFormPass` keeps a second, test-only derivation that disagrees with the product one on a Tier-B window leaf") was
probed with crafted REDEFINES classes over POINTER, INDEX, national, boolean, COMP-2 and mixed members: no window leaf
diverged. A crafted `BINARY-DOUBLE UNSIGNED` / `PIC 9(20) COMP-5` pair did: `#4 ElementType: U#1 derived=Int128 legacy=ulong`,
`V#2 derived=Int128 legacy=UInt128`. `StorageFormPass.StorageElementType` never learned the unsigned-binary carriers (kb/Work
R10), and the NIST sweep that ran it contains neither.

**The fix.** `PicInfo.IsStringCarrier` is the category half and `ClrType` answers "string" by it; `DataItem.IsStringCarrier`
(`IsElementary && (StoreAsImage || Pic.IsStringCarrier)`) is the item half and `ElementType` answers "string" by it. Every
copy now reads one of the two and keeps only its own extra arm (a group, a REDEFINES view, a character-form numeric). The
harmonize reads `ActivationCrossing.StringCarried`, the predicate the emitter's signatures read. A formal is never a table, so on
every reachable state this is the same answer. The test-only derivation is deleted: `StorageElementType`, `ElementTypeOf`,
`IsCharacterImageOf`, `Verify`, `Desc` and `StorageForm.IsCharacterImage`. `StorageElementType`'s one product reader, the
listing's index-name type, reads a private `long` constant in `SymbolTableFinish`. A shared `IndexDeclaration.CellType`
was tried first; `BackendContractDriftTests` refused it as unclassified C# text on the backend input, and adding a leak row
would have been new debt. The stale pipeline docs (`PassPhase.StorageComputed`, the `GroupTail` comment, the harmonize's "twin of" a deleted
method) describe the pass as it runs. DESIGN-data-model's status block records that the carrier is not a projection of
`Storage`; DESIGN-listing and DESIGN-message-control drop the deleted name.

**The tests.** `StorageFormEquivalenceTests` (crafted cases plus the sixteen NIST partitions) now checks that every elementary
item has a form and that the form holds characters exactly when the item is string-carried. That ties
`StorageFormPass.BaseElementary`'s category switch to `PicInfo.IsStringCarrier`. The new `StringCarrierDriftTests` pins
`IsStringCarrier == (ClrType == "string")` over every PicCategory x Usage pair, and pins every consumer predicate against a
bound item of each carrier kind. Adding a `Boolean => "ulong"` arm to `ClrType` alone made 26 rows red.

**Behavior-neutral**, by the §4 oracle (see the report). No inventory row; codes COBOL8662-8664 returned unused.

**The train's red, fixed (wave 20262251 A).** Train 20261201T143152Z's gate went RED on one Unit case,
`AnalyzedProfileMembersDriftTests.EveryPicInfoMember_IsInTheProfileList_OrDeclaredNotEssential`: "PicInfo member(s)
IsStringCarrier are in neither StrongTypeModel.ProfileMember nor this test's NotEssential list". The new public property was
never classified on the one profile-member list (kb/Work PB6369). It is now a `ProfileMember` with `(ProfileCompare.Not,
ProfileKeySlot.None)`. It is a function of `Category`, so comparing it would be a second, hand-kept compare. A key slot would
change every type-identity key a compiled program already carries (§2023:14.8.2.2 compares keys across compilations). Before
the fix, the predecessor's targeted filter had not matched the Architecture sweep. The re-run filter names it:
`Passed! - Failed: 0, Passed: 1450` (AnalyzedProfile|StrongType|TypeIdentity|StringCarrier|StorageForm|Listing|BackendContract|HostSurface|SameEssential),
and `Passed: 121` (DescriptionCopyCompleteness|Architecture|PicInfo|DataItem). The branch also carries the PB6325 train
(worktree-wf_769de4ce-022-3, merged unchanged).

