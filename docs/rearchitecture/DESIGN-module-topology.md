# DESIGN — Module / Folder / File Topology

> Which assembly owns each kind of type, and the class boundaries that keep one job in one place. The project set and the
> folder tree in full are `docs/PROJECT_ORG_DESIGN.md` §1; the file, namespace and naming rules are
> `DESIGN-architecture-review.md` §8.2. This document holds the reasons for the split. The internal algorithm of each part is its own
> design's: the emit tree (`DESIGN-emit-tree.md`), the edition gate (`DESIGN-version-conformance-pipeline.md`), the back ends
> (`DESIGN-backend-abstraction.md`), the runtime (`DESIGN-runtime-library.md`).

---

## 2. The design

### 2.1 Project / assembly split

| Assembly | Depends on | Role |
|---|---|---|
| **`WiseOwl.Cobol.Runtime`** | *(nothing)* | Typed-native runtime kernel emitted programs bind against. |
| **`WiseOwl.Cobol.Editions`** | Runtime | The construct/reserved-word catalogue + edition-severity policy + `EditionInfo` value + diagnostic catalogue. Referenced by BOTH Frontend and Compiler. |
| **`WiseOwl.Cobol.Frontend`** | Editions, Runtime | Preprocessor + ANTLR lexer/parser + parse tree + frontend diagnostics. |
| **`WiseOwl.Cobol.Model`** | Editions, Frontend, Runtime | What the binder hands to a back end: the model (`Binding/Model/`), the bound tree (`Binding/Bound/`) and the back-end contract (`Backend/`: `CodeGenBackend`, `AssemblyPackager`, `OutputFileProtocol`). No Roslyn. |
| **`WiseOwl.Cobol.Listing`** | *(nothing)* | The source listing's document model and its writers. |
| **`WiseOwl.Cobol.Compiler`** | Model, Editions, Frontend, Listing, Runtime | Binder + bind pipeline + validation + driver. No Roslyn, no back end (kb/Work PB6832). |
| **`WiseOwl.Cobol.Lowering`** | Model | Bound tree → the one emit tree (`DESIGN-emit-tree.md`). No Roslyn. |
| **`WiseOwl.Cobol.Backend.CSharp`** | Model, Lowering, Microsoft.CodeAnalysis | The C# back end: `CSharpPrinter` prints the emit tree, `RoslynBackend` compiles it. |
| **`WiseOwl.Cobol.Backend.Cil`** | Model, Lowering | The IL emitter: the emit tree to an IL module. |
| **`WiseOwl.Cobol.Backend.Cil.Cecil`**, **`WiseOwl.Cobol.Backend.Cil.Srm`** | Backend.Cil | The two writers of the IL module (`DESIGN-backend-abstraction.md` §3). |
| **`WiseOwl.Cobol.Cli`** | Compiler, Lowering, Backend.CSharp, Backend.Cil.Srm, Backend.Cil.Cecil | Thin System.CommandLine shell and the host that composes a back end (`Backends.Create`). |

`WiseOwl.Cobol.Editions` is an **assembly, not a folder**: Frontend cannot reference Compiler (would cycle), so the *only* way
Frontend and Compiler can share ONE `ConstructRegistry` + `EditionSeverityPolicy` is a common lower layer. It holds data
+ policy, no ANTLR, no Roslyn. The `VersionConformancePass` needs the bound tree and so stands in Compiler.

> The bound tree is in `WiseOwl.Cobol.Model`, not in the compiler. Its consumers outside the compiler are the lowering
> (`WiseOwl.Cobol.Lowering`, which turns it into the emit tree) and the back ends (`WiseOwl.Cobol.Backend.CSharp`,
> `.Backend.Cil` with its Cecil and SRM writers; DESIGN-backend-abstraction §3), each in its own assembly; none of them
> references the compiler. The lowering and the back ends that read the tree reach it through `InternalsVisibleTo`: the tree has no
> public surface.

### 2.2 Namespace policy

Each namespace root is its csproj's `RootNamespace`, and each folder adds its name (`DESIGN-architecture-review.md` §8.2 rule 1). The
root is the project's name, with one exception: `WiseOwl.Cobol.Model` is rooted at `WiseOwl.Cobol.Compiler`, because the model is the
lower half of the compiler's namespace.

The ANTLR package name is single-sourced in the MSBuild property
`<AntlrNamespace>WiseOwl.Cobol.Frontend.Parsing</AntlrNamespace>` of the Frontend csproj, which passes it to the generator
(`Invoke-Antlr4CSharp.ps1 -PackageName`, a mandatory parameter with no default) and into the generation's up-to-date
stamp.

### 2.3 Folders

The folder tree of every project is `docs/PROJECT_ORG_DESIGN.md` §1.2.

### 2.4 The statement binder: a dispatch table and one class per verb family

`Binding/Procedure/StatementBinder.cs` holds the statement dispatch. The state its collaborators share is `BinderContext`, passed to
their constructors; no binder reads another's private state. The procedure table (`ProcedureTableBuilder`), the operands
(`OperandBinder`, `LiteralOperandBinder`, `ReceivingOperandBinder`, `ArithmeticReceiverBinder`, `ArithmeticOperandScreen`) and the
expressions (`ArithmeticExpressionBinder`) stand beside it, and `Binding/Procedure/Verbs/` has one class per verb family or
operand kind (`MoveBinder`, `ControlFlowBinder`, `EvaluateBinder`, `SequentialIoBinder`, `KeyedIoBinder`, `ConditionBinder`, …).

The syntax-rule checks a verb binder applies are the pure rule types of `Binding/StatementRules/`, one per verb or rule family. They
hold statement legality only: "what is legal at which edition" is the `VersionConformancePass`'s, outside the ledger of
`DESIGN-version-conformance-pipeline.md` §1.1.

One helper, `Binding/Procedure/PhraseBlocks.cs`, binds every statement's (positive, NOT) conditional-phrase pair.

### 2.5 The data binder: a thin orchestrator and named passes

`Binding/DataBinder.cs` orchestrates the data half of one source element: it builds the state, runs the pass pipeline and returns the
result (`DataBindResult`, what every later reader and back end takes). Each concern that is no pass has its binder
(`FileControlBinder`, `FileSectionBinder`, `SpecialNamesBinder`, `ReportSectionBinder`, `LinkageBinder`, `ConstantEntryBinder`,
`OoDataBinder`, and the types of `Binding/DataDescription/`).

The resolution passes are named `IBindPass` classes in `Binding/Passes/`, listed in order by `BindPipeline.Build` (one source element)
and `BindPipeline.GroupTail` (the whole group). Each declares the phase it `Requires` and the phase it `Produces`, and
`BindPipeline.ValidateDag` asserts the chain when it is first used, so a pass moved before its prerequisite stops the compiler at
startup. The facts about how an item is used (`WholeGroupReferenced` and its siblings) are collected by
`UsageCollectionPass` *after* procedure binding, so the binder gains no facts from downstream.

### 2.6 One canonical mechanism per job

| Job | ONE owner |
|---|---|
| Decoding a COBOL literal | `Frontend/Common/CobolLiteral.cs` |
| Writing a C# literal | `Lowering/CSharpLiteral.cs` |
| Figurative fill and figurative-operand classification | `Model/Binding/Model/FigurativeConstants.cs` (in `WiseOwl.Cobol.Model`, so the binder and the lowering ask one service) |
| Record offset/width/key geometry | `Model/Binding/Model/RecordLayout.cs` |
| Phrase-pair (ON/NOT-ON) | `Compiler/Binding/Procedure/PhraseBlocks.cs` |
| Storage-form decision | `Model/Binding/Model/StorageForm.cs` + `Compiler/Binding/Passes/StorageFormPass.cs` |
| Powers of ten | `Pow10` in `Runtime/Values/Numeric/` |
| Synthesized C# names | `Model/Binding/Model/NamingConvention.cs` |

### 2.7 `StorageForm`

How an item is stored is ONE `closed` record, `StorageForm` (`NativeInt`, `NativeFloat`, `CharImage`, `TierBWindow`, `DynamicTable`,
`DynamicString`, `ObjectRef`, the pointer forms, `MessageTagRef`, `IndexCell`). `StorageFormPass` computes it **once**, after
`UsageCollectionPass`, so whole-group use is known; `DataItem.StoreAsImage` is a projection of it. The lowering reads it and cannot
mutate it.

### 2.8 Bound-tree dispatch

A consumer of the bound statements implements `IBoundStatementVisitor<T>`, whose dispatch `Compiler.SourceGen` generates from the
`[BoundNode]` roots, so a missing arm is a **compile error** (`StatementEmitter`, `UsageCollectionPass`).

### 2.9 `ReferenceResolver`

`ReferenceResolver` is the one funnel a written reference resolves through, over collaborators of its own: `NameResolution`,
`SubscriptBinder`, `RefModBinder`, `PositionBinder`, `CounterResolver` and `ObjectPropertyResolver`. FUNCTION arguments parse as the
grammar's own expressions and bind through `ArithmeticExpressionBinder`: there is no second expression parser.

### 2.10 OO

`Oo/` holds the class table (`OoClassTable`, built by `OoClassTableBuilder`), the rules over it (`OoConformance`,
`OverrideResolver`) and the bind orchestration (`OoDriver`), which `CompilationGroupBinder.Bind` sequences, so no OO pass ordering lives in code
generation. The symbols (`OoClassSymbol`, `OoInterfaceSymbol`, `OoMethodSymbol`, `OoMethodBinding`) are in the model. The method in
whose scope a name resolves is entered and left as a scope (`ProcedureBindState.ActiveMethodScope.Enter`), never set as a flag. All OO C#
names are in `NamingConvention`.

### 2.11 Edition framework → `WiseOwl.Cobol.Editions`

`ConstructRegistry`, `ReservedWords`, `EditionCodes`, the diagnostic catalogue (`Diagnostics/`, generated from its rows) and
`EditionSeverityPolicy` have their one home here, and so has `EditionInfo`, the immutable edition value. `EditionContext`, the compiler's
diagnostic sink of one compilation, takes an `EditionInfo` and stands in `Compiler/Binding/`.
`constructs/`/`reserved-words.json` are the canonical catalogue.
There is NO reverse-signature recogniser: hard-reserved
constructs gate through the `VersionConformancePass`, and a word reserved for a vendor's extension (the JSON and XML statements) is
named by COBOL0313 where the parse fails, a token-keyed hint (a parse-error re-diagnosis, not an ISO edition gate).

### 2.12 CodeGen ↔ Runtime coupling

A lowering names a Runtime member only through `RuntimeRefs`, the typed catalogue `Compiler.SourceGen`'s
`RuntimeMembersGenerator` writes into the Lowering compilation from the runtime's `[GeneratedCodeCallable]` members
(DESIGN-emit-tree.md section 4), so a Runtime rename or re-shape stops the Lowering build instead of failing at
generated-compile time. The receiver a numeric expression is rendered for travels as a `ReceiverContext` parameter; `EmitContext` holds
no receiver state, so a render cannot read a stale one.

### 2.13 Lowering hygiene

`Lowering/Emit/` holds value renderers only; what emits the DATA DIVISION is `Lowering/DataDivision/` (`RecordStructEmitter`,
`GroupImageCodec`, `GroupValueSlicer`, `ValueInitializer`). `RoslynBackend` compiles; what every back end shares, the runtime deploy and
the `runtimeconfig.json`, is `AssemblyPackager` in the model.

### 2.14 Frontend

The grammar is `CobolParserCore.g4` and the fragments of `Grammar/Core/`. JSON and XML statements are not ISO COBOL and have no grammar
rule. The generated parser is build output and is not tracked.

### 2.15 Naming & partial-file convention

1. **Partial files are ALLOWED only for source-generated halves** (e.g. ANTLR `Generated/`). A logical
   unit that a human maintains is **one class in one file**, OR a set of **real collaborator classes** — never a
   `sealed partial class X` split for size: every partial has full private access, so the split is a naming convention and not
   encapsulation. This is the end state: `DataBinder`, `PlaceTree`, `SpecialNamesBinder` and `NumericRenderer` are hand-maintained types
   that are still split by concern (`DESIGN-architecture-review.md` §8.2 rule 4).
2. **File name = the single public type it contains.** `KeyedIoBinder.cs` contains `KeyedIoBinder`.
3. **Folder = sub-namespace.** `Binding/Procedure/Verbs/KeyedIoBinder.cs` → `WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs`.
4. **No type named `Accept` unless it is the ACCEPT verb** (`AcceptDisplayBinder`); the visitor's `Accept` is
   the only other one.
5. Each subsystem file carries a short header block: *owns / requires-passes / produces* (preserving the strong
   §-citation comment culture).
