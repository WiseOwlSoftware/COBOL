# PB3252: slice 1 landed: SignKind is typed and the separate-sign rule is written once (wave 20262278 group A)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. Status: `half`.

**Done in this slice (behavior-neutral):**
- `PicInfo.SignKind`, `PicInfo.SignKindFor` and the persisted model's `PicRecord.SignKind` carry the runtime's
  `NumericSign` enum, never its member name as text. Every screen reads the enum: `MoveOverlap`'s sign comparison,
  `ActivationDescriptions.SignPhrase` and its type-identity key text (an enum prints its member's name, so the key
  is unchanged), `StrongTypeModel`'s profile slot.
- The separate-sign width rule (§2023:13.18.52.4 GR6a) is stated once: `PicInfo.HasSeparateSign` and
  `PicInfo.ZonedWidth`. `DataItem.ElementaryImageWidth`'s zoned arm, `DataItem.DisplayTextWidthOf`, `MoveEmitter`'s 1985
  figurative width and the CODE-SET SR3 screen (`CheckCodeSetRecordItemsPass`, where `DataBinder.CheckCodeSetRecordItem`
  moved) read them instead of two string patterns and a `Contains("Separate")` substring test
  (data-binding-7--duplication--f1#2 is closed by this).
- The repository attribute keeps the member's NAME (`CobolDescriptionFieldsAttribute.SignKind` stays a string, so the
  persisted schema does not change); `RepositoryAttributeRenderer` writes `NumericSign`'s name and
  `RepositoryReader.Fields.NamedKind` reads it back, refusing an entry that states none (as before) or a name no
  member carries (before, any text was accepted and then matched no screen).
- `IntrinsicBinder.FoldFrom` asks `PicInfo.IsBinaryFloat` (new; the IEEE binary float usages) instead of comparing
  `PicInfo.ClrType` with `"float"`/`"double"`, and `ClrType`'s float arm reads the same fact.
- `BackendContract`'s L9 row lost `Model.PicInfo.SignKind`, `Model.PicInfo.SignKindFor()` and `Model.PicRecord.SignKind`;
  DESIGN-backend-abstraction §1.3 L9 says what was removed.

**Left for the next slice (why):**
- `PicInfo.ProfileInitializer` → the Roslyn backend. Tried in this slice and reverted: the stored 1985 code read
  `1985-GR-VI.5.12.4-4` names `PicInfo.cs#ProfileInitializer`, and a move whose text changes (a static function needs
  `pic.` before every member) is no pure move, so `code_read_landing.py` refuses it until the read is redone. The move
  goes with a re-read of that row (`code_reads.py plan --edition 1985`), or by the 1985 lane first. The moved function
  should format under the invariant culture: `{Scale}` of a `PIC 99P` item prints U+2212 under sv-SE (PB3257's sibling).
- `PicInfo.ClrType` and `PicInfo.DefaultInitializer`: both are KEYED slots of `StrongTypeModel`'s type-identity key
  (`ProfileKeySlot.Value`), so removing them changes every emitted key text (an explained oracle difference), and
  `ClrType` carries `DataItem.ElementType`, `DataItem.FieldType`, `DataItem.ListedFieldType` (the listing's NativeType)
  and `HostType.CsType` with it, with binder readers in `SubscriptBinder`, `ClassifyRedefinesClassesPass` and
  `StorageFormPass`. One slice of its own.
- `OoConformance`'s covariant-return adapter test compares `ClrType` strings of two object references; it waits for the
  `ObjectRefDescriptor` slice (DESIGN-architecture-review §8.6's in-flight set), as the note says.
- `OmittedFormalGuard.Presence`/`PresenceMember` and `OmittedProbe`'s names: untouched.

**Sites (this slice's diff):**
- `src/WiseOwl.Cobol.Compiler/Binding/Model/PicInfo.cs` (`PicInfo.SignKind`, `HasSeparateSign`, `ZonedWidth`, `IsBinaryFloat`, `ClrType`, `SignKindFor`)
- `src/WiseOwl.Cobol.Compiler/Binding/Model/DataItem.cs` (`DataItem.ElementaryImageWidth`, `DisplayTextWidthOf`)
- `src/WiseOwl.Cobol.Compiler/Binding/Model/RepositoryRecord.cs` (`PicRecord`)
- `src/WiseOwl.Cobol.Compiler/Binding/Model/StrongTypeModel.cs` (`StrongTypeModel.ProfileMember`, `ProfileMemberOf`)
- `src/WiseOwl.Cobol.Compiler/Binding/Passes/CheckCodeSetRecordItemsPass.cs` (the SR3 signed-item screen)
- `src/WiseOwl.Cobol.Compiler/Binding/PictureAnalyzer.cs` (the `signKind` local)
- `src/WiseOwl.Cobol.Compiler/Binding/Repository/RepositoryReader.cs` (`RepositoryReader.Pic`, `Fields.NamedKind`)
- `src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/IntrinsicBinder.cs` (`IntrinsicBinder.FoldFrom`)
- `src/WiseOwl.Cobol.Compiler/CodeGen/RepositoryAttributeRenderer.cs` (the description's `SignKind` argument)
- `src/WiseOwl.Cobol.Compiler/CodeGen/Verbs/MoveEmitter.cs` (the 1985 figurative width)
- `src/WiseOwl.Cobol.Compiler/Oo/ActivationDescriptions.cs` (`ActivationDescriptions.SignPhrase`)
- `docs/rearchitecture/DESIGN-backend-abstraction.md` (§1.3 L9)
- `tests/WiseOwl.Cobol.Tests.RepoDrift/Architecture/BackendContract.cs` (the L9 PB3252 row)
- `tests/WiseOwl.Cobol.Tests.Unit/ImageWidthIsStorageWidthTests.cs`, `RedefinesClassificationTests.cs`, `RepositoryReaderTests.cs`
