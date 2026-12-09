## Entry 4462 — 2026-12-06 18:09 PST — The carrier is a typed fact: Carrier replaces PicInfo.ClrType and DataItem.ElementType/FieldType (PB6849, W1-8 of PB6838)

The type an elementary item's value is held in was a C# type NAME computed in the binder (`PicInfo.ClrType`, `DataItem.ElementType`,
`DataItem.FieldType`) and read as text by the emitters, the type-identity key and the host surface. The Cecil back end cannot print a
name that the Roslyn printer spelled, so the binder now states the fact.

**Mechanism.** `Carrier` (`Binding/Model/Carrier.cs`) is a `CarrierKind` (Int64, Int128, UInt64, UInt128, Double, Single, Decimal, String,
ObjectReference, Pointer, ProgramPointer, FunctionPointer, MessageTag, Unstored) plus, for an object reference, a `ClassRef` holding the
class's emitted name. `Decimal` (the unreached FLOAT-DECIMAL fallback) and `Unstored` (a group, or a description with no picture, today's
`"object"`) are the two kinds the plan's list did not name; today's spellings need them. `PicInfo.Carrier` is the old `ClrType` switch over
kinds; `DataItem.Carrier` is the old `ElementType` decision (a string-carried leaf is `String`). `Carrier.KeyText` is one frozen switch with
today's exact spellings, read by `StrongTypeModel` (the profile member keeps the key label `ClrType`, so every key already carried is
unchanged), `HostSurface.TypeOf` and `OoConformance` (a `Carrier` equality). The lowering spells a carrier in `Lowering/Emit/CSharpTypes.cs`
(`EmitType`, `EmitElementType`, `EmitFieldType`); the 18 emitter files that read `ClrType`/`ElementType`/`FieldType` changed callers only. `ListedFieldType`
composes its text from the same table. No `ClrType`, `ElementType` or `FieldType` remains.

**Witnesses.** `CarrierKeyTextDriftTests`: a census of 8,017 PicInfo profiles (every category x usage x digit tier x scale x sign, plus eight
object-reference descriptors) whose golden `TestData/carrier/carrier-census.txt` was captured from `PicInfo.ClrType` in the first commit of the
branch, before the change; KeyText equals it, the census reaches every `CarrierKind`, and the C# spelling equals KeyText. PB2116 oracle against the
base `5d214144aba8`: `=== ARCH-ORACLE: IDENTICAL - 24291 cases`.

**Not done here.** Two tables (KeyText, the C# spelling) hold one set of spellings on purpose: the key is a cross-run-unit wire contract, the spelling a
printer's; the census test holds them equal. Prose in the surveys, scout notes and DATA_MODEL_DESIGN history still names `ClrType`; they describe the
tree of their day. Runtime comments naming `PicInfo.ClrType` were left to avoid touching the Runtime beside W1-9.

