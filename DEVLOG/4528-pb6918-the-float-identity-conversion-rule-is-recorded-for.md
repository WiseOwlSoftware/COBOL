## Entry 4528 — 2026-12-08 11:27 PST — PB6918: the float identity conversion rule is recorded for the IL printer

Re-probe: no IL printer of the emit tree exists on e1fe1c662d (no `Conversion`, `EmitExpr` or `IEmitExprVisitor` use under `src/WiseOwl.Cobol.Backend.Cil*`), so the defect has no code to fix yet. The rule (an `Identity` conversion over `float` or `double` emits `conv.r4` or `conv.r8`) is now in `docs/rearchitecture/DESIGN-emit-tree.md` section 6, and PB6918 is blocked by PB6838 with its `**Sites:**` paragraph. No code, golden or diagnostic changed.

