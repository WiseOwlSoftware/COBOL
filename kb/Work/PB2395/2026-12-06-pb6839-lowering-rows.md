## PB6839: the C# emitters left the C# back end, and this note's edges rows were re-keyed

kb/Work PB6839 moved the emitters of `src/WiseOwl.Cobol.Backend.CSharp` (`ProgramEmitter`, `Emit/`, `Verbs/`, `DataDivision/`, `Roslyn/` and the root emitters) into their own assembly, `src/WiseOwl.Cobol.Lowering` (namespace `WiseOwl.Cobol.Backend.CSharp.*` became `WiseOwl.Cobol.Lowering.*`, new layer `lowering`); `RoslynBackend` and the printer stay in `WiseOwl.Cobol.Backend.CSharp`. The tolerated rows of `docs/rearchitecture/architecture-edges.json` this note removes pairs from are re-keyed by that move; the pairs and this note's scope are unchanged.

**Removes (DESIGN-architecture-review §8.1, `tolerated`, the rows as re-keyed by PB6839):** `WiseOwl.Cobol.Lowering.Roslyn → WiseOwl.Cobol.Compiler.Binding`, `WiseOwl.Cobol.Lowering.DataDivision → WiseOwl.Cobol.Compiler.Binding`, `WiseOwl.Cobol.Lowering.Emit → WiseOwl.Cobol.Compiler.Binding`.
