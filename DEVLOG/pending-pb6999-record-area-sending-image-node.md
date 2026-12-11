## PB6999: the record-area channel's sending image as an emit-tree node

kb/Work PB6999's second half (wave 20262463 group A). The first half (train 20261211T051346Z) made the two record-area STORE primitives return statement nodes; the
sending half, `RecordAreaImage.Of` (the image a WRITE, REWRITE, RELEASE or SEND sends, APPLY COMMIT saves, a communication statement passes and a debug item shows), was
still text built on `StorageImage.Of`, which held PB6977's `TransactionEmitter.EmitMembers`.

**Mechanism.** `Of` is a read, so its twin returns an expression: `RecordAreaImage.TryNode(tree, record, transfer, use, out image)` builds `Of`'s arms as nodes of the
file input-output family wherever `PlaceTree` builds the place, and answers false otherwise. Two `PlaceTree` members carry it: `StorageImage` (new, the twin of
`StorageImage.Of`: a group's sending image or a variable-length operand's current image under a one-way transfer; an elementary item's characters, packed for usage
bit, paired for usage national) and `CurrentImage(group, transfer)`, now asking the record's capability as well as the one-way transfer's through
`PlaceRenderer.VarGroupStruct(group, transfer)` (renamed from `VarGroupTransferStruct`; the one struct decision the text's `ComposeVarGroup` makes). `Of` takes the unit's
`TreeEmission` and returns the node as a hole (`EmitHole.Text`) where it builds, its old body (`RecordAreaImage.Text`) otherwise; `SendImage` and
`SequentialIoEmitter.FloorLengthArg` take the tree as well, so every caller moved (ReleasedRecord, Transaction, Communication, Messaging, DebugTrigger, Keyed and Sort
through FloorLengthArg). `CurrentRecord` passes no tree: the operand-text visitor that reads it has none. No member joined the raw-text ratchet (no hatch door was added).

**Re-probe.** `rawrite.cob` (group, alphanumeric, national, usage-bit and COMP records written and read back) printed `RG=[ABC123] RA=[XYZ   ] RB=[01000001] RC=0065`
on the new build, and its WRITE lines print `RG.AsImage()`, `RA`, `NationalImage.Bytes(RN)`, `CobolBits.Pack(RB, 8)` (nodes) and `CobolNum.FormatImage(RC, _P_6)` (text).

**Found on the way.** The first oracle capture failed the emit-tree check on `pb348_release_from_figurative_image_2002`/`_2014`: `PlaceTree.Read` of an SD's
`01 SRT-NUM PIC 9(3).` is typed `long` where the class declares the field `string`. `PlaceTree.StorageImage` refuses that arm unless the read is a string (as
`NumericMove` does); the typing disagreement is a lead in the report.

**Proof.** `compare_oracle.py --conversion --families FileInputOutput,Unconverted --no-build` against base f1d33078e32e: `=== ARCH-ORACLE: CONVERSION — 2151 of 24571 cases
moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical`. Test `RecordAreaStoreTests.TheImageAWriteSends_IsAFileInputOutputNode_WhereThePlaceBuilds`
pins the shape; `RecordAreaUseDriftTests`' two patterns follow the new `Of` signature.

**Register.** PB6999 `landed` (`closes_rows: []`, a behaviour-neutral conversion). PB6977, PB6978 and PB6979 drop it from `blocked_by`; PB6978 and PB6979 each carry an
addendum saying their remaining need is a general `PlaceTree` write twin, not a record-area primitive. DESIGN-emit-tree.md section 4 states the sending half.

**Self-review and pins.** Preflight found two reds, both fixed: `PlaceTree.StorageImage`'s default arm is a partial function over the PICTURE (`StorageImage.Of`'s), so
`ThrowArmRatchetDriftTests` pins PlaceTree at 12 (was 11) with the reason; a refusal message spelled two runtime type names (`RuntimeApiGuardTests`). The elementary arms of
`PlaceTree.StorageImage` restate `StorageImage.ElementaryCharacterImage`'s as its tree twin (the PB6873 twin pattern); the oracle's identical IL holds them equal.
