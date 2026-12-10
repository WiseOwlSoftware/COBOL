## Entry 4611 — 2026-12-10 00:59 PST — PB6615 discharged: INITIALIZE of an unsubscripted dynamic table element is already refused; PB6909: the exception-object selector as emit-tree nodes, with a type pattern and an or-pattern

### PB6615 discharged: INITIALIZE of an unsubscripted dynamic table element is already refused

PB6615 asked whether `INITIALIZE WS-ROW` over an `OCCURS DYNAMIC` element is an extension or a refusal. PB6598 adjudicated it (a refusal under §2023:8.4.2.3.3 SR5) and landed the fix at 2c72b2070c. Re-probe on this tree at `--std 2023`: COBOL2270, exit 65. The note is retired as a duplicate of PB6598; no code changed.

### PB6909: the exception-object selector as emit-tree nodes, with a type pattern and an or-pattern

**Note:** kb/Work PB6909 (decision, architecture), wave 20262435 group F. No conformance row moves (`closes_rows: []`).

**Re-probe.** On base 518ff2a195 the Format-4 selector of §2023:14.9.49.4 GR14 was still text: `pb365_use_eo_interface_two_pass`
(compiled with `--source-format free --emit-csharp`) printed `if (__obj is CY365 or __FACTORY_CY365) return __RunUse(1, 1, 1);` and
`if (__obj is IZ365) return __RunUse(0, 0, 0);` from `CodeWriter` lines.

**The first blocker had already been met.** The note waited for the OO units to declare their classes as `TypeDecl`s. kb/Work PB6912
and PB6927 had since given the module `EmitModule.OoTypes`, which lets a `ModuleType` name an object class or interface the OO
emitter writes as text. Both GR14 censuses are subsets of that list.

**The second blocker, the pattern node.** `TypePattern` and `OrPattern` join `EmitPattern`, with builder methods and C# printer arms.
An `or` that is an operand of `and` prints in parentheses, because C# binds `and` tighter. The new body rule B13 holds a type
pattern to an `isinst` of an object reference against a reference type (CS8121, CS8116; ECMA-335 III.4.6). It sits in
`EmitDeclarationChecker.Rules`, in `PropertyRules` (`MethodDecl.Body`) and in DESIGN-emit-tree.md's B table, with planted defects
B13, B13b and B13c.

**The selector.** `EcEmitter.EmitObjDispatchSelector` now returns a `MethodDecl` for a program class, the way `EmitDispatchSelector`
does, and `DispatchEmitter.EmitUseMachinery` takes it as a member. `EmitObjDispatchPass` now writes no text: it takes each
declarative's run from the selector, so it leaves `UnconvertedCSharpSites.json`. An OO method's local function and an OO class's member get the
same nodes behind their text header. The emitted C# changes only in layout: each test is now a braced block, and the tail is
`return -3;`.

**Two defects the conversion exposed, both fixed.** `EmitBodyChecker.ForFragment` did not receive the module's `OoTypes`, so a
fragment could not name an object type as a reference. `ProgramEmitter.Emit`'s class-only path called `ToModule` with no `OoTypes`
at all. `MethodSelectionScopeDriftTests` found the second one when a class-only compilation threw `EmitTreeCheckException` (B13 on
`MSSEX`). Both returns now pass the one list.

**Tests.** New: `TypePatternTests` (the shapes are clean and compile, an `or` under `and` is parenthesized, and `OoTypes` is admitted
in a body and in a fragment), plus B13, B13b and B13c in `EmitDeclarationRulesTests` (B13 is held to CS8121). Changed:
`Format4UseObjectSelectorDriftTests.Selector` now reads the body up to the tail's comment, because each test is a braced block.
Unit, Lowering.Tree plus the EcEmitter drift classes plus the selector tests: `Passed! - Failed: 0, Passed: 503`. RepoDrift
`UnconvertedCSharpRatchetDriftTests`: `Passed! - Failed: 0, Passed: 2`. Conformance suite,
OO/EC/USE subset: `Passed! - Failed: 0, Passed: 7860`.

**Self-review.** One mechanism builds the selector for all three placements. No C# text is left in a program class's node. The type
pattern's rule lives in one place (B13, `EmitBodyChecker.IsReference`). It admits the module's `OoTypes` as B9 does, but B9 keeps
its own two messages, which its planted defects pin. The sibling,
`EcEmitter.ObjectApplicableTest` (§2023:14.6.13.1.5's RAISING-phrase test), stays text: its consumers are text owned by kb/Work PB6896,
and the pattern nodes are now available to that conversion.

**Review round 1, R1-1: BASE in a Format-4 USE.** The census typed every name as `new ModuleType(name)`, but the standard class BASE
(§2023:16.1) and its factory are the runtime's `BASE` and `__FACTORY_BASE`, which no module declares. So the selector of
`USE AFTER EXCEPTION OBJECT BASE` (legal: §2023:14.9.49.3 SR16) was a tree the checker refused, with two `ModuleType` findings and two
B13 findings. Every test host checks the tree, so such a program could not pass a test. The census now carries the class, not its
name: `OoClassSymbol.FactoryOrInstanceClasses` is a `ClassRef` pair marked `StandardClass.Base` and `BaseFactory` for BASE, and
`CarrierTypes.OfClass` is the one map from a `ClassRef` to its tree type, read by an object reference's carrier and the selector's
type patterns alike. New case `pb6909_use_exception_object_base` raises an instance and the factory object of a subclass of BASE, then
a class outside it. With the old line restored it fails with the same four findings; with the fix it passes. No other site builds a
`ModuleType` from an OO class name. R1-2: DESIGN-emit-tree.md section 5 again says that `__EcPerform` and `__RunF3` stay text.

