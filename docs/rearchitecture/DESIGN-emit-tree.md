# The emit tree

Canonical design of the one back-end-neutral tree `WiseOwl.Cobol.Lowering` produces and both printers print (kb/Work PB6838 decisions, built by PB6848). It supersedes `docs/DESIGN.md`'s former rule "the bound tree is the single model every back end consumes": the bound tree is the lowering's input; the emit tree is every back end's.

## 1. Purpose and position

`Lowerer.Lower(bound, name)` returns an `EmitModule` (`src/WiseOwl.Cobol.Lowering/EmitModule.cs`): the units (`EmitUnit(Name, Body)`) and a `ModuleDecl` holding the declarations. The C# printer (`Backend.CSharp/CSharpPrinter.cs`) prints it as the text Roslyn compiles, and today it is the only reader: the CIL back ends still lower the bound tree themselves (`CilBackend.Emit` takes the `BoundCompilation`, in `Backend.Cil`). From the PB6838 pilot on, an IL printer lowers the same tree to an `IlModule`; then every code-generation decision lives once, in the lowering, so the two printers cannot disagree about one.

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

It states .NET semantics: typed values, storage locations, exact member identity, explicit conversions (`Conversion` with a `ConversionKind`; no implicit ones), evaluation order, structured control, exception regions. It does not state presentation: no C# spelling, no style, no IL opcode. `EmitTreeShapeDriftTests` holds this by reflection over every stored member, transitively: a node's property holds a tree type, a primitive or an enum, a `string` on an allowlist (names the compiler allocated, comments, type and member identity, the hatch's site), or a named exception (`Constant.Value`, the `object` a constant holds, which the checker types; `StatementSpan`; the hatch's `RecordedOperation`s on the two `Unconverted*` nodes only). Any other struct or record is looked into member by member, and any other class is refused. No held type is a Roslyn or back-end type or one whose name says C#, style, syntax or IL; every kind is a sealed record; every abstract type is a marked root.

## 4. Building: `EmitBuilder` and family scopes

`EmitBuilder` is the only way lowering code makes nodes. `Family(EmitFamily)` opens a scope (a disposable struct; a misnested dispose throws; `None` is refused); every node made inside carries the innermost open family as `Origin`, so cross-family use is recorded by the code that makes the decision. `Current` throws outside a scope. The builder also allocates locals, labels and closure environments uniquely per unit and offers a factory for every node kind (`LocalAt`, `Call`, `Binary`, `If`, `Try`, `Lambda`, `DisplayClass` and the rest). `Stamp` gives a hand-built node the current family.

`EmitFamily` carries the 31 construct families of the CIL back end's coverage table plus `Unconverted` (the hatch's own family).

## 5. The migration hatch and its ratchet

While emitters still write text through `CodeWriter`, the writer records `RecordedOperation`s and `ToModule` wraps each unit's recording in `UnconvertedStatements(Recording, Site)` with `Origin = Unconverted`; `Site` is `SiteName.Of(file, member)`, the emitter that opened the unit. The C# printer replays the recording; the IL printer refuses it. `UnconvertedExpr` is the same door for an expression. A family becomes nodes one package at a time; the writer stays named `CodeWriter` until then.

`UnconvertedCSharpRatchetDriftTests` runs a Roslyn semantic walk over the Lowering sources and lists every member that calls a `CodeWriter` method or makes a hatch node, keyed by its file and full signature (`Type.Member(ParameterTypes)`, a nested type by its containing types), so a new overload of a listed member is a new member. `Architecture/UnconvertedCSharpSites.json` lists the members allowed to: a member may leave (a stale entry fails, so the list follows a conversion), a new one may not join, and the number of calls per member is not pinned. `CodeWriter.cs` and `Tree/EmitBuilder.cs` are the mechanism and are not read. After a conversion, run the class with `WISEOWL_WRITE_UNCONVERTED_SITES=1` to prune. A family rule (a member of a converted family on the list is red) arrives with `EmitFamilies.Sources` in PB6838 W1-3.

## 6. The checker

`EmitTreeChecker.Check(module)` returns `EmitTreeFinding(Family, Span, Where, Message)`s; `CheckOrThrow` throws `EmitTreeCheckException`. Rules: every node has an `Origin`; every `ModuleType` names a declared type; no two types have one qualified name, and no two methods of a type have one signature (name, generic arity, parameter types, `ref`/`in`/`out` counting as one by-ref, since C# overloads on none of them); a non-abstract method has a body and an abstract one has none; arguments match parameters by canonical type text; every constant, in a body or a declaration (a field's value, a parameter's default, an attribute argument), holds a value of exactly its type (a boxed primitive, a string, an integer for a runtime enum, or null for a reference: no null of a value type, which is a `DefaultValue`, and no other object); locals are declared once, used only inside the block that declares them (a catch variable inside its clause), and definitely assigned on every path (flow analysis); labels are declared once and gotos reach a label in an enclosing scope; no goto or return leaves a `finally`; closure environments are declared before use and captured variables belong to them. Each rule has a planted-defect test (`EmitTreeCheckerTests`).

**Operators and conversions (`EmitOperators`, the one table).** `Unary.Type`, `Binary.Type` and the checker read one table: the part of numeric promotion on which C# (ECMA-334 clause 12.4.7) and the CLI (ECMA-335 III.1.5: narrow integers are `int32` on the stack) agree. `sbyte`, `byte`, `short`, `ushort` and `char` promote to `int`; a binary operator's two operands promote to one type, which is its result (`byte + byte` is `int`, so a store into a `byte` needs an explicit narrowing `Conversion`). `int + long` and `int + uint`, which C# widens and the CLI does not, are refused, as is `-uint` (C# `long`, CLI `int32`): the lowering states the widening as a `Conversion`. Only integer `+`, `-` and `*` have a checked form. `==` and `!=` of anything but a primitive are an identity comparison only on a class C# compares by reference and the CLI by `ceq` on two object references (ECMA-335 III.1.5, Table 4: never a value type): `object`, an array, a module interface, and a module class that is no record and declares no `op_Equality`, nor does any base class (a base's user operator applies to its derived classes, ECMA-334 clause 12.4.6; a runtime or generic-instance base is refused, since the tree does not state its operators). A receiver or a field's instance may be of a module class deriving from the member's declaring type: an inherited member needs no conversion in C# or IL. A struct or record struct, a record class, a delegate, a generic parameter, a by-ref, a generic instance, a runtime type, and `string`, `Int128`, `UInt128` and `decimal` are refused: C# binds their `op_Equality` (or refuses, CS0019), so their equality is an explicit `Call`. A `NumericWiden` is one of C#'s implicit numeric conversions (ECMA-334 clause 10.2.3), and every other numeric pair is a narrowing; numeric conversions take the CLI numerics only, since `decimal`, `Int128` and `UInt128` convert through their operator methods (`UserDefined`).

**The checker never throws.** It computes each node's type itself and reports; a node's own `Type` is defined only on a tree that passes (`ElementPlace` of a non-array throws there), so only a checked tree reaches a printer. `--emit-tree` writes the findings of a defective tree, and says so where the dump would be when the dump refuses one. In every test host the checker runs on every compile, in throwing mode (the plan's D7): `tests/Directory.Build.props` sets the AppContext switch `WiseOwl.Cobol.Lowering.CheckEmitTree` (`EmitTreeChecker.TestHostSwitch`), `Lowerer.Lower` calls `CheckOrThrow` under it, and each gated assembly's `GateLegDriftTests` asserts its host carries it. The product never sets it.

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
