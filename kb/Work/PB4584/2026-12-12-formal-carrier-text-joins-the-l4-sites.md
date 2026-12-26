# PB4584 — the formal carrier and argument area text join this note's sites (kb/Work PB6339, wave 20262476 group B)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

A formal parameter's carrier and argument area reach the backend as member text the binder formats, beside the storage tier's
channels this note names: `LinkageFormal.CarrierField` (`__lnk{Uid}`, from `FormalCarrier.AreaPointerName`), `LinkageFormal.ArgumentAreaField`
(`__lna{Uid}`) and, for the method arm, `OoFormal.AreaPointerClrName`. `PtrBindBasedAndAddressablesPass` copies the carrier text into
`RedefinesClass.BasedPointerField`, and `ProgramEmitter`, `EmitterState` and `CallEmitter` declare the members from it. The two
binder sites that recovered WHICH formal owns an area class's pointer by comparing that text (`FormalCarrier.IsAreaFormal`,
`LinkageBinder.GlobalBridgeMembersOf`) now read the reference `RedefinesClass.AreaFormal` (kb/Work PB6339's landing), so when this
wave replaces `BasedPointerField` with the symbol, nothing compares the text; the carrier and area members are this wave's to make
symbols the backend spells. DESIGN-backend-abstraction §1.3's L4 row names them.

**Sites:**
- `src/WiseOwl.Cobol.Compiler/Binding/Model/LinkageFormal.cs` (`LinkageFormal.<own>`, `LinkageFormal.ArgumentAreaField`), `src/WiseOwl.Cobol.Compiler/Binding/LinkageBinder.cs` (`LinkageBinder.CallBindLinkage`)
- `src/WiseOwl.Cobol.Compiler/Binding/Model/FormalCarrier.cs` (`FormalCarrier.AreaPointerName`)
- `src/WiseOwl.Cobol.Compiler/Binding/Model/OoFormal.cs` (`OoFormal.AreaPointerClrName`)
- `src/WiseOwl.Cobol.Compiler/Binding/Passes/PtrBindBasedAndAddressablesPass.cs` (`Run`)
