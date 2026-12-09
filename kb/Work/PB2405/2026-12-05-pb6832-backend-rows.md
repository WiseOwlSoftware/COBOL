## PB6832: the C# back end left the compiler, and this note's edges rows were re-keyed

kb/Work PB6832 moved `src/WiseOwl.Cobol.Compiler/CodeGen` into its own assembly, `src/WiseOwl.Cobol.Backend.CSharp` (namespace `WiseOwl.Cobol.Compiler.CodeGen.*` became `WiseOwl.Cobol.Backend.CSharp.*`, layer `compiler.codegen` became `backend.csharp`), and moved `BackendOptions` into the compiler's contract (`WiseOwl.Cobol.Compiler.Backend`). The tolerated rows of `docs/rearchitecture/architecture-edges.json` this note removes pairs from are re-keyed by that move; the pairs and this note's scope are unchanged.

**Removes (DESIGN-architecture-review §8.1, `tolerated`, the rows as re-keyed by PB6832):** `WiseOwl.Cobol.Backend.CSharp.Verbs → WiseOwl.Cobol.Compiler.Binding`, `WiseOwl.Cobol.Backend.CSharp.Roslyn → WiseOwl.Cobol.Compiler.Binding`, `WiseOwl.Cobol.Backend.CSharp.DataDivision → WiseOwl.Cobol.Compiler.Binding`, `WiseOwl.Cobol.Backend.CSharp.Emit → WiseOwl.Cobol.Compiler.Binding`.
