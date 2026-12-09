## PB6834: the CIL lowering reads this note's types, and its edges row names this note

kb/Work PB6834 added the CIL back ends; their shared lowering (`WiseOwl.Cobol.Backend.Cil.Lowering.CilLowering`, layer `backend.cil`) reads `CallExternalBacking`, `RangeCollationCarrier`, `CellLifetime` and `ReportScope`, the types this note moves out of `WiseOwl.Cobol.Compiler.Binding`, exactly as the C# back end's rows do. The tolerated row of `docs/rearchitecture/architecture-edges.json` that holds those pairs names this note among its removers; this note's scope is unchanged.

**Removes (DESIGN-architecture-review §8.1, `tolerated`, the row PB6834 added):** `WiseOwl.Cobol.Backend.Cil.Lowering → WiseOwl.Cobol.Compiler.Binding` (`CallExternalBacking`, `RangeCollationCarrier`, `CellLifetime` and `ReportScope`).
