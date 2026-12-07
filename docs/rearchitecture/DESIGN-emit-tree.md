# The emit tree

Canonical design of the one back-end-neutral tree `WiseOwl.Cobol.Lowering` produces and both printers print (kb/Work PB6838 decisions, built by PB6848). It supersedes `docs/DESIGN.md`'s former rule "the bound tree is the single model every back end consumes": the bound tree is the lowering's input; the emit tree is every back end's.

## 1. Purpose and position

`Lowerer.Lower(bound, name)` returns an `EmitModule` (`src/WiseOwl.Cobol.Lowering/EmitModule.cs`): the units (`EmitUnit(Name, Body)`) and a `ModuleDecl` holding the declarations. The C# printer (`Backend.CSharp/CSharpPrinter.cs`) prints it as the text Roslyn compiles; the IL printer lowers the same tree to an `IlModule`. Every code-generation decision lives once, in the lowering, so the two cannot disagree about one.

The tree lives in `src/WiseOwl.Cobol.Lowering/Tree/`. The Lowering assembly references no Roslyn, Cecil, SRM or back end (`EmitTreeShapeDriftTests`; the edges file holds the direction).

## 2. The node set

Nodes are immutable sealed records. Every node carries `Origin` (an `EmitFamily`), and every statement a list of `Comment`s.

| Category | Types (file) |
|---|---|
| Types and identities | `EmitType` (`PrimitiveType`, `RuntimeType(TypeRef)`, `ModuleType(QualifiedName)`, `ArrayType`, `ByRefType(Element, EmitRefKind)`, `GenericInstance`, `GenericParameter`), `MethodRef`, `MethodInstance`, `CtorRef`, `FieldRef`, `PropertyRef`, `Local`, `LabelRef` (`EmitTypes.cs`) |
| Declarations | `ModuleDecl`, `TypeDecl`, `GenericParameterDecl`, `FieldDecl`, `MethodDecl`, `ParameterDecl`, `PropertyDecl`, `EventDecl`, `AttributeUse`, `NamedArg` (`EmitNodes.cs`) |
| Places | `LocalPlace`, `ParamPlace`, `ThisPlace`, `FieldPlace`, `ElementPlace`, `DerefPlace`, `CapturedPlace` (`EmitExpressions.cs`) |
| Expressions | `Constant`, `DefaultValue`, `Load`, `AddressOf`, `Store`, `Call`, `New`, `NewArray`, `ArrayInit`, member initializers, `CloneWith`, `Conversion`, `Unary`, `Binary`, `Logical`, `Conditional`, `IsType`, `AsType`, `StringConcat`, `Lambda`, `UnconvertedExpr` |
| Statements | `Block`, `LocalDecl`, `ExprStmt`, `If`, `While`, `DoWhile`, `Loop`, `Switch`, `StringSwitch`, `Label`, `Goto`, `Return`, `Throw`, `Rethrow`, `Try`, `StatementScope`, `DisplayClassDecl`, `UnconvertedStatements` (`EmitStatements.cs`) |

Closures: a `DisplayClassDecl(Id, Fields, CapturesThis, Scope)` opens a closure environment; a `Lambda` names its environment by id and reads captured variables through `CapturedPlace`. Each back end chooses its own display-class shape.

## 3. What the tree states, and what it must not

It states .NET semantics: typed values, storage locations, exact member identity, explicit conversions (`Conversion` with a `ConversionKind`; no implicit ones), evaluation order, structured control, exception regions. It does not state presentation: no C# spelling, no style, no IL opcode. `EmitTreeShapeDriftTests` holds this by reflection: no property is a Roslyn or back-end type or one whose name says C#, style, syntax or IL; no `string` property exists outside an allowlist (names the compiler allocated, constants, comments, type and member identity, the hatch's site); every kind is a sealed record; every abstract type is a marked root.

## 4. Building: `EmitBuilder` and family scopes

`EmitBuilder` is the only way lowering code makes nodes. `Family(EmitFamily)` opens a scope (a disposable struct; a misnested dispose throws; `None` is refused); every node made inside carries the innermost open family as `Origin`, so cross-family use is recorded by the code that makes the decision. `Current` throws outside a scope. The builder also allocates locals, labels and closure environments uniquely per unit and offers a factory for every node kind (`LocalAt`, `Call`, `Binary`, `If`, `Try`, `Lambda`, `DisplayClass` and the rest). `Stamp` gives a hand-built node the current family.

`EmitFamily` carries the 31 construct families of the CIL back end's coverage table plus `Unconverted` (the hatch's own family).

## 5. The migration hatch and its ratchet

While emitters still write text through `CodeWriter`, the writer records `RecordedOperation`s and `ToModule` wraps each unit's recording in `UnconvertedStatements(Recording, Site)` with `Origin = Unconverted`; `Site` is `SiteName.Of(file, member)`, the emitter that opened the unit. The C# printer replays the recording; the IL printer refuses it. `UnconvertedExpr` is the same door for an expression. A family becomes nodes one package at a time; the writer stays named `CodeWriter` until then.

`UnconvertedCSharpRatchetDriftTests` runs a Roslyn semantic walk over the Lowering sources and lists every member that calls a `CodeWriter` method or makes a hatch node. `Architecture/UnconvertedCSharpSites.json` lists the members allowed to: a member may leave (a stale entry fails, so the list follows a conversion), a new one may not join, and the number of calls per member is not pinned. `CodeWriter.cs` and `Tree/EmitBuilder.cs` are the mechanism and are not read. After a conversion, run the class with `WISEOWL_WRITE_UNCONVERTED_SITES=1` to prune. A family rule (a member of a converted family on the list is red) arrives with `EmitFamilies.Sources` in PB6838 W1-3.

## 6. The checker

`EmitTreeChecker.Check(module)` returns `EmitTreeFinding(Family, Span, Where, Message)`s; `CheckOrThrow` throws `EmitTreeCheckException`. Rules: every node has an `Origin`; every `ModuleType` names a declared type; type and method names are unique; a non-abstract method has a body and an abstract one has none; arguments match parameters by canonical type text; operators apply to primitives; locals are definitely assigned on every path (flow analysis); labels are declared once and gotos reach a label in an enclosing scope; no goto or return leaves a `finally`; closure environments are declared before use and captured variables belong to them. Each rule has a planted-defect test (`EmitTreeCheckerTests`).

## 7. The canonical dump and `--emit-tree`

`EmitTreeDump.Dump(module, documentRoot)` is deterministic: one line per node, scalar and list item, invariant culture, file names relative to the document root, no machine path. `Hash` is the SHA-256 of the dump. The hidden option `--emit-tree` (C# back end only) writes `<out>.tree.txt`: a `# tree check: clean|N finding(s)` header, then the dump. It is not in `CompilerDriver.Options`, so it enters no cache key.

## 8. The generator

`EmitNodeGenerator` (`Compiler.SourceGen`, an incremental generator run over the Lowering assembly) reads the `[EmitNode]` roots and emits, per root, `I{Root}Visitor<out T>` and `EmitVisitor.Accept`, plus `IEmitShapeSink` and `EmitShape.Describe`, which walk every node's state (backed properties, base type first, declaration order). The dump, the checker's structural walk and the shape test share that one walk. `BoundVisitorGenerator` serves only the compiler assembly.

## 9. Writing a fix

Converted family: open `using (b.Family(EmitFamily.X))`, build nodes through the builder, never text. Unconverted emitter: edit the text as before; the member is already on the list, and the ratchet allows the edit but not a new member. To convert a family: replace its writer calls by builder calls, delete its members from the sites file by the prune run, and keep the emitted C# identical (PB2116 oracle).

## 10. Deviations from the plan and what is deferred

- `Conversion` is the node name (the plan's `Convert`); `EmitRefKind` and `TypeDeclKind` are this tree's enums.
- `ModuleType` is by qualified name, resolved against the module's declarations.
- No `VerbEndColumn` on `StatementSpan` use here; extra primitives (`Void`, `Object` and others) are present.
- Holes (P1a) are deferred; `EmitFamilies.Sources` and the WOC analyzer belong to PB6838 W1-3 and W1-11.
