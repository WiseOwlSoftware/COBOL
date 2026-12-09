## Entry 4542 — 2026-12-08 16:24 PST — PB6931: delete three caller-less VarGroup string builders from RuntimeApi; The emit-tree checker refuses a statement C# refuses (PB6914, B11)

### PB6931: delete three caller-less VarGroup string builders from RuntimeApi

Re-probe: `git grep` found `VarGroupRunOf`, `VarGroupWindowOf` and `VarGroupFixed` only at their definitions in `RuntimeApi.cs`; `Access.HostLandingRequireCapacity` was already deleted by PB6928. Deleted the three members (14 lines). The other `VarGroup*` builders have callers. Build 0 warnings, 0 errors.

### The emit-tree checker refuses a statement C# refuses (PB6914, B11)

`EmitBodyChecker` checked an `ExprStmt`'s expression and a `for`'s step as values, so `b.Do(b.Load(..))` and a getter call as a statement passed it and Roslyn refused them
with CS0201. Re-probe on this tree: planted `Do(Load)`, `for (..; ..; i + 1)` and a `Do` of a getter call each passed the checker and failed Roslyn.

Fix: rule B11, `StatementExpression`, at the one place both sites share. It admits `Store`, `Call` of an ordinary method or a setter, `New`, `ObjectInit` and
`UnconvertedExpr` (opaque text); the tree has no increment, decrement or await node. The step is now checked like a statement expression, so a void call as a step no longer
reports "a void expression is used as a value". Sweep: a grep of `src` for `.Do(` of a Load, Binary, Unary, Conversion, Constant, Conditional, IsNull, IsPattern, CloneWith or
Coalesce finds no producer of a refused statement, and the full Unit run (46008 tests) is green.

Goldens: B11, B11b and B11c in `EmitDeclarationRulesTests`, each held to CS0201 by Roslyn; the rule table row and the `MethodDecl.Body` property row name B11. 58 filler
`b.Do(<value>)` sites in four test files became `EmitTreeSamples.Use`. No snapshot re-recorded.

