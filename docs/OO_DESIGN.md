# Wise Owl COBOL — OO COBOL -> .NET classes (deep-dive design)

> **Status: LIVE / authoritative subsystem design** for the Wise Owl COBOL rewrite (COBOL -> idiomatic
> typed-native C# via Roslyn; no byte substrate). The condensed cross-referenced view is
> `docs/DESIGN.md` §10; THIS is the full design (decisions + rationale + C# mapping + hard
> problems + edge cases). The locked invariants and cross-cutting consistency live in the SSOT.
>
> **The OO subsystem is IMPLEMENTED end-to-end** and is the CURRENT behavior of the compiler;
> the decisions, rationale, C# mapping, hard problems, and edge cases below describe that live design.
>
> The delivered surface: the `CobolObject` runtime base (D2) + USAGE OBJECT REFERENCE (typed and
> universal); the `OoClassUnit` collection + the pass-1 class symbol table (D1); the emit-into-a-type
> parameterization of the emitter; method exit-bounded PC ranges + `BoundMethodReturn` (D8, the
> catch-at-entry form); INVOKE NEW / instance calls with typed object references and the
> 0813/0820–0827 diagnostic band; method LINKAGE → typed `ref` C# parameters over capturable locals,
> LOCAL-STORAGE → C# locals (re-init per activation), method WS → STATIC fields under the §2023:13.5.3 SR 1
> edition window, per-method DATA scopes (§2023:11.7.4 GR5 shadowing), the LOCAL-FUNCTION dispatcher, INVOKE
> USING/RETURNING marshaling under §2023:14.8.2 (D6 — type-preserving crossings, §2023:14.9.23.3 SR 10 object-data
> auto-CONTENT), and implicit-RECURSIVE reentrancy (:12032); INHERITS (`: BASE`, override marking +
> §2023:9.3.8.2 signature checks via the shared pair-mode relation, `OoConformance.SignatureDifference`) and SELF/SUPER (D5: `this.M(…)`
> virtual GR2 / `base.M(…)` non-virtual GR3).
> FACTORY (§2023:11.4) is realized as per-class factory SINGLETON classes (`__FACTORY_FOO : __FACTORY_BASE |
> CobolObject` with `__Instance` + a `__Create` override when the class inherits BASE — §2023:8.6.4 per-class copies of inherited factory
> data, SELF-in-factory polymorphism SR4f/GR2, §2023:9.3.6 chain resolution; `INVOKE Class "M"` →
> `__FACTORY_CLS.__Instance.M(…)`). OVERRIDE / [IS] FINAL enforce strict §2023:11.7.3 SR4a/SR3 + the FINAL
> family and drive the total D7 modifier table. INTERFACE-ID + IMPLEMENTS + PROPERTY declarations and
> references are live: C# interface emission over the prototypes' signatures (§2023:11.5/§2023:11.6; prototype
> LINKAGE per §2023:10.6.2 SR4), the BINDER-authoritative §2023:9.3.11/§2023:9.3.8.2.3 conformance pass over the
> §2023:11.8.4 GR2 closure (Roslyn is provably insufficient in BOTH directions — 9(4)/9(8)→one carrier, `ManagedPointer<string>`
> under-rejects; legal covariant returns over-reject, cured by explicit-interface-implementation
> ADAPTERS), interface-typed receivers, and PROPERTY (§2023:13.18.42 clause-synthesized accessors under the
> pinned §2023:11.7.4 GR1a names `__GET_/__SET_`, plus the §2023:8.4.3.9.4 GR1–GR3 property-reference desugar).
> Universal/dynamic dispatch (D10 `__CobolInvoke`) and EC-OO (the exception-OBJECT channel over the
> landed EC engine) are live. All `oo_*` conformance goldens are byte-exact.

## Summary

OO COBOL → idiomatic .NET classes, designed fresh for the C#-native (Roslyn) target. The byte-model legacy kept its whole data engine and only swapped `ldsfld State`→`ldfld State`; the C#-native target instead emits ONE real C# class per CLASS-ID (the driver PROGRAM stays the static `Program` class), instance fields per OBJECT data item, real C# methods per METHOD-ID, and INVOKE → real C# `new`/`obj.M(...)`/`base.M(...)`. This is a major simplification: the one thing the byte model needed Mono.Cecil two-pass resolution for (cross-type method/type binding, virtual dispatch, parameter-conformance checks) Roslyn now gives for free — the residual "two-pass" belongs to the BINDER: pass-1 builds the class/method symbol table (class → method-name → {param modes, return}), pass-2 binds bodies, so each BoundInvoke carries its resolved call form (new/virtual/base/static/dynamic) and per-arg marshal mode (ref/value/copy) as bound-tree facts; every back end (Roslyn primary, Cecil and SRM CIL — G4 `CodeGenBackend`) only prints the emit tree lowered from those facts, and the C# compiler merely re-resolves what the binder already validated.

TYPE-EMISSION MODEL: every CLASS-ID Foo → `public class Foo : CobolObject` (or `: Base`; the standard class BASE is the runtime `BASE`, D4); a `CobolObject` runtime base hosts universal/dynamic dispatch + NULL/IS semantics reflection-free (rejected: derive from System.Object → universal dispatch then needs reflection). The "emit fields+paragraphs+statements into a type" routine is parameterized by (type, instance-vs-static, storage-source), so a driver program and a class emit their members on the SAME statement/PC-dispatch machinery. STORAGE SCOPES (two counterintuitive): OBJECT-para WORKING-STORAGE → INSTANCE fields; METHOD WORKING-STORAGE → none: it is illegal at every edition (decision R62; §2023:13.5.3 SR1, see Spec corrections #1); METHOD LOCAL-STORAGE → C# locals (re-init each call); LINKAGE → method parameters; method-local names SHADOW object data (§2023:11.7.4 GR5). New (the standard class BASE's factory method, D4) creates through the ctor: chain base ctor first (C# default, matches COBOL base-then-derived init), then VALUE-init this class's instance fields. FACTORY → a REAL sibling singleton class per CLASS-ID (`__FACTORY_FOO : __FACTORY_BASE | CobolObject` with `__Instance` + a `__Create` override when FOO inherits BASE — NOT C# statics: §2023:8.6.4 gives every class its OWN copy of inherited factory data, SELF-in-factory is polymorphic per §2023:14.9.23.3 SR4f + §2023:8.4.3.8.4 GR2, and §2023:9.3.6 factory resolution walks INHERITS — three facts statics cannot satisfy).

INVOKE RESOLUTION (each grounded in a conformance .cob): `Class "New" RETURNING o`→`o=(C?)__FACTORY_C.__Instance.__New()` (only when C inherits the standard class BASE — D4); `obj "M" USING.. RETURNING..`→`obj.M(args)` virtual; `SELF "M"`→`this.M()` (virtual, §2023:8.4.3.8.4 GR2 — runtime-class dispatch); `SUPER "M"`→`base.M()`; `Class "M"`(non-NEW)→static call. Dynamic/universal (method-name is a data item, or receiver is a universal `CobolObject?`) cannot be a static C# call → a virtual `__CobolInvoke(string name, CobolInvokeArg[] args, CobolInvokeArg? returning)` on CobolObject whose body is a switch over the class's methods (reflection-free, AOT/WASM-safe); typed-literal INVOKE stays the fast path. INVOKE on a real .NET object (interop) is deferred — §2023:14.9.23.4 GR2b makes non-COBOL INVOKE implementor-defined.

METHOD ATTRS map cleanly because COBOL forbids implicit hiding: instance methods → `virtual` by default (§2023:9.3.6 runtime-class dispatch); OVERRIDE→`override`; FINAL→`sealed override`; §2023:11.7.3 SR4a (redefining a base signature without OVERRIDE is an ERROR) means we NEVER emit C# `new`/hiding. (ABSTRACT is NOT ISO — vendor extension only; dropped from the ISO surface. **Spec corrections #4.**)

CORRECTNESS BLOCKER (the only one): GOBACK in a method ≠ STOP RUN. In a method GOBACK returns from the method only; STOP RUN ends the run unit. GOBACK and STOP RUN are distinct signals: STOP RUN binds to `BoundStop`, program GOBACK to `BoundGoback`, and a method-context GOBACK to a distinct `BoundMethodReturn` (carrying the RETURNING item, if any) whose method-return path is separate from the run-unit `StopRun` (see D8 and "Greenfield seams"). SETTLED (SSOT §18 item 18): COBOL allows MULTIPLE class inheritance (§2023:11.3.2 `INHERITS FROM {name}…`), which `: Base` cannot express in C# — v1 restricts to single inheritance and rejects 2+ bases LOUDLY — LANDED (P9 Step 10): the grammar parses the §2023:11.3.2 repetition (`INHERITS FROM? className+`, superset-parse doctrine — FROM is un-underlined on printed page 294, so it is an OPTIONAL WORD per §2023:8.3.2.4.3 and `CLASS-ID. C INHERITS B.` is conforming), `OoClassSymbol.Bases` carries the full list, and pass-1 raises COBOL0849 over the DISTINCT names (negative corpus `oo-multi-base-inherits` + the `Class_MultiBaseInherits_0849` spine fact). The INHERITS clause's own rules are asked FIRST and of EVERY class definition, the parameterized skeletons `OoExpansion` keeps out of the table included (`OoExpansion.Result.ParameterizedClasses`): §2023:11.3.3 SR7 (a name written twice), SR3 (the class itself), SR4 (a cycle) and SR5 (a FINAL base) — all COBOL2791, the one INHERITS-clause descriptor.

### The P9 subsystem topology (PHASE-09 Part A)

OO lives in `src/WiseOwl.Cobol.Compiler/Oo/` (`WiseOwl.Cobol.Compiler.Oo`): `OoClassTable` (the PURE pass-1 symbol
table) + `OoClassSymbol`/`OoInterfaceSymbol`/`OoMethodSymbol` (immutable pass-1 identity; the after-data-bind
signature — formals/RETURNING/data roots/pc range — attaches as `OoMethodBinding`, a null-deref if read too
early) + `OoConformance` (the §2023:9.3.8.2/§2023:9.3.11 validator; `ValidateImplements` RETURNS the covariant
`AdapterPair` list, threaded via `BoundCompilation.OoAdapters` to the interface emitter) + `OoDriver` (the
bind bodies: interface prototype data, class OBJECT/FACTORY halves + signatures, method-body rosters — owned
and sequenced by `CompilationGroupBinder.Bind`; the former emitter-hosted `IOoBindHost` seam is DELETED) +
`NamingConvention` (the ONE home for `__GET_`/`__SET_`, `__FACTORY_`/`__Instance`, and EVERY synthesized C# name that embeds a user-defined word: each such family carries a NON-EMPTY
tag (`__formal_` for a method formal's `ref` parameter, `__addr_`, `__fkey_`, `__cap_`, `__dbg_`, `__new_`,
`__sum_`), listed once in `CobolWordDerivedPrefixes`; no emitter-fixed
`__X` member enters a family and no site derives an untagged `"__" + word` — the shape that turned a formal named
N into the paragraph-count constant `__N`). The file-connector key bands (`::EXT::`, `::INST::`, `::FACT::`, `::SORT::`) are declared
once, in the runtime (`Runtime.IO.FileRegistryKey`, which `FileRegistry` reads back), and one rule keys every owner's files
(`Binding/Model/FileConnectorKey.Of`): an INST or FACT host file is minted per OBJECT, so a subclass's factory has its own connector
(§2023:9.3.9), under the class's run-unit root `OoClassSymbol.RunUnitKey` (`ProgramTable.ClassPath` of the EXTERNALIZED name). Statement binding is the P7 collaborator `Binding/Procedure/Verbs/InvokeBinder.cs`; emission is
`Lowering/Verbs`: `ClassUnitEmitter` (a class's types), `MethodEmitter` (a method), `InvokeEmitter` and `InvokeArgumentEmitter` (INVOKE), and the types beside them (DESIGN-emit-tree.md, "The object-oriented families"). The former ambient flags are gone: `ActiveMethodScope` push/pops
via `BinderContext.EnterMethodScope`; the class-unit and owner-class facts (`OoDataBinder.IsClassUnit`, `OoDataBinder.OwnerClassName`) are read from the `init`-only `DataBinder.OoRole`;
per-binder configuration set by `OoDriver` at construction. P9's feature closes: ANY LENGTH §2023:13.18.2
(all three unit-kind legs; `IsAnyLength` + the runtime-length store/LENGTH channels + the `CobolArgAdapt.Text`
width −1 full-string mode; the RETURNING leg takes n from the INVOKE receiver through the
method's trailing `__retLen` parameter, which `OoSignatureNodes` appends for exactly the methods whose RETURNING
item is ANY LENGTH: the class method, the interface member and the covariant adapter all read the one builder); the length of a
result only part of which can be in use (§2023:14.6.5, §2023:13.18.38.4 GR8 a) is asked through the optional parameter
`ResultLength? __resultLength`, which the same builder appends for every method whose result crosses in a form a group can cross in
(`OoSignatureNodes.TakesResultLength`), an occurs-depending group or not, because a method and the interface method or overridden
method it is reached through share one CLR signature and the conformance rules do not compare their OCCURS clauses
(§2023:9.3.8.2.3; INTERPROGRAM_DESIGN, "The length of a result is asked, never inferred"); the §2023:4.2.2 interface conformance leg proven
(`oo_interface_conformance` + the 0828 lossy-projection negative); and the class-level ENVIRONMENT DIVISION
scoping fixed (the DEVLOG-738 latent bug: a half's own env shadowed the class env; `oo_class_env` witnesses
CURRENCY-through-shadow). The class definition is a source element of its own (§2023:10.5), and so are its factory and
instance definitions, the source units it contains: `OoDriver.BindClassData` binds the class's environment division
ONCE, in the class's own binder, declaring its REPOSITORY and SPECIAL-NAMES words and the CLASS-ID in the class's
§2023:8.3.2.2 census alone, and each half binder inherits that configuration (`ConfigurationStep`, §2023:12.3.4
GR1, the contained-program model) before it binds its own environment and data divisions (`OoDriver.OoReparent`).
A factory or object data item spelled like a class the REPOSITORY names, an alphabet the class's SPECIAL-NAMES
declares, or the CLASS-ID is therefore legal (§2023:8.4.6.1), until that half itself references the class-name
(the reference census). A half's data-name or named CAPACITY register (or a method's own data-, condition- or
index-name or register) spelled like a SYMBOLIC CHARACTERS name of the class is the item a reference there names (§2023:8.4.6.1): the half's
own words hide the inherited symbolic at the lookup (`ConfigurationNames.HidesSymbolic`), and a method's names hide it, and an
object constant-name, at reference time (`OoDataBinder.ActiveMethodDeclares`). That method tier is
`MethodTiers.Declares`, which asks every table of the method the symbol table keeps, `MethodTier.Declares` (its
`DataNames`, `ConditionNames`, `TypeNames`, `CapacityRegisters` and `IndexNames`; listing step 6b moved each off the model
scope, kb/Work PB5932), and the method's words that are not table entries
(the method's constant entries, and the words its data division declares before anything binds, `DeclaredWords`, a type declaration's
members excepted, §2023:13.18.58.4 GR1; binder working state, kept per method by the class half's `SymbolTable` and never on the model scope). Every `SymbolTable` lookup with a
method tier asks the same predicate after its own name class's method index: `TryResolve`, `TryResolveCondition`, `IndexCandidates`,
`CapacityRegisterNamed` and `TypeDeclarationNamed` each answer from the method when it declares the spelling in their class, and report "not found here" when
it declares it in another, so a method's word hides the object's declaration of it whatever either's class (§2023:11.7.4 GR5, §2023:8.4.6.1). A method's own index-names, CAPACITY registers and type-names are
`MethodTier`, whose `Declares` the predicate asks.
A method's names join the METHOD's scope as they are declared, never the class's: each record or type
declaration a method's entry opens is the method's from that moment (`OoDataBinder.RootOwner`, written in `BindEntries`), and
every registration — a data-name, its index-names, a condition-name, a type-name — asks `DataBinder.NameScopeOf` (the owner of
the item's root) at the entry's bind and at a post-build TYPE / SAME AS copy alike. A reference the method's DATA division makes
(a constant's `LENGTH OF` operand, a TYPE clause's type-name, a SAME AS operand) is answered from the method first, exactly as
one its statements make: `DataBinder.ActiveScope` reads `CurrentMethodScope` (the statements' method, else the method whose data
binds), and the post-build passes read `ScopeOf` of the entry's root. A method's type-name is a local name (§2023:8.4.6.2.2;
§2023:13.18.27.3 SR4 bars GLOBAL there) found by `TypeNames.TypeDeclarationNamed` before its object's, and `AllTypeDecls` walks every
element's declarations for the whole-forest passes. The names join the class's maps before the method binds, so
the method's own data division resolves against the object's names and a later TYPE copy's members cannot leak to sibling methods.

## Spec corrections

> These four corrections are each verified against `specs/ISO_COBOL_2023.md` (ISO/IEC 1989:2023) with the
> line anchors below. The affected decisions/hard problems/edge cases carry matching CORRECTION notes.

1. **Method WORKING-STORAGE is ILLEGAL at EVERY edition (decision R62).** §2023:13.5.3 Syntax rule 1 (specs/ISO_COBOL_2023.md:16461): within a class definition the working-storage section may be specified only in a factory definition or an instance definition, "but not in a method definition"; nor in an interface definition. Corroborated by INVOKE SR 10 (:28443 — object WS exists but cannot be an INVOKE argument). Method definitions still take a full data division (§2023:10.6 :12818) — LOCAL-STORAGE + LINKAGE are the 2023-legal method storage; method-vs-object name shadowing per §2023:11.7.4 GR 5 (:13281). The live grammar still parses a full dataDivision inside methodDefinition (`Core/CobolOO.g4:43-49`), so the G7 EditionValidator must reject method WS at `--std 2023` with a versioned diagnostic; the D3 static-field mapping applies only in editions whose standard permits method WS. Current state: `OoDataBinder.BindMethodData` refuses a method WORKING-STORAGE SECTION with COBOL1519 at 2002, 2014 and 2023 alike (also under `--permissive`); Annex E.2 lists no 2023 removal of it (it does list EXIT METHOD's) and vendor documentation for earlier editions carries the same sentence, so the ban is original text (confidence medium-high; the 2002/2014 texts were not obtained). There is no registry row and no edition window.
2. **EXIT METHOD was REMOVED in 2023.** §2023:14.9.14.2 has exactly four EXIT formats — simple EXIT / EXIT PROGRAM [RAISING] (archaic) / EXIT PERFORM [CYCLE] / EXIT PARAGRAPH|SECTION — no METHOD or FUNCTION alternative (specs/ISO_COBOL_2023.md:27346-27381); Annex E.2 explicitly lists "EXIT METHOD statement" (:49034) and "EXIT FUNCTION statement" (:49036) among removals since the previous standard. In 2023 methods terminate via GOBACK or by falling out of the procedure division. The shared grammar still accepts `EXIT METHOD [RAISING]` (`Core/CobolControlFlow.g4:213`) — edition-gate it: a method-return synonym at 2002/2014, a removed-feature diagnostic at 2023.
3. **INVOKE has NO ON EXCEPTION phrase (in ANY spec surface designed here).** The §2023:14.9.23.2 general format is exactly `INVOKE {class|identifier} {method} [USING …] [RETURNING identifier-4]` — no ON EXCEPTION / NOT ON EXCEPTION and no explicit scope terminator - Table 12 gives INVOKE none; `END-INVOKE` is not COBOL, has no lexer token and is an ordinary user word (decision R58) (specs/ISO_COBOL_2023.md:28376-28390). Failures surface as EC exception conditions instead: null receiver → EC-OO-NULL (GR 5, :28506); method not found / insufficient resources → EC-OO-METHOD (:28528) — routed through the EXISTING §2023:14.6.13 EC machinery (declaratives, >>TURN, EXCEPTION-* functions), never a handler phrase. This differs from CALL. The live grammar is already correct (invokeStatement has no exception alternative); the dead sketch `CobolParserOO.g4`'s `invokeOnException` must NOT be revived.
4. **ABSTRACT is NOT ISO.** A grep over the entire spec returns zero matches — ABSTRACT is not a reserved word, clause, or concept anywhere in ISO 1989:2023. CLASS-ID's only modifiers are `[AS literal-1] [IS FINAL] [INHERITS FROM …] [USING …]` (specs/ISO_COBOL_2023.md:12742-12744) — all four PARSE (`classIdParagraph`; D12), and a method definition's only attributes are `[OVERRIDE] [IS FINAL]` (plus the GET/SET PROPERTY selector form, :12798-12821). Any "ABSTRACT class" notion is a vendor extension (Micro Focus/IBM) and must not appear as ISO surface in this design.

## Version gating (G1 — four compilers in one)

The ENTIRE OO subsystem (CLASS-ID/FACTORY/OBJECT/METHOD-ID, INVOKE, USAGE OBJECT REFERENCE, SELF/SUPER, the standard class BASE (New / FactoryObject), INTERFACE-ID/IMPLEMENTS, SET … TO object-reference, repository CLASS entries) is introduced in COBOL-2002 and present in 2014/2023. Every edition-varying construct carries TWO co-equal obligations: (1) the complete per-edition ISO-spec behavior in every edition that HAS it; (2) the correct DIAGNOSTIC in every edition that LACKS it (not-yet-introduced or removed). Tests (NIST etc.) only VERIFY; they never SCOPE. Concretely:
1. `--std 2002|2014|2023` → the full per-edition spec behavior designed in this doc.
2. `--std 85` → every OO construct is REJECTED with a specific edition diagnostic (e.g. "CLASS-ID requires COBOL-2002 or later; compiling as COBOL-1985"), NOT a generic syntax error. The live grammar already gates the parse with `{is2002()}?` predicates (CobolParserCore.g4: classDefinition in compilationGroup, the repository CLASS entry, invokeStatement, PD returningClause, BY VALUE args, SET-to-objectReference, GOBACK RETURNING); a diagnostic pass must map each gated rule to its versioned diagnostic so the version test matrix's negative corpus (`docs/VERSION_TEST_MATRIX_DESIGN.md` — the (construct × edition) matrix; Phase 0 done) can assert it.
3. Edition deltas WITHIN OO (2002→2014→2023) are gated by DialectLevel per `docs/VERSION_CHANGE_REFERENCE.md` (the 130-row edition-change checklist — 2002→2023 deltas ONLY; OO's own 2002 introduction has NO row there and derives from the 2002 standard) (e.g. row 97: FLAG-02 flagging of EC-PROGRAM TURN in elements that invoke methods, 2002→2014; row 15: external-item conformance-check ECs, 2014→2023) — never hard-coded to 2023.
Positive conformance tests live in `conformance:cases/*/oo_*`; the rejected-at-85 cases are matrix cases, never skipped.

## Decisions

### D1. One C# type per CLASS-ID; the driver PROGRAM stays the static `Program` class; the BINDER owns cross-type resolution and parameter/return conformance DIAGNOSTICS (backend-neutral, G4); Roslyn re-checks the rendered C# as a safety net only.

**Rationale.** The C#-native target's defining advantage: the byte model needed Mono.Cecil two-pass resolution (define all type+method signatures, then bodies) purely to bind cross-type INVOKE and emit callvirt; emitting C# source hands all of that to the C# compiler. The residual 'two-pass' is the BINDER's: pass-1 builds the class/method symbol table (class→method→{param modes,return type}); BoundInvoke then carries the chosen call form (new/virtual/base/static/dynamic) and per-arg marshal modes, so both backends (Roslyn now, CIL later — G4) render the same bound facts. A user-visible Roslyn CS error from emitted code is an emitter BUG (loud-failure invariant), never the user diagnostic surface. ISO §2023:9.3.6 runtime-class dispatch ≡ C# virtual dispatch exactly.

**Rejected alternatives.** Port the legacy per-instance-ProgramState model (instance `State` byte field + `ldarg.0;ldfld State`) — rejected by the OWNER-LOCKED no-byte-substrate rule and because it throws away Roslyn's free type-checking. Emit via Mono.Cecil like legacy — rejected: re-introduces the manual cross-type MethodDefinition registry the source target eliminates.

### D2. Introduce a `CobolObject` runtime base class; every emitted COBOL class is `class Foo : CobolObject` (or `: Base` when it INHERITS, whose own root is CobolObject — for the standard class BASE, the runtime `BASE : CobolObject`, D4).

**Rationale.** Gives a single reflection-free home for universal/dynamic dispatch (`__CobolInvoke`), object-identity/NULL/`IS class` semantics, and a future EC-OO surface — AOT/WASM-safe (no Type.GetType, no reflection).

**Rejected alternatives.** Derive each class straight from System.Object — rejected: universal-object-reference dispatch (`INVOKE U name`) and `obj IS Class` would then require reflection or a marker interface, defeating AOT safety. A marker interface ICobolObject instead of a base class — rejected: a base class can carry the default `__CobolInvoke` body and shared state; an interface cannot supply a default reflection-free dispatcher cleanly.

### D3. Storage-scope mapping: OBJECT-paragraph WORKING-STORAGE → INSTANCE fields; FACTORY WORKING-STORAGE → the factory object's fields; a METHOD has NO WORKING-STORAGE (§2023:13.5.3 SR1); METHOD LOCAL-STORAGE → C# locals (re-init per call); LINKAGE → method parameters. Method-local names shadow object data.

**Rationale.** ISO §2023:8.6.4 (persistence of automatic/initial/static internal items) fixes each scope's persistence: working-storage of an instance definition IS object data → "in each instance object of a given class, there is one copy of each static item" → per-instance object state; a method has no WORKING-STORAGE at any edition (§2023:13.5.3 SR1), so state shared across activations lives in the instance or factory definition; LOCAL-STORAGE items are automatic → "allocated and set to initial state each time the runtime element … is activated" → re-initialized on each entry (locals). §2023:11.7.4 GR5 makes a method-local name shadow the same name in object data.

**Rejected alternatives.** Make LOCAL-STORAGE static — rejected: LOCAL-STORAGE must re-init each activation.

**Spec correction #1 (final).** A method definition may NOT contain a working-storage section at ANY edition (§2023:13.5.3 SR 1, specs/ISO_COBOL_2023.md:16461; interfaces get none either); it is COBOL1519. The legal method storage is LOCAL-STORAGE (→ C# locals) + LINKAGE (→ parameters); OBJECT/FACTORY WS is unaffected. The data-division placement of EVERY class-body definition is ONE table, `Binding/OoDefinitionRules.cs` (definition kind × section, judged once per parsed definition): a method carries LOCAL-STORAGE and LINKAGE only (§2023:13.4.3, §2023:13.5.3, §2023:13.8.3, §2023:13.9.3 SR1 refuse FILE, WORKING-STORAGE, REPORT, SCREEN), a factory or instance definition carries everything BUT LOCAL-STORAGE (§2023:13.6.3 SR1) and LINKAGE (§2023:13.7.3 SR1) — all COBOL1519 (`DiagnosticCatalog.OoDataDivisionPlacement`), the DATA-division twin of `OoEnvironmentRules` (COBOL2644). (An earlier design mapped method WS to `private static` fields as a pre-2023 behavior; that mapping and its `method-working-storage-window` registry row were deleted.)

**Implementation.** D3 is realized: LOCAL-STORAGE → C# locals declared in the method entry (re-init per activation is the language semantics of a local declaration); LINKAGE → `ref` parameters copied into CAPTURABLE locals (see the D6/D8 notes for why locals, not raw params). A method WORKING-STORAGE SECTION draws COBOL1519 (its entries bind for recovery only). REDEFINES / OCCURS INDEXED / ODO / level-66 in method data are carried (M2-OO-1h); an EXTERNAL clause there is refused by the clause-placement screen unless the entry is a level 1 type declaration (§2023:13.18.22.3 SR1 admits it only in file description entries, level 1 working-storage entries and level 1 type declarations). The GLOBAL clause is refused in EVERY factory, instance and method definition (a method prototype included, §2023:10.6.1 NOTE) by the same table's walk: `OoDefinitionRules.Screen` finds each GLOBAL clause written in the definition's data division over `GlobalClauseSites` — the grammar rules that carry the clause, which are §2023:13.18.27.3 SR1's entry kinds (constant, data description, file description and report description entries) — and reports §2023:13.18.27.3 SR4 as COBOL1520 (`DiagnosticCatalog.GlobalInOoDefinition`). `OoDefinitionRulesDriftTests` holds `GlobalClauseSites` equal to the parser rules whose ATN matches the GLOBAL token, less the USE statement's GLOBAL phrase.

**BASED data and ADDRESS OF targets in class data.** ⛔ **Scope correction: `ADDRESS OF` an item of an OBJECT's or FACTORY's working-storage or file section is REFUSED (COBOL2784, §2023:8.4.3.11.3 SR1, second sentence).** What a class's own data does keep is the BASED item (ALLOCATE, SET ADDRESS OF based TO pointer) and the method's local-storage and linkage items as `ADDRESS OF` operands; the object/factory cell machinery below still backs a BASED root, but no `ADDRESS OF` sender names object data any more. §2023:13.16.3 SR16 admits the BASED clause in the working-storage, local-storage and linkage sections, which a factory and an instance definition have (a method has only local-storage and linkage), so a class's data is pointer-backed exactly like a program's: the ONE cell-backing forcer (`DataBinder.ForceStringCanonical`) re-bases each BASED root and each record named by a `SET … TO ADDRESS OF x` sender, and ONE renderer (`ObjectCellEmitter.PointerBackings`, shared with `ProgramEmitter`) declares the implicit pointer + deref cell + backing, or the addressable `StorageCell` + backing, in the type-half that owns the forest. Two class-unit specifics: (1) the ADDRESS-OF pre-scan walks each bound METHOD's procedure division (`OoDataBinder.BoundMethods` — the synthetic class unit has none of its own) and resolves every head in the method's own scope (§2023:11.7.4 GR5); (2) the member's STORAGE DURATION follows its section per D3 — object/factory WS → an instance member of that type-half; method LOCAL-STORAGE / non-formal LINKAGE → a per-ACTIVATION member: `EmitMethod` saves the activator's value, starts the activation fresh (a NULL pointer, §2023:13.18.5.4 GR2; a new cell seeded with the record's initial image, §2023:8.6.4) and restores it in the activation's `finally`, so a recursive INVOKE on the same object neither inherits nor clobbers its caller's address. They are members rather than C# locals because the method's dispatch is a local function and C# cannot capture a `ref` local (the backing is a `ref string` bridge). A method formal / RETURNING item named by `ADDRESS OF` IS forced like any other method LINKAGE root (method arm — §2023:8.4.3.11.3 SR1 admits a linkage-section item): its per-activation cell is seeded with the initial image, a PRESENT formal's argument is copied into it at entry and copied back out at exit, and the RETURNING item is delivered from it — through ONE composer, `MethodBoundary.Value` (copy-out and RETURNING) and its inverse `MethodCellFormalStore` (copy-in). A cell-backed item crosses as its IMAGE when `OoSignatureNodes.CrossingType` says `string` (a group, or an elementary item stored as its image), else as its typed value read through its window. Because the crossing is a boundary copy, the program path's boundary-copy limitation (INTERPROGRAM_DESIGN) applies: the address is the method cell's, not the invoker's argument's. The INVOKE site decodes a string-carried numeric RETURNING result through the receiver's own byte form (`NumericImagePlace`, §2023:14.8.3.3 — same PICTURE and USAGE), the same decode its BY REFERENCE copy-out always used. A PROPERTY accessor reads and writes its subject through the subject's PLACE, so a subject whose record is cell-backed (or a Tier-B REDEFINES window) has no field of its own and still works; §2023:13.16.3 SR21 (PROPERTY × BASED / TYPEDEF, COBOL2333) is asked of the entry's own clauses.

### D4. New is the STANDARD CLASS BASE's factory method (§2023:16.2 BaseFactoryInterface), not a method every class has; its creation step is the generated public ctor: base ctor chains first, then VALUE-initialize this class's own instance fields.

**The standard class BASE (§16).** §2023:16.1: "A standard class BASE shall be provided
by the implementation. It may be used as the root of a class hierarchy to provide standard object life-cycle
function. This use is not required". Its two interfaces, BaseInterface and BaseFactoryInterface (§2023:16.2), are built-in
interface symbols its two halves implement (`OoStandardClasses.BuildInterface`), the runtime's `IBaseInterface` and
`IBaseFactoryInterface`; a REPOSITORY interface-specifier finds them unless the group defines an interface of the name. Its implementation is the runtime pair `WiseOwl.Cobol.Runtime.Control.BASE` (object half —
BaseInterface's `FactoryObject`, §2023:16.2.2.2 GR1, a virtual `__FactoryObject()` returning the virtual
`__FactoryOfClass` every BASE-derived class overrides with its own singleton) and `__FACTORY_BASE` (factory half —
BaseFactoryInterface's `New`: the VIRTUAL body `CobolObject? __New()` wrapping the virtual `__Create()` every
BASE-derived factory overrides with `new C()`. ⛔ BOTH ARE CONCRETE, and `__FACTORY_BASE` declares the same
`__Instance` run-unit singleton every generated factory has: §2023:16.2.1.2 GR1 makes New on BASE's own
factory create an object, so `INVOKE BASE "NEW"` and `SET f TO BASE` are legal source and render as
`__FACTORY_BASE.__Instance.__New()` / `.__Instance` exactly like any class — one shape for every factory, no BASE arm
at an emit site; a generated factory with any superclass hides the accessor with `new`. Virtual because §2023:16.2 does not declare New FINAL: a
BASE subclass's `METHOD-ID. NEW OVERRIDE.` adopts `__New` as a C# `override` (§2023:11.7.3 SR3; its result type is the
universal one because §2023:16.2's `object reference active-class` returning item crosses the ABI as the universal type),
`INVOKE C "NEW"` then dispatches to it, `INVOKE SUPER "NEW"` inside it renders `base.__New()` (`InvokeForm.NewSuper`,
non-virtual like every SUPER call) and `INVOKE SELF "NEW"` stays virtual (`NewSelf`). `METHOD-ID. NEW.` without
OVERRIDE in a BASE subclass is §2023:11.7.3 SR4a (0837); outside BASE's hierarchy NEW is an ordinary factory method-name; an `OutOfMemoryException` there is §2023:16.2.1.2 GR2 — NULL, plus
EC-OO-RESOURCE through `RaiseIfEnabled(CheckedCondition.OoResource, …)` when checking for it is enabled). The names are the
emitted-type convention for the class-name BASE (sanitize + uppercase, behind `__FACTORY_`), so `INHERITS FROM BASE`,
`USAGE OBJECT REFERENCE BASE` and `FACTORY OF BASE` need no special case in the emitter.
In the binder, `OoStandardClasses.BuildBase` gives every compilation group an `OoClassSymbol` for BASE (`IsStandard`,
never in `OoClassTable.Classes`, no source) whose factory roster holds New and whose instance roster holds
FactoryObject, each with its §2023:16.2 signature as a real `OoMethodBinding` (`StandardMethod` marks them). It is reached
exactly like any class — through a REPOSITORY class-specifier (§2023:8.4.6.4; §2023:11.3.3 SR2; §2023:12.3.8.3 SR6 b) — and
`ObjectClassNames`' class lookup answers BASE with it only when no class of the group is DEFINED under that name (the §2023:12.3.8.4
GR6 implementor-defined choice). Methods then join a subclass's interfaces by ordinary §2023:9.3.9 inheritance, so
`INVOKE C "New"` resolves only when C inherits BASE; a class that does not has NO New, and naming it through any
receiver form is COBOL2448 citing the governing §2023:14.9.23.3 rule (SR3 class-name, SR4 a/c FACTORY OF, SR4 f/h
SELF/SUPER). New and FactoryObject are not inline-invocable: §2023:16.2 describes both returning items with ACTIVE-CLASS,
which §2023:8.4.3.4.3 SR4 excludes (COBOL2140). An invocation of either binds through `MethodActivationBinder.OoBindStandardInvoke`,
whose result description is the receiver's own class view (the named class ONLY for a class-name; the declared class
or ACTIVE-CLASS of a reference; ACTIVE-CLASS for SELF/SUPER) — that is what §2023:16.2's `active-class` means for it.

**Rationale.** C# already runs base-then-derived ctor order, which matches COBOL initialize-inherited-then-own-data;
§2023:16.2.1.2 GR1's "allocates storage for an object, initializes its instance data in accordance with 14.6.2.4" is
exactly `new C()`.

**Rejected alternatives.** A separate static `NEW()` factory method calling a parameterless ctor + an Initialize method (the legacy InitializeState shape) — rejected: redundant in C#; the ctor IS the initializer and field initializers + ctor body cover VALUE.

### D5. INVOKE call-form table: Class "New" RETURNING o → `o = null; o = (C?)__FACTORY_C.__Instance.__New()` (a FACTORY OF reference or SELF/SUPER in a factory method name the factory instead); obj "M" → `obj.M(args)` (virtual); SELF "M" → `this.M()`; SUPER "M" → `base.M()`; Class "M" (non-New) → the factory singleton's virtual member; dynamic/universal → `recv.__CobolInvoke(name,args)`, whose object-reference deliveries narrow through `CobolObject.NarrowUniversal` (a non-conforming class is EC-OO-UNIVERSAL, §2023:14.9.23.4 GR7c); NULL "M" → `CobolObject.RequireNonNull((CobolObject?)null)`, the one null-receiver guard, raising EC-OO-NULL. INVOKE NULL is legal source: §2023:14.9.23.3 SR1 asks only for an object reference, and §2023:8.4.3.7.3 SR2 makes NULL one that "is not a universal object reference", so literal-1 is required (SR4, SR7) but no SR4 a)–i) roster constrains it, BY CONTENT / BY VALUE stay legal (SR6 is the universal receiver's), and SR5 / SR18 have no formal to compare with. `InvokeBinder.OoBindNullInvoke` asks the syntax rules that read only the operand (SR9–SR17) and binds `BoundInvokeNull`, which carries nothing: §2023:14.9.23.4 GR5 terminates the statement before an argument crosses or a result is delivered. Its EC-OO-NULL row is its own in `StatementRaiseDeclarations.NodeKindRaises`; the inline form refuses NULL outright (§2023:8.4.3.4.3 SR2).

**Rationale.** Direct, idiomatic, statically-resolved (AOT-safe) for the literal-method 90% path; matches §2023:9.3.6 (object→instance/factory resolution, SUPER restricted search), §2023:8.4.3.8 (SELF virtual on runtime class, SUPER non-virtual).

**Rejected alternatives.** Route ALL invokes through a single `__CobolInvoke` string-switch (uniform but slow, unidiomatic, defeats Roslyn overload/type checks) — rejected; reserve __CobolInvoke only for the genuinely-dynamic cases. The legacy uniform `callvirt CobolProgramEntry.Invoke(ManagedPointer[])` ABI — rejected: not idiomatic C#, hides types from Roslyn.

### D6. Parameter passing: every formal crosses as its argument's CARRIER (`ManagedPointer<T>`), its AREA (`CellPointer?`) and a `bool` presence flag; BY REFERENCE → a VIEW over the argument itself plus the cell it lives in (§2023:14.2.3 GR8 — no copy-in, no copy-out); BY CONTENT / BY VALUE → a detached cell and no area; RETURNING → C# return value; OMITTED → a placeholder cell + the presence flag + the omitted-arg condition.

**⛔ The method ABI is one shape per formal: `ManagedPointer<T> carrier, CellPointer? area, bool omitted`.**
ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal parameter
occupies the same storage area as the argument." The carrier of a BY REFERENCE identifier argument is a view over the
argument (the typed INVOKE's arm chain states the read, `InvokeArgumentStore` the write; the universal switch views the
caller's LIVE `CobolInvokeArg` box; an argument whose characters stand in a cell or in a formal gives both lanes the
carrier a CALL gives it, `PlaceTree.CharactersCarrier`, so a part of the formal costs the part: `CobolInvokeArg.Characters`), and the area is the cell the argument lives in (every BY REFERENCE operand is claimed onto
a cell — `PtrBindBasedAndAddressablesPass`). In the body a RESIDENT formal (`LinkageBinder.FormalIsCarrierResident`, the
program arm's test) reads and writes through its carrier on every access — its access path is the carrier and its value step (`DataItem.ResidentCarrier`, `CarrierValueSegment`; rendered `__lnk{Uid}.Value`) — and an AREA
formal (group / REDEFINED / addressed / passed on BY REFERENCE) is described as a BASED item whose per-activation pointer `CobolArgAdapt.Area` sets to
the argument's area; only an argument with no area gives it a fresh cell, filled from the carrier and, BY REFERENCE, stored
back at return. A variable-length group formal is an area formal too: it is laid over an argument of the
same storage, its components numbered from the area's component ordinal (`CellPointer.DynBase`), and a fresh area is its
own seeded cell filled through the component carrier. A strongly-typed group with an object-reference or pointer leaf, fixed or variable-length
(`OoClassTable.LeafCarried` — no character image) crosses as its LEAF VECTOR; where one side lives in a cell (an area
formal, or a group claimed onto a cell because it is passed BY REFERENCE) the vector is composed and distributed member by
member through `PlaceCursor` (`PlaceTree.GroupLeaves` / `WriteGroupLeaves`), in its record struct's field order, so
the managed slots cross whole (no REDEFINES can sit inside such a type, §2023:13.18.44.3 SR14). The
argument's storage is identified ONCE, when the statement begins (§2023:14.6.4 7); §2023:14.9.23.4 GR7a: the binder's identification point, `BoundIdentify`, built by `PropertyAccessBinder.Identified`,
holds a cell-backed class's `StorageCell` in a statement-local, so a recursive activation that re-seats a method's
per-activation cell (LOCAL-STORAGE, §2023:8.6.4) or an area formal's data-address pointer cannot redirect a view that is still
another activation's formal — the CALL lane shares the mechanism. So `INVOKE O "M" USING G G` gives the method two
descriptions of ONE storage area. §2023:14.9.23.4 GR9: "If an
OMITTED phrase is specified or a trailing argument is omitted, the omitted-argument condition for that parameter
shall be true in the invoked method" — and a C# `ref T` has no omitted state, so the ABI carries one. It is
EVERY formal's, not only an OPTIONAL one's: §2023:8.8.4.8.4 GR1c makes omission transitive through a forwarded formal
whatever the receiving formal's own phrase, exactly as the program ABI's null carrier is (the rejected
alternative, a flag on OPTIONAL formals only, cannot carry that case). The flag is `OoFormal.OmittedFlag`
(`__omittedN`, positional and outside every word-derived family, so no `__formal_` `ParamName` can collide); `OoSignatureNodes` declares the pair and
`OoSignatureNodes.Parameters` states it for every caller — the typed INVOKE, the covariant adapter, the universal switch and the
PROPERTY setter — so signature and argument lists cannot drift. In the body an omitted formal's carrier is a placeholder
cell (an area formal's a blank cell whose pointer answers IsNull) and nothing is stored back; every REFERENCE to it (or to a subordinate) renders through
`OmittedFormal.Ref(ref local, __omittedN, Method, …)`, which raises EC-OO-ARG-OMITTED under checking (§2023:14.9.23.4
GR10; INTERPROGRAM_DESIGN's OMITTED paragraph holds the one mechanism for all three
element kinds). An accessor a PROPERTY clause generates has no formal of its own: its signature describes the SUBJECT of the clause,
which is the object's data and never omitted (`OoMethodSymbol.LinkageFormals` leaves it out). The universal switch admits `__a.Length` down to one past
the last non-OPTIONAL formal (§2023:14.8.2.1; §2023:9.3.6 match rule 1), reads `CobolInvokeArg.Omitted`, and exempts a
spelled OMITTED (descriptor `ActivationDescription.Omitted`) from the descriptor check against an OPTIONAL
formal only (§2023:9.3.6 match rule 3 b) — "no further checking is performed"). Binder side: `OoBindResolvedInvoke`
appends an explicit omitted `BoundInvokeArg` for each trailing OPTIONAL formal, and §2023:14.9.23.3 SR18 is
`COBOL2237`. Conformance: §2023:9.3.8.2.3 GR8 (OPTIONAL presence) is `OoConformance.OptionalMismatch`, read by
`MethodConformanceMismatches`. The presence fact itself is shared with the program ABI — see
INTERPROGRAM_DESIGN, `OmittedProbe`.

**§2023:9.3.8.2.3 per-method conformance is written ONCE — `OoConformance.MethodConformanceMismatches`** (rules 1–4,
5 covariant RETURNING, 6, 7 via `SignatureDifference`'s strongly-typed arm, 8, 9 RAISING via
`RaisingMismatches`, and the closing sentence's mutual-reference ban between the two RETURNING descriptions via
`ReturningCircularity` — the transitive closure over returning-item object references and a class's INHERITS /
IMPLEMENTS, distinct interfaces only; owner decision R63, CONFORMANCE.md D-OOCIRC), and it has
exactly three askers, each naming which side is interface-1 (and passing the names of interface-1 and interface-2): §2023:9.3.11 IMPLEMENTS
(`ValidateImplements` — the implementing class; COBOL0841), §2023:11.7.3 SR9 overrides (`ValidateOverrideSignatures`
— the overriding method; COBOL0829) and the interface relation (`InterfaceConformsTo` — GOBACK §2023:14.9.18.3 SR4b
/ EXIT §2023:14.9.14.3 SR5b). Rule 9 covers every element of interface-1's RAISING phrase: a) the same exception-name;
b) the same class or a superclass with the same FACTORY presence, or an interface the factory/instance object
implements (`ObjectReferenceFacts.ImplementsClosure`); c) the same interface or one it inherits. The override pass is not a
second hand-written copy of rules 1–6 and 8, and rule 9 is in neither;
no asker carries rule text of its own.

**A GROUP formal or RETURNING item crosses as its CHARACTER IMAGE, through THE ONE CHANNEL.** §2023:14.2.3 GR8 makes
a BY REFERENCE formal "occupy the same storage area as the argument" and §2023:14.9.23.4 GR8 delivers the RETURNING
item; Wise Owl COBOL realizes both through the generated `AsImage()`/`FromImage()` round trip. ⛔ `MethodEmitter` does
**not** spell that round trip itself — it routes every group crossing through `PlaceTree.GroupImage` /
`PlaceTree.WriteFullGroupImage`, the one reader and writer of a group's character image whatever its storage shape (a
consumer that called `AsImage()` itself would be wrong for a window), building the boundary root's `Place` with
`MethodEmitter.MethodRootPlace` because a method's LINKAGE/LOCAL roots are **locals** of the method body, not fields (D3). A Tier-B
REDEFINES canonical root is the exception handled before that call: its storage IS its character area local
(`MethodRedefinesBackingDecl`) at the **class** width, since a wider level-01 redefiner needs the full backing
(§2023:13.18.44.3 SR8), not the canonical view's width.

**§2023:14.9.23.3 SR13 is its own screen, ahead of the Tier-C posture.** A group INVOKE operand (identifier-3, -4 or -5,
typed or universal) with a subordinate ACTIVE-CLASS object reference is COBOL2728 (`InvokeOperandRules.ActiveClassSubordinateAdmitted`), so the rule — not a carrier — refuses it.

**The leaf-vector crossing: a strongly-typed group with no character image.** §2023:13.18.60.3 confines
a subordinate object reference to a strong type declaration, and §2023:14.8.2.2 / §2023:14.8.3.2 require the argument and the
formal (the two returning items) to be "of the same type". Such a group crosses a typed INVOKE as `object?[]`, the
vector of its record struct's PHYSICAL fields (`OoClassTable.LeafCarried` selects it, ahead of `StringCarried`, in
`OoSignatureNodes.CrossingType`; `RecordStructEmitter.LeafMembers` gives that struct and every struct nested in it `AsLeaves()` and
an instance `WithLeaves`; `PlaceTree.GroupLeaves` / `WriteGroupLeaves` are the one reader and writer): an elementary
field by value (an object reference as the reference), a fixed table as an array of its occurrences, a nested group by its own
vector, a dynamic-length item as its current content and a dynamic-capacity table as its current occurrences in its
element's form. **An entry's form is a function of the item's DESCRIPTION alone** (`LeafEntry`): the two sides of a crossing are two
records, and how each keeps a number (a native field, or the characters of its storage) is that record's own storage decision, which
the other side cannot know. A numeric or index item (`PicInfo.HasImageByteForm`) is therefore always its storage image, which a cell's
window reads directly and a native field encodes and decodes; every other item is its own element type. `WithLeaves` is an instance method because a dynamic-capacity table is recreated in the
RECEIVER's description (§2023:14.6.9.2; `CobolDynTable.Recreated`): its minimum, expected capacity and element seeds are the
receiving table's, which a vector cannot carry. BY REFERENCE copies back, BY CONTENT does not, RETURNING delivers it, and
a group MOVE between two groups of the type is the same vector (§2023:14.9.25.3 SR2). **Why a field-wise copy and not one
emitted struct per type declaration:** every `TYPE T` clone has its own `private record struct`, and two EQUIVALENT
type declarations in two source elements (§2023:8.5.3.1 — the program's `T` and the class's `T`) are two C# types that cannot
see each other, so a shared struct would serve only the same-element case and the cross-element case would still need a
conversion; the vector is the one carrier that works between any two of them, and it changes no other emission.
**The program ABI** (CALL / user function, `CobolArg`) carries such a group as its cell AREA: BY
REFERENCE the argument's own, BY CONTENT a detached copy (`CobolArgAdapt.ContentRecord`), RETURNING a store into the
receiver's area (`CobolArgAdapt.StoreReturnArea`); a variable-length one's components ride the same area
(`StorageCell.CopyArea` / `StoreArea`). Every operand that may cross so is in a cell: an item an activation names, a method's
RETURNING item among them (`PtrBindBasedAndAddressablesPass`), and every compiler temporary of such a description, so a property
reference, an inline invocation or a function-identifier written as an argument (`CompilerTemps.Create`). `ParameterConformance.CheckArgument` /
`ReturningCarrierResidue` refuse only storage no cell claim reaches, naming the carrier, after the rule has admitted it. Universal dispatch carries it: the caller boxes the same leaf vector, and the
run-time relations admit only an argument of the same type (§2023:8.5.2.1 category = type-name, §2023:8.5.3.1 identity).

**Tier-C posture at the method boundary.** A NON-strong group with a pointer leaf, or a variable-length group
(§2023:8.5.1.12.1) outside the current-extent carrier, has no character image (`DataItem.IsImageCapable`) and the crossing stages the documented Tier-C
loud (DESIGN §4.2) — it is never a backend compile error. That distinction is load-bearing: the bind
side (`OoDataBinder`) applies no image screen, and the description of such a group (`ActivationDescriptions.Of`, none)
is asked only when an INVOKE or an override/implements **pair** exists, so a method that is merely DECLARED must
still emit compilable C#. No code outside the generator spells `.AsImage()`/`.FromImage(` itself. Held by the golden
`pb177_method_group_boundary`, whose two never-invoked Tier-C methods are exactly this case.

**Rationale.** §2023:9.3.6 match-rule 3c requires a BY REFERENCE argument and its formal parameter to be the same class/category — so a real typed `ref` parameter is fully conformant; this is precisely why the C#-native target can use typed parameters instead of the legacy ManagedPointer[] byte ABI. RETURNING-as-return is the idiomatic and §2023:14.9.23.4 GR8-faithful mapping.

**Rejected alternatives.** Keep the ManagedPointer[] args ABI (legacy) for uniformity with CALL — rejected: byte-substrate-adjacent, unidiomatic, and unnecessary now that types are native. Box everything to object[] for all params — rejected: loses Roslyn type checking and adds boxing.

**Implementation.** Every formal is a `ref` parameter (uniform; the value-param-when-never-written polish is deferred — deciding it needs the body's write-set, which isn't known when signatures must exist). The load-bearing realizations:
1. **The conformance rule is selected by the EFFECTIVE passing mode.** The identical-description rule is **§2023:14.8.2.3.2, BY REFERENCE ONLY** (incl. SIGN representation via `PicInfo.SignKind`, carried in the description `ActivationDescriptions` builds, BLANK WHEN ZERO, JUSTIFIED; and the §2023:14.8.2.2 rule-1 GROUP-PREFIX allowance: a by-ref group formal may be SMALLER than the argument — the callee sees the leading positions, the write-back SPLICES the prefix and preserves the tail). **BY CONTENT** (explicit, SR-10 auto-CONTENT, and all literals) follows **§2023:14.8.2.3.3**: COMPUTE rules for numeric formals (ANY fixed-point numeric argument/literal — converted by rescale+truncate through the OWNER class's `internal` profile, qualified `{OWNER}._P_n`; the cross-class-profile rule), SET rules for object references — `OoConformance.ObjectRefAssignmentMismatch`, the ONE §2023:14.9.39.3 SR10/SR12/SR14 sender-into-receiver table, keyed on the RECEIVER's §2023:13.18.60.2 description (universal accepts anything; an interface receiver takes an implementing class or factory; an object-class receiver takes the same class or a subclass unless ONLY, with FACTORY presence invariant; an ACTIVE-CLASS receiver takes only ACTIVE-CLASS with the same FACTORY presence). §2023:9.3.8.2.3 GR5 shares the table with `activeClassSenderAdmitted: false` — its printed 5 b)/5 c) enumerate no ACTIVE-CLASS sender where SET SR10 c)/SR12 b) do, MOVE rules otherwise (pad/truncate; integer-display→alnum legal); §2023:9.3.6 rule 5 makes TRUNCATING literals conforming. **RETURNING delivery** follows §2023:14.8.3.3 rule 1 = SET rules (subclass results deliver into superclass-typed and universal receivers; C# 9+ covariant returns render override covariance, §2023:9.3.8.2.3 5a/5c2). A reference-modified argument is §2023:8.4.3.3.4 GR5/GR6's unique data item — its class, category and usage, no PICTURE clause — described by `ItemDescriptions.OfReferenceModification` (item 6).
2. **§2023:14.9.23.4 GR6a auto-CONTENT, decided before resolution**: a keyword-less identifier is BY REFERENCE only when it meets §2023:14.9.23.3 SR9 (a data item of the file, working-storage, local-storage or linkage section) and SR10 (not factory/instance object data) — `ParameterConformance.MeetsByReferenceRules`, the test CALL's GR9 a) asks too — and is otherwise resolved as a SENDING operand and passed BY CONTENT (callee writes invisible): object data, an object property (§2023:8.4.3.9.4's conceptual temporary — so only its GET runs), a report's PAGE-COUNTER, EXCEPTION-OBJECT. Explicit BY REFERENCE of object data is COBOL4269 (SR10 — the same code through a universal receiver, where SR6 makes every argument BY REFERENCE, and through NULL); a non-numeric literal-2 BY VALUE is COBOL4268 (SR16); of any other non-section item COBOL2452 (SR9 — an object property excepted, §2023:8.4.3.9.3 SR6). Every BY REFERENCE argument and the RETURNING item (typed and universal) also take the SR12 bit-alignment proof (COBOL2453) and the SR11 section rule. literal-2 binds through the ONE `LiteralOperandBinder.NonNumericLiteralOperand` mapping (alphanumeric, hexadecimal, national, boolean; a constant-name substitutes its literal, §2023:13.10.3 SR2), refuses a zero-length literal (SR17, COBOL2454), and takes the shared §2023:14.8.2.3.3 verdict; NULL is identifier-5 and crosses BY CONTENT into an object-reference formal. Through a UNIVERSAL receiver an ADDRESS-IDENTIFIER crosses as its pointer value under a class-pointer descriptor (`ActivationDescriptions.OfAddress` — the same restrictions a pointer ITEM's description carries: `Clauses`, a data-pointer's TYPE identity or a program-pointer's prototype NAME, and `ContentRestriction`, its prototype's signature class; `*` for none).
3. **Call-site lowering**: a plain field of matching storage passes `ref` DIRECTLY (subscripts evaluate once — GR7a for free); everything else is copy-in temp → `ref` temp → copy-out (BY REFERENCE identifiers only), groups crossing as character images, storage-form bridges via caller-side `FormatDisplay`/`ParseDisplay`/`NumericImagePlace`; float formals read the float value directly (never the scaled-integer path). **Emission order per GR8**: the call → the BY REFERENCE copy-outs → the RETURNING store into identifier-4 LAST.
4. **The crossing form is a function of the DESCRIPTION** (`ActivationCrossing.MethodCrossesAsCharacters`, `OoSignatureNodes.CrossingType`): a group, a string-category item and a fixed-point numeric item with a byte image (`PicInfo.HasImageByteForm`) cross as their characters (`ManagedPointer<string>`), a floating-point or index item crosses as its native carrier, and a pointer or object reference as its element type. How a source element STORES the item is its own affair (`StorageForm`: a reference-modified store, a redefinition, a PROPERTY subject, a figurative constant or an address taken all change it) and is never asked for a signature: a prototype, a superclass, a subclass, an activating element and the external repository hold the same description (§2023:9.3.8.2.3, §2023:14.8.2.3.2) and none of them knows the other's procedure division, so a signature that followed the storage would differ between two of them. The method converts between the two at its boundary, in one place (`MethodBoundary.NumericAs`: a native value to its byte image and back, `NumValue.ImageOfCarrier`/`NumValue.CarrierOfImage`), for the formals, the RETURNING item, the accessors of a PROPERTY clause and the argument the activating element forms. The box of a universal invocation (D-U6a) holds the same form, on both sides, so the item's bytes reach the formal, and come back from it, as they are: "the activated runtime element operates as if the formal parameter occupies the same storage area as the argument" (§2023:14.2.3 GR8), and content that is no number is content the method can test (§2023:8.8.4.4.4 GR3n; witness `wiseowl/cases/14.9.23-INVOKE/pb8492_universal_invoke_keeps_content`).
5. **Emitted-name safety**: a METHOD-ID named like its CLASS-ID is legal COBOL. A method is a source element of its own (§2023:10.5), its METHOD-ID declares its method-name there (§2023:8.4.6.5), and §2023:8.3.2.2's one-type-per-word rule binds only "Within a source element", so the binder keeps ONE §2023:8.3.2.2 census per method (`SourceElementScopes.CensusOf(OoMethodSymbol)`, entered by `OoDataBinder.EnterMethodDeclarations` for the method's data entries, its METHOD-ID and its procedure-names). §2023:8.3.2.2 says "used", and the object-class-names, interface-names and parameter-names a method references are declared by its CLASS, so the one class-name resolver (`ObjectClassNames.Lookup`) records each one it resolves in the referring element's census (`SourceElementScopes.RecordReferenceUse` into `SourceElementScopes.CensusOf`, the one census per source element, which a contained program's references reach too): a METHOD-ID spelled like its CLASS-ID stays legal until the method also references that class-name (`INVOKE X "NEW"`, a `USAGE OBJECT REFERENCE X` item), and then COBOL2692 refuses whichever of the declaration and the reference comes second (negatives `pb3132-method-id-spells-its-class-id-and-invokes-it`, `pb3132-method-paragraph-spells-a-class-it-references`, `pb3132-contained-program-paragraph-spells-a-class-it-references`). C# forbids a member named like its enclosing type (CS0542), so the method's SLOT renames to the prefix family `NamingConvention.ClassNamedMethodName` (`__method_X`): no COBOL word begins with `__` (§2023:8.3.2.1), whereas the `_M` suffix it replaced was also the identifier of a legal sibling method-name `X-M` (CS0111). The factory singleton class is the same kind of prefix, `__FACTORY_X`, never the suffix `X__FACTORY` that the class-name `X--FACTORY` spells. The object data and the instance methods share ONE emitted C# class (the factory data and the factory methods likewise), and a data-name spelled like a METHOD-ID of the same definition is legal for the same reason (the method-name is the method's source element's word), so the methods' C# names are reserved in the data's member scope before the data binds (`OoDataBinder.ReserveClassMemberNames`): the private data field takes the distinct name (`PQ_2`), never a second member `PQ` (CS0102; golden `conformance:cases/_unassigned/pb2921_data_named_like_method`). The enclosing C# type's own name is reserved there too, since an object data-name may spell the CLASS-ID (the class definition's word): the field never takes the type's name (CS0542; golden `conformance:cases/_unassigned/pb3154_half_data_named_like_class_words`). A SLOT is every method C# requires to share one member name: an override chain (C# overrides by name) with every interface prototype a member of it implements (C# implements implicitly by name). `OverrideResolver.NameMethodSlots` names each slot once, after `ResolveOverrides` has marked every override and before any INVOKE binds: the word of its first non-overriding method (a standard method's runtime name when the slot holds one), renamed to `__method_X` when ANY type declaring a member of the slot (an instance class, a factory class, an interface) spells it, and followed by the digest of the descriptions of its parameters and returning item when it has any (`NamingConvention.DescribedMethodName`, DESIGN-external-repository §15.4). So a subclass named like an inherited method overrides it, a class implements a prototype spelled like the class, and an interface declares a prototype spelled like the interface (which retired the COBOL4213 restriction and fixed the CS0535 the implementation arm drew; golden `9.3.6-Method-invocation/pb3342_slot_named_like_its_class`). BASE's FactoryObject is `__FactoryObject` in the runtime for the same reason `New` is `__New`: a class named FactoryObject may override it. Numeric profiles emit `internal` so CONTENT conversions qualify them cross-class.
The procedure-division header's BY phrases parse and CARRY on a method: `OoDataBinder.BindMethodData` binds its header through the ONE header binding the program arm also calls (`ProcedureHeaderBinder.Bind`), which threads the using-phrase mode across the formals (§2023:14.2.3 GR4, transitive until the other phrase) into `OoFormal.ByValue`, asks the ONE header screen (`ProcedureHeaderScreen.ByValueClass`, §2023:14.2.2 SR2, COBOL1553). A BY VALUE formal crosses the method ABI exactly as a BY REFERENCE one does (the typed `ref` plus the omitted flag): the activator hands a DETACHED temporary and the method skips the copy-out (§2023:14.2.3 GR10), so there is no second C# signature. `InvocationArgumentBinder` takes the argument's mode from the formal when the formal is BY VALUE (§2023:14.9.23.4 GR6b), refuses SR5 a)/b) from both sides, asks SR16 (a literal) and SR15 (an identifier's class, COBOL2741), and binds a BY VALUE argument through the BY CONTENT arms (§2023:14.8.2.3.3 covers both) — the INVOKE and inline forms alike. Unlike the header's phrases and CALL Format 1's (§2023:14.9.4.4 GR5), an INVOKE argument's BY phrase is NOT transitive: the §2023:14.9.23.2 figure repeats `[BY phrase] operand` as one unit, so `InvocationArg.OfInvokeArgument` reads each argument alone and a keyword-less one takes its mode from its formal (§2023:14.9.23.3 SR14, §2023:14.9.23.4 GR6, witness `pb5465_invoke_by_phrase_not_transitive`). A universal invocation passes every argument BY REFERENCE (SR6), so a method with a BY VALUE formal never matches it (§2023:9.3.6 match rule 3 a); the `__CobolInvoke` case breaks to EC-OO-METHOD). `MethodConformanceMismatches` compares the passing mode per formal pair (§2023:9.3.8.2.3 GR1). A PROGRAM or FUNCTION BY VALUE formal, floating-point included, is carried by the program ABI. The fixed-point⇄float BY CONTENT conversion IS carried on the INVOKE lane, as on CALL (`InvokeArgumentEmitter.IsFloatLanding` over `FloatResultant`), and every storage-less BY CONTENT sender — a numeric literal, an arithmetic expression, a boolean value — is described as the sender it is (`ActivationDescriptions.OfValue`) and asked ONE verdict, `ParameterConformance.ContentConformanceReason` over the run-time relation's `CallArgumentViolation` (§2023:14.8.2.3.3 rule 2 in its order: 2 b) SET for an index formal, 2 a) COMPUTE, 2 c) length only, 2 d) MOVE), by the INVOKE, CALL and function lanes alike (D6 item 7); a numeric literal or an arithmetic expression into a non-numeric elementary formal crosses as the formal's MOVE record (`ElementaryMoveConverter.Convert`) on both the INVOKE and CALL carriers: rule 2 d) takes the argument's VALUE as the MOVE's sending operand (kb/Work PB1936), so an expression is a numeric sender on Table 16's NONINTEGER row (admitted into a numeric-edited formal and edited, refused into an alphanumeric or national one), refused into a group formal (no character image for §2023:14.9.25.4 GR4's copy) and into a class-pointer or object-reference formal (no SET format sends a value); a reference-modified argument whose length is a run-time value crosses BY REFERENCE into a group formal (item 6, D-RM1 a)). OMITTED and OPTIONAL are carried (the pair above). The one-entry / one-relation redesign of argument conformance across CALL, function, typed and universal INVOKE is one relation (item 7 below).

6. **One relation, read at two times.** §2023:14.9.23.4 GR7b locates the
   method for EVERY INVOKE by §2023:9.3.6's match; conformance is asked of a typed receiver at compile time (§2023:14.9.23.3 SR5c,
   §2023:14.8.1) and of a universal one at run time (GR7 c)). The typed lane therefore asks the universal switch's two relations
   over the SAME descriptions `Oo/ActivationDescriptions` builds for the box (`OfPlace`, `OfFormal`), through ONE binder
   entry, `InvocationArgumentVerdicts.ByReferenceArgumentVerdict`: `ActivationMatch.MatchViolation` (the match's description half —
   rules 3 a)-c), 3 d) 1.-3., 3 e), null or the reason; `Matches` is it plus the ACTIVE-CLASS value half, which the typed
   lane answers statically by §2023:14.8.2.3.2 rule 4 with `invokedWith`) and
   `ArgumentConformance.ParameterViolation` (§2023:14.8.2.2's group rules; GR7 c)'s ANY LENGTH ban bans the bound METHOD's
   description, not a pair, so it is the universal switch's unconditional stop and never the typed lane's). The verdict has TWO
   halves, because the two rules differ in kind: what the typed lane REFUSES is SR5c's conformance alone (a syntax rule), and
   what it cannot RUN is the match (a general rule of execution). A pair that matches is refused when `ParameterViolation`
   finds a residue; a pair that does not match is refused when `ArgumentConformance.NonMatchingParameterViolation` says so —
   §2023:14.8.2.1 sends two elementary items to §2023:14.8.2.3.2, whose rules are the match's own identities (so the
   non-match is the refusal), and a pair with a group on either side to §2023:14.8.2.2, whose rule 1 admits an alphanumeric
   group opposite an elementary alphanumeric item of no fewer bytes, a pair 3 e) never matches. Such a pair is legal source:
  it compiles with the advisory COBOL9508, and the statement raises EC-OO-METHOD in place of the
   activation (`BoundInvoke.NoMatch`; `InvokeEmitter.EmitInstanceInvoke` asks GR5's null test, then
   `ActivationMatch.NoMatchingMethod`), the universal switch's answer for the same pair, when no other method of the name matches
   ("Method resolution" below). `--conformance-checking off`
   (§2023:4.2.2) suppresses the refusal half alone: the match is a run-time rule, so a nonconforming invocation compiled
   with the checking off raises EC-OO-METHOD too. The same split covers the other match rules:
   `InvocationArgumentVerdicts.ContentArgumentVerdict` asks a BY CONTENT / BY VALUE argument's §2023:14.8.2.3.3 conformance and then rules 4 / 5
   c)–d) (`ActivationMatch.ContentMatchViolation`, the SET or MOVE validity), and `OoBindResolvedInvoke` asks rule 1 (the
   count, RETURNING on both sides or neither) and rules 6 / 7 (`ActivationMatch.ReturningMatches`) as
   `BoundInvoke.InvocationNoMatch`. A pair the match admits and the conformance does not (compiled only with the checking off)
   crosses by the MOVE the match proved valid (docs/conformance D-NONCONFORMING-ACTIVATION). A BY CONTENT
   argument is moved through `ElementaryMoveConverter.Convert` with the method owner's numeric profile (`receiverProfile`). A
   returning item is received unchanged into a temporary of its own description (`BoundInvoke.ReturningVia`), then moved to
   identifier-4. The relation's reasons cite the
   chapter's clauses as the edition in force numbers them (§2002:14.7.1, §2014:14.8.1, §2023:14.8.2), and every rule of another chapter a
   reason cross-references (the type equivalence, variable-length groups, NULL, the group MOVE, the SET rules, arithmetic expressions, the
   universal INVOKE's ANY LENGTH ban) likewise, a rule COBOL-2002 lacks at the edition that introduced it: `ConformanceClauses` is the one table,
   the binding model chooses the edition's (`ConformanceChapter.Of`, over `EditionInfo.Choose`), the binder passes it and the generated case names its field (`ConformanceClauses.Field`), the
   COBOL-2002 name-bound relation is §2002's by definition, and a caller that names none (the run-time CALL lane, which has no edition)
   cites §2023. A BY REFERENCE INVOKE argument has NO second comparator; a reference-modified argument BY CONTENT takes
   §2023:14.8.2.3.3's MOVE rules like any operand (§2023:9.3.6 4) d)). This item is the INVOKE step of item 7, whose pair mode
   (override, implements, property, RETURNING) asks `ActivationSignature.InterfaceDifference` or `SignatureDifference` (item 7) over the same
   descriptions. What the one relation settles by
   construction: a reference-modified argument is §2023:8.4.3.3.4 GR6's elementary item, described as a whole item `PIC X(n)`, `N(n)`, `A(n)` or
   `1(n)` of its category, usage and length n is and with no other clause (`OfReferenceModification`, `ActivationDescription.Slice`; docs/conformance D-RM1). So `X(1:5)` matches a
   `PIC X(5)` and a `PIC X ANY LENGTH` formal, a bit or national slice matches a bit or national group of its number of positions, and a slice opposite an
   alphanumeric group is the next pair; a slice whose length is a run-time value has no length at compile time, so the typed lane refuses it into a formal of a fixed length
   (`ActivationClauses.SameLength` is the one answer for every rule that asks for the same length) and the universal lane compares its evaluated length. Whether a length is a run-time value is one fact of
   the description, `ActivationDescription.PositionsAreMaximum`, for such a slice and for a whole DYNAMIC LENGTH or ANY LENGTH item alike (D-RM1 (f)). A whole
   `PIC X(n)`, or a slice, into a group formal of no more bytes conforms (§2023:14.8.2.2 SR1) and does not match (3 e)), so it raises
   EC-OO-METHOD on both lanes (golden `9.3.6-Method-invocation/pb7491_typed_group_argument_no_match`) and COBOL9508 says at compile time what to do; a bit / national group is "described with PICTURE 1(m) / N(m)" (§2023:13.18.29.4 GR1b /
   GR2 b)), so its description carries that picture's clauses: it matches an elementary bit / national item of its
   length (§2023:14.8.2.3.2 "Additionally" b) / c)) on both lanes, and no group of another length (EC-OO-METHOD, not
   EC-OO-UNIVERSAL); a slice whose length is a run-time value takes
   §2023:14.8.2.2 SR1 at compile time on its MAXIMUM extent (docs/CONFORMANCE.md D-RM1, the occurs-depending model of
   §2023:14.8.2.2) — identifier-1's bound, `RefModPlace.MaximumInnerPositions`: its static positions, a DYNAMIC LENGTH
   item's §2023:8.5.1.10.1 maximum size, and for an ANY LENGTH item, whose description fixes none (§2023:13.18.2.4 GR1b), the
   carrier's ceiling, which every group formal fits — and the evaluated length at the boundary (a reference-modified RETURNING
   item is described by the same `OfPlace` on every lane, so it is measured as the slice it is) — on
   the universal lane through the box's evaluated description (EC-OO-UNIVERSAL when it is shorter than the formal), on
   the typed lane through the carrier: such a slice states its storage AREA with its evaluated length
   (`ArgumentFacts.AreaNode` over `PlaceTree.SlicePositions`, `CellPointer.Extent`), so a group formal is laid over a slice
   at least as long as itself and holds a SHORTER one padded to the formal's width, the write-back splicing through the
   slice, truncated to it; the 3 e) ANY LENGTH item is read through §2023:14.8.2.3.2
   "Additionally" d)/e) on BOTH lanes (`ActivationDescription.AnyLengthClauses`: the argument compared as if it were
   described with ANY LENGTH — only the length is relaxed), so a `PIC X(4)` argument matches a `PIC X ANY LENGTH` formal
   and, through a universal receiver, is then refused by GR7 c) (EC-OO-UNIVERSAL), and so does a slice. The CALL lane's §2023:14.8.2.3.2 rule 2 d) and §2023:14.8.3.3
   5) arms read the same any-length form (`SameClausesAtFormalLength`), so an ANY LENGTH formal or
   sending item relaxes the length and nothing else on every lane. Both lanes
   quote the relation's refusal, so a refusal spells each description as its entry does and never as its identity key:
   `ActivationDescription.Clauses` is the 3 e) identity (compared), `ClausePhrases` the same clauses as phrases
   (`PICTURE 9(6)`, `USAGE POINTER TO T-REC`, `DECIMAL-POINT IS COMMA`; never compared), built beside it by
   `ItemDescriptions.ElementaryClauses`, and `ActivationClauses.ClauseDifference` names the phrases one side has
   and the other lacks. `InvocationArgumentVerdicts` holds no comparator of its own: its BY REFERENCE entry asks the two relations
   and names no `RefModPlace`, and no `if` of `InvocationArgumentBinder` branches on one, so the binder's entry
   and the relation agree over every elementary, reference-modified and ANY LENGTH pair; the rows for slices compile to their
   verdicts, and a refusal carries no identity key. Goldens:
   `conformance:cases/_unassigned/pb2077_refmod_argument_both_lanes`,
   `conformance:cases/9.3.6-Method-invocation/pb7491_typed_group_argument_no_match` (and its COBOL-2002 twin
   `14.8.22@2002-INVOKE-STATEMENT/pb7491_typed_group_argument_by_name`) and the negatives
   `pb9146-invoke-slice-of-run-time-length`, `pb2077-refmod-shorter-than-group-formal`.

7. **The relation family is the ONLY conformance comparator, at bind time as at run time (CALL, function, typed and universal INVOKE).** The standard writes the description identity once — §2023:9.3.5.3's eight clauses — and asks it from five
   places: the method match (§2023:9.3.6 3) e)), prototyped activations (§2023:14.8.2.3.2 rule 2, imported by §2023:14.9.4.3 SR25,
   §2023:8.4.3.2.3 SR13 and §2023:14.9.23.3 SR5c), interface conformance (§2023:9.3.8.2.3 GR3), OVERRIDE (§2023:11.7.3 SR3) and a
   prototype against its definition (§2023:13.7.3 SR2). The compiler writes it ONCE too: `ActivationDescriptions` builds the
   description (the `Clauses` key through `PictureClauseIdentity`, the ONE builder of that key; a `GroupAtom` carries
   each leaf's category and clauses, so a group's subordinate layout is part of the description), and
   `Runtime/Control` holds every relation over it, one type per relation — `ActivationMatch`
   (`Matches` / `MatchViolation` / `ReturningMatches`, §2023:9.3.6), `ArgumentConformance` (`ParameterViolation` for a
   method, `CallArgumentViolation` for a program or function: rule 1's length or rule 2's identity, §2023:14.8.2.3.3's SET /
   COMPUTE / MOVE regime, §2023:14.8.2.2), `ReturningConformance` (`ReturningViolation` for a method, `CallReturningViolation`
   for a program or function, §2023:14.8.3), `ActivationSignature` (`SignatureDifference`, the symmetric identity of §2023:9.3.8.2.3 rules 2, 3, 6 and 7, which §2023:11.7.3 SR9, §2023:9.3.11, §2023:8.4.3.9.3 SR7 and §2023:13.7.3
   SR2 import; null when the two are the same description; and `InterfaceDifference`, which the override, IMPLEMENTS and interface
   checks ask: that identity, but for two variable-length groups the last sentence of §2023:9.3.8.2.3, that they are compatible and every variable-length
   data item corresponds to one, `GroupCompatibility.UnpairedTable`. The sentence asks no length, so two such groups whose last fixed run differs in
   length conform, and a dynamic-capacity table opposite a fixed or OCCURS DEPENDING table (whatever its elements hold), or beyond the other group's end, does not), and the identities and statement validities more than one of
   them reads (`MoveViolation`, `MaySet`, the clause and object-reference identities, the §2023:8.5.1.12 walk) are the
   internal `ActivationClauses`, one copy each. `ParameterConformance.CheckArgument`
   is the ONE bind-time entry: CALL Format 2, a function reference and INVOKE build the argument's description
   (`OfCallArgument` / `OfPlace` / `OfValue`, the §2023:14.9.4.4 GR8 reduction written once) and the formal's, and ask
   `CallArgumentViolation` (program, function) or `MatchViolation` then `ParameterViolation`
   (method — the match first, §2023:14.9.23.4 GR7b); the returning arm asks the returning relations. Pair mode —
   `MethodConformanceMismatches` (override, implements, interface) asks `InterfaceDifference` through
   `OoConformance.InterfaceConformanceDifference`; the property accessor check and
   `PrototypeSignatures` (§2023:13.7.3 SR2), whose rules list no clauses, ask `OoConformance.DescriptionDifference`, which adds
   the SYNCHRONIZED clause and a group's subordinate entries; it and the variable-length MOVE element test ask `SignatureDifference` through
   ONE entry, `OoConformance.SignatureDifference(DataItem, DataItem, …)`, which describes both items with
   `ActivationDescriptions.Of` (an item with no description is the same as nothing). There is NO
   `DataItem` comparator: `OoConformance.DescriptionMismatch`, `ContentMismatch`, `ContentValueMismatch`, the literal
   arms and the rest of the family do not exist (CLAUDE.md rule 4: no shim survives; §2023:8.5.3.1's structural
   walk, `StrongTypeModel.SameElementaryLayout`, is a different rule and stays — see the design correction below). The
   PARSE-TREE half of §2023:14.9.4.4 GR8 / §2023:14.9.23.4 GR4 (which node an argument's identifier or literal landed in) is one
   reduction too, `ActivationArguments.Reduce`, asked by every CALL spelling and every INVOKE argument. Every activation lane asks
   `CheckArgument`, every description field is read by a relation, and no member outside the builder reads two
   `DataItem`s' picture, usage, ANY LENGTH or category against each other. Two relations would diverge: a reference-modified argument BY
   REFERENCE would run into a prototyped CALL's, a function's and a typed INVOKE's `PIC X(5)` formal, and a whole `PIC X(4)`
   would run into a typed INVOKE group formal, while the universal lane refuses each — one rule in two currencies.
   **Where it stands.** Built: the typed INVOKE BY REFERENCE step (item 6);
   `ParameterConformance.CheckArgument`'s BY REFERENCE arm asks `CallArgumentViolation` (rule 2: every activation that
   entry serves has a program-specifier, the NESTED phrase or is a function) over `ActivationDescriptions.OfPlace` /
   `Of`, so a slice BY REFERENCE into a prototyped program's, a NESTED program's or a function's elementary or ANY
   LENGTH formal is refused as on the INVOKE lanes; `ReturningConformanceReason` asks `CallReturningViolation` for every
   pair but two object references (§2023:14.8.3.3 rule 1's SET table, unchanged); `ActivationDescriptions.Of` describes a
   level-66 THROUGH alias as the alphanumeric group §2023:13.18.45.4 GR2 makes it; `ReferenceGroupViolation` applies
   §2023:14.8.2.2 SR1 to a fixed group opposite a variable-length one in the pair lengths §2023:8.5.1.12.3 gives (the walk's
   `GroupCharTally`); and the `DataItem` comparator is pair mode only. The
   BY CONTENT / BY VALUE arm: `ParameterConformance.ContentConformanceReason` — asked by CALL, a function and every
   INVOKE argument shape (identifier, literal-2, figurative, boolean value, arithmetic expression) — describes the
   argument (`OfCallArgument` / `OfValue`) and asks `CallArgumentViolation`, and `OoConformance.ContentMismatch`,
   `MoveContentMismatch`, `ContentValueMismatch`, the two literal arms and the `ContentValue` input type are deleted.
   ⚠ DESIGN CORRECTION: two object references BY CONTENT stay with the class table
   (`OoConformance.ObjectReferenceContentMismatch`), as the returning arm's pair does: the compile-time SET reads the
   class facts AS A PAIR (`ObjectReferenceFacts.SetOperands`, a parameterized class's formal standing for the most favourable
   actual) and an ACTIVE-CLASS formal's alternatives are conditions on the invocation, which no
   description carries. The relation gained what the bind-time copy had and it lacked — §2023:14.8.2.2's strongly-typed
   sentence in BY CONTENT mode (`StrongTypeViolation`, both modes), §2023:14.9.25.3 SR6 / SR7 for a figurative argument
   (`MoveValidity.FigurativeRefusal`, the one copy the compiler's MOVE chain asks too; an ALL literal of boolean
   characters is `ActivationCategory.FigurativeBoolean`), and a MOVE refusal that names its rule (`MoveViolation`) —
   and the bind-time copy's one refusal the standard does not make is gone (a group argument BY CONTENT into a numeric
   formal: §2023:14.8.2.2 SR2's MOVE admits it). The GR8 reduction is written once (`ActivationArguments.Reduce`);
   a keyword-less CALL argument is reduced before its shape is dispatched, so a sole identifier is passed BY REFERENCE
   (§2023:14.9.4.4 GR9 a) 1.). Pair mode is OUTSIDE the prototype signature classification, in the relation:
   `MethodConformanceMismatches` (every formal and a non-object RETURNING), the property accessors (through
   `DescriptionDifference`) and `MoveBinder.ElementMovesOf` ask `OoConformance.SignatureDifference`, and an object-reference description carries
   `ObjectNameIsParameter` (a skeleton's parameter-name; §2023:9.3.8.2.4 makes its identity each expansion's
   question, so a pair that turns on it is admitted, `ActivationSignature.TurnsOnParameterName`). The relation
   settled one difference the comparator carried from §2023:14.8.2.2 SR1's activation reading: a 4-byte alphanumeric group
   and a `PIC X(4)` were "the same description" at equal width, so such an override, IMPLEMENTS pair or property
   compiled, where §2023:9.3.8.2.3 GR3 refuses it (a group has no PICTURE clause; §2023:8.4.3.9.3 SR7 likewise). A bit /
   national group stays the same description as the elementary `PIC 1(m)` / `N(m)` item of its usage (§2023:13.18.29.4 GR1
   b) / GR2 b)); two fixed groups are the same description at the same length, two variable-length groups when
   compatible at the same collapsed length (§2023:9.3.5.3 GR7 keeps a variable-length group apart from a fixed one).
   **A signature is compared as TEXT; a pointer formal is its TO phrase.** A restricted program- or
   function-pointer's description is its USAGE clause — `Clauses`, the TO phrase by the folded externalized name of the
   prototype it names, and the same inside a strong group's `StrongType` key (docs/CONFORMANCE.md D-RP1) — for every
   asker, `PrototypeSignatures.Same` included (§2023:8.13: the signature is "the description of the parameters"; §2023:13.7.3 SR2).
   So no description reads another prototype's signature, and "the same signature" needs no fixed point: two prototypes
   that name each other are two signatures. The signature also holds "type declarations required for the description of
   parameters" (§2023:8.13), and a TYPED restricted pointer formal's type declaration is a conformance fact (§2023:14.8.2.3.2's BY
   REFERENCE "of the same type", §2023:8.5.3.1's same type-name), so `PrototypeSignatures.SameDescription` compares its
   `ActivationDescription.PointerType` too (null for an untyped `FUNCTION-POINTER TO` formal) and `DescriptionKey` keys it:
   a prototype `USING TYPE T1` and a definition `USING TYPE T9`, both `TO Q1`, are two signatures. The pair-mode relation does not read it, since §2023:9.3.8.2.3 GR3 / 6 list only the clauses. What a
   pointer may CONTAIN (`DataItem.PointerRestrictionIdentity`, read as
   `ActivationDescription.ContentRestriction` by the SET relation alone) is the identity of its prototype's signature,
   `PrototypeSignatures.Identity`, stamped by `PrototypeSignatures.StampContentRestrictions` once every forest's pointers
   name their prototypes. (No partition refinement makes mutually naming prototypes one
   class: under D-RP1 it would admit a prototype `USING TO Q1` for a definition `USING TO Q2` whose formal a
   caller checked against the prototype could not pass BY REFERENCE.) `PrototypeSignatures.Same` asks
   `OoConformance.DescriptionDifference` per formal and returning item (with BY VALUE and OPTIONAL) under plain identity
   equality, so there is no `DataItem` comparator family (`DescriptionMismatch`, `StrongTypeMismatch`,
   `AsIfElementaryGroupMismatch`, `CategoryArmMismatch`, `PictureClauseIdentity.Mismatch` / `MismatchAtAnyLength`,
   `ObjectRefDescriptor.SameDescriptionAs` / `TurnsOnFormal` are deleted); the conformance
   layer (`Oo/`, the verb binders, the prototype signatures) compares no two items' description facts. Asking
   the relation changed one prototype verdict: a
   bit / national group is the elementary `PIC 1(m)` / `N(m)` item §2023:13.18.29.4 GR1b / GR2 b) treat it as, so a
   prototype's bit group matches a definition's `PIC 1(m) USAGE BIT` (the comparator refused every group opposite an
   elementary item) — and, for the same reason, two bit (or two national) groups of one length match whatever their
   subordinate split, because the subordinate-layout half below is asked only of two groups that are NOT bit or
   national groups. That keeps "the same signature" an EQUIVALENCE, which its key (`PrototypeSignatures.SignatureKey`)
   relies on: had
   two bit groups still compared their split, `PIC 1(8)` would equal a 4+4 and a 2+6 bit group that differed from each
   other (golden `conformance:cases/_unassigned/pb3101_bit_group_signature_equivalence`).
   **⚠ DESIGN CORRECTION: `GroupAtom` does NOT gain each leaf's identity.** §2023:13.7.3 SR2's subordinate-layout
   half for two groups (a group's description is its subordinate entries) is §2023:8.5.3.1's structural
   relation — each elementary item at the same relative position, of the same length, with the same essential clauses —
   which lives once, in `StrongTypeModel` (`SameElementaryLayout`, the walk type-declaration equivalence and its
   `TypeIdentityKey` use), and `PrototypeSignatures.SameDescription` asks it beside the relation. Copying those
   characteristics into the run-time `GroupAtom` would write §2023:8.5.3.1 a second time, in the runtime, and carry it into
   every generated group atom for a question only the compiler asks. §2023:9.3.8.2.3 GR3 names clauses a group does not
   carry, so the pair-mode relation compares two fixed groups by length, and only §2023:13.7.3 SR2,
   whose "match the description" a group's subordinate entries answer, asks the layout.
   Goldens: `conformance:cases/_unassigned/pb3101_activation_lanes_one_relation`, `conformance:cases/14.8.2.3.3-Elementary-items-passed-by-content-or/pb3101_content_one_relation`,
   `conformance:cases/_unassigned/pb3101_pair_mode_one_relation`; negatives `pb9146-prototype-slice-of-numeric-into-numeric`,
   `pb9146-function-slice-of-run-time-length`, `pb9146-nested-slice-of-other-length`, `pb3127-nested-any-length-clause-differs`,
   `pb3101-content-zero-into-alphabetic`, `pb3101-content-space-into-boolean`,
   `pb3101-property-accessors-group-and-elementary`; for the reduction, `conformance:cases/14.9.4-CALL/pb613_gr8_one_reduction` and
   negative `pb613-bare-literal-by-value-formal`.

### D7. Method attributes: instance methods are `virtual` by default; OVERRIDE→`override`; FINAL→`sealed override` (FINAL root → non-virtual); FACTORY methods → `virtual`/`override` members of the per-class FACTORY SINGLETON class, NEVER C# `static` (factory invocation dispatches on the runtime factory class, §2023:9.3.6, and SELF-in-factory is polymorphic, §2023:8.4.3.8.4 GR2 — statics cannot express either). Never emit C# `new`/method-hiding.

**Rationale.** §2023:9.3.6 dispatch is always on the runtime class → virtual by default. §2023:11.7.3 SR4a makes redefining a base signature WITHOUT OVERRIDE a compile error, so COBOL never expresses C# hiding. A method of the same name and another method resolution signature is legal without the phrase and takes the C# slot all the same; what an invocation runs is then "Method resolution"'s answer, not the slot's.

**Rejected alternatives.** Emit non-virtual methods and only mark virtual when overridden somewhere — rejected: requires whole-program analysis to know if a class is ever subclassed and breaks separate compilation; virtual-by-default matches the spec directly.

**CORRECTION (Spec corrections #4).** ABSTRACT is NOT ISO (zero occurrences in the whole spec; CLASS-ID modifiers are only AS/FINAL/INHERITS/USING, :12742-12744; method attributes only OVERRIDE and [IS] FINAL, :12798-12821). ABSTRACT (and STATIC/visibility attributes) are vendor extensions — out of the ISO surface; FACTORY methods emit as `virtual`/`override` members of the FACTORY SINGLETON class (§2023:11.4; brief D11 — NOT C# statics: SELF-in-factory dispatches on the runtime factory, SR4f/GR2), never via a method attribute. If a vendor-dialect ABSTRACT is ever wanted it is a dialect-gated extension, never default 2023 surface.

**Implementation (OVERRIDE/FINAL).** The attributes are live: `METHOD-ID … [OVERRIDE] [IS FINAL]` + `CLASS-ID … [IS FINAL]` parse (spec order; the OVERRIDE token via the XOR-recipe — user word at 85, 0901 ≥2002), and STRICT §2023:11.7 is enforced at pass-1: SR4a redefinition-without-OVERRIDE = **0837** through the ONE `EditionContext.Removed` policy seam (error strict; warning + the name-match inference under `--permissive` — the documented migration leniency); SR3 OVERRIDE-without-a-base-method = **0838** (from 2014 the base method has the same signature: both rules are then asked by `OverrideResolver.CheckSignatures`, once every formal is described); override of a FINAL method (§2023:11.7.3 SR3 second sentence, §2023:11.7.4 GR3) = **0839**; INHERITS FROM a FINAL class (§2023:11.3.3 SR5, §2023:11.3.4 GR3) is an INHERITS-clause rule = **2791** (one descriptor per rule). Both rosters (instance + factory) take identical rules. Emission is the TOTAL D7 table: override → `override` (`sealed override` when itself FINAL in a non-sealed class); FINAL root method or ANY fresh slot in a FINAL class → NON-virtual; FINAL class → `sealed` (both type halves — the generated `__Create` of a sealed factory is an `override`, never a fresh `virtual`: a `virtual` member in a `sealed` type is Roslyn **CS0549** on emitted code, the trap the table exists for, guarded by the oo_override_final golden). SR2/SR8 (no attributes in method PROTOTYPES) is enforced by the interface machinery (see below).

**Implementation (INTERFACE-ID / IMPLEMENTS / PROPERTY).** INTERFACE-ID (§2023:11.5/§2023:11.6) is live end-to-end.
GRAMMAR: `interfaceDefinition` (an alternative of `compilationGroup`, superset-parsed and introduction-gated post-bind
by OoConstructGate.CheckInterfaceDefinition; INTERFACE_ID token; interface INHERITS
repetition supported — C#-native, the deliberate asymmetry with single class inheritance), the
`implementsClause` in both FACTORY/OBJECT paragraphs, `methodPropertySelector` on METHOD-ID, the
`propertyClause` in dataDescriptionClause, and the REPOSITORY INTERFACE/PROPERTY specifiers. WORDS:
GET/PROPERTY/INTERFACE are §2023:8.9-reserved 2002+ via the XOR recipe (user words at 85, 0901 ≥2002);
IMPLEMENTS is §2023:8.10 CONTEXT-SENSITIVE (spec :10853) — a user word at EVERY edition, token + cobolWord but
NEVER CheckedTokenTypes. The VALUE clause needed a loop guard (both the valueItem list AND the
multi-operand `valueClauseOperand+` item): at 2002+ PROPERTY terminates a VALUE clause — reserved, never a
constant-name operand — else `VALUE 100 PROPERTY.` swallows the clause. PASS-1: interfaces build FIRST
(OoInterfaceSymbol; prototypes via TryAddPrototype; one descriptor per rule — 0820 one class/interface
namespace §2023:8.4.6.4/§2023:8.3.2.2, 4212 §2023:11.7.3 SR2/SR8 no prototype attributes, 0822 a second prototype of one name
(A.4.10 item 3), §2023:10.6.2 SR4 header-only + LINKAGE-only data division); prototype LINKAGE binds through the SAME OoDataBinder.BindMethodData machinery
(`OoBindInterfaceData`), so ValidateImplements compares RESOLVED descriptions. CONFORMANCE: the
§2023:9.3.11-via-§2023:9.3.8.2.3 pass over the §2023:11.8.4 GR2 closure (`ImplementsClosure`: direct + interface-INHERITed
+ class-INHERITed, cycle-safe; instance and factory sides separately) is BINDER-authoritative = **0841**,
because the C# projection is insufficient in BOTH directions: PIC 9(4) and 9(8) formals both emit
`ManagedPointer<string>` (Roslyn under-rejects — the identical-description rules 2/3 live only in `SignatureDifference`),
and C# forbids the covariant interface-implementation returns that rules 5a/5c2 PERMIT (Roslyn
over-rejects — cured by `AdapterPairs` → explicit interface implementations
`PROTO_RET IFACE.M(…) => (PROTO_RET)this.M(…);` as headerExtras on the instance half; the cast is what rule 5 a)
needs when the implementation's RETURNING item is INTERFACE-typed and the prototype's universal — an interface type has
no implicit conversion to the universal class, CS0266). An overriding method's
member has the return type of the root of its override chain (`OoSignatureNodes.ReturnProjection`): C# has no covariant spelling for a
result that crosses as an INTERFACE (CS0508), and a later class may add a method of the name that returns another subclass ("Method resolution"). The
method converts at the `return`, and the adapter pair is asked of the root's type (every
`ObjectRefKind` has an IMPLEMENTS and an OVERRIDE leg in `pb1499_interface_return_covariance` and `pb7811_interface_return_covariance`). EMISSION: `public interface
IFOO : <the interfaces its INHERITS names>` with FieldEmitter statics (numeric profiles + group structs — C# 8+ interface statics, so
cross-unit CONTENT conversions qualify `{IFACE}._P_n`) + the prototypes' signatures through the ONE
`OoSignatureNodes` builder (shared with class methods and adapters — the no-drift rule); the instance base
list joins Implements with all that each inherits (`OoClassSymbol.ListedInterfaces`); the factory half takes
FactoryImplements (the factory SINGLETON classes make factory IMPLEMENTS emittable, not validate-only).
A REPEATED interface-name in either IMPLEMENTS clause is legal and absorbed into the set:
§2023:11.8.3 / §2023:11.4.3 carry no repetition rule, unlike §2023:11.3.3 SR7 and §2023:11.6.3 SR6 for the two INHERITS clauses.
INTERFACE INHERITS (CONFORMANCE.md D-INH1): SR6 is keyed on the WRITTEN interface-name (two REPOSITORY aliases
of one externalized interface are one base); `OverrideResolver.CheckPrototypes` compares a declared prototype with each of its name in
`OoInterfaceSymbol.InheritedClosure()`: the same method resolution signature is refused (§2023:11.7.3 SR4b, COBOL2761; at 2002 the
same name), another one is legal and conforms (§2023:11.7.3 SR9, §2023:9.3.10, COBOL0829), and is the one the interface presents,
emitted as a hiding member; §2023:11.6.3 SR5 is `OoConformance.ValidateInterfaceInheritance`
(after the formals bind): a name inherited from several interfaces, which the interface does not declare, needs ONE inherited prototype that conforms to the rest,
recorded as the interface's presentation (`ChooseInheritedPrototype`) — `AllPrototypes()` and the IMPLEMENTS pass read it,
and `EmitInterfaceUnit` declares it as a hiding `new` member of the C# interface (two base-interface members of one name
are ambiguous at every call, CS0121).
RECEIVERS: an interface-typed `USAGE OBJECT REFERENCE IFOO` is legal (0813 accepts interfaces,
§2023:13.18.60.2); INVOKE through it resolves over `AllPrototypes()` (§2023:14.9.23.3 SR4e; 0825 on a miss) and emits
static C# interface dispatch behind the same GR5 null guard; `ObjectRefAssignmentMismatch` carries the
interface branch (class→implemented-interface via the closure; interface→inherited-interface) and ALL
NEW/RETURNING/argument paths route through it. The §2023:14.9.39.3 SR8 / SR10 / SR12 / SR14 table itself is the runtime's
`ObjectReferenceSet.Refusal` over two `ObjectReferenceOperand`s: the compiler builds each operand's
class facts from its class table (`ObjectReferenceFacts.SetOperand` — the class and its ancestors, the §2023:11.8.4 GR2 implements
closure, an interface and the interfaces it inherits) and the run time reads the same facts from the
`ActivationDescription`s that cross a universal INVOKE or a CALL located at run time, so the two phases ask ONE table. PROPERTY (§2023:13.18.42) DECLARATIONS are LIVE: the clause
synthesizes accessors per GR1/GR2 under the PINNED §2023:11.7.4 GR1a names `__GET_<P>`/`__SET_<P>` — the
"clone" of the subject description is the SUBJECT DataItem itself (identical by construction), and the
emitter renders DIRECT field bodies (`=> subject;` / `{ subject = __V; }`) — observably identical to the
spec's implicit-MOVE methods; WITH NO GET/SET suppresses a side; FINAL carries. Explicit
`METHOD-ID. GET|SET PROPERTY p` methods join the roster under the SAME pinned names (real bodies), so
override/0829/implements machinery applies to accessors UNCHANGED. ⛔ **OVERRIDE / FINAL RESOLVE OVER COMPLETE
ROSTERS**: the clause's accessors are "a method implicitly generated for a data item described with
the PROPERTY clause" (§2023:8.4.3.9.1), i.e. superclass methods like any other, and WHICH entries carry the clause is a fact
of the BOUND data (a SAME AS entry is "as though the data description identified by data-name-1 had been coded in
place", §2023:13.18.49.4 GR1) — so `OverrideResolver.ResolveOverrides` (OVERRIDE marking, §2023:11.7.3 SR3 / SR4 a), FINAL, and
§2023:13.18.42.3 SR4 by property-name over the base chain) runs ONCE, in `CompilationGroupBinder`, after every class's data has
bound and before any signature is compared. It does not run inside `OoClassTableBuilder.Build`, before any clause accessor
exists: an OVERRIDE of one would be refused 0838, a FINAL one could be redefined, and SR4 would depend on source order. The
accessor rules each have one home: §2023:11.7.3 SR5 (an explicit accessor for a data-name carrying ANY PROPERTY clause, WITH
NO GET / NO SET included) in `OoDataBinder.BindPropertyClauses`; §2023:11.7.3 SR6 / SR7 (the header — USING count, the
RETURNING phrase, an ACTIVE-CLASS formal or returning item) on the BOUND header in `OoDataBinder.BindMethodData`, for
instance, factory and interface-prototype accessors alike (COBOL2790); §2023:13.18.42.3 SR2/SR3/SR5/SR6
in `OoDataBinder.BindPropertyClauses` and SR4 in `ResolveOverrides` (COBOL2563), SR3's elementary half in the clause-placement
table's ElementaryOnly row (`CheckPictureRequiredPass`). `BindPropertyClauses` runs after `BindResolve`, once, over the COMPOSED
object data: a TYPE or SAME AS clause brings the PROPERTY clauses of the description it names (§2023:13.18.57.4 GR1, §2023:13.18.49.4
GR1), makes its subject a group and gives it a usage, so before the composition neither the property subjects nor any rule about
them can be read. Property REFERENCES (`P OF obj` — the §2023:8.4.3.9.4 GR1–GR3 implicit-INVOKE desugar with
BoundSequence + temps) are live, and their OBJECT is any identifier (§2023:8.4.3.1.2 Format 7 `property-name-1 OF
identifier-3`; §2023:8.4.3.1.3 SR1): `ObjectPropertyResolver.ResolveObjectProperty`
(`ObjectPropertyResolver.cs`) takes over at the resolution-failure chokepoint and SPLITS the chain — the head
word is the property-name, identifier-3 is the written reference less that word and its reference modifiers (§2023:8.4.3.1.4
GR1 a) qualifiers and subscripts before d) OF; g) the reference modifier last, on the property's value), and identifier-3
is resolved by the ORDINARY resolver, so a qualified, subscripted data name and a chained property (`NM OF NXT OF D`)
need no arm. What a word cannot spell is the grammar's `propertyObject` suffix (`OF SELF | SUPER | object-view |
function-identifier | NULL`), bound by `PropertyObjectBinder.OoBindPropertyObject` through the resolver's statement site (`IStatementSite.BindPropertyObject`):
SELF / SUPER / `object-class-name-1 OF SUPER` select the accessor exactly as an INVOKE through them selects a method
(the ONE `PredefinedObjectRules.OoPredefinedSearchRoot` — §2023:8.4.3.8.3 SR1/SR4, §2023:8.4.3.8.4 GR2–GR4) and invoke it on `this` / `base`
(`OoPendingPropertyOp.Form`). A method or accessor that only another superclass than object-class-name-1 has is legal source (§2023:14.9.23.3 SR4 h), i)
ask for a method "of a class inherited by" the class; §2023:8.4.3.9.3 SR3/SR4 for one in the object), and GR4's search does not find it: both are bound to that
method with `BoundInvoke.InvocationNoMatch`, warned of (COBOL9771) and raise EC-OO-METHOD where they run (`MethodSearchBinder.WarnMethodOfAnotherSuperclass`); a view or a function is bound to its temporary, whose evaluating pre-ops travel with the
property (`OoPendingPropertyOp.Prelude`) so they run before its GET. The pure PROBE (`ObjectPropertyResolver.IsObjectPropertyReference`,
asked by CALL / INVOKE for §2023:14.9.4.3 SR20's BY CONTENT omission and by a user function's argument manner) cannot bind a view's
conformance check or a function's activation, so it reads the object's DESCRIPTION instead and the committing arm reads it off the
temporary it bound: a view's last phrase, a function's RETURNING item (§2023:8.4.3.2.4 GR1, the function-prototype-name and the
function-pointer-name forms alike, `IntrinsicBinder.SignatureOf`). `K OF SUPER` is one spelling of two formats —
the qualified SUPER (K a class-name) and the property K of SUPER — decided by the symbol in ONE place,
`ObjectPropertyResolver.QualifiedSuperClass`; the qualified SUPER's only home is the invocation receiver, elsewhere §2023:8.4.3.8.3
SR3 (COBOL2900). Likewise `A OF G AS C` reads as the property A of a view and as a view of the qualified item
`A OF G`; the data reference wins the parse (GR1 c) before d)) and the resolver re-reads it as the view when `A OF G` is a
data name (`ViewOfQualifiedItem`; a receiving one is §2023:8.4.3.5.3 SR2, COBOL2871). §2023:8.4.3.9.3 SR2 (a universal
object, NULL, a computed non-object) is COBOL2918. Each reference's POLARITY (GR1 sending / GR2 receiving / GR3
both) is `BoundStores.StoreKindOf`, a TOTAL classification — a non-nullable answer from the exhaustive bound-statement
visitor — so every statement that can carry a property classifies it, the SET formats for object references,
pointers, program- and function-pointers and saved locales, ALLOCATE and FREE included (those
answered "outside the taxonomy" and the property was refused 0843 in every one, against §2023:8.4.3.9.3 SR5/SR6); STRING
INTO is a RECEIVING operand (§2023:14.9.43.3 SR10), so a WITH NO GET property is legal there, but it stores only the positions it
references (§2023:14.9.43.4 GR7: the rest "will contain data that was present before"), as does a store into a reference-modified
receiver (§2023:8.4.3.3.4 GR5: a subset). Both are `StoreKind.WriteInPart`: the GET runs first when the class has one (the kept
positions are the property's value), the SET after, and a missing GET is not refused (`BoundStores.Hit` notes a
store through a window once for every whole-receiver arm). The GET's PLACEMENT follows the reference's evaluation
window exactly as a function activation's does (§2023:8.8.4.13 GR2): a reference evaluated once per
statement is a statement-level pre-op, but one written in a per-evaluation window — a PERFORM UNTIL / VARYING
condition, a SEARCH WHEN, an EVALUATE object, a non-first AND, OR or XOR operand, a VARYING BY / AFTER FROM operand — is
drained by that window (`OperandEvaluationWindow.Mark` marks BOTH pending lists; `PropertyAccessBinder.OoDrainPropertyGets`) and fetched at
each evaluation, and not at all when a short-circuit never reaches it. Every such reference is sending, so the
window never needs the GR2 SET. A RECEIVING reference identifies ONE object (§2023:14.6.4 "Item identification is the process of identifying
a specific data item referenced by an identifier by evaluating all of that identifier's references", §2023:8.4.3.9.4 GR3): `PropertyAccessBinder.OoWrapPropertyOps`
evaluates identifier-3 once, with its Prelude, into an identified-object temporary (`CompilerTemps.ForIdentifiedObject`),
and both accessors invoke on that temporary, so the GET and the SET reach the same object however the statement changes
identifier-3's subscripts in between. WHERE the steps go is the statement's: a binder that places its receivers CLAIMS each
property receiver (`ProcedureBindState.ClaimInterleavedReceiver`), the wrap gives it a `ReceiverBracket` (the OPEN steps: the
identification; the FETCH steps: the GET, left out where the operation only stores, as the initial setting of a PERFORM VARYING property does, §2023:8.4.3.9.4 GR2; the CLOSE steps: the SET) under a `BoundReceiverBrackets` node, and `ReceiverBracketEmitter` places
it at one of two timings. IDENTIFIED AS IT IS STORED (`Receive` opens the bracket just before the receiver's store and closes
it just after): the arithmetic statements (§2023:14.7.7 GR4b, through `SizeErrorScope.GuardedStore`, skipping the SET for a
receiver whose store raised a size error), every MOVE built by `MoveBinder.BindMoveOf` — the written MOVE and the implicit
moves of READ / RETURN … INTO, ACCEPT FROM, UNSTRING INTO / DELIMITER IN and INITIALIZE (§2023:14.9.25.4 GR1) — SET Format 1
(§2023:14.9.39.4 GR2) and the pointer formats 7 to 10 (GR12, GR14, GR16, GR20), a PERFORM VARYING induction variable at each setting and augmenting store (§2023:14.9.28.4 GR12; the UNTIL
condition's next evaluation reads the new value) and the SEARCH VARYING item at each increment (§2023:14.9.37.4 GR3b).
IDENTIFIED AT THE STATEMENT'S START and SET with its store (`Identify` opens the brackets as the statement's first operation,
§2023:14.6.4 GR7; `Receive` or `Settle` closes each): STRING (INTO, POINTER), UNSTRING (every INTO / DELIMITER IN / COUNT IN,
POINTER, TALLYING) and CALL (each BY REFERENCE argument and the RETURNING item, §2023:14.9.4.4 GR3a, SET at a successful
return, OUTSIDE the activation's try: a condition the SET method raises arises after a successful call, which GR3 i) hands
to 14.6.13.1 and never to ON EXCEPTION; `CallPropertyReceiverPartitionTests`) — so the SET runs before the statement's
ON / NOT ON phrases, which may read the property. Every other statement keeps
the statement-level shape (the identification and GET before it, the SET after it), which IS §2023:14.6.4 GR7's identification
at the start for a statement without a phrase body that reads its own receiver: INSPECT (§2023:14.9.22.4 GR6), ACCEPT from a
device, INVOKE RETURNING (§2023:14.9.23.4 GR7a), SET Format 5 (GR9 states no per-receiver identification) and the pointer
formats. An unplaced bracket fails the compile, so an emitter that forgets its placement cannot drop a GET or a SET. INTERFACE PROPERTIES: §2023:11.7.2's METHOD-ID format is shared by
definitions and prototypes and §2023:11.7.4 GR6/GR7 make a GET/SET phrase a get/set property method, so an interface's
`METHOD-ID. GET|SET PROPERTY p` prototype joins its roster under the same pinned `__GET_<P>`/`__SET_<P>` name;
`ValidateImplements` pairs it with the class's accessor (explicit or clause-defined) by that roster key, the C#
interface declares the member, and `ObjectPropertyResolver.ResolveObjectProperty` resolves `p OF i` for an
interface-typed `i` over the interface's prototype closure (`AllPrototypes`) — the roster an INVOKE through `i`
resolves over — with the interface qualifying the formal statics (`OoPendingPropertyOp.InterfaceCsName`). REGISTRY: interface-definition-2002, repository-interface-2002,
repository-property-2002, implements-clause-2002, property-clause-2002, method-property-selector-2002
(the construct catalogue rows for the four independently-reachable gates; bind-time `ConstructRegistry.Check` gates —
the INTERFACE-ID unit at `OoClassTable`, both repository specifiers in `DataBinder`, the PROPERTY clause in the
`DataBinder` clause loop; the `VersionConformancePass` funnel at end state). GOLDENS: oo_interface (two classes
implementing one interface, polymorphic dispatch through an interface-typed reference), oo_interface_covariant
(the adapter, compile+run), oo_property, oo_property_methods.

### D8. GOBACK inside a METHOD returns from the method only; STOP RUN ends the run unit. Emit a method-return path (a `return`/labeled break out of the method's PC-dispatch loop) distinct from the `StopRun` exception.

**Rationale.** §2023:14.9.18.4 GR4 / method semantics: GOBACK in a method is a normal method return (control + any RETURNING value go back to the INVOKE site); STOP RUN (§2023:14.9.42) terminates the whole run unit. Fix in the BINDER (G4): STOP RUN → `BoundStopRun`; GOBACK in a method context → a distinct `BoundMethodReturn` (carrying the RETURNING item, if any); each backend renders its own form. This is the single decision that silently miscompiles if missed.

**Rejected alternatives.** Keep throwing StopRun and catch it at each method boundary — rejected: a caught StopRun loses the RETURNING value and is fragile across nested INVOKEs; an explicit method return is correct and idiomatic.

**Signal architecture.** STOP RUN and GOBACK are distinct signals: STOP → `BoundStop` (`Binding/Procedure/Verbs/ControlFlowBinder.cs`) → `throw new StopRun()` (`Lowering/StatementEmitter.cs`) unwinding to Main; GOBACK binds separately to `BoundGoback` → `TerminationNodes.Goback` (`Lowering/Verbs/TerminationNodes.cs`), which moves the RETURNING source, stages RAISING, and throws `ProgramReturn` — caught at the program's own `__Activate` (`Lowering/DispatchEmitter.cs`), never crossing a CALL boundary (ProgramReturn = the settled SSOT §18 #10 carrier, `src/WiseOwl.Cobol.Runtime/Control/ProgramTable.cs`). A method-context GOBACK becomes `BoundMethodReturn` (D8); EXIT METHOD is edition-dependent — a method-return synonym at 2002/2014, REMOVED in 2023 (**Spec corrections #2**, specs/ISO_COBOL_2023.md:27346-27381, :49034).

**Realization — the catch-at-entry form (chosen over the `return` form).** A method-context GOBACK executes inside however many NESTED bounded dispatch frames its out-of-line PERFORMs have stacked — a C# `return` exits ONE frame, resuming the outer PERFORM's loop (a silent wrong-control-flow miscompile; the test `OoSpineTests.MethodGoback_ReturnsFromMethodOnly_UnwindingNestedPerformFrames` reproduces exactly this shape). So the realization mirrors ProgramReturn precisely: `BoundMethodReturn` → `throw new MethodReturn()` (`src/WiseOwl.Cobol.Runtime/Control/MethodReturn.cs`), caught at the method's public entry — `try { __MDispatch(entry, last); } catch (MethodReturn) { }` (`Lowering/Verbs/MethodEmitter.cs`) — after which the entry returns the method's RETURNING item (the RETURNING LINKAGE local is the C# return value). The RETURNING value is NOT lost (the D8 rejection concerned conflation with StopRun, not the signal mechanism). STOP RUN inside a method deliberately stays `StopRun` — it must NOT be caught at the method boundary (§2023:14.9.42). EXIT METHOD binds to the same `BoundMethodReturn` in a method (`OoBindExitMethod`), 0827 outside one; its 2023 removal rides the `exit-method-window` registry row (0900 below 2002 / 0902 at 2023).

### D9. Defer parametric polymorphism (method overloading by signature); v1 requires unique method names per class.

**Rationale.** Parametric polymorphism is an OPTIONAL feature in ISO §2023:9.3.5.3 ('optional feature in this Working Draft International Standard'). COBOL resolves overloads by method-resolution-signature (PICTURE/USAGE/category, §2023:9.3.5.3) but C# resolves by .NET type — lossy: PIC 9(4) and PIC 9(8) both map to `long`, colliding in C#. No conformance/NIST OO program uses overloading (verified: every METHOD-ID name is unique within its class). Deferring is safe and spec-permitted.

**Rejected alternatives.** Name-mangle each method by its full COBOL resolution signature (e.g. M__9_4) to keep distinct C# methods — rejected for v1: unidiomatic output and unneeded by the corpus; keep as the documented escape hatch if a future program needs overloading.

### Method resolution: one search, asked at compile time and at run time

**The algorithm** (§2014:9.3.6 and §2023:9.3.6; the 2023 text adds only the ALIGNED clause to the clauses compared). An invocation binds
the method the class of the object at run time gives it: the factory half for a factory object, the instance half otherwise.

1. The method of the name in the class of the object, when it is an exact match.
2. Otherwise the first inherited class whose method is an exact match: each superclass in the order of the INHERITS phrase, and before the
   next one its own superclasses, each class once (`OoClassSymbol.Lineage`).
3. Otherwise the class of the object, when its method matches.
4. Otherwise the first inherited class, in the same order, whose method matches.
5. When an argument is a literal, 3 and 4 again without the no-truncation requirement.
6. Otherwise EC-OO-METHOD.

SUPER runs the same steps over a restricted set of classes (§2023:8.4.3.8.4 GR3, GR4). An interface is never searched: the object's class is.
For a reference described with an interface, the compiler asks which prototype of the name the invocation matches (`MethodRoster.Candidates`: the one the
interface presents, then every inherited one of another signature), because the interface "has all the method specifications" it inherits (§2023:9.3.10).
A match is match rules 1 to 7. An exact match adds the three criteria, and "a method invocation is considered to match exactly if all
parameters match exactly": an argument passed by reference or omitted always does, one passed by content or by value does when it is
described as its formal is, an alphanumeric, boolean or national literal counts as an item with no PICTURE clause (a group's description),
and a numeric literal as an unedited DISPLAY item of its digits, sign and decimal point. An alphanumeric, boolean or national literal is "equivalent to a data item
with no PICTURE clause and a VALUE clause that specifies that literal", an elementary item whose PICTURE clause is implied: X(n), 1(n) or N(n) (§2023:13.16.3 SR9), so
`"ABCD"` is an exact match of a `PIC X(4)` parameter and of no group (`ActivationDescriptions.OfLiteral`). The returning item takes part in the match, and in
the exactness only between two methods of one class.

COBOL-2002 asks the name alone (§2002:9.3.5): the class of the object, then the inherited classes in the same order. What the bound method's
description refuses is then EC-OO-UNIVERSAL, not a reason to search on (§2002:14.8.22.3 GR7c). `DialectBehavior.MethodResolutionBySignatureMatch`
is the switch.

What the text leaves open: "each inherited class upward in the hierarchy of inheritance" does not say whether a superclass's own superclasses
come before the next superclass; the depth-first reading is the documented one (docs/conformance 5/A.4.10 item 1). Two methods of one name
in ONE class (parametric polymorphism) is the optional facility the compiler declines (COBOL0822), so the preference among them is never asked.
The exact-match criteria are not part of that facility: they decide between classes.

**When a lineage has two methods of one name.** Two superclasses that each define it, or a subclass that declares one of another method
resolution signature. §2014:11.7.2 SR3 and §2023:11.7.3 SR3 give an OVERRIDE the signature of the method it overrides (the clauses of each
parameter and of the returning item, §2023:9.3.5.3 6)), so a returning item of a subclass, or a group opposite a `PIC X(n)`, is not an override
there: it is declared without the phrase (SR4 a)), conforms by SR9, and is a second method of the name. COBOL-2002 relates the two by name
(§2002:11.6.2 SR3). `OoMethodSymbol.ResolutionSignature` is the signature (`ItemDescriptions.SignatureOf`, null at 2002),
`OverrideResolver.CheckSignatures` the rule: COBOL0838 for an OVERRIDE with no method of its signature, COBOL0837 for a redefinition of the same
signature without the phrase, COBOL0839 for a method of the signature of an inherited FINAL one ("this method shall not be overridden", GR3; a method of
another signature overrides nothing).

**What can differ.** Two methods of one name that a class inherits from two superclasses can differ in everything, from COBOL-2014 on: §2002:11.2.2 SR7, which asked the class for a
method of its own, has no counterpart there, and resolution tells the two apart. Two that do not conform to each other are two CLR members ("Reaching the method"). Two methods of which one is
declared in a class below the other conform to each other (SR9), so their signatures can differ in two places only: a parameter
or a returning item that is an alphanumeric group in one and an elementary alphanumeric item in the other, which the conformance between interfaces compares by the same
clauses, and a returning item that is an object reference (rule 5's covariance). Both kinds of item cross as one C# type. `ItemDescriptions.KindOf` is the one
statement of the first: the method ABI (`OoMethodSymbol.ParameterKinds`, `ReturningVaries`) and the match with the other kind (`OfOtherKind`) ask it, and
`MethodSignatureKindSweepTests` holds it to the conformance rules and the signature over every pair of descriptions.

**One implementation.** `MethodRoster.Candidates` gives the methods an invocation can bind, in search order, less any that an earlier one is
matched alike (`OoMethodSymbol.IsMatchedAlike`): the match rules ask more than the clauses of the signature, the BY REFERENCE or BY VALUE phrase (rules 3 a), 4 a), 5 a)),
the OPTIONAL phrase (3 b), 4 b), 5 b)) and the length of a group that receives a literal (4 d), 5 d)), so two methods of one signature are one candidate only when
those agree too (`OoMethodSymbol.Slot`); `MethodRoster.Resolve` states the steps. Its askers:

- **A typed INVOKE, SELF, SUPER, an inline invocation and an object property** (`MethodSearchBinder.OoBindSearchedInvoke`, `MethodInvocation.Select`). The compiler
  binds the invocation against the method the described class resolves it to, which states what crosses; the class of the object, which may be compiled
  later and elsewhere, binds the method. The invocation carries what the match rules need of it (`InvocationMatch`, `Runtime/Control/MethodInvocation.cs`):
  for each argument whether it matches, and matches exactly, an elementary formal and a group one, and the description of its returning item. A class with
  several methods of the name selects among them by the steps above, and one with a single method asks whether it matches. COBOL9508 is the compile-time warning on
  each typed route: for an argument the described class's methods do not match, and, through an interface, for one that matches the prototype and no method
  of a class of the compilation that implements the interface (`MethodSearchBinder.WarnOfImplementers`; docs/CONFORMANCE.md D-GROUP-ELEMENTARY-MATCH).
- **A universal INVOKE** (`UniversalAnswers.Of`, `UniversalDispatchEmitter.CobolInvokeMembers`). Every argument is passed by reference, so each is an
  exact match and the first method that matches is the answer. The object's class asks its candidates in order in one switch section.

**Reaching the method.** A CLR member has one description (`MethodSignatureKey`, whose digest is part of its name). `OoMethodSymbol.Slot` is the member: the method-name, the half and the
digest of the method at the root of the override chain. Methods that conform to each other have one key and share one member, whatever their signatures (`OverrideOf` is that C# relation);
methods of one name that do not are members of two names, each inherited, overridden, copied and implemented for itself.

- **The class of the object chooses the member.** A call on the member the described class resolves to dispatches over that member's overrides only. An object of a class that inherits a method of
  another member too can resolve the invocation to that one ("it is the class of the actual object referenced at runtime that is used", §2023:9.3.6), and that class can be compiled after
  the statement. So the statement names no other class. It asks the object whether its class resolves the name by a search no one CLR member leads through (`CobolObject.ResolvesApart`, which each such
  class overrides from `OoClassSymbol.SearchedApart`). If not, which is the answer of every object whose class has one member of the name, the call is the CLR's own virtual dispatch. If so, the
  statement invokes by the name (`InvokeEmitter.EmitByClassOfObject`), through the switch a universal INVOKE goes to, `__CobolInvoke` of the object's class. The two arms evaluate the operands once each.
  An unqualified SUPER asks by a key of its own (`NamingConvention.SuperSearchKey`), for the restricted search in the runtime class (§2023:8.4.3.8.4 GR3). A reference to an object property asks the
  same question: its accessor is invoked "in accordance with the rules of the INVOKE statement" (§2023:8.4.3.9.4 GR1), and the description of temp-1 and temp-2 is the described class's.
- **An invocation by the name states its operands, not the parameters** (`BoundInvoke.ByName`, `CobolInvokeArg.Passed`, `CobolInvokeArg.Receiving`): the statement does not see the method. Each
  argument crosses with its description, by reference as a universal one's does, and by content or by value as the sending operand a CALL states to a program it does not see. The arm of the class
  asks `UniversalInvocation.BindsOneOfSeveral` whether the method matches in the step at hand (exact, then match, then a match that truncates a literal: `MethodMatchStep`), and lands each sending
  operand in its own parameter's record by the MOVE or SET the rules name (`MethodBoundary.Landed`, the adapters a program's formals are read through). The result returns by a MOVE when the
  item is described otherwise (match rule 7, `CobolInvokeArg.Deliver`). When no arm of a step binds, the class goes on to the next step (`CobolInvokeArg.Searched`), and the last raises EC-OO-METHOD.
- **One member returns one C# type.** Two methods of the same parameters that return object references of two classes have one key and one member. Where neither class conforms to the other, the member
  returns the objects of the first only (`OoConformance.MembersHoldResults`), so the class that inherits the two resolves the name apart, as it does for two members, and an invocation finds each by its
  returning item (match rule 6). The class interface of the second superclass is implemented there by an adapter (`InterfaceAdapterEmitter.ClassInterfaceAdapters`).

- **The member takes the invocation.** Every method whose name can have a second signature (`OoMethodSymbol.TakesInvocation`: an alphanumeric group or
  elementary parameter or returning item, or an object reference returned) has a last parameter `MethodInvocation? __invocation = null`, at every edition, so a class of one
  module extends a class of another. No invocation (a .NET caller, a class compiled at COBOL-2002, a call whose method is already bound) binds the first
  method in the order of the search. The runtime's member of a method of the standard class BASE takes none, and neither does any method that shares it
  (`OoMethodSymbol.HasRuntimeMember`): one that overrides BASE's, and a FactoryObject or New described as BASE's in a class that does not inherit BASE. Such a method has
  the runtime's member name and type in every class, because a class of any module may inherit it beside BASE (§2023:9.3.9) and has the two in one slot.
- **A class with several candidates** renders the slot as a selecting member (`MethodSlotEmitter.MethodSelector`): `MethodInvocation.Select` gives the position of
  the method bound, and the member calls that method's own body, its SUPER target ("SUPER: the selected method's body" below; `OoClassTable.ResolveSuperCalls` records it). The
  SUPER entries of a class select the same way over what each reaches. FINAL seals the slot only of a method that takes no invocation.
- **The member's return type** is that of the root of the override chain (`OoSignatureNodes.ReturnProjection`), because a later class may add a method that
  returns another subclass; the caller narrows the result to the class of the method it was bound to. An interface prototype of another type is
  implemented by an adapter.
- **A value that depends on the formal.** An argument passed by content is moved to the formal of the method bound, and a MOVE to a group differs from a MOVE to
  an elementary item for a sender that is not alphanumeric. Such an argument crosses as both values, and `MethodInvocation.Content` takes the one of the formal's
  kind once the method is bound.
- **The constant part** of an invocation, and the returning descriptions a class selects by, are fields of the module's `__MethodResolution` class
  (`MethodResolutionTable`), so an INVOKE in a loop allocates none.

**An interface is implemented by any method of the name that conforms to the prototype** (§2023:9.3.8.2.3, "there is a method in interface-1 with the same name
that satisfies the following conditions"): `OoConformance.ValidateImplements` asks the class's candidates in the order of the search. The interface's member is
the slot, which selects.

### D10. Universal/dynamic INVOKE → a virtual `object? __CobolInvoke(string name, object?[] args)` on CobolObject; each class overrides with a switch over its method roster.

**Rationale.** A method-name-in-a-data-item or a universal `object?` receiver cannot bind statically; a per-class generated switch is reflection-free and AOT/WASM-safe, and the literal-typed path stays the fast direct call.

**Rejected alternatives.** Reflection (MethodInfo.Invoke) — rejected: not AOT/WASM-safe, slow, and forbidden by the interop AOT rule. A global Dictionary<(Type,string),Delegate> — rejected: still needs runtime type lookup and is less debuggable than a per-class switch.

**Implementation.**
The signature is `void __CobolInvoke(string name, CobolInvokeArg[] args, CobolInvokeArg? returning)`:
the mutable `CobolInvokeArg.Value` is the SR6 BY-REFERENCE
write-back channel and its `Description` is the caller's `ActivationDescription` (runtime, `Control/ActivationDescription.cs`): shape, §2023:8.5.2 class and category, the §2023:9.3.6 3) e) clause identity, the LOCALE external identification,
ANY LENGTH, positions, the §2023:8.5.3.1 strong-type identity, the §2023:8.5.1.12 layout and signature, the object-reference
phrases and, on a formal, OPTIONAL and BY VALUE. The compiler builds every description in ONE place
(`Oo/ActivationDescriptions` — caller arguments and RETURNING in the binder, method formals and returning items as
`static readonly` fields of the class half, caller arguments and RETURNING as static fields of the module's `MethodResolutionTable`) and renders it through ONE node form (`ActivationDescriptionTree.Of`).
The same description crosses a CALL whose activated program the activating element holds no signature for
(`BoundaryItem.Description`, `ArgumentConformance.CallArgumentViolation` / `ReturningConformance.CallReturningViolation`;
INTERPROGRAM_DESIGN), which shares the §2023:14.8.2.2 group core and the §2023:14.8.3 returning core with this lane.
The generated case asks the standard's TWO relations of them (`ActivationMatch`, then `ArgumentConformance` / `ReturningConformance`), in the order §2023:14.9.23.4 GR7
prescribes:
- **GR7 b) — resolution: `ActivationMatch.Matches` / `ReturningMatches`.** §2023:9.3.6's match rules decide whether a
  method is BOUND at all: rule 1 (argument count, trailing OPTIONAL formals counting as equal; RETURNING present on both
  sides or neither), rule 3 for every argument (all BY REFERENCE: a BY VALUE formal never matches; an OMITTED argument
  needs an OPTIONAL formal; an object reference needs the 3 d) 1.–3. description, and for an ACTIVE-CLASS formal its
  VALUE must be an object of the class the method is invoked on, or that class's factory with FACTORY — 3 d) 4./5.,
  asked through `CobolObject.__InstanceClassType` / `__FactoryClassType`, which every emitted class half overrides; any
  other argument the same class and category, 3 c), and the same 3 e) clauses — a group carries none, so two groups
  match whatever their sizes and a group never matches an `X(n)`; a strongly-typed group's category is its type-name,
  §2023:8.5.2.1) and rules 6/7 for the RETURNING items, split on the invocation's item: an OBJECT REFERENCE, POINTER or
  INDEX one needs a method item that "may be a sending item in a SET statement" — the same SET class, and for a pointer
  §2023:14.9.39.3's restriction rules (SR19 both directions for a data-pointer, SR22 for a restricted program-pointer
  receiver, SR20 for a function-pointer) over the USAGE TO phrase the description carries — and every other one a
  method item that "may be a sending item in a MOVE statement": §2023:14.9.25.3 SR1, SR2 (strong type), SR8 (the
  fixed-width binary sender), SR9 (§2023:8.5.1.12) and SR10's Table 16, the last two read from the ONE copy both phases
  share, `Runtime/Values/MoveValidity` (the compiler's `MoveTable16` chain asks it through `Table16Operand.Heading`;
  each description carries its `Table16` heading and `BinaryWidth`). A MOVE-valid pair that §2023:14.8.3.3
  then refuses (a `9(4)` method item into a `9(8)`) is bound and raises EC-OO-UNIVERSAL under GR7 c); a MOVE-invalid
  one (a `9V99` into an `X(4)`) is not bound. A method that does not match is NOT bound: its case `break`s out of the switch into
  `base.__CobolInvoke`, the search continues up the INHERITS chain (§2023:9.3.6 2)/4)), and the CobolObject root sets
  EC-OO-METHOD (§2023:9.3.6 6)) — a declarative on EC-OO-METHOD selects it. The standard class BASE's New and FactoryObject
  match the same way (`StandardMethodCrossing.Binds`).
  **At `--std 2002` there is no match (`DialectBehavior.MethodResolutionBySignatureMatch`, VCR 7.134).**
  §2002:9.3.5 binds "a method with the method-name specified in the invocation" found in the class, and only a name found
  nowhere sets EC-OO-METHOD (§2002:14.8.22.3 GR7b), so the case does not `break` for a mismatch: the argument count, the
  RETURNING presence and every argument's pair are the violations of the one relation below, EC-OO-UNIVERSAL
  (§2002:14.8.22.3 GR7c, §2002:14.7), through `ArgumentConformance.NameBoundParameterViolation` (the BY REFERENCE
  conformance of §2002:14.7.1.1 and §2002:14.7.1.2.1 with the OPTIONAL and BY VALUE rules of §2002:14.8.22.2 SR17 and SR5a),
  and the typed lane asks the same relation at compile time (`InvocationArgumentVerdicts.ByReferenceArgumentVerdict`, §2002:14.8.22.2 SR5c). An
  alphanumeric ELEMENTARY formal opposite a larger alphanumeric group (§2002:14.7.1.1) is carried by
  `UniversalGroupCarrier.FixedView` like a smaller group formal. The standard class BASE's New and FactoryObject, which the
  runtime implements, are bound by the same rule. **The edition is the one of the unit that contains the INVOKE**, never the class's (docs/manual/separately-compiled-units.md):
  every arm of every `__CobolInvoke`, emitted or the runtime's, asks `UniversalInvocation.Binds`, which reads the edition of the running element (`ExceptionEngine.Edition`) before the
  method is entered. Below 2014 it binds by name and stops a
  §2002:14.7.1 / §2002:14.7.2 / §2002:14.7.2.2 violation as EC-OO-UNIVERSAL (checked) or with no condition (unchecked), so
  `INVOKE aFactoryObject "New" RETURNING typed` (the NOTE under §2002:16.1.2.1 GR1) runs New with checking off.
  An INVOKE a .NET host makes, whose edition nothing states, answers 2023. The root's EC-OO-METHOD message cites
  §2002:9.3.5 GRL2.2 below 2014.
- **GR7 c) — the bound method's conformance: `ArgumentConformance.ParameterViolation` / `ReturningConformance.ReturningViolation`.** An ANY
  LENGTH formal or returning item ("neither a formal parameter nor the returning item in the invoked method shall be
  described with the ANY LENGTH clause"), §2023:14.8.2.2 SR1 (a formal group no larger than the argument), the
  strong-type sentence (§2023:8.5.3.1 equivalence of the two declarations, `StrongTypeModel.TypeIdentityKey`), §2023:8.5.1.12
  compatibility of a variable-length pair (`GroupCompatibility.Walk` over the `GroupAtom` layouts both descriptions
  carry — the ONE walk the compiler's bind-time screens ask too; a fixed partner is that walk's other side,
  its record image a carrier in its own shape), §2023:14.8.2.3.2 "Additionally" b)/c) for bit / national groups, and §2023:14.8.3
  for the RETURNING pair (§2023:14.8.3.2's same length, §2023:14.8.3.3's clause identity, rule 1's SET table for an object
  reference). The two ACTIVE-CLASS arms depend on HOW the method was invoked and are the exception to the stop below.
 An ACTIVE-CLASS returning item is §2023:14.8.3.3 rule 2 b) 4. through a universal invoking reference: its
  sending operand is a UNIVERSAL object reference, so only a universal receiving item conforms
  (`ReturningConformance.ActiveClassReturningViolation`, asked by `UniversalInvocation.ActiveClassViolation` before the
  method runs — an emitted case with an ACTIVE-CLASS item, and BASE's New / FactoryObject). An ACTIVE-CLASS formal is
  §2023:14.8.2.3.2 rule 4: a) and b) admit only an invocation with SELF, SUPER, an ACTIVE-CLASS reference or that
  object-class-name (with ONLY), which a universal invoking reference never is, so an argument supplied for it cannot
  conform (`ArgumentConformance.ActiveClassFormalViolation`, asked by the same method for each such
  formal after the match bound the method and before it runs; an OMITTED argument has nothing to conform). Both proceed
  when checking is off: the delivery's class narrowing `CobolObject.NarrowUniversal` is the floor under the returning
  arm, and the formal arm's match (§2023:9.3.6 3) d) 4./5.) already required an object of the class the method runs on. The EC-OO-UNIVERSAL
  exception condition is set to exist WHEN checking for it is enabled in BOTH the activated method and the
  activating runtime element; the method invocation is then unsuccessful and control continues per GR7g through
  the §2023:14.6.13 EC machinery (declaratives / >>TURN), like every other EC. When checking is not enabled in both,
  EC-OO-UNIVERSAL is NOT set to exist, and what a nonconforming crossing does depends on the arm. Every arm but the
  two ACTIVE-CLASS ones (ANY LENGTH, §2023:14.8.2.2, strong type, §2023:8.5.1.12, the bit / national groups, §2023:14.8.3's returning
  pair) cannot proceed in a typed-native model, so the implementor's abnormal-termination surface applies
  (`CobolImplementorFatalException`, no EC name); the ACTIVE-CLASS formal and returning arms proceed unchecked.
- **GR7 d) — the external items (every INVOKE form, typed and universal, and PROPERTY accessors).** A method has
  no external items of its own (§2023:13.4.3 SR1 keeps FILE SECTION out of a method; a method WORKING-STORAGE EXTERNAL
  item is refused), so its activation checks its factory's or object's: each class half with external items emits
  `private static void __DescribeExternals(int __self)` (the same `ExternalDescriptionEmitter.ExternalDescribes` a program's
  `DescribeExternals()` is), and every method prologue — before the module-stack push, i.e. before GR7 e)'s
  transfer — calls `ExternalTable.DescribeAtMethodActivation(<half key>, __DescribeExternals, <mask>)`. The half registers
  whether or not its group enables a check, since the element that checks can be another module's; an
  activation whose pair enables nothing registers once per run unit. §2023:14.8.4.1's pair: the
  activating half is the INVOKE statement guard's EC-EXTERNAL checking flags (the CALL boundary reads the same
  flags), the method's half is `MethodChecking.ExternalCheckMask`, folded before the METHOD's Environment
  division. A violation is a `CobolFatalException` carrying the Table 13 name, so the INVOKE's guard selects it like
  EC-OO-METHOD.

The case LABEL is the method's `OoMethodSymbol.DispatchKey` — its EXTERNALIZED name under the one case-insensitive
word mapping (`CobolObject.NormalizeMethodName`) the INVOKE literal (bind time) and identifier-2 (run time) take:
§2023:8.3.2.2 1) maps a universal method-name "to the externalized name of the method to be invoked", the same roster
key the typed path resolves by, so `METHOD-ID M2 AS "MixedExt"` answers `"MixedExt"` and not `"M2"`.
A UNIVERSAL reference emits as **`CobolObject?`** (CobolObject IS the
runtime universal type, GR2b defers non-COBOL interop, no cast at dispatch sites). Which names a type has a
section for is `UniversalAnswers.Of`'s: a method that overrides nothing; a name with several candidates, asked in resolution
order ("Method resolution" above); and an override the section below would ask by another method's words, because its descriptions
differ (COBOL-2002 overrides by name) or it does not check EC-OO-UNIVERSAL alike. Any other override is delivered by the
inherited section and C# virtual dispatch (oo_universal_inherit's DERIVED-VOICE). An absent or non-matching name chains base;
a type with no section ⇒ no override emitted; BOTH type halves get switches (a universal can hold a
factory object). Box forms are CANONICAL BY DESCRIPTION (each side's storage form is computed independently
per unit, so "box per your own storage" would desync): a string-carried item → string; a fixed-point numeric of usage DISPLAY or NATIONAL → its
character IMAGE string (the image is formed from the native value and read back on each side independently); another
numeric → the native value; an object reference → the reference. Binder:
`BoundInvokeUniversal`/`BoundUniversalArg` (facts differ in KIND from BoundInvoke — no roster exists);
SR6/SR7/SR8/SR10 + Tier-C = **0866**. SET Format 5 is live (grammar `dataReference+`; a
dataReference SENDER parses as the Format-1 shape by alternative order, so `BindSetTo` re-routes
SEMANTICALLY when either side is an object reference; NULL/SELF senders + SR13 class-name→factory-
singleton senders come through the gated rule; SR8/SR9/SR12 = **0867**; universal-into-typed is rejected —
the narrowing tool is the OBJECT VIEW, `SET B TO U AS C`, live (see "OBJECT-VIEW" below)). Object relations are live
(Format 3 `=`/`<>` only + both-class-object = **0868**; identity renders
`object.ReferenceEquals(l, r)` in the ConditionRenderer's object branch BEFORE the figurative branch, so
NULL never width-materializes). Box forms are the ARGUMENT's own form (a string-carried item → string, a numeric → the form it crosses a method
boundary in, D6 item 4: its byte IMAGE, or the native value of a floating-point or index item, an object reference →
the reference, a variable-length group → its carrier, a strong group with no image → its leaf vector), and a fixed GROUP argument boxes as its character IMAGE on
BOTH sides: the universal argument read (`UniversalObjectEmitter.UniversalRead`) reads it through `BoundaryImages.BoundaryImage` and
the write (`UniversalObjectEmitter.UniversalWrite`) returns it through `BoundaryImages.BoundaryStore` — the one boundary reader / writer the CALL and typed
INVOKE lanes use — so the universal lane matches the typed lane shape by shape. A
group FORMAL the relations admitted in another shape is converted by the callee (`UniversalGroupCarrier`): §2023:14.8.2.2
rule 1's PREFIX (the formal sees the argument's leading positions; its write-back is spliced over them and the tail
survives), §2023:8.5.1.12's fixed / variable-length pair (through the pair's two shapes, `VarGroupConversion.FromImage` / `ToImage` /
`OverlayImage` / `OverlaidImage`, both directions, and the RETURNING delivery) and two variable-length groups of different shapes (`VarGroupConversion.ArgumentView` rebuilds the argument's
carrier in the formal's shape segment by segment of the walk's correspondence and keeps the whole of the argument's last fixed run, because
an override of the method bound may describe a longer group than that method does; `VarGroupConversion.Overlay` stores the
formal's back over the argument's storage, keeping what the formal does not reach — the typed INVOKE lane uses the same
pair, `InvokeArgumentEmitter.VarGroupShapes`). A REFERENCE-MODIFIED argument is the §2023:8.4.3.3.4 GR6 unique data item, described as a whole item of its category, usage and
evaluated length is (docs/conformance D-RM1), so it matches an elementary formal of that description and no alphanumeric group. The relation's match is the typed comparator's identity over every elementary picture,
national / boolean / numeric-edited included; the goldens `conformance:cases/9.3.6-Method-invocation/pb480_universal_match_relations`,
`conformance:cases/9.3.6-Method-invocation/pb1112_active_class_universal`, `conformance:cases/14.9.23-INVOKE/pb480_universal_variable_length` and
`conformance:cases/_unassigned/pb480_universal_variable_length_shapes` witness each arm, and
`conformance:cases/9.3.6-Method-invocation/pb2076_universal_returning_move_match` rules 6 and 7, `conformance:cases/_unassigned/pb2463_universal_returning_set_match`
rule 6's object-reference arms and `conformance:cases/_unassigned/pb2463_call_object_reference_set_conformance` the CALL lane's. The one
Table 16 matches the printed table cell for cell.
Rule 6 for an OBJECT REFERENCE returning item is the §2023:14.9.39 Format 5 table (`ObjectReferenceSet.Refusal`, the one
copy the compiler's SET screens ask too) over CLASS FACTS each description carries (`ActivationDescription.ObjectClasses`
— the class, for ACTIVE-CLASS "the class containing the data item", and its ancestors; `ObjectInterfaces` — the
interfaces its objects implement, or an interface and those it inherits), built by `ObjectReferenceFacts.DescribedOperand`, `SetOperand`'s derivation with every class and interface spelled by its EXTERNALIZED name, because a description
is compared with one of another, separately compiled group (DESIGN-external-repository §6.4): a method returning an unrelated class, an interface the receiver's class is not, a universal reference into a
typed item, or an ACTIVE-CLASS item of a class that is not the receiver's or a subclass does not match, and the search
ends in EC-OO-METHOD. The standard class BASE's New and FactoryObject describe their returning items as written in BASE
(`StandardMethodCrossing`), so through a universal receiver they match a universal item, one described with BASE (FACTORY
OF BASE) or ACTIVE-CLASS of the same FACTORY presence. §2023:14.8.3.3 rule 1 is the same table at the bound method's and a
CALL's conformance (`ReturningConformance.PairViolation`), and §2023:14.8.2.3.3's object-reference BY CONTENT argument
of a CALL asks it through `MaySet`. §2023:14.8.3.3 rule 2 describes an ACTIVE-CLASS returning item's sending
operand by how the method was INVOKED (2 b) 1.–4.); a universal dispatch is always 2 b) 4. with a universal invoking
reference, so `ReturningConformance.ActiveClassReturningViolation` asks the table with a universal sender, and the delivery's class narrowing (`CobolObject.NarrowUniversal`) stays the floor for the unchecked
invocation. What a PROGRAM- or FUNCTION-pointer may CONTAIN is fixed by its prototype's SIGNATURE, not its name
(§2023:13.18.60.4 GR25 / GR26): `PointerRestrictionResolver.Resolve` stamps each pointer item in two
passes over every forest — `DataBinder.ResolveRestrictedPrototypes` attaches the prototype its `TO` phrase resolves to
(`DataItem.RestrictedPrototype`), then `PrototypeSignatures.StampContentRestrictions` the identity of that prototype's
signature (`DataItem.PointerRestrictionIdentity`) — BEFORE any signature check runs (the §2023:10.6.2 SR2 / SR3 prototype pairs
and the §2023:9.3.8.2.3 override / implements / interface-inheritance / property-accessor checks run after it:
before it a TO phrase is the word written, not the externalized name of the prototype it names). A temporary made later, such as
a function's result, has both facts of the item it is described as (`DescriptionCopier`).
`PointerRestrictions.SignatureRestriction` reads that identity, the text of `ActivationDescription.ContentRestriction`,
which the SET relation and the rules that send to it read (§2023:14.9.39.3 SR20 / SR22; §2023:14.8.2.3.3; §2023:9.3.6 4) c), 5 c) and
rule 6's SET validity) and nothing else. Every other relation compares the USAGE clause's TO phrase by the prototype it
NAMES (`PointerRestrictions.NamedRestriction`, the text of `ActivationDescription.Clauses`,
docs/CONFORMANCE.md D-RP1): §2023:9.3.6 3) e), §2023:14.8.2.3.2, §2023:14.8.3.3, the pair-mode conformance of §2023:9.3.8.2.3 GR3
and 6 (an override, an IMPLEMENTS pair, an interface pair, a property accessor pair) and the signature graph itself
(§2023:13.7.3 SR2 / §2023:10.6.2 SR2 / SR3 through `PrototypeSignatures.Same`), all through `ActivationSignature.SignatureDifference`
or the activation relations; and §2023:14.8.2.3.2's "of the same type" the item's §2023:8.5.3.1 type as well
(`ActivationDescription.PointerType`, asked by `ArgumentConformance.RestrictedPointerTypeViolation` on the CALL and both
INVOKE lanes). So a pair of pointers to two prototypes of one signature passes BY CONTENT and is refused BY REFERENCE,
as a subclass's object reference is, and a prototype `USING TO Q1` is not the signature of a definition `USING TO Q2`.
Because a signature describes a pointer formal by name, it is compared as text: two prototypes that name each other or
themselves are two signatures (their formals name two prototypes), and two differently named prototypes of one signature
share one content identity, which is CANONICAL and group-independent (`DESIGN-external-repository.md`
§2023:6.4): `PrototypeSignatures.Identity`, `SIG <hex>` — the SHA-256 of the prototype's namespace and its
`PrototypeSignatures.SignatureKey` (every description written by `PrototypeSignatures.DescriptionKey`, the relation `Same`
reads as a key) — so two separately compiled groups describe one signature's pointers with one string, and
the key's identity is `Same`'s (no key reads another identity). Every
prototype has a compile-time signature: one whose details §2023:12.3.8.4 GR10c / GR11 c) take from the external repository has
the entry's, decoded and stamped the same way (`RepositoryCodec.Decode`; DESIGN-external-repository §8.2, §6.4), and a
specifier nothing answers is REPO-1 — so the SET relation (`ActivationClauses.SamePointerRestriction`, read by `MaySet`
alone) compares two restricted pointers' signature identities and nothing else (there is no "no
compile-time signature" class and no conform-to-anything mark). A pointer that is a MEMBER of a
type declaration or of a group is
compared by §2023:8.5.3.1's type-declaration equivalence (`StrongTypeModel.EquivalentTypeDeclarations` /
`SameElementaryLayout`), whose per-item profile compare (`SameAnalyzedProfile`) elides `PicInfo.RestrictedPrototypeName`
and `RestrictedTypeName` from the record equality and asks the USAGE clause's TO phrase by the prototype it names
(`PointerRestrictions.NamedRestriction`, D-RP1) and `StrongTypeModel.SameRestriction` instead, under one private
`Comparison` that carries the declaration pairs assumed equivalent while compared (so a type whose data-pointer member is
restricted back to it terminates). `StrongTypeModel.TypeIdentityKey` keys such a member the same way (the folded prototype
name; for a data-pointer the folded type-name and the key of the declaration it resolves to, `@depth` for a cycle). It never
reads a signature identity: the key is compared ACROSS compilations
(`ActivationDescription.StrongType`, `PointerType`), and an identity only a compilation that holds the prototype's
signature can compute keyed one declaration two ways, refusing a `TYPE TB` argument opposite a `TYPE TB` formal compiled
without the prototype. So the signature relation reaches a pointer by NAME whether it is a formal or a member: a
strongly-typed group formal (§2023:9.3.8.2.3 GR7) whose member is `TO QA` and one whose member is `TO QB` are two
signatures, as an elementary formal `TO QA` and one `TO QB` are.
No profile projection leaves either restricted name in the record compare, and no signature description reads what a
pointer may contain.

### D12. Parameterized classes and interfaces (§2023:9.3.12 / §2023:9.3.13) are EXPANDED, one ordinary class per expansion — never C# generics; the parameterized definition itself is a skeleton that emits nothing and binds only for its own rules.

**Rationale.** §2023:12.3.8.4 GR5 states the semantics as a construction: "The class object-class-name-1 is created
from the parameterized class object-class-name-2 by replacing each specification of the formal parameter by the
corresponding actual parameter" (GR8 the interface twin), and §2023:9.3.12 then requires the result to be "treated in
all respects the same as if it were a class that is not a parameterized class", with "its own factory object".
The binder resolves method names, §2023:9.3.8.2 conformance, typed `USAGE OBJECT REFERENCE` descriptions and INVOKE
rosters STATICALLY on a class NAME, and a formal parameter is unconstrained — so none of those can be answered
inside the definition, only inside an expansion. `Oo/OoExpansion.cs` therefore realizes GR5 literally: the
definition's own on-channel tokens are copied, each user-defined-word occurrence of a formal is replaced by its
actual, the header and end-marker names become the expansion's name, the USING clause and the header's
`AS literal-1` are dropped, and the run is RE-PARSED (`FragmentParse.ParseTokens`, tokens keep their line/column
so diagnostics point at the definition's own lines). The result enters `OoClassTableBuilder.Build` beside the written
definitions, and from there on NOTHING distinguishes an expansion from a written class — every later OO rule
(IMPLEMENTS conformance, override marking, factory singletons, EC-OO, USE Format 4) applies with no new code.
Token substitution is exact, not approximate, because §2023:11.3.4 GR6 / §2023:11.6.4 GR4 confine a parameter-name to
object-class-name / interface-name positions: every occurrence IS a specification of the formal. A formal written
in a DECLARATION slot (data-, condition-, paragraph-, section-, method-, file-, report-, screen-, property-name)
would be renamed silently, so it is COBOL2239; one written in a data REFERENCE fails downstream as an
undefined name once substituted.

**Determinations.** (1) IDENTITY is the expansion's EXTERNALIZED name (§2023:9.3.12 / §2023:9.3.13 "same externalized name … same
actual parameters … are the same class instance"): the literal of its specifier's AS phrase, else the word the specifier
declares (§2023:12.3.8.4 GR2). The word belongs to one REPOSITORY paragraph (§2023:8.4.6.4): two paragraphs may give one word to two
expansions, and two words, of one paragraph or of two, may name one. Specifiers repeating one (externalized name, definition,
actuals) triple in any number of source elements create ONE class, the definition and the actuals compared by their externalized
names as well; an externalized name reused with a different definition or different actuals is COBOL2240. The class table holds an
expansion under its word when that is its externalized name, else under a key of the externalized name (`ExpansionNames.GroupNameOf`),
and its emitted type is named by the externalized name, so two groups that give it different words name one type. (2) The skeleton's `AS literal-1` externalizes the SKELETON and is not carried into an expansion —
§2023:9.3.12 forbids two expansions with different actuals to share an externalized name, so carrying it would make
every program with two expansions non-conforming by construction; an expansion's externalized name is its
specifier's own (determination 1). (3) Only the header and end
marker are renamed: a METHOD-ID spelled like its class is legal (method-names and class-names are different
categories of user-defined word), so the definition's own name is not a
formal and is not substituted in the body; a body reference to it names the skeleton, which §2023:12.3.8.4 GR1 confines
to the REPOSITORY paragraph. (4) An actual whose kind differs from its formal's REPOSITORY specifier (a class for
an `INTERFACE T` formal, or the reverse) is COBOL2240: the GR5 substitution would write a specifier naming the
wrong kind. (5) A defect in a skeleton line that no formal touches is found once per expansion and reported ONCE
(`EditionContext` records each distinct diagnostic line once — one fact, one report).

(6) The definition is still a class or interface DEFINITION, so every rule of its own text governs it whether or
not anything expands it. An EXPANDED definition is asked through its expansions, which re-bind
every line of it with the actuals substituted; one that nothing expands is asked as itself, and only then
(`ExpansionNames.IsExpanded`, the expansion's names in the compilation group's tier of the symbol table): a report naming the definition beside each expansion's report of the same
line would state one fact twice. For an unexpanded definition `OoClassTableBuilder.Build` builds a symbol
through the same `NewClassSymbol` / `NewInterfaceSymbol` and roster collection the table's classes use, kept in
`ParameterizedClasses` / `ParameterizedInterfaces` and out of every name lookup, and asks it the header rules every
definition is asked (CLASS-ID / INTERFACE-ID / METHOD-ID AS literal, duplicate METHOD-ID, the INHERITS and IMPLEMENTS
REPOSITORY rules). `OoDriver.BindParameterized` then binds its environment and data divisions and its method
headers as itself, after every emitted class and BEFORE `OverrideResolver.ResolveOverrides` (a PROPERTY clause's accessors are a
fact of the bound data), and KEEPS the forests (`OoDriver.SkeletonClasses` /
`SkeletonInterfaceData`, carried on `GroupBindContext` outside `AllBinders`): no pass that produces code sees
them, and the edition pass's data gates (`VersionConformancePass.GateData`) read them as they read every emitted
class's, together with every INTERFACE's prototype forest, which no gate read either — so a
`USAGE FLOAT-BINARY-64` in an unexpanded skeleton, or on an interface prototype's formal, is COBOL0900 below
2014. Every syntax rule asked of a class
or interface definition after the bind reads the ONE enumeration of the definitions bound as themselves
(`OoClassTable.ClassDefinitions` / `InterfaceDefinitions`: the emitted ones and these unexpanded skeletons): the
OVERRIDE / FINAL / redefinition resolution and the PROPERTY-subject screen (`ResolveOverrides`, §2023:11.7.3 SR3 / SR4,
§2023:13.18.42.3 SR4 — skipped for a skeleton one of whose superclasses is a parameter-name, `OoClassSymbol.InheritsFormal`, the
inherited set being each expansion's) and the four conformance passes of `OoConformance` (`ValidateInterfaceInheritance`
§2023:11.6.3 SR5, `ValidateOverrideSignatures` §2023:11.7.3 SR9, `ValidatePropertyAccessorPairs` §2023:8.4.3.9.3 SR7,
`ValidateImplements` §2023:11.8.3 SR2; a skeleton returns no covariant adapter, nothing emits it, and one whose superclass
is a parameter-name is not asked for a prototype it does not define, which the actual superclass may supply) — their pairs that turn on a formal
are the most-favourable readings (b) and (a) below. The slot a parameter-name may not stand in
(§2023:11.3.4 GR6) is asked of the parse tree through `OoExpansion.DeclarationSlots`, a table total over the grammar's
`def`-labelled name rules (an index-name was missed by the former hand-written
list). A parameter-name resolves through the one
funnel as a FORMAL (`OoNameResult.IsFormal`, from the scope's own USING clause, asked before any group
class of the same spelling). §2023:11.3.4 GR6 lets it stand "only where an object-class-name or an interface-name is
permitted", so a reference typed by it takes the alternative its REPOSITORY specifier declares, marked FORMAL
(`ObjectRefDescriptor.Formal` — an AXIS of the object-class-name / interface-name alternative, not a fifth kind,
because the formal IS that alternative; the measured universal stand-in drew five false refusals).
§2023:9.3.8.2.4 treats the definition "as if the actual parameter classes or interfaces were substituted", so the rule is:
**a question that turns on WHICH class or interface the formal names is each expansion's; every other question is
asked of the skeleton.** Concretely: (a) a SET-style pair (§2023:14.9.39.3, the BY CONTENT and RETURNING conformances that
are "as if a SET") is asked with the formal side standing for the actual MOST FAVOURABLE to the pair
(`ObjectReferenceFacts.SetOperands`), so only what no actual can change is refused — the FACTORY and ONLY axes (SR12 a)1./a)3.:
`SET ONE TO X` with ONE `T ONLY` and X `T` is refused in every expansion), a universal sender into a formal-typed
receiver, a formal-typed sender into ACTIVE-CLASS (SR14), an interface formal into a class-typed receiver; two
references to the SAME parameter-name are one class (opaque identity). What SELF or an ACTIVE-CLASS reference is, and what it
implements, turns on a formal too: a superclass that is one, or, for an interface, a formal the IMPLEMENTS clause of its half names
(`OoClassSymbol.ImplementsFormal`). (b) An identical-description question
(§2023:9.3.8.2.3 GR2 through `OoConformance.SignatureDifference`) is admitted when the two sides differ only in a name a formal may
take (`ActivationSignature.TurnsOnParameterName`, over `ActivationDescription.ObjectNameIsParameter`). (c) A statement that SELECTS A METHOD through a formal — an INVOKE whose
receiver is a formal-typed reference or a formal class-name, SELF of a method the definition does not define while
a superclass is a formal (`OoClassSymbol.InheritsFormal`), SUPER or `B OF SUPER` over a formal superclass, an inline
invocation or object property through a formal, `SET … TO` a formal class-name — binds the operands whose rules do
not read the method (an undefined argument name is §2023:8.4.2.1's refusal in every expansion) and is then the
expansion's: the site records it on the EXPANSION-DEFERRAL ledger (`EditionContext.NoteExpansionDeferred`) and the
statement funnel keeps a `BoundDeferredToExpansion` (never emitted; the refusal ledger stands aside for it). The
node KEEPS what the verb binder built (`Bound`), so the statements nested in a deferred compound statement — an IF's
branches under a condition read through a formal — are the same in every expansion and are walked by the edition
pass like any others; and each statement takes its own refusals off the ledger (`EditionContext.TakeRefusalsSince`),
so a compound statement never answers for a nested statement's deferral shadow. So
`OoDriver.BindClassBody` runs over every skeleton after the emitted classes (`CompilationGroupBinder.Bind`), their forests take
part in `ResolvePointerRestrictions`, and the edition pass walks their bound trees as well as their data. A
skeleton's WRITTEN superclass is its `Base` as an ordinary class's is, so SUPER binds against it.

**Diagnostics.** COBOL2239 — the definition's own rules (§2023:11.3.3 SR8/SR9, §2023:11.6.3 SR4/SR7, §2023:11.3.4 GR6 /
§2023:11.6.4 GR4, §2023:12.3.8.3 SR3), reported on the skeleton whether or not anything expands it, each cited in the edition
compiled under (`OoExpansion.HeaderRules`; kb/Work PB4950). The repeated parameter-name rule (§2023:11.3.3 SR9 /
§2023:11.6.3 SR7) arrives in COBOL-2014 (§2014:11.3.2 SR9 / §2014:11.6.2 SR7; `DialectBehavior.ParameterNameAppearsOnceInUsingClause`,
VCR row 7.129). At 2002 `USING P P` names two formal parameters P (§2002:11.2.3 GR5 / §2002:11.5.3 GR3), so the clause is
accepted and every occurrence of P an expansion would replace, other than the formal's own REPOSITORY specifier, is
refused COBOL2239 as a reference that identifies neither formal (§2002:8.4.1). The predicate that chooses those occurrences is
the substitution's own (`OoExpansion.IsUserWordOccurrence`), so the refused set and the replaced set cannot drift; with
every reference refused, which actual replaces the specifier in an expansion changes nothing. COBOL2240 — the
EXPANDS phrase (§2023:12.3.8.3 SR4/SR7, §2023:12.3.8.4 GR5/GR8, kind, identity). A reference to the skeleton anywhere but
a REPOSITORY paragraph is refused by `OoNameResolution.Resolve` through the REFERRING construct's own code with
the §2023:12.3.8.4 GR1/GR7 reason (`OoClassTable.IsParameterized`). The whole surface rides the CLASS-ID /
INTERFACE-ID and REPOSITORY-specifier 2002 introduction gates (COBOL0900 below 2002).

**Across assemblies (D3; DESIGN-external-repository §10.5; DOC-A.1-138).** A skeleton is published, not
generated from: `ClassUnitEmitter.EmitSkeletonUnit` writes a `public static class` carrying the definition's `[CobolUnit]` and
`[CobolSkeleton]` (its text from `SkeletonText`, its formals, the identity of each specifier of its own REPOSITORY
paragraph, and the `CompileState` it was compiled under). A group that expands a skeleton it does not define re-lexes
that text (`FragmentParse.ParseUnit`) under the recorded edition and words map, and `OoExpansion` expands it exactly as
a written skeleton — the same `SubstitutedTokens`, with the actual's own specifier (`AS literal`) carried onto the
formal's, so an expansion names the class its actual names wherever it is made. An expansion's meaning is an
`ExpansionKey` over the skeleton and the published surface of everything it names, computed by `ExpansionPlacementPass`
once the group is bound (a class's surface exists only then). Import-before-expand is import-before-EMIT: an existing
expansion of that name and key (any assembly of the search space, the skeleton's own group included, through the CLR's
reference cycle) is named by `using` aliases of the symbol's simple names and the group emits no copy; otherwise an
expansion that names no class of the group is compiled apart into its own `<name>.dll` (`ExpansionAssemblies` through
`CompilerDriver.Compile`), and one that does is emitted in the group's assembly. An expansion is bound like any other
class, so from binding onward nothing tells it from a written one; only where its text is emitted differs.

**Rejected alternatives.** A C# generic `class C<T> where T : CobolObject` — rejected: an unconstrained T cannot
bind `INVOKE ITEM "SHOW"` statically, conformance per expansion (§2023:9.3.8.2.4 "as if the actual parameter classes
or interfaces were substituted") would have to be re-derived at every use, and the binder's name-keyed model
would need a second, type-argument-keyed path everywhere. A deep CLONE of the parse tree with rewritten
terminals — rejected: the generated contexts carry labelled child fields and Start/Stop tokens that a generic
clone must re-point, where the re-parse builds them correctly by construction through the one grammar.

## C# mapping

TYPE + NEW + DISPLAY (from oo_hello.cob):
  CLASS-ID. GREETER INHERITS FROM BASE. / REPOSITORY. CLASS BASE. / OBJECT. / 01 MSG PIC X(13) VALUE "HELLO, WORLD!".
  / METHOD-ID. SAYHELLO. ... DISPLAY MSG.
  →
    public class GREETER : BASE {
        private string _MSG = CobolString.Store("HELLO, WORLD!", 13);  // instance field (OBJECT WS), VALUE-init in ctor
        public GREETER() { /* base() first; then VALUE inits */ _MSG = CobolString.Store("HELLO, WORLD!", 13); }
        protected override __FACTORY_BASE __FactoryOfClass => __FACTORY_GREETER.__Instance;   // FactoryObject
        public virtual void SAYHELLO() { System.Console.WriteLine(_MSG); }
    }
    public class __FACTORY_GREETER : __FACTORY_BASE { … protected override BASE __Create() => new GREETER(); }
  Driver: INVOKE GREETER "NEW" RETURNING G  →  G = null; G = (GREETER?)__FACTORY_GREETER.__Instance.__New();
          INVOKE G "SAYHELLO"               →  G.SAYHELLO();

LINKAGE (ref/returning) + per-instance state (from oo_method_args.cob):
  OBJECT WS: 01 BAL PIC 9(4). METHOD ADDTO / LINKAGE 01 LK-AMT PIC 9(4) 01 LK-RES PIC 9(4) / PD USING LK-AMT RETURNING LK-RES / ADD LK-AMT TO BAL / MOVE BAL TO LK-RES.
  →
    private long _BAL = 0L;  // per-instance
    // a formal → a view of the argument's characters (D6 item 4), its storage area and its omitted-argument condition; RETURNING → return, in the same form
    public virtual string ADDTO(ManagedPointer<string> __formal_LK_AMT, CellPointer? __area0, bool __omitted0) {
        long LK_RES = 0L;
        _BAL = FixedPointStore.Store(_BAL + NumericImage.ParseImageSending(__formal_LK_AMT.Value, _P_1), 0, _P_0);
        LK_RES = FixedPointStore.Store(_BAL, 0, _P_2);      // MOVE BAL TO LK-RES
        return NumericImage.FormatImage(LK_RES, _P_2);
    }
  INVOKE A1 "ADDTO" USING AMT RETURNING R  →  the view reads and writes AMT itself (§2023:14.2.3 GR8), so a store through the formal is a store into AMT:
      R = NumericImage.ParseImage(A1.ADDTO(ManagedPointer<string>.OverField(() => NumericImage.FormatImage(AMT, _P_AMT), v => AMT = NumericImage.ParseImage(v, _P_AMT)), null, false), _P_R);
  (An item the caller stores as its characters needs no conversion. §2023:9.3.6 match rule 3 c) requires the two descriptions to agree, so both sides have one image.)

INHERITS + SUPER (from oo_super.cob):
  CLASS-ID. DOG INHERITS FROM ANIMAL. / METHOD SPEAK / INVOKE SUPER "SPEAK" / DISPLAY "DOG".
  →
    public class DOG : ANIMAL {
        public override void SPEAK() { base.SPEAK(); System.Console.WriteLine("DOG"); }
    }
  (ANIMAL.SPEAK is `public virtual void SPEAK()`. INVOKE D "SPEAK" on a DOG dispatches to DOG.SPEAK virtually.)

POLYMORPHIC SELF (from oo_self_polymorphic.cob):
  ANIMAL.DESCRIBE (inherited by DOG): INVOKE SELF "SOUND"; DOG overrides SOUND.
  →
    public class ANIMAL : CobolObject {
        public virtual void DESCRIBE() { System.Console.WriteLine("DESCRIBING:"); this.SOUND(); }  // this.SOUND() is virtual
        public virtual void SOUND() { System.Console.WriteLine("GENERIC"); }
    }
    public class DOG : ANIMAL { public override void SOUND() { System.Console.WriteLine("WOOF"); } }
  On a DOG, D.DESCRIBE() → this.SOUND() → DOG.SOUND() → "WOOF". (§2023:8.4.3.8.4 GR2: SELF resolves on the runtime class.)

OBJECT GROUP + OCCURS per-instance (from oo_object_group.cob):
  OBJECT WS: 01 PERSON. 05 PNAME PIC X(4) VALUE "ANN". 05 PAGE-N PIC 9 VALUE 0. / 01 TBL. 05 SLOT PIC 9 OCCURS 3 VALUE 0.
  →
    private _T_PERSON _PERSON = new();                 // per-instance nested record struct
    private long[] _SLOT = new long[3];               // per-instance array; MOVE n TO SLOT(k) → _SLOT[k-1]=...
  (Group→record struct + fixed OCCURS→T[] mapping is identical to PROGRAM data; the ONLY delta is instance vs static field — no byte image.)

OBJECT REFERENCE storage — the §2023:13.18.60.2 general format is a TUPLE (kind × FACTORY × ONLY × name),
carried by ONE `ObjectRefDescriptor` on PicInfo.ObjectRef; `ObjectRefDescriptor.Class` is the SINGLE
derivation of the emitted type (PicInfo.Carrier and StorageForm.ObjectRef both read it):
  01 U USAGE OBJECT REFERENCE.                     → private CobolObject? U = null;   // GR22 b) universal (D-U1)
  01 R USAGE OBJECT REFERENCE IFOO.                → private IFOO? R = null;          // GR22 c) interface-name-1
  01 G USAGE OBJECT REFERENCE GREETER.             → private GREETER? G = null;       // GR22 d)1.b.
  01 GO USAGE OBJECT REFERENCE GREETER ONLY.       → private GREETER? GO = null;      // GR22 d)2.b. — EXACT class
  01 F USAGE OBJECT REFERENCE FACTORY OF GREETER.  → private __FACTORY_GREETER? F = null;  // GR22 d)1.a.
  01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.        → private OWNER? A = null;         // GR22 e)2. — the CONTAINING class
  01 FA USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS. → private __FACTORY_OWNER? FA = null;  // GR22 e)1.
  (ONLY and the FACTORY axis are STATIC facts the C# type cannot carry — an ONLY reference emits the same C#
   type as a plain one; §2023:14.9.39.3 SR12a.1./a)3. enforce them at BIND time, which is where the standard puts
   them. ACTIVE-CLASS emits the containing class for a LOCAL: GR22 e) admits that class or a subclass of it, both
   assignable. §2023:13.18.60.3 SR16 confines ACTIVE-CLASS to a factory definition, an instance definition, or a
   method's LINKAGE/LOCAL-STORAGE — and a method PROTOTYPE of an interface is a method definition (§2023:10.6.1 NOTE), so
   it is admitted there with NO containing class (the description is owner-less: `ObjectRefDescriptor.ActiveClass(null)`;
   §2023:9.3.8.2.3 GR2d / 5 d) compare the phrase and the FACTORY presence only). Anywhere else it is COBOL1924;
   FACTORY OF / ONLY on an interface-name is COBOL1925. An ACTIVE-CLASS FORMAL names the ACTIVATION's class, so it
   CROSSES the method ABI as `CobolObject?` (`OoSignatureNodes.FormalCrossingType`) — one C# signature for the method, its
   overrides and the interface prototype it implements — and the body casts it to the containing class at the copy-in;
   the INVOKE temporary is the same universal type, narrowed back into the argument on copy-out.)
  SET G TO NULL → G = null;   IF G = NULL → G is null;   IF U = G → object.ReferenceEquals(U, G).
  ("IS class-name" is NOT ISO — no instance-of condition exists in the 2023 text; the runtime-type-test
  surfaces are the Format-3 relations above and OBJECT VIEWS (§2023:8.4.3.5, EC-OO-CONFORMANCE — see "OBJECT-VIEW"
  below). A vendor IS-class test would be dialect-gated extension surface, never default.)

OBJECT-VIEW (§2023:8.4.3.5, identifier Format 5; live; golden conformance:cases/8.4.3.1-Identifier/pb1425_object_view):
  `identifier-1 AS { [FACTORY OF] object-class-name-1 [ONLY] | interface-name-1 | UNIVERSAL }`.
  GRAMMAR: `objectReferenceAtom : objectView | objectReferenceTerm` — the view is an ATOM because §2023:8.4.3.1.4 GR1
  applies it (c) before the inline invocation operator (e), so `U AS C :: "M"` invokes on the view; the phrase
  repeats (a view of a view, §2023:8.4.3.1.3 SR1). Every object-reference position (INVOKE receiver, inline receiver,
  SET Format 5 sender, RAISE) reaches it through the one `objectReference` rule. Every RECEIVING position parses it
  (with SELF, SUPER and NULL) as a `nonReceivableIdentifier`, so §2023:8.4.3.5.3 SR2 is COBOL2871 wherever a view is
  written as a receiver (the receiving chokepoint's `ReceivingOperandForms` table).
  UNIVERSAL is a token, §2023:8.9-reserved 2002+ (a user word at 85). Edition gate `object-view-2002` on recognition.
  BINDER (`ObjectViewBinder.OoBindObjectView`): GR1 "treated at compile-time as though it had the description specified
  by the AS phrase" → a compiler temporary DESCRIBED by the phrase (`CompilerTemps.ForObjectView`), filled
  by a statement pre-op `BoundObjectView` and read as `BoundNumRef` — the inline invocation's carrier, so every
  computed-operand position takes it with no arm of its own. SR1 (identifier-1 not of class object, NULL, SUPER)
  = COBOL2870; SELF is admitted (class object). The phrase's name resolves through the one reading the USAGE
  clause uses (`OoDataBinder.DescribeNamedReference`); FACTORY OF / ONLY on an interface = COBOL2872.
  RUN TIME (`CobolObject.ObjectView<T>`): GR2 instance of the class or a subclass (`is T`), GR3 the factory object
  of the class or a subclass (`is __FACTORY_C`), GR4/GR5 ONLY = exactly that type, GR6 implements the interface
  (`is I`), GR7 UNIVERSAL = no check (a reference conversion). A NULL reference references no object, so nothing is
  checked. A non-conforming object sets EC-OO-CONFORMANCE (Table 13 fatal) when it is ENABLED (§2023:14.8.1 NOTE 3) —
  `CheckedCondition.OoConformance`, precise on the `BoundObjectView` node. With checking off
  nothing is set: an object that is still a `T` (it failed only ONLY's exact-class test) is viewed as one; an object
  of an unrelated class cannot be held by typed code, so the run unit stops with `CobolImplementorFatalException`
  (the NarrowUniversal posture).

THE OO IDENTIFIERS IN THE EXPRESSION TIER (§2023:8.4.3.1.3 SR1; live; golden
conformance:cases/8.4.3.1-Identifier/pb1425_predefined_object_operands):
  GRAMMAR: `primaryExpression` carries `objectView` and `selfAndSuper` beside `functionCall` and
  `inlineMethodInvocation`, so every SENDING position the expression tier serves takes them: a relation or EVALUATE
  operand (§2023:8.8.4.2.15, reference identity — `IF O = SELF`, `IF U AS C = D`), an INVOKE argument (the `SELF` arms
  of `invokeArgument` are gone: SELF is the sole primary of its expression arm), an inline-invocation argument, a
  SET sender (`SET O TO SELF` parses through `setToSender`'s arithmetic arm, the expression tier carrying SELF;
  that alternative is left with NULL). The GOBACK / EXIT RAISING phrase's identifier-1 (`raisingPhrase`) is
  `objectReference`, RAISE's operand rule. A RECEIVING position never parses an expression; it parses SELF, SUPER,
  NULL and the view only as a `nonReceivableIdentifier`, refused by §2023:8.4.3.8.3 SR2 (COBOL3978), §2023:8.4.3.7.3 SR1
  (COBOL3977) and §2023:8.4.3.5.3 SR2 (COBOL2871) at the receiving chokepoint.
  BINDER: ONE door, `OoIdentifierBinder.OoBindOoIdentifier` (Formats 4, 5, 6) — every consumer of a SOLE identifier
  (`SoleOperand.OoIdentifier`: the relation and EVALUATE operand binders, the INVOKE / inline argument
  reduction, `SetSenders.Classify`, `ArithmeticExpressionBinder.BindPrimary`) asks it. SELF binds to a compiler temporary
  described ACTIVE-CLASS (FACTORY OF in a factory method — §2023:8.4.3.8.3 SR7 / §2023:8.4.3.8.4 GR1;
  `CompilerTemps.ForSelf`) filled by the pre-op `BoundSelfReference` (`this`, no check). The positions whose
  rules NAME SELF keep it by name, never as the temporary: SET Format 5 (`SetSender.Predefined` → SR10 d), SR12 c),
  SR14 b), SR9 for SUPER) and the INVOKE argument (`InvocationArg.Self`, the SET rules of §2023:14.8.2.3.3). SUPER
  anywhere but an invocation's receiver (`OoBindByReceiver`) is §2023:8.4.3.8.3 SR3 — COBOL2900; outside a method,
  SR1 — COBOL6002. In an arithmetic expression an object reference is §2023:8.8.1.1's COBOL0844 under every
  dialect: `--permissive`'s digit decoding reads characters, which class object and class pointer do not have
  (`OperandClass.IsDigitDecodable`).
  The object of an object-property identifier (`BAL OF SELF`, `BAL OF [K OF] SUPER`, `BAL OF U AS C`) is Format 7's
  identifier-3 — see the PROPERTY paragraph above (`ObjectPropertyResolver.ResolveObjectProperty`).
  OUTSIDE the expression tier a sending identifier is the grammar's `sendingIdentifier`, which has the same formats, bound by
  `SendingIdentifierBinder` (DESIGN-frontend-grammar.md §3.15). An object operand there is refused by its statement's own rule
  (MOVE §2023:14.9.25.3 SR1), never as a parse error.

DYNAMIC/UNIVERSAL dispatch (live; goldens oo_universal / _name / _inherit / _relation):
  INVOKE U MNAME USING X RETURNING R →
      var __ua = new CobolInvokeArg[]{ new(<X's description>, () => <X in its crossing form>, v => <store v into X>, <X's area>) { Characters = <X's carrier> } };   // live over X (§2023:14.2.3 GR8)
      var __ur = new CobolInvokeArg(<R's description>);
      CobolObject.RequireNonNull(U).__CobolInvoke(CobolObject.NormalizeMethodName(_MNAME), _MNAME, __ua, __ur);
      <R store>;   // §2023:14.9.23.4 GR8's delivery, in the crossing form (D6 item 4)
  // each class: public override void __CobolInvoke(string __name, CobolInvokeArg[] __a, CobolInvokeArg? __ret)
  //   { switch(__name){ case "BUMP": <GR7c checks> <unbox> this.BUMP(ref __p0); <re-box> return;
  //     default: base.__CobolInvoke(__name, __a, __ret); return; } }

## Hard problems

### COBOL permits MULTIPLE class inheritance — §2023:11.3.2: `CLASS-ID. name … [INHERITS FROM { object-class-name-2 } … ]`. C# has only single class inheritance, so `: Base` cannot express two+ COBOL superclasses.

Implemented at every edition that has classes (mandatory at 2002, where §2002:3.1 makes only the
communication facility optional; COBOL0849, the old decline, is retired). The design is the standard's own
**copy model** (§2002:9.3.9 NOTE: "the subclasses are treated as if their source code had a copy of the superclass
definitions"):

- **Links.** `OoClassSymbol.Superclasses` holds every written superclass in INHERITS order; `Base` is the first.
  `OoClassTable` resolves each, refuses a repeat (SR7, COBOL2791, asked on the written names first), a cycle through
  any of them, and a FINAL one, and marks each class reached off a subclass's first lineage as **carried**.
- **Lineage.** `OoClassSymbol.Lineage()` is the one linearization every walk uses (method lookup, conformance,
  roster marking, property screens, the RETURNING reach): the class, then each superclass depth-first in the order the
  INHERITS clause writes them, each class once (the diamond's shared class at its first reach). That is the reading of
  §2002:9.3.5 GRL2.2 ("each inherited class upward in the hierarchy of inheritance is inspected in left to right order
  as written in the INHERITS clause"), recorded in `docs/conformance/` (A.4.10).
- **Emission.** The C# class derives from its EMITTED BASE (`OoClassSymbol.EmittedBase`): the first superclass, unless the
  lineage holds a class the compilation has no source for (the standard class BASE, an imported class) off that
  superclass's lineage; then the first class of the lineage, every superclass before any other ancestor, whose lineage
  holds every such class, in the order the subclass's lineage inspects them, so C# dispatch below the copies follows
  §2002:9.3.5 GRL2.2 (`OoClassTableBuilder.ChooseEmittedBase`). An ancestor serves where no superclass does: a class
  whose lineage reaches BASE only through a superclass that orders a shared class otherwise (C INHERITS FROM A B, A and
  B each inheriting Z, B also BASE: lineage C A Z B BASE) derives from BASE itself (`pb5580_base_through_an_ancestor`).
  Single-inheritance output is unchanged. Every other class on the lineage (`CopiedSuperclasses()`) is re-emitted
  from its OWN bound unit as a copy type stacked above the base in lineage order (`__COPY_{k}_<CLASS>`, factory
  `__FACTORY___COPY_{k}_<CLASS>`; `ClassUnitEmitter.EmitCopy`), so the subclass holds one copy of each inherited class's data
  (§2002:11.2.3 GR4) and its methods; a copy omits a method an emitted-base lineage class that the lineage inspects
  before it defines (`CopyRenders`), and a method a base call there reaches is a C# `override` in the copy, whatever
  its OVERRIDE clause (so a copy of an override stacked above nothing of its name is a fresh slot with a universal
  dispatch case, and `BackendAnswers` describes every method). A copy implements its class's interfaces, unless a class
  of its lineage is a copy stacked above it (only when the base is not the first superclass: Z above B in the example);
  then the highest such copy implements them, since C# admits an interface only on a type that holds every member
  (`OoClassSymbol.CopiesImplementedAt`).
- **SUPER: the selected method's body.** A SUPER call reaches the method it selected (§2023:8.4.3.8.4 GR3/GR4) by a C# base
  call when the derivation reaches it below the calling definition (`OoClassSymbol.SuperCallReaches`). Where it does not
  (chiefly `class-name-1 OF SUPER` naming a later superclass whose method an earlier lineage defines), the type that holds
  the selected method's definition (`DefinitionSite`) renders the method's body under a non-virtual name, a SUPER TARGET
  (`__SUPER_<n>_<OWNER>_<METHOD>`, `NamingConvention.SuperTargetName`, OWNER the owner's externalized name in its one
  upper-case spelling made identifier characters, `NamingConvention.SuperClassKey`: two classes of one run unit never share
  one, §2023:8.3.2.2, where two modules' classes may share a C# type name), the method's slot there calls it, and the SUPER call reaches it directly through a cast to
  that type. A class of the compilation renders the targets `OoClassTable.ResolveSuperCalls` records
  (`OoClassSymbol.SuperTargets`); a class whose module publishes its repository record (every class a module can import)
  renders EVERY method's target in every type of its derivation, and the runtime's BASE renders New's and FactoryObject's
  (`__SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___New`, `__SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___FactoryObject`), so a SUPER selecting a method of BASE or of an imported
  class, even one an imported class's module emitted in a copy, reaches its body.
- **SUPER: the runtime class.** An unqualified SUPER searches the methods of the RUNTIME class, ignoring the containing
  class and its subclasses (§2023:8.4.3.8.4 GR3; docs/conformance/3/D-SUPER-RUNTIME-CLASS.md;
  `OoClassSymbol.SuperSearchMethods`), where `class-name-1 OF SUPER` (GR4) does not depend on it; the bound tree keeps them
  apart (`InvokeForm.Super` and `NewSuper`, `InvokeForm.SuperOf` and `NewSuperOf`). Each class that is not FINAL declares a
  virtual SUPER ENTRY per method-name its unqualified SUPERs search for, in each half (`OoClassSymbol.SuperEntries`,
  `NamingConvention.SuperEntryName`, `protected virtual __SUPERCALL_<n>_<CLASS>_<METHOD>`, CLASS the class's
  `SuperClassKey`, as for a target), in the type that renders its
  definitions (its own type, or a copy of it); its body reaches the method its superclass resolves the name to (selected by the invocation where there are several), and the
  SUPER call is `this.<entry>(…)`. Each class of the compilation, as the runtime class, overrides in its own type each
  entry of its lineage whose answer it changes from what reaches it from below (`OoClassSymbol.SuperEntryBelow`, the
  emitted base's answer or the entry's default; `SuperEntryOverrides`), reaching its answer as any SUPER does: a diamond's
  second arm's SUPER in an object of the subclass selects the first arm's method. A FINAL class has no subclass, so it
  declares no entry and its SUPER reaches the method directly. An imported class's searches come from its repository
  entry, so a subclass compiled in a later module overrides the imported class's entries by the same name.
- **Carried classes.** A carried class also emits its class and factory INTERFACES (`__CLASSIF_<CLASS>`, `__FACTORYIF_<CLASS>`; `EmitClassInterfaces`), which every class that
  carries it implements; an object reference of a carried class (all but ONLY) is typed by that interface
  (`ObjectRefDescriptor.Carried`), so an object of the subclass is assignable to it. Each member's return type is
  the C# return type of the root of its override chain: C# implements an interface member through an override's
  overridden member, so a copy whose slot is the OTHER arm's override still implements it. A carried class's
  override, whose ACTIVE-CLASS result crosses as its class interface, keeps the overridden method's class return type
  (`OoSignatureNodes.ReturnProjection`, the rule of the paragraph on covariant returns above), so a second arm may override BASE's New or a
  common superclass's method (`pb6804_second_arm_overrides_new`).
- **A class interface extends nothing; an INTERFACE-ID's extends what its INHERITS clause names.** An INTERFACE-ID is a name the user declares, and a program in another .NET language gets the .NET interface it
  stands for: `INTERFACE-ID. D INHERITS B` is `public interface D : B`, so a host calls B's methods through a D and gives a D where a B is asked for (§2023:9.3.10; `InterfaceFromAHostTests`). It declares its own
  prototypes and, where it inherits a name from several interfaces, the one prototype §2023:11.6.3 SR5 asks for (`OoInterfaceSymbol.PresentedInherited`), which hides the others (C# `new`): without it a call of that
  name through D is ambiguous (CS0121). A class interface is the compiler's own: it declares the methods its class defines (`OoClassSymbol.InterfaceMethods`, `InterfaceDeclares`; that of the class below the standard
  class BASE also New and FactoryObject, for BASE has no class interface) and extends nothing. What an object is, its class states: a class lists its own class interface, and for its IMPLEMENTS clause each interface
  named and each that one inherits (`OoClassSymbol.ListedInterfaces`, §2023:11.8.4 GR2), except what its superclass in the same module lists already: its subclasses inherit the list. The list names the inherited
  interfaces too, so that an object is of each also where the module of the interface between is absent. Rule D21 of the emit tree refuses a class interface that extends another.
  *A reference* is converted where the source uses it as a reference to a superclass or to an interface that its class implements or its interface inherits (`ObjectNodes.ReferenceAs`,
  `AsObjectOf`), and an INVOKE of an inherited method converts the receiver to the interface that declares it (`MethodCallNodes.InvokedMethod`, `ReceiverOf`; `OoClassSymbol.InterfacePresenting`,
  `OoInterfaceSymbol.Presenting`). The binder has proved each of these conversions (§2023:9.3.8, §2023:14.9.39.3), and what is executed is one cast. Between two modules the object is asked (`ForeignConversions`).
  *The relation of two descriptions* is asked at run time only for an argument passed by content or by value to a formal of another description (§2023:14.2.3 GR9, GR10), where the answer is the descriptions' and not
  the object's. The .NET types answer it, and for a class interface, which extends nothing, the mark it carries: `[ConformsTo<T>]` names the object or factory type of its class (`ConformsToAttribute.Conforms`).
  *Why.* The CLR and the C# compiler search the hierarchy of a class for the implementation of each interface the class lists, and expand, for each interface listed, all that it lists itself. If class k's
  interface extended the k-1 above it, class k would list k interfaces, and that for a line of classes that names no interface at all: 480 classes, each with one method, took 35 seconds to load and more than a
  minute to compile as C#. With a class interface that extends nothing they load in 0.7 seconds and compile in 5.
  *What a line of INTERFACE-IDs costs* is .NET's cost of that shape, and the compiler adds to it only what grows with the source: each interface names those it inherits and each class those its superclass does
  not name (`ALineFourTimesAsLong_ListsFourTimesAsManyInterfaces`), and the binder reads each pair of the line a fixed number of times (`OoLineWorkTests`). The start of a line of n interfaces where one class
  implements the last, beside C# written by hand (`interface I1 : I0`, …), and of n classes that each implement the interface of their level, in seconds:

  | n | interfaces: C# by hand | `csharp` | `srm`, `cecil` | with classes: C# by hand | `csharp` | `srm`, `cecil` |
  |---|---|---|---|---|---|---|
  | 120 | 0.1 | 0.1 | 0.1 | 0.1 | 0.4 | 0.1–0.2 |
  | 240 | 0.4 | 0.4 | 0.1–0.2 | 1.0 | 1.7–2.0 | 0.4–0.5 |
  | 480 | 5.2 | 5.8 | 0.2 | 10–12 (with an interface for each class 15–17) | 18 | 1.0–1.2 |
  | 960 | 95–110 | 87–136 | 0.7–0.8 | | | |

  The C# compiler writes, for each type, a row for every interface that a listed one extends, and the CLR expands each row again; the CIL back ends write the interfaces that a declaration names, from which the CLR
  finds the rest, so their modules start fast. The C# compiler itself takes 60 seconds for the 480 classes and interfaces written by hand and 68 for the C# generated for them; inside `cobol` it takes 100, because
  the tool runs without profile-guided recompilation (`TieredPGO`), which makes the usual short compilation faster. The hand-written C# line of 480 interfaces overflows the 1 MB stack of a Windows main thread in the
  CLR's loader; a COBOL program runs on a stack of its own size and does not.
  *What still grows faster than the source.* The CLR gives each class the interface map and the method table of its superclass with its own added. That is inheritance itself: 960 C# classes in one line, with no interface
  at all, take the CLR 2 seconds, and 960 COBOL classes 6. And a class of several superclasses carries the definitions of all but one line
  of them ("the subclasses are treated as if their source code had a copy of the superclass definitions", §2002:9.3.9 NOTE), so n classes that each have two superclasses
  below the same ones hold n²/2 copies.
- **No override has a return type of its own.** An override returns the type of the method at the root of its chain (`OoSignatureNodes.ReturnProjection`), New's creation step `__Create` included, which returns `BASE` in
  every class (`ClassHalfMembers.CreateOverride`), and the activating element converts what it receives. A covariant override in .NET is a slot of its own that the CLR checks, at each class, against every one
  below it: with `__Create` returning each class's own type a line of 960 classes took 17 seconds to load.
- **A prototype is asked of the interface that presents it.** `OoConformance.ValidateImplements` asks each interface of the closure for the prototypes it presents itself (`PresentedHere`).
- **The derivation is arranged once.** A class's links are final when the class table is built (`OoClassSymbol.SettleLineage`); from then on the lineage of a class with several
  ways up, the order and positions of its copies and the copies implemented at each position are found once and kept, and so is, when every method is bound, the first definition of each CLR member in
  the derivation with those below it (`OoClassSymbol.Rendered`). `CopyRenders`, `BaseCallReach`, `SelfCallReach` and the root of a C# slot are all read from that one answer.
- **One name, two roots: the class-interface adapters.** Where a method-name is inherited from two superclasses whose
  prototypes differ, the class declares its own method of that name (§2002:11.2.2 SR7 and its NOTE: B's M returns X,
  C's returns Y, A's returns a Z that inherits both). C# gives each emitted type one slot named M, rooted in the method
  the derivation reaches first. A class interface the type lists whose member returns the other root's type then has
  no implicit implementation: Roslyn refuses the type (CS0738), and a CIL writer emits a type the runtime will not load.
 Each emitted type of the derivation (the class's own type and each copy, both halves) therefore
  implements every such member explicitly (`InterfaceAdapterEmitter.ClassInterfaceAdapters`): when its return type is not the
  return type at the root of the type's C# slot (`InterfaceAdapterEmitter.MembersApart`), the adapter calls the method a call on `this` names
  there (`OoClassSymbol.SelfCallReach`), so dispatch runs the object's override, and casts the result to the member's
  type. §2002:11.6.2 SR9 (§2023:11.7.3 SR9) makes that cast an upcast, and `ValidateMultipleInheritance` asks it
  (`pb7483_sr7_override_through_each_superclass`, `pb7483_inherited_prototypes_override_2023`).
- **Rules.** §2023:11.3.3 SR6 (two different same-named inherited methods, one FINAL) and, at COBOL-2002 alone, §2002:11.2.2 SR7 (inherited
  prototypes no one method conforms to; "Method resolution" above has what later editions do) are COBOL2791 (`OoConformance.ValidateMultipleInheritance`), with every own
  method held to every inherited method it shadows; §2023:8.4.3.8.3 SR5 (a bare SUPER in a class of several
  superclasses) is COBOL8990.
- **The repository.** A class's record lists every superclass in INHERITS order, the class of its lineage its type
  derives from when that is not the first superclass (the importer finds it on the completed lineage), whether it is carried, and the method names its unqualified SUPERs search for
  (`ClassRecord.Superclasses`, `ClassRecord.EmittedBase`, `ClassRecord.Carried`, `ClassRecord.SuperSearches`,
  `ClassRecord.FactorySuperSearches`; schema version 4, the SUPER contract of DESIGN-external-repository §6.2), so an
  importing compilation sees an imported class's whole lineage and where its module emitted each copy, types a reference to
  an imported carried class by its class interfaces, and overrides the imported class's SUPER entries.
- **An imported class is copied from its carried definition.** A lineage no one class's lineage holds every imported class of, in the
  subclass's order (two imported classes on two lineages; BASE alone always serves), copies an imported class from the definition its module
  carries: the next paragraph. Every SUPER is built, into BASE, into an imported class and from a copied one.

#### A copy of an imported class (built)

§2002:11.2.3 GR2 makes the INHERITS clause name classes "inherited by class-name-1 according to 9.3.9", and §2002:9.3.9 says "Each
instance object has its own copy of inherited data", the NOTE reading that as if "their source code had a copy of the superclass
definitions". A class no single superclass lineage can derive from without copying an imported class (two imported classes on two
lineages, `ExternalRepositoryClassImportTests.TwoImportedClassesOnTwoLineages_AreCopiedFromTheDefinitionTheirModuleCarries`, row
2002-GR-11.2.3-2) owes two things, and the design answers each with a mechanism the compiler already has.

1. **The bodies: a carried definition, re-bound as a copy.** A copy is re-emitted from a bound unit (`ClassUnitEmitter.EmitCopy`), and an importer
   holds only signatures. The repository already carries a definition the importer re-binds: a parameterized class's skeleton publishes its
   post-text-manipulation source, the resolution of every class and interface word its own REPOSITORY declares, and the `CompileState` that
   fixes what the source means, and `OoExpansion.Expand` re-parses and re-binds it under that state (DESIGN-external-repository §10.5). The
   design extracts that triple as one record, `CarriedDefinition(Source, Resolutions, State)`, which `SkeletonRecord` holds beside its
   formals, and which `ClassRecord` gains as `Definition` for every published class that is not FINAL (a FINAL class "shall not be the superclass for any other class",
   §2023:11.3.4 GR3). An importer whose lineage needs a copy of an imported class binds that class's carried definition as a COPY UNIT: the
   expansion path's parse and scope (the recorded state, the recorded resolutions, never the importer's options or words), marked so that it
   emits only its copy type (`__COPY_{k}_<CLASS>`, as an in-group copy does), declares no class identity of this group, and publishes
   nothing. Its ACTIVE-CLASS descriptions and its SELF describe the imported class (`OoClassSymbol.ActiveClass`), as every other reference its
   text makes to its own name does. Its methods' bodies then run on the subclass's own data, which is §2002:9.3.9's obligation; a delegate to an instance of the
   imported class would give the subclass a separate object's data and is rejected for that reason.
2. **The conformance: a published class is referenced through its class interface.** An object of the subclass derives from the C# type
   of its emitted base, not from the second lineage's imported class, so it is not an instance of that class's C# type, and every module
   compiled against that class (its own module included) types a reference to it by that C# type. A CARRIED class emits
   `__CLASSIF_<CLASS>`/`__FACTORYIF_<CLASS>` and is referenced through them (`ObjectRefDescriptor.Carried`). Since any published class may be
   carried by a module compiled later, every published class that is not FINAL is a carried class in this sense: it emits its class and factory interfaces, and every object reference of it that is not ONLY is typed by them in
   every module. An ONLY reference keeps the class type: it references "an instance object of the specified class" (§2023:13.18.60.4 GR22d.2.b).

**What changes, and its cost.** The repository schema is 5 (`CobolRepositoryAttribute.CurrentSchemaVersion`; one reader, so a
module compiled at 4 is refused as another version and recompiled). Every module that publishes a non-FINAL class emits its two interfaces and
under `--repository-definitions on` its definition string (the size of the class source), and an invocation through a reference to such a class is an interface call instead
of a virtual one. The generated C# of every OO program with such a class changes; its behaviour does not.

**Rejected.** Relocatable bodies (each published class's methods as static bodies over an abstract data part, or default interface
methods over a data accessor): every data reference of every method of every class becomes an indirection, a far larger change for the same
two obligations. An IL copy of the imported module's method bodies retargeted onto the copy type: a back-end-specific rewrite the Roslyn
back end cannot express, and one the carried definition makes unnecessary.

**Questions the design left open.** (a) Whether `CompileState` is complete for a class as it is for a skeleton (a class definition may hold its own
ENVIRONMENT DIVISION; when drafted, the state was exhaustive for skeletons only). (b) EXTERNAL and GLOBAL items inside a copied
class, which re-bind by name in the importer's run unit. (c) A copied class's own SUPER entries and targets (`SuperEntries`,
`SuperTargets`), re-derived from the copy unit, against the names the imported module already published. (d) Whether the interface typing
of every published class is needed at schema 5 or only for a class a module marks copyable. The build ran in slices: the
`CarriedDefinition` extract (behaviour-neutral), schema 5 with the definition and the interfaces, then the copy unit.

**Amendments.** R1: the carried source is the publisher's source, so a class carries its definition
only when its module is compiled with `--repository-definitions on` (default `off`; decision kb/Work/PB6969/2026-12-10-decision-r1-carried-source.md),
and an importer whose lineage needs a copy of a class published without one is refused with a diagnostic naming that cause and the option. R2: a copy
records its definition's digest as an expansion does (`ExpansionIdentity.Key`), so a redeployed library whose class changed refuses the stale
copy. R3, question (d): interface typing is needed for every published non-FINAL class (a later module decides the copy), its factory
interface included. R4, questions (a) to (c): `CompileState` covers a class definition in slice 1, a copied
class's EXTERNAL items describe under its own half key, and slice 3 tests SUPER into an imported superclass that is also the first lineage.

**Slice 1, built.** `CarriedDefinition(Source, Resolutions, State)` (Binding/Model/SkeletonRecord.cs) is the one record of a
definition another compilation binds again; `SkeletonRecord` holds it as `Definition` beside its formals, and the skeleton's writer, reader,
expansion key and re-parse read it there. The `[CobolSkeleton]` attribute and the schema are unchanged, and so is every expansion key: the key's
parts digest the same values. R4 (a): `CompileState` states each reason for every definition a module may carry, the COPY-name
reason holds at every edition a class definition is written in, and a class
definition that is not parameterized, with its own SPECIAL-NAMES (DECIMAL-POINT IS COMMA, a CURRENCY SIGN with a PICTURE SYMBOL) and
REPOSITORY, re-parses from its carried text to the tree its group read.

**Slice 2, built.** The schema is 5. `[CobolSkeleton]` holds a skeleton's formals and `[CobolDefinition(source, …)]` its carried definition
(`RepositoryAttributes.SkeletonAttribute` / `DefinitionAttribute`, read by `RepositoryReader.Definition`); a class's type carries a
`[CobolDefinition]` too, read as `ClassRecord.Definition`, when its module is compiled with `--repository-definitions on` (R1). The producer
is `CarriedDefinitions.OfClass` (Binding/Repository), called by `RepositoryPublication.Publish` for every class of the group that is
not FINAL, an expansion included; `CarriedDefinitions.Resolution` is the one resolution of a carried definition's specifier, the skeleton's
included. `ExpansionKey.Normalized` drops a class's definition: an expansion generated against a class reads its signatures, never its bodies.
- **Every class that is not FINAL is carried** (R3): `OoClassTableBuilder.Build` sets `IsCarried` on every such class written in the group, so
  it emits `__CLASSIF_<CLASS>`/`__FACTORYIF_<CLASS>` and every reference to it that is not ONLY is typed by them. An item typed by a C# interface reaches the universal
  type only by an explicit conversion, so the three places that hand an object reference to a universal crossing (the ACTIVE-CLASS formal
  carrier, an INVOKE argument temporary, a RETURNING delivered through `CobolArgAdapt.StoreReturn`) convert through
  `ObjectNodes.ReferenceAs`; an interface-name reference needed it before and has it now.
- **An expansion is carried as any class is**, wherever it is placed: it "is treated in all respects the same as if it were a class that is not a
  parameterized class" (§2023:9.3.12), so it can be one superclass of several. A module names the types of an expansion that lives in another
  assembly by the placement (`ExpansionPlacement.Types`: the two halves, the class interfaces and the copy types, `OoClassSymbol.ClrNamesAs`), and an expansion that is a
  class is published with its definition under `--repository-definitions on`, in its own assembly too.
- **A directive inside the definition withholds it (COBOL9437).** A carried definition states ONE `CompileState`, taken at its first line,
  and its text holds no directive line, so a definition with a token on a line compiled under another state (a `>>TURN`, `>>PROPAGATE`,
  `>>REF-MOD-ZERO-LENGTH` or `>>DEFINE` written inside it, or a `>>POP` of one) is published without it, with warning COBOL9437 naming the
  class; a copy that would need it is refused COBOL9467, as R1's refusal is. `>>LEAP-SECOND` cannot occur there: §2023:7.3.17.3 SR1 "The
  LEAP-SECOND directive shall not be specified within a compilation unit" refuses it (COBOL2652).
- **Tests.** `RepositoryReaderTests.AClassThatIsNotFinal_CarriesItsDefinition_OnlyUnderRepositoryDefinitionsOn`,
  `ADirectiveInsideTheDefinition_WithholdsIt_WithCOBOL9437`, `ALeapSecondDirectiveInsideAClass_IsRefused_NotWithheld`,
  `CliParserTests.RepositoryDefinitions_DefaultsToOff_SelectsOn_AndRejectsAnythingElse`, and the golden
  `11.3-CLASS-ID/pb6969_class_reference_holds_subclass_object` (a subclass object through class-, interface- and universal-typed references,
  ACTIVE-CLASS, ONLY and FACTORY OF).

**Slice 3, built: the copy source.** `OoClassTableBuilder.Build` chooses a class's emitted base first among the classes that need no copy
of an imported class (`ChooseEmittedBase` over the classes of the group), and only when none serves, among those whose imported classes carry
their definitions (`CarriesItsDefinition`), so a lineage the group's own sources serve keeps its derivation. When even that fails an imported
class of the lineage is published without its definition, refused COBOL9467 naming the class, its module and `--repository-definitions on`
(BASE alone always serves, so nothing else reaches it; COBOL8989 is retired). Each imported class a class of the group copies has a COPY SOURCE
(`OoClassSymbol.CopySource`, `OoClassTable.CopySources`): its carried text lexed again under its recorded edition and words map, its tokens
re-lined to the INHERITS clause that asks for the copy in a `DiagnosticRegion` reported there (as an expansion of a skeleton read from the
repository is, `OoExpansion`), and made a class symbol by the steps a written class takes (`NewClassSymbol`, `AddMethods`, `LinkSuperclasses`),
named by the imported class's C# type (`CopyOf`) and declared in no name table, so every word of its text, its own class-name included, resolves
as the repository answers it. It binds only as it was compiled (COBOL9468 otherwise): its recorded `CompileState` binds as the group's at the
INHERITS clause (`BindsAs`), and every specifier of its REPOSITORY paragraph names the identity it recorded (`CarriedDefinitions.Resolution`).
- **It binds as a class and renders only as copies.** The copy sources' units follow the group's classes (`SourceUnitForest.Collect`), so they
  bind data, signatures and bodies through every pass and their uid bands follow every other; `OverrideResolver` marks their rosters and joins
  each method's slot to its imported twin, whose C# name the imported module fixed. `BoundCompilation.CopyUnits` holds them apart from
  `ClassUnits`: they are never emitted, placed, listed or published, and `ClassUnitEmitter.EmitCopy` renders the copy from the copy source's unit
  (`ResolveSuperCalls` reads its SUPER selections there). Their warnings are their module's, withdrawn (`WithdrawWarningsOf`); an error stops
  the compilation.
- **R2, a stale copy.** The copy's factory type has a type initializer that verifies the deployed imported class still carries the definition
  the copy was made from (`CopiedDefinition.Verify` over `CarriedDefinition.Digest`, the runtime's one digest of the source, the state but
  `FlagExtensions`, and the resolutions). A replaced module fails it, and a class whose type initialization fails is one whose methods are not
  available, EC-OO-METHOD (§2023:14.9.23.4 GR7b; `RunUnit.FactoryObject`).
- **R4 (b), (c).** A copied class's data and its EXTERNAL items describe under the copy source's own half key (`EmitCopy` passes
  `copied.HalfKey`), so a copied EXTERNAL item is the run unit's one item of its name (§2023:13.18.22.4 GR1; the copy test's SHARED), and an unqualified SUPER in a copied method dispatches on the runtime class through the imported class's published SUPER
  entries: `ASuperInACopiedMethod_SearchesTheRuntimeClassAcrossTwoLibraries` (P6970C's copy of P6970B reaches P6970X's M, P6970B's own object
  P6970A's).
- **Tests.** `ExternalRepositoryClassImportTests`: `TwoImportedClassesOnTwoLineages_AreCopiedFromTheDefinitionTheirModuleCarries` (each object's
  own copy of the inherited data, SELF the subclass object), `…_PublishedWithoutTheirDefinitions_AreRefused` (COBOL9467),
  `ACopyOfAnImportedClass_UnderAnotherEdition_IsRefused` (COBOL9468), `ACopyOfAnImportedClass_WhoseModuleIsReplaced_StopsTheRunUnit` (R2) and the
  SUPER test above.

### GOBACK vs STOP RUN inside a method (the only correctness blocker). A method-context GOBACK must return from the method (with the RETURNING value), never unwind past the INVOKE caller.

Bind by context (semantics live in the binder, not an emitter flag): inside a method body the binder binds GOBACK to `BoundMethodReturn` (with the RETURNING item, if any) and STOP RUN to `BoundStop`; emitters only render each node. In a method, GOBACK (and, in pre-2023 editions only, EXIT METHOD — **Spec corrections #2**) terminates the method via `throw new MethodReturn()` caught at the method entry (the catch-at-entry form — a plain C# `return` would exit only ONE of the method's nested dispatch frames; see the D8 realization); STOP RUN keeps throwing the run-unit `StopRun`. The PROGRAM (Main) keeps the existing try/catch(StopRun). GOBACK and STOP RUN bind to distinct nodes (`BoundGoback`→ProgramReturn vs `BoundStop`→StopRun); the method-context split is `BoundMethodReturn`→MethodReturn (see D8 and "Greenfield seams").

### Per-instance vs static field selection must thread through the WHOLE statement/expression emitter (DISPLAY/MOVE/arithmetic/PERFORM read & write data items), not just field declarations — the legacy solved this with one chokepoint (ldarg.0;ldfld vs ldsfld).

The emitter's 'emit a data item reference' consults the bound item's owning scope: an instance object item emits `this._FIELD` (or `obj._FIELD` for a qualified receiver — but COBOL OO data is always SELF-relative inside a method), a static/program/method-WS item emits the bare static field. Because the statement emitters all funnel through one shared data-item rendering path, this is a single parameterization, mirroring the legacy chokepoint but in source. The per-unit emitter machinery keeps this small: program classes emit INSTANCE fields with per-unit emitter state, and inside its own class an instance field needs no prefix at all; the outer-storage case is solved with `private ref T fld => ref __outer.fld` bridge properties (see "Greenfield seams").

### DataBinder/DataItem/PicInfo currently model ONLY PICTURE items and silently ignore USAGE OBJECT REFERENCE (no PicCategory for it), so object-reference fields and INVOKE targets cannot be typed or resolved.

The bound model carries an `ObjectRefDescriptor` (Binding/Model/ObjectRefDescriptor.cs) on `PicInfo.ObjectRef`: **Kind ∈ {Universal, Interface, ObjectClass, ActiveClass} × Name × Factory × Only** — the four axes §2023:13.18.60.2 prints. `OoDataBinder.BindObjectRefDescriptor` is the ONE adjudication of a written phrase (kind resolution against the pass-1 class table → 0813; the interface alternative's FACTORY/ONLY ban → 1925; §2023:13.18.60.3 SR16 placement → 1924), and every consumer ASKS the descriptor rather than re-deriving the kind. ⛔ It replaced a single `string? ObjectClassName`, whose one axis made ACTIVE-CLASS and ONLY unrepresentable (and therefore REJECTED as legal source), left FACTORY OF loud-staged, and spelled "universal" as "no class name recorded" — a test equally true of every other shape. INVOKE binding reads the descriptor to pick the roster: universal → the dynamic path, interface-name → `AllPrototypes()`, object-class-name/ACTIVE-CLASS → the named/containing class, and its FACTORY roster when FACTORY OF was written (§2023:9.3.6 — a class has two separate method interfaces). A class-name target (not a data item) means NEW/factory dispatch. ⛔ The method is then looked up on the roster in ONE place, `MethodRoster.Find` (Binding/Model/MethodRoster.cs), keyed by the externalized name on every arm (§2023:14.9.23.4 GR2a → §2023:8.3.2.2; §2023:11.7.4 GR1b): the invocation through a typed receiver, SELF and SUPER, a property's accessor, the statement funnel's probe, and the IMPLEMENTS and override walks all ask it, and no other site writes a `factory ? FindFactoryMethod : FindMethod` or a name search of `AllPrototypes()`. The DIAGNOSTIC-FREE reading of which methods an invocation activates, for a question asked before the statement binds, is `InvokedMethodProbe.InvokedMethodsOf` (an inline invocation, segment by segment) and `InvokedMethodOf` (an INVOKE statement): they select the receiver's roster as `OoBindByReceiver` does — an object view's last AS phrase (`InvokedMethodProbe.ViewRoster`, which the property-object probe reads too), SELF and SUPER through `OoPredefinedSearchRoot` with `report: false`, a function-identifier's RETURNING item, a data item's descriptor, a class-name's factory interface — and stop at the first segment they cannot select.

**Conformance that depends on the INVOCATION.** An ACTIVE-CLASS formal or returning item means "the class of the object the method runs on", so ISO §2023:14.8.2.3.2 rule 4, §2023:14.8.2.3.3's ACTIVE-CLASS paragraph and §2023:14.8.3.3 rule 2 state its conformance in terms of how the method is invoked. The INVOKE binder describes that invocation ONCE, as an `ObjectRefDescriptor` (`invokedWith` — §2023:14.8.3.3 rule 2 b)'s four cases: a class-name is that object-class-name with ONLY, SELF and SUPER are ACTIVE-CLASS, an object reference is its own description), and hands it to the one entry: an ACTIVE-CLASS formal of an activation is asked `OoConformance.ActiveClassFormalMismatch` (by `InvocationArgumentVerdicts` and `OoConformance.ObjectReferenceContentMismatch`), and an ACTIVE-CLASS returning item is delivered as `OoConformance.ReturningSender(returning, invokedWith)`. The MATCH of an argument passed by content or by value with an ACTIVE-CLASS formal (§2023:9.3.6 rules 4 c) and 5 c)) is the same question, the SET into the receiving operand that paragraph names, and `ContentArgumentVerdict` asks it of the same method (docs/conformance/3/D-ACTIVE-CLASS-MATCH.md). The standard class BASE's New / FactoryObject results (`OoBindStandardInvoke`) read the same view. The run-time lane is the same rule with the one invocation a universal dispatch can be, a universal reference: for the returning item rule 2 b) 4., a universal sender (`ReturningConformance.ActiveClassReturningViolation`), and for an ACTIVE-CLASS formal rule 4 a) / b), which a universal invoking reference never meets, so a supplied argument cannot conform (`ArgumentConformance.ActiveClassFormalViolation`). Both are asked by `UniversalInvocation.ActiveClassViolation` after §2023:9.3.6 bound the method (a method that does not match is EC-OO-METHOD) and proceed unchecked. The standard class BASE is a COBOL method here, its checking half always enabled (docs/CONFORMANCE.md DOC-A.1-101). The override / implements PAIR (§2023:9.3.8.2.3 GR2d) passes none and compares the two descriptions.

### Cross-compilation-unit resolution: the driver PROGRAM and each CLASS are separate program units in one compilation group; INVOKE in the driver references a class defined later in the file, and a method body references sibling methods/inherited members.

A genuine two-PASS over the compilation group, owned by the BINDER (G4): pass-1 walk every classDefinition and build the binder's class symbol table (class name, base name, method roster with each method's USING param modes + RETURNING presence/type, FACTORY-vs-OBJECT, attributes); pass-2 emit all class types and the Program into ONE C# source file (one compilation), so the C# compiler resolves all cross-type and inheritance references. The symbol table is used only to marshal INVOKE args and select the call form.

### INVOKE on a NULL object reference must raise EC-OO-NULL (§2023:14.9.23.4 GR5) through the EC engine, not throw a raw NullReferenceException.

For a typed INVOKE emit a guard `recv ?? throw new CobolException(EC.OO_NULL)` (or a small `CobolObject.RequireNonNull(recv)` helper) before the call. **CORRECTION (Spec corrections #3):** INVOKE has NO exception phrase in ISO (the §2023:14.9.23.2 format ends at RETURNING, specs/ISO_COBOL_2023.md:28376-28390; the dead sketch's `invokeOnException` must not be revived). INVOKE failures route exclusively through the §2023:14.6.13 EC machinery: EC-OO-NULL (:28506) / EC-OO-METHOD (:28528) raised as fatal exception conditions, handled by USE declaratives / >>TURN checking like every other EC — no per-statement handler. The full EC-OO family (Table 13, :24748-24756) is integrated. EC-OO-NULL and EC-OO-METHOD are raised only when checking for them is enabled at the INVOKE; unchecked, no condition is raised (§2023:14.6.13.1.1) and the run unit terminates (`ExceptionEngine.OoNullViolation` / `OoMethodViolation`).

### Method LINKAGE + PROCEDURE DIVISION USING/RETURNING: the live grammar carries USING on procedureDivision and RETURNING gated {is2002()} — but mapping positional COBOL params (BY REFERENCE default) to typed C# params requires per-method param-mode info at the INVOKE site, across units.

The pass-1 symbol table records each method's ordered formal parameters with mode (REFERENCE/CONTENT/VALUE/OMITTED-capable) + type, derived from its LINKAGE items and the PD USING/RETURNING. At an INVOKE, marshal each argument per §2023:14.9.23.4 GR6 (BY REFERENCE assumed when the arg qualifies and the formal is REFERENCE; else CONTENT) → emit `ref`/copy/value accordingly; RETURNING → assign the C# return into the receiving item via the normal MOVE/Store path.

## Edge cases

- INVOKE on a null object reference → EC-OO-NULL (§2023:14.9.23.4 GR5, specs/ISO_COBOL_2023.md:28506), raised through the §2023:14.6.13 EC engine. CORRECTED (Spec corrections #3): INVOKE has NO ON EXCEPTION phrase — no inline handler exists or may be designed; USE declaratives / fatal-EC semantics apply.
- Unknown method / method not found at the receiver's class hierarchy → EC-OO-METHOD (§2023:14.9.23.4 GR7b). For the static typed path this is a COMPILE-time COBOL diagnostic raised by the BINDER (method-name lookup over the pass-1 class symbol table; backend-neutral per G4 — a Roslyn CS error here would be an emitter bug); for the dynamic __CobolInvoke path it is the switch default → raise EC-OO-METHOD.
- FACTORY data is one copy PER CLASS (§2023:8.6.4 :8765 — including a class that merely INHERITS it: DOG-without-a-factory-paragraph still owns its OWN copy of ANIMAL's factory data — the anti-static fact, proven by oo_factory's FC=02/FC=01); factory data lives as INSTANCE fields of the per-class factory object, factory methods as its virtual members; the factory object is ONE PER RUN UNIT (`__Instance` reads `RunUnit.Current.FactoryObject<__FACTORY_CLS>()`, created at the first reference — §2023:9.3.14.2 "created before it is first referenced by a run unit", never a process static, which outlived the run unit); `INVOKE Class "M"` (non-NEW) → `__FACTORY_CLS.__Instance.M(…)`.
- Method WORKING-STORAGE (pre-2023 editions ONLY — ILLEGAL in 2023 per §2023:13.5.3 SR 1, Spec corrections #1) persists across activations and is shared across instances → STATIC fields (NOT per-instance) — counterintuitive; the naive instance-field mapping silently miscompiles a method-WS counter. At `--std 2023` it is a versioned diagnostic instead.
- Method-local data-name identical to an object data-name → the method-local declaration wins inside the method; the object data is inaccessible there (§2023:11.7.4 GR5 — "If a given user-defined word is defined in the data division of this method definition and in the data division of the containing object definition, the use of that word in this method refers to the declaration in this method. The declaration in the containing object definition is inaccessible to this method"). Emit the local/static method field, shadow the instance field. **⛔ That precedence is `DataNames.TryResolve`'s, and NO binder may resolve a name any other way.** A rule that is a predicate over the *declaration* rather than over a storage place — the §2023:14.9.39.3 SR18 / §2023:14.9.3.3 SR1 based-item screen is the one that got this wrong — asks `NameResolution.DeclarationOf`, never a data-name table directly: the unit-wide multimap it once read (`ForestSlice.ByName`, since listing step 6b's closing slice `DataNames._dataNames` beside each method's own `MethodTier.DataNames`, kb/Work PB5932) could not see a method, so it answered a scoped question with the wrong item and the verdict went wrong in BOTH directions (a legal method-local `01 MB BASED` refused; a method-local non-based item shadowing an object-level BASED one accepted for rebasing). `BasedItemScopeTests` moves one declaration between the two scopes and asserts the verdict follows it.
- **A CONSTANT entry follows the same rule.** A method is a source element of its own (§2023:3.164, §2023:8.4.6.1), so its constant entries live in the method's own table (a `SymbolTable.ConstantNames` the class half's symbol table keeps per method, `_methodConstants`; listing step 6b slice 3 moved the tables from `ConstantEntryBinder` into `ConstantNames.cs`, kb/Work PB5932), never in the class binder's one table, and `ConstantNames.ConstantNamesFor` is the one answer to which element's constant a word names: inside a method, the method's own entry; nothing when the method's data division defines the word as a data-name, condition-name or index-name (that item is what the word names, GR5); otherwise the object's or factory's constant. `SymbolTable.Identify`'s constant arm (`ConstantNamed`), the cycle and failed-entry readers and the PICTURE-expansion guard all ask it, so a sibling method and the object never see a method's constant, a method's data item is never hidden by its object's constant, and §2023:13.10.3 SR9 compares a duplicated constant-name only within one element. The pre-bind reader (`PreBindConstants.Identify`) walks the same scopes over the parse tree. Golden `conformance:cases/_unassigned/pb3164_method_constant_scope`, negative `pb3164-method-duplicate-constant-unequal`.
- RETURNING on a method declared void, or a void INVOKE that omits RETURNING when the method has one → compile-time COBOL diagnostic from the binder's signature check against the pass-1 symbol table (G4: the binder owns conformance diagnostics for both backends; Roslyn merely re-enforces in the rendered C#).
- ~~NEW on an ABSTRACT class~~ — DROPPED (Spec corrections #4): ABSTRACT is not ISO; no ISO construct produces an abstract class, so this case cannot arise on the ISO surface (revisit only if a vendor-dialect ABSTRACT extension is ever added).
- OVERRIDE without a matching base signature, or overriding a FINAL method → compile-time error (§2023:11.7 SR3; C# `override` of a non-existent/sealed base is a compile error — reject at bind for a COBOL-worded diagnostic).
- Object data that is a GROUP or fixed OCCURS table → per-instance record struct / array, byte-identical mapping to PROGRAM data except instance-vs-static (proven by oo_object_group: R1 filled, untouched R2 keeps defaults).
- SELF in a FACTORY method resolves on the factory interface; SELF in an instance method on the instance interface (§2023:14.9.23.3 SR4f/g) — pick `this` consistently; SUPER must name object-class-name when INHERITS lists 2+ bases (§2023:8.4.3.8.3 SR5) — COBOL8990.
- Universal object reference (`OBJECT REFERENCE` with no class) → C# `CobolObject?` (D-U1); INVOKE through it forbids BY CONTENT/BY VALUE (§2023:14.9.23.3 SR6) and uses the __CobolInvoke dynamic path; `identifier-2` (method-name in a data item) is allowed only for a universal reference (§2023:14.9.23.3 SR7).
- `SET o TO NULL` → `o=null`; `IF o = NULL`/`o = q` → reference comparison `o is null`/`ReferenceEquals` (`o IS Class` is NOT an ISO condition — see the C# mapping note above).
- INVOKE arg is a literal or BY CONTENT → synthesize a copy (a temp local) so the method cannot mutate the caller's literal/source — mirrors the §2023:14.9.23.4 GR6 content semantics.
- Same class inherited indirectly twice (diamond, §2023:11.3.4 GR4) → one copy of its data: the lineage holds it once, so the first superclass's chain or one copy type carries it (Hard problems, multiple inheritance).
- Method-name AS literal-1 (externalized name, §2023:11.7.4 GR1b) is MANDATORY for a conforming 2023 implementation — §2023:A.4.10 enumerates EXACTLY three optional OO items (CLASS-ID INHERITS repetition, INTERFACE-ID INHERITS repetition, parametric polymorphism §2023:9.3.5.3) and this is not among them — so it is a sequenced obligation, never optional scope; v1 currently uses the COBOL method-name directly as the C# method name (sanitized). CALL-CONVENTION/ENTRY-CONVENTION naming rides the same sequencing.

## Legacy port map

> The legacy OO design docs were deleted; the legacy code (deleted from `main`, archived at the tag in `docs/rearchitecture/LEGACY-ARCHIVE.md`) is the only remaining
> record. This section records the slice order legacy landed, each slice's portable algorithm/decision, and —
> explicitly — what is NOT portable (the byte substrate). Port ALGORITHMS and slice sequencing; never the
> ManagedPointer/ProgramState mechanics.

### Slice 1 — CLASS-ID + one METHOD-ID + NEW + no-arg INVOKE + USAGE OBJECT REFERENCE — ✅ done (multi-method scoping landed with it via per-method scopes)
- **Portable — class-unit routing + group checks.** Compilation collects classDefinition contexts alongside program units; a case-insensitive `classNames` set is built up front and fed into semantic-model construction so class names are whitelisted in reference resolution (no undefined-name diagnostic on an INVOKE class target); after bind the module is tagged IsClass / ClassMethodName / BaseClassName (`legacy-compiler/Compilation.cs:60,125,140-194,531-548,749-767`). Substrate-free; ports directly (greenfield home: the pass-1 class symbol table after CallCollectUnits — see Greenfield seams).
- **Portable — the object-reference data model.** Usage alt → an Object usage kind + declared class on the symbol (`Semantics/SemanticBuilder.cs:1278,1596`); PIC-less legal → ObjectReference category (`PicUsageResolver.cs:58-60`); occupies NO storage (`StorageLayoutComputer.cs:230-233`); .NET default null IS COBOL initial NULL (no init emitted); usage-mapper default hardened to Unknown so a stray usage keyword can't masquerade as a zero-storage object ref.
- **NOT portable.** The `static <class> _OBJ_<name>` field registry (`CodeGen/Binder.cs:555-572`) — static fields are correct only for driver-program refs and can't live inside a class instance. Greenfield: an object-ref item is just a C# field of the class type (instance field when it lives in OBJECT data) — the limitation dissolves.

### Slice 2 — INVOKE USING/RETURNING + the COBOL0111 arg hardening
- **Portable — INVOKE discrimination + declared-class dispatch.** `CallBinder.BindInvoke` (`Semantics/Bound/Binding/CallBinder.cs:30-101`): SELF/SUPER detected from the objectReference alternatives (receiver = `this`); "NEW" recognized by method name on a class target; instance call resolves the receiver symbol and dispatches on its DECLARED class (`DataSymbol.cs:102`). (A real FACTORY design supersedes the NEW-by-name shortcut.)
- **Portable — the "never silently drop an argument" rule.** A dropped/unbound USING arg SHIFTS the trailing RETURNING slot (the blocker: first USING param bound to the RETURNING pointer, runtime crash, no diagnostic). Legacy rejected literal / BY VALUE / BY CONTENT args loudly (COBOL0111); greenfield must bind them COMPLETELY (D6) — either way, arity/mode mismatch is a loud compile error, never a silent shift.
- **NOT portable.** The whole `ManagedPointer[]` positional ABI, `public virtual void M(ManagedPointer[] args)` signatures, the STATIC `_linkage_<name>` fields (non-reentrant; sibling-method LINKAGE cross-wiring forced the COBOL0117 reject — `CilEmitter.cs:552-591`). Greenfield: real typed C# parameters + a real return value (D6); keep only the ORDERING contract (USING params in declaration order, RETURNING as the distinct out-slot) + the loud diagnostics.

### Slice 3a — INHERITS FROM + virtual dispatch/override — ✅ done (the Cecil depth-sort is obsolete — Roslyn resolves declaration order; override-under-exact-name is subsumed by the uppercase CsName convention)
- **Portable — emission ordering.** Classes before programs, base before subclass: sort IsClass first, then InheritanceDepth ascending (cycle-safe walk over BaseClassName with a seen-set), programs last, STABLE so the first program keeps the entry point (`CilEmitter.cs:101-145`). For Roslyn this is "generate all class declarations into one compilation so base types + INVOKE targets resolve"; the depth-sort stays reusable for any per-class ordering need.
- **Portable — override under the base's EXACT name.** COBOL method names are case-insensitive; .NET member matching is case-sensitive — an override whose spelling differs from the base ("speak" vs "SPEAK") silently took a NEW slot and dispatched to the base (a miscompile). Rule: detect overrides case-insensitively across the base chain and emit `override` under the base's exact spelling.
- **Portable — group diagnostics.** Unknown INHERITS base → loud (never degrade to a root class); subclass-own OBJECT data unsupported → loud, checked against the OBJECT paragraph's WS PARSE SUBTREE, not the flattened symbol list — methods' LINKAGE OCCURS INDEXED index-names are force-placed into WS (ISO §2023:8.5.1.2) and false-fired the symbol-list check (`Compilation.cs:749-767`).

### Slice 3b — INVOKE SUPER (non-virtual) + SELF dispatch semantics — ✅ done (`this.M()` virtual / `base.M()` non-virtual per D5; SUPER-in-root → 0827; generated members are `__`-namespaced so the legacy name-collision wart cannot recur)
- **Portable — the three dispatch rules** (`CilEmitter.cs:1670-1760`): SELF → receiver `this`, resolved on the CURRENT class + chain, called VIRTUALLY (a subclass override wins even when the SELF call sits in an inherited base method — oo_self_polymorphic); SUPER → receiver `this`, resolved starting at the BASE class, called NON-virtually so override-calls-base cannot recurse; plain instance → receiver's declared class, virtual (a base-typed ref holding a subclass dispatches to the override — oo_inherit). C# mapping: virtual call / `base.M(...)` / virtual call — D5 already encodes this.
- **Portable — SUPER in a root class = clean compile diagnostic** (legacy COBOL0115, detected by scanning the module for the IsSuper invoke; `Compilation.cs:760-761`), never an internal error.
- **Legacy wart to NOT port:** by-name-only method resolution could collide with synthesized helper names (Dispatch/InitializeState); greenfield must namespace/escape generated members.

### Slices "typed-native flip" + multi-method — instance state + method scoping
- **Portable — the instance-state decisions:** per-instance state lives on the ROOT class only; a subclass adds only its own NEW fields (once subclass data is supported) and its parameterless ctor (= the COBOL NEW factory, D4) just chains base, which allocates+initializes exactly once; the TWO-OBJECT INDEPENDENCE test is the canonical proof (a static/shared field silently passes every single-object test — the #1 risk). In WiseOwl.Cobol this collapses naturally: OBJECT data = instance fields (record-struct members / natives) per the existing data mapping.
- **NOT portable:** the byte `State` field, `EmissionContext.StateIsInstance` chokepoint flag, `EmitTypedFieldOwner` ldarg.0 plumbing, ctor-time InitializeState — all ProgramState mechanics (`CilEmitter.cs:874-1110`, `Emission/CilDataEmitter.cs:33-46`). By the end of that legacy work the byte State was already EMPTY for a fully-typed class — the greenfield starts there.
- **Portable — the per-method paragraph-scope algorithm (ports VERBATIM onto the greenfield PC-dispatcher):** (1) each METHOD-ID gets its own child Scope; its paragraphs declare METHOD-LOCALLY (siblings may reuse paragraph names; PERFORM/GO TO resolve method-first, then program-wide) — and EVERY paragraph-resolution pass must be equally method-aware or the feature re-breaks (legacy needed it in three places: `SemanticBuilder.cs:1762-1810`, `ReferenceResolver.cs:41-51`, `ProcedureNameResolver.cs:111-193`); (2) the binder builds a method roster (Name, EntryParagraphIndex, LastParagraphIndex, USING param names in ABI order) by grouping the paragraph dispatch order on the paragraph's declaring scope (`CodeGen/Binder.cs:985-1005`); (3) each public method runs ONLY its contiguous range `Dispatch(entry, last)` with the exit bound = its LAST paragraph (NOT −1/end-of-program), so falling off the end is the implicit GOBACK instead of running into the sibling method's paragraphs (`CilEmitter.cs:370-391`). Guard with the fall-through test (`OoTests.Invoke_MultiMethod_FirstMethodDoesNotFallIntoSecond`). SECTIONs inside methods SILENTLY truncated the range to [first..first] — legacy rejected loudly (COBOL0116); greenfield must reject or implement deliberately.
  **In the greenfield (two deliberate deltas):** (a) resolution inside a method is CONFINED to the method's own scope with NO program-wide fallback (`OoMethodScope` + the ResolveProcedure method branch) — the legacy's "then program-wide" leg would have made a cross-method PERFORM resolve instead of failing (trap #10); the greenfield has exactly ONE resolution pass (ResolveProcedure), so the three-places re-break hazard is structural-impossible. (b) SECTIONs inside methods are IMPLEMENTED deliberately (a section registers in the method scope; its paragraphs are contiguous within the method range) — COBOL0116's reject is superseded, and the guard is `OoSpineTests.Trap4_MethodFallThrough_DoesNotEnterSiblingMethod` + `Trap10_CrossMethodPerform_FailsLoud`.
- **Portable — two-phase method emission:** declare all method signatures BEFORE any body so (a) INVOKE SELF resolves a sibling and (b) the public COBOL method names are reserved first, with paragraph-helper names uniquified AROUND them; keep the dispatch map keyed by method identity, not name (`CilEmitter.cs:335-362`).

### Never landed in legacy (net-new design here, NOT a port)
FACTORY (§2023:11.4, D7), PROPERTY (§2023:13.18.42), and EC-OO (Table 13) are net-new here and now implemented. Also net-new and implemented: per-method LINKAGE with multi-method params (per-method data scopes + typed `ref` params; the trap-#6 cross-wiring test is `OoSpineTests.Trap6_SiblingMethodLinkage_NoCrossWiring`); method-scoped SECTIONs (method-scoped ranges); INVOKE literal / BY CONTENT arguments (bound fully per D6; BY VALUE stages 0828 pending the header BY-phrases); and SET on object references (D-U7). Still open: subclass-own OBJECT data; data-name method selector (universal-ref-only per SR 7); object references held BY a class instance (an object-ref item in OBJECT data works today — oo_hello-shaped drivers hold refs in program WS; a CLASS holding refs to OTHER classes rides the same PicInfo machinery). (Per §2023:A.4.10, specs/ISO_COBOL_2023.md:40408-40414, only THREE OO items are optional — multiple-inheritance repetition ×2 and parametric polymorphism; everything above is MANDATORY for a conforming 2023 implementation.)

### Adversarial regression traps (each was a REAL caught bug — reproduce as day-one greenfield tests)
1. Two-object independence (shared-static corruption; oo_instance_data pattern b1/b2/b1).
2. Case-mismatched override still dispatches (emit under the base's exact name).
3. Dropped/reordered INVOKE arg shifting the RETURNING slot (bind literal/BY VALUE/BY CONTENT completely or reject loudly).
4. Method fall-through into the next method's paragraphs (exit-bounded range).
5. SECTION inside a method truncating the dispatch range.
6. Sibling-method LINKAGE cross-wiring.
7. SUPER in a root class → clean diagnostic, not an internal error.
8. INHERITS unknown base → loud, never silently a root class.
9. Subclass-own-data detection must not false-fire on synthesized index-names placed in WS (ISO §2023:8.5.1.2).
10. Three-level SUPER chains; state allocated exactly once across ctor chaining; PERFORM/GO TO method-local resolution incl. backward GO TO; cross-method PERFORM rejected.

**Reusable test assets:** `conformance-suite/cases/11.7-METHOD-ID/oo_hello|oo_instance_data|oo_method_perform|oo_method_args|oo_inherit|oo_super|oo_self|oo_self_polymorphic|oo_object_group` (.cob + .out goldens — 9 pairs), all compiled strict + run + byte-compared by CorpusRunnerTests (oo_instance_data = trap #1 two-object independence; oo_method_args = USING/RETURNING). The adversarial suite is `tests/WiseOwl.Cobol.Tests.Conformance/OoSpineTests.cs` (traps #4/#10, the D8 GOBACK/STOP RUN/EXIT METHOD split, the 0813/0820–0827 diagnostic band). The legacy `OoTests` suite (archived at the tag, `docs/rearchitecture/LEGACY-ARCHIVE.md`) was the port checklist reference.

## Greenfield seams (the compiler seams the OO subsystem plugs into)

### Grammar seam — the OO surface already parses
The LIVE fragment is `src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolOO.g4:18-98`: classDefinition (CLASS-ID, single INHERITS FROM), objectParagraph, methodDefinition (full env/data/procedure divisions), invokeStatement (USING BY VALUE/REFERENCE/CONTENT/bare/literal + RETURNING, NO exception phrase — already ISO-correct per Spec corrections #3), and objectReferenceUsage as TWO explicit alternatives (the lesson: never an optional `className?` tail — it regressed '85 `IS [NOT] NUMERIC`). `CobolParserOO.g4` is a DEAD unbuilt sketch (regen inputs are only `Grammar/CobolParserCore.g4;Grammar/Core/*.g4`, `WiseOwl.Cobol.Frontend.csproj:44`) — its FACTORY/attributes/generics/invokeOnException content is reference-only, and invokeOnException is spec-WRONG. Gate inventory (nine `{is2002()}?` hooks): `CobolParserCore.g4:105` (classDefinition in compilationGroup), `:412` (repository CLASS entry), `:442` (PD returningClause/raisingClause), `:626-627` (ALLOCATE/FREE), `:663` (invokeStatement), `:904` (BY VALUE arg), `:1004` (SET … TO objectReference), `:1061` (GOBACK RETURNING/GIVING), `Core/CobolData.g4:312` (objectReferenceUsage). **`inlineMethodInvocation` is NOT among them and must not become one**: the §2023:8.4.3.4 construct parses at EVERY edition and the `VersionConformancePass` names 2002 on RECOGNITION (`VisitInlineMethodInvocation` → `Check(InlineMethodInvocation2002)`), because the §2023:8.7.4 `::` invocation operator is a distinctive token — a predicate would give a raw `COBOL0001` about punctuation where a named `COBOL0900` belongs. Missing: method-name AS literal only — added incrementally per the Version-gating rules (the qualified `object-class-name OF SUPER` is the `selfAndSuper` rule, SR4 COBOL2777). **The object-reference operand is ONE rule**: `objectReference : inlineMethodInvocation | objectReferenceAtom`, `objectReferenceAtom : functionCall | selfAndSuper | dataReference | predefinedNull` — INVOKE's receiver, SET Format 5's sender and RAISE take `objectReference`, so an inline invocation (§2023:8.4.3.1.2 Format 4) or a function-identifier (Format 1) whose item is an object reference is legal in all three (§2023:14.9.23.3 SR1, §2023:14.9.29.3 SR2, §2023:14.9.39.3 SR9 ask the class); the inline form's receiver is the atom (no indirect left recursion; its `::` segment repeats). The binder binds such an operand ONCE (`OoIdentifierBinder.OoBindComputedObjectReference`) and its temporary is the receiver or raised object (`OoObjectReferenceTemporary`, the position's own rule against the identifier as written). The GOBACK/EXIT RAISING phrase's identifier-1 (`raisingPhrase`) takes this rule too, and the expression tier carries the view and SELF / SUPER as identifiers (see "THE OO IDENTIFIERS IN THE EXPRESSION TIER"). Edition-gates to ADD per the Spec corrections: method-WS rejection at 2023 (#1) and `EXIT METHOD` removal at 2023 (#2, `Core/CobolControlFlow.g4:213`).

### Binder seam
`CallCollectUnits` collects `classDefinition` units and builds the pass-1 `OoClassTable`
(`src/WiseOwl.Cobol.Compiler/Oo/OoClassTable.cs` — class → base link → method roster with HasUsing/HasReturning;
structural diagnostics, one descriptor per rule: 0820 duplicate class/interface name, 0821
unknown-INHERITS-base [trap #8], 2791 the INHERITS clauses' own rules, 0822 duplicate-method [D9], 8989 a
multi-superclass class whose copied superclass has no source here) BEFORE any unit binds, so a class defined anywhere in the group is RESOLVABLE from any
unit — the cross-unit forward reference D1 exists for.

⛔ **RESOLVABLE IS NOT REFERENCEABLE, and `ObjectClassNames` (`src/WiseOwl.Cobol.Compiler/Binding/NameTables/ObjectClassNames.cs`)
is the ONE funnel that composes the two.** ISO §2023:8.4.6.4 scopes every written object-class-name and
interface-name to "the name of the containing object class definition or declared in the REPOSITORY paragraph
of that or a containing source element" — a strictly NARROWER set than the group table, and the set every
per-construct rule instantiates (§2023:11.3.3 SR2 INHERITS, §2023:11.4.3 SR1 / §2023:11.8.3 SR1 IMPLEMENTS, §2023:11.6.3 SR2
interface INHERITS, §2023:14.2.2 SR8/SR9 the RAISING phrase, §2023:14.9.49.3 SR16/SR17 USE Format 4). The scope is
computed by walking the reference's parse-tree ancestors — §2023:12.3.3 SR1/SR2/SR3 leave only the outermost
program, the function definition, the class definition and the interface definition able to carry a
REPOSITORY, and §2023:12.3.4 GR1 spreads each one's entries to every contained source unit — memoized per source
element on `SourceElementScopes.RepositoryScopeFor`. `Resolve` diagnoses through the REFERRING construct's own code
(0813, 0821, 0840, 0859 …); `Lookup` is the non-diagnosing half for the sites that PARTITION on "is this word
a class-name here?" (INVOKE's receiver, the RAISING word, the property-reference qualifier). A site that called
`Find`/`FindInterface` directly would compile `USE AFTER EXCEPTION OBJECT C` in a program with NO
REPOSITORY clean; the remaining direct callers are all
re-lookups of an already-scope-checked declared name.
⛔ **A SPECIFIER'S `AS literal-n` MAKES THE WRITTEN WORD A LOCAL NAME**. §2023:12.3.8.2 prints `CLASS object-class-name-1 [ AS literal-1 ]` and `INTERFACE interface-name-2 [ AS literal-2 ]`, and §2023:12.3.8.4 GR2 makes the literal "the externalized name by which the class [or] interface ... is known to the operating environment". So the scope is a MAP, declared word → externalized name (null when no AS was written, and for the containing definition's own name): `RepositoryScope.ClassTarget` / `InterfaceTarget`, and `Lookup` finds the definition by its externalized name (the literal, else the declared word), and, without a literal, by the word it declares when no definition is externalized so (determination D-R3, `RepositoryNameRule`). The literal is read by the pure `ExternalizedName.Peek`. The operand may be a constant-name (§2023:13.10.3 SR2): every AS phrase read before a DATA DIVISION binds (this scope, `OoClassTable`'s CLASS-ID / INTERFACE-ID / METHOD-ID names, `ProgramIdParagraphBinder.Bind`'s PROGRAM-ID / FUNCTION-ID name) reads it through `PreBindConstants.Identify` — the source element's own constant entries, and for a method its object or factory definition's too (§2023:11.7.4 GR5) — and the binder's AS screens read the same entry through `DataBinder.ReadConstant`; `RepositorySpecifierBinder.BindSpecifierExternalizedName` is its one diagnosing screen (§2023:12.3.8.3 SR2, COBOL1761), and SR1 — a repeated name's specifications identical — is `DataBinder.CheckRepositorySpecification`, over the whole specification (kind, AS literal, EXPANDS phrase) and keyed on the name across every kind, so `CLASS H EXPANDS P USING A` beside `CLASS H EXPANDS P USING B`, or a name specified as both a CLASS and an INTERFACE, is COBOL1761. A USAGE OBJECT REFERENCE descriptor carries the RESOLVED definition's name, never the local word, so every re-lookup of a descriptor name stays a lookup in the group table. The property specifier's `AS literal-4` is the property's name in the declared classes (§2023:12.3.8.3 SR16a), read by `ObjectPropertyResolver.ResolveObjectProperty`.
⛔ **A CLASS THE GROUP DOES NOT DEFINE IS IMPORTED BY IDENTITY, AND IS THEN A CLASS LIKE ANY OTHER** (DESIGN-external-repository §8.4, §10.1; DOC-A.1-161). `Lookup` asks the group's definitions, then the standard class BASE, and only then `ObjectClassNames.ImportClass(identity)` (`identity = literal ?? word`), which asks the table's `IOoImporter` — the external repository's provider — once per identity and registers the answer BEFORE completing it (a method of the class may take the class itself). The symbol's `Origin` is `Imported` (`OoSymbolOrigin` replaced `IsStandard`), it has no definition in the source map, it is in no emission list (`Classes`, `ImportedClasses` is the separate one), its `Name` is the table key `class "<identity>"` (`ImportedKey`), its `ClrName` the full type name under `global::` and its methods are `OoMethodSymbol`s over the decoded forest, whose signatures are functions of the decoded descriptions (D6 item 4). Everything downstream — INVOKE, typed object references, INHERITS with an OVERRIDE and `INVOKE SUPER`, the activation descriptions — reads it as a source class. An object-reference description carries the resolved `Identity` and, for an imported class, its `ClrName`; the run-time description spells the externalized names, so the same class under two words in two groups is one class (§2023:14.8.2.3.2 rule 3).

⛔ **A METHOD SYMBOL CARRIES ITS ORIGIN AS A TYPE, NOT AS THE NULLNESS OF ITS CONTEXT**. `OoMethodSymbol.Origin` is the same `OoSymbolOrigin` the class symbol carries: `Source` (a METHOD-ID of the group built it), `Standard` (BASE's `New` and `FactoryObject`, ISO §2023:16.2), `Imported` (decoded from an assembly of the external repository) or `Generated` (a PROPERTY clause's accessor, ISO §2023:13.18.42). No symbol carries a parse context: the bind session's `SourceMap` holds each `Source` symbol's CLASS-ID, INTERFACE-ID or METHOD-ID definition (and what made a class or an interface an expansion), recorded by `OoClassTableBuilder.Build` as it makes the symbol, and `SourceMap.Of(symbol)` THROWS on every origin but `Source`, so no reader can hand a missing context to `edition.At`; a reader that may meet any origin (a method found through INHERITS or by an interface's roster key, a bound-method list) asks `Origin` first, and a diagnostic about a method no METHOD-ID wrote stands at the class that must implement or own it (`OoConformance.ValidateImplements`'s COBOL0841). `HasFixedClrName` is `Origin is Standard or Imported`. `OoMethodSymbolOriginTests` pins the shape and `OoClassTablePositionTests` the positioned diagnostics.
⛔ **INVOKE AND THE INLINE METHOD INVOCATION ARE ONE ACTIVATION, NOT TWO** (`InlineInvocationBinder.cs`).
§2023:8.4.3.4.4 GR1 does not merely resemble the INVOKE statement — it DEFINES the §2023:8.4.3.1.2 Format 4 identifier as one of
four INVOKE statements written out longhand, and §2023:8.4.3.4.3 SR3 requires that statement to be valid under §2023:14.9.23's own
syntax rules. So the two syntaxes meet at an `InvocationSite`: the argument operands (as `InvocationArg`, decoupled from
whether a BY phrase could be written), whether an argument phrase was written at all, and the RETURNING destination —
either INVOKE's written identifier or, for the inline form, the GR1 b)/c) TEMPORARY. `OoBindByReceiver` (SELF/SUPER,
typed/interface/universal identifier-1, class-name-1), `OoBindInstanceInvoke`, `OoBindClassInvoke`,
`OoBindResolvedInvoke` and `InvocationArgumentBinder` are shared verbatim; the inline binder adds exactly two things —
`CompilerTemps.ForInvocation` (the GR1 b) clone of the method's own RETURNING item, so the delivery is an IDENTITY
crossing and §2023:14.8.3.3 has nothing to check) and registration of the activation on `ProcedureBindState.PendingPreOps`, the ONE
statement-scoped pre-op list the user-function activation and the function-bearing subscript already use. It hoists
through `OperandEvaluationWindow.Hoist` / `AttachPerEvaluation` unchanged, because §2023:8.4.3.4.3 SR1 gives the construct the
same non-receiving property §2023:8.4.3.2.3 SR1 gives a function-identifier: no store polarity, no post-ops. The expression
the site yields is a `BoundNumRef` over the temp — the SAME carrier a user-defined function result takes, so every
general-operand chokepoint (`IntrinsicBinder.OperandOf` → `BoundFieldOperand`) serves it with no new code. SR2 (no NULL,
no universal receiver) is COBOL2138, GR1 b)'s missing RETURNING is COBOL2139 and SR4 (ANY LENGTH / ACTIVE-CLASS
RETURNING) is COBOL2140. SR1 holds STRUCTURALLY for every purely receiving rule — the operand alternative was added
to exactly the rules that admit `functionCall` and to no receiving rule — but four of those rules are MIXED-ROLE (the arithmetic TO / FROM / BY /
INTO operand: a receiver in Format 1, a sender in Format 2), and there SR1 is the bind-time Format-1 screen every
arithmetic verb asks through the ONE `ArithmeticOperandRole` classification (COBOL1689). As an arithmetic SENDING operand the invocation takes the same §2023:8.8.1.1 class screen
a function-identifier does (`ArithmeticExpressionBinder.BindIdentifierOperand`, COBOL0844): the temporary carries the method's
RETURNING class (§2023:8.4.3.4.4 GR1), so an alphanumeric result is not an arithmetic operand; a SOLE invocation stays a
legal relation / EVALUATE comparand (`SoleOperand.OoIdentifier`).

INVOKE binds via `OoBindInvoke` (`Binding/Procedure/Verbs/InvokeBinder.cs`): identifier-1-shadows-class-name resolution, literal
selector, `BoundInvoke(Form, …)` for NEW (RETURNING required + §2023:14.8 receiver conformance — 0826) and the
no-arg instance call (unknown method 0825 — the compile-time GR7b analog); SELF/SUPER (3b), factory calls,
USING/RETURNING marshaling, and universal/dynamic dispatch (D10) all bind. Method
bodies bind through `BindClassBody` — per-method `OoMethodScope`s confine paragraph/section resolution
(§2023:11.7; a cross-method PERFORM/GO TO fails loud with the method-scope hint — trap #10 structural); method
GOBACK → `BoundMethodReturn` (D8), EXIT METHOD → same in a method / 0827 outside, EXIT PROGRAM in a method →
0827 (§2023:14.9.14.3 SR7). SET on object references (Format 5) and RAISE identifier / EXIT PROGRAM RAISING
identifier bind through the same OO machinery (D-U7, EC-OO).

### Emitter seam
OO binding lives in `Oo/OoDriver.cs` (a `CompilationGroupBinder` collaborator): `OoClassUnit` (the ClassUnit counterpart of the
program unit), the two-phase bind (`BindClassData` for EVERY class — the synthetic-unit DataBinder + `OoDataBinder.BindMethodData`
per method between `BindDeclarations`/`BindResolve`, so signatures exist before ANY body binds regardless of source
order — then `BindClassBody`). `CompilationGroupBinder.Bind` runs `BindClassBody` only after EVERY program unit's DATA division
has bound and the group's REPOSITORY tables (`BindSession.Repository`) exist, and hands each class binder the class
REPOSITORY's user functions and program prototypes (`RepositoryPrototypeBinder.ResolveFunctions` / `RepositoryPrototypeBinder.ResolvePrograms`) — §2023:12.3.4
GR1 applies a class definition's configuration section to its factory, object and methods. OO emission lives in `Lowering/Verbs/ClassUnitEmitter.cs`: `ClassUnitEmitter.EmitClassUnit` — the SAME per-unit
emitter-state switch as the program-class emitter renders `public class FOO : CobolObject` with FieldEmitter
INSTANCE fields (VALUE → field initializers; the implicit public ctor IS New's creation step — D4) and
method-WS STATIC fields (D3).
**Dispatcher realization:**
each METHOD-ID emits as `public virtual <ret> M(ref …)` whose paragraphs render inside a LOCAL FUNCTION
`__MDispatch` over the method's contiguous slice of the class's ONE pc space (`EmitDispatchMethod(header,
from, to)`; `_dispatchName` threads the PERFORM/SORT emit sites). The local function is what lets paragraph
code address the method's LINKAGE/LOCAL-STORAGE C# LOCALS by capture (a `ref` parameter is NOT capturable —
hence the param→local copy-in/copy-out at the method boundary); captures lower to by-ref frames (zero
allocation), and recursion (methods are implicitly RECURSIVE, :12032) is reentrant because every activation
owns fresh locals. Falling past the slice's last paragraph returns (trap #4); `__N` stays one class-level
const. INVOKE renders in `InvokeEmitter.EmitInvoke`: New → `InvokeEmitter.EmitNew` (the factory's `__New()`, D4/D5); instance → the D6 marshaling
around `CobolObject.RequireNonNull(recv).M(…)` (GR5; see the D6 implementation note). Classes emit before programs
(source order; Roslyn needs no depth sort — the legacy Cecil ordering is obsolete); a class-only compilation
unit emits classes + an empty Main.
The per-unit emitter machinery this builds on emits one `internal sealed class _PRG_<NAME> : ICobolProgram` per program into ONE `.g.cs` (every emitted type — the program classes, each CLASS-ID and INTERFACE-ID type, `__CobolModule` — lives in the module's namespace `Cobol.<assembly>`, and every name outside it is `global::`-qualified, DESIGN-external-repository §4.5) — each with INSTANCE fields, a ctor taking the container, instance `__Activate()` + `__Dispatch(int,int)` PC-loop methods, and `private ref T fld => ref __outer.fld` bridge properties. The per-unit emitter-state switch IS the "emit fields+paragraphs+statements into a type parameterized by (type, instance-vs-static, storage-source)" shape this doc's Summary calls for. The pass-1 class symbol table (D1) is built after `CallCollectUnits`, before per-unit binding, so a driver INVOKE sees later classes; methodDefinition contexts (which own their own data/procedure divisions) take a synthetic reshaping (direct-children-only accessor discipline); LINKAGE-formal resolution before field emission is where method LINKAGE→parameters slots in; the EC group gate spans all units and INVOKE sites emit EC propagation pickups (per Spec corrections #3 they surface EC-OO conditions, participating in the same propagation as CALL sites).

### Registry/GOBACK seam — OO bypasses the registry
`ProgramTable` (`src/WiseOwl.Cobol.Runtime/Control/ProgramTable.cs`) owns §2023:8.4.6.3 program-name resolution, §2023:14.6.2.3 instance-state, CANCEL, ExternalTable, and cross-assembly discovery via each module's one registration member `__CobolModule.EnsureRegistered()` (`Lowering/ProgramEmitter.cs`; DESIGN-external-repository §11.2) — all on the opaque `ICobolProgram.Call(CobolArg[], ManagedPointer?)` ABI, which D6 explicitly REJECTS for methods. So OO INVOKE bypasses the registry entirely (direct typed C# calls); classes need only type emission alongside program classes — registry involvement returns only if dynamic-name class lookup is ever wanted. Signals: STOP RUN → `BoundStop` → `throw new StopRun()` unwinds to Main; GOBACK → `BoundGoback` → `TerminationNodes.Goback` (`Lowering/Verbs/TerminationNodes.cs`: RETURNING move, RAISING staging, `throw new ProgramReturn()`) caught at the program's own `__Activate` (`Lowering/DispatchEmitter.cs`); EXIT PROGRAM is `__asCalled`-gated. The method context adds the third signal: method GOBACK → `BoundMethodReturn` → `throw new MethodReturn()` caught at the method entry (D8), with EXIT METHOD edition-gated per Spec corrections #2.

## ISO citations

- ISO/IEC 1989:2023 §2023:11.3 CLASS-ID paragraph (§2023:11.3.2 general format: `INHERITS FROM {object-class-name-2}…` — multiple inheritance; AS literal; IS FINAL; USING parameterized class — D12)
- §2023:9.3.12 / §2023:9.3.13 parameterized classes / interfaces; §2023:12.3.8.2 EXPANDS; §2023:12.3.8.3 SR3/SR4/SR7; §2023:12.3.8.4 GR1/GR5/GR7/GR8 — D12 (`Oo/OoExpansion.cs`)
- §2023:11.4 FACTORY paragraph + §2023:8.6.4 (one copy of each static/factory item per class) — FACTORY → `virtual`/`override` members of the per-class factory singleton (NOT C# statics: §2023:9.3.6 runtime-class dispatch + SELF-in-factory polymorphism, §2023:8.4.3.8.4 GR2)
- §2023:11.7 METHOD-ID paragraph (SR3 OVERRIDE needs matching non-FINAL base signature; SR4a redefining base signature w/o OVERRIDE is an error → no C# hiding; GR5 method-local shadows object data; SR6/7 GET/SET PROPERTY shape; SR2/8 OVERRIDE/FINAL not in prototypes)
- §2023:11.8 OBJECT paragraph (instance object definition; IMPLEMENTS interface-name list)
- §2023:8.4.3.8 SELF and SUPER (GR2 SELF resolves on the runtime class → virtual; GR3 SUPER restricted search → base.; SR4/5 object-class-name OF SUPER when 2+ bases)
- §2023:9.3.6 Method invocation (object→instance vs factory resolution; SUPER restricted search; match-rule 3c BY REFERENCE same class/category → typed `ref` is conformant)
- §2023:14.9.23 INVOKE statement (general format USING BY REFERENCE/CONTENT/VALUE/OMITTED + RETURNING; SR4 method-name lookup by receiver kind; SR6 universal ref forbids BY CONTENT/VALUE; SR7 identifier-2 method-name only for universal; GR5 null→EC-OO-NULL; GR6 default arg-passing; GR7b not-found→EC-OO-METHOD; GR8 RETURNING)
- §2023:9.3.5.3 (method resolution signature + parametric polymorphism is OPTIONAL)
- §2023:16.1 / §2023:16.2 the standard class BASE — New (§2023:16.2.1, BaseFactoryInterface) and FactoryObject (§2023:16.2.2, BaseInterface), present only in a class that inherits BASE (D4)
- §2023:13.18.60.4 USAGE OBJECT REFERENCE (typed vs universal object references)
- §2023:14.9.23.4 GR2b non-COBOL INVOKE is implementor-defined (basis for deferring .NET-object interop INVOKE)

### Verified 2023 line anchors (specs/ISO_COBOL_2023.md)

- Structure §2023:10.6: class-definition :12739-12750 (CLASS-ID modifiers :12742-12744 — AS/FINAL/INHERITS/USING ONLY); factory-definition :12752-12760; instance-definition :12762-12770 (both take IMPLEMENTS, :12755/:12765); interface-definition :12783-12796 (NO data division; methods are prototypes, :12823); method-definition :12798-12821 (attrs = [OVERRIDE] [IS FINAL] only; GET/SET PROPERTY selector :12810-12814); end markers §2023:10.7 :12883.
- §11 paragraph map: §2023:11.3 CLASS-ID :12999; §2023:11.4 FACTORY :13069; §2023:11.6 INTERFACE-ID :13157; §2023:11.7 METHOD-ID :13210; §2023:11.8 OBJECT :13295. Every method is implicitly RECURSIVE :12032.
- Spec corrections: method WS ban §2023:13.5.3 SR 1 :16461 (+ INVOKE SR 10 :28443); EXIT formats §2023:14.9.14.2 :27346-27381 + Annex E.2 removals :49034/:49036; INVOKE format §2023:14.9.23.2 :28376-28390 (no exception phrase), EC-OO-NULL :28506, EC-OO-METHOD :28528; ABSTRACT — zero matches in the whole spec.
- PROPERTY clause §2023:13.18.42 :21136-21170 (WS of factory/instance only, SR 1 :21153; elementary, no OCCURS, no ACTIVE-CLASS refs :21165; generated GET/SET :21170; property temps via implicit INVOKE :7393-7395).
- Universal object reference: §2023:13.18.60 USAGE :22636, GR 22b :22912, glossary :2352; INVOKE via universal forbids BY CONTENT/VALUE (SR 6 :28435); identifier-2 method-name ONLY with universal (SR 7 :28437); runtime (not compile-time) conformance :12291, EC-OO-UNIVERSAL :24756; EXCEPTION-OBJECT is implicitly universal :7249; NULL/SELF/SUPER are NOT :7283/:7331.
- EC-OO family: Table 13 under §2023:14.6.13.1.6 :24748-24756 — EC-OO-ARG-OMITTED / -CONFORMANCE / -EXCEPTION / -IMP / -METHOD / -NULL / -RESOURCE / -UNIVERSAL (all Fatal except EC-OO-IMP); object-view raise sites :7211-7229.
- RAISE §2023:14.9.29 :29727-29761 (RAISE identifier-1 = exception object; NULL/SUPER forbidden, SELF legal; unhandled-at-exit → EC-OO-EXCEPTION per §2023:14.6.13.1.5 :24575,:24602-24608) — the landed EC engine gets an object channel, not a new mechanism.
- Conformance is TWO distinct rule sets: §2023:14.8 (:25245, params :25270, returning :25419 — argument↔formal at INVOKE sites, cited by INVOKE SR 5c :28433; ANY LENGTH pairing :25375/:25377/:25414/:25503-25505) vs §2023:9.3.6 (:12105) + §2023:9.3.8.2 (:12294) / §2023:9.3.8.2.3 interfaces (:12309) — method-SIGNATURE conformance for override/implements (:12177,:12247); inline-invocation RETURNING may not be ANY LENGTH/ACTIVE-CLASS :7151; ANY LENGTH clause §2023:13.18.2 :17576 (SR 2 :17593).
- §2023:A.4.10 :40408-40414 — EXACTLY three optional OO items (CLASS-ID INHERITS repetition, INTERFACE-ID INHERITS repetition, parametric polymorphism §2023:9.3.5.3 :12102); ALL other OO surface (FACTORY/OBJECT, interfaces, PROPERTY, universal refs, object views, SELF/SUPER/NULL/EXCEPTION-OBJECT, INVOKE + inline invocation, ACTIVE-CLASS, single-INHERITS, RAISE with objects, EC-OO) is MANDATORY for a conforming 2023 implementation. Single INHERITS is mandatory; only the repetition is optional.

## Open questions (multiple inheritance is implemented, Hard problems; the rest are live here)

- Multiple class inheritance — RESOLVED: the copy model (Hard problems).
- Parametric polymorphism (overloading by method-resolution-signature, §2023:9.3.5.3) is OPTIONAL and currently deferred (no corpus use). If targeted, decide between C# name-mangling by signature vs leaning on the processor's object-management-system methodology the spec permits — an owner/architecture call about generated-name idiomaticity.
- Grammar extension scope/ordering — MOSTLY RESOLVED: FACTORY, OVERRIDE/[IS] FINAL, INTERFACE-ID/IMPLEMENTS, and PROPERTY (clause + GET/SET selector) are ALL implemented behind `{is2002()}?` gates with paired pre-2002 diagnostics and matrix rows. Still missing: method-name `AS literal` (the qualified `object-class-name OF SUPER` is implemented) (per §2023:A.4.10 :40408-40414 both MANDATORY for a conforming 2023 implementation — sequencing, never optional scope).
- INTERFACE-ID + IMPLEMENTS → C# interfaces — RESOLVED: an explicit BINDER conformance pass is REQUIRED, not optional; Roslyn satisfaction is provably insufficient in both directions (lossy projections under-reject: 9(4)/9(8) both `ManagedPointer<string>`; covariant returns over-reject: rules 5a/5c2 permit what C# interface implementations forbid — cured by explicit-implementation adapters). See the INTERFACE/PROPERTY implementation note.
- EC-OO — RESOLVED: the exception-OBJECT channel rides the EC engine through ONE signal architecture (BoundRaising carries ObjectSource; ExceptionEngine carries the object register + a propagation slot mutually exclusive with the named slot; the SAME propagation-pickup emission consumed at CALL AND every INVOKE site incl. universal dispatch). RAISE identifier-1 (never fatal by itself, GR2 — continue-after-RAISE golden-proven), EXCEPTION-OBJECT (CobolObject? per D-U1; the "EXCEPTION-OBJECT" LastName SENTINEL makes §2023:15.33.3 RV1's EXCEPTION-STATUS work with ZERO function changes), USE Format 4 (__EcObjDispatch — the operand is the discriminated `BoundEoOperand`, `BoundEoClass(OoClassSymbol)` | `BoundEoInterface(OoInterfaceSymbol)`, both resolved through `ObjectClassNames`'s §2023:8.4.6.4 scope; GR14 is TWO PASSES — every object-class-name-1 entry in source order, then, only if none qualified, every interface-name-1 entry — and each pass tests its alternative's OWN census of emitted C# types: GR14a selects a FACTORY OR INSTANCE object of the class or a subclass and the two are DISJOINT emitted hierarchies, so a class entry tests `OoClassSymbol.FactoryOrInstanceClrNames` as one C# or-pattern, `__obj is FOO or __FACTORY_FOO`, while GR14b's IMPLEMENTS closure (§2023:11.8.4 GR2 / §2023:11.4.4 GR2) rides `is` over the single emitted interface both halves carry, `OoInterfaceSymbol.ImplementedClrNames`; GR3: F4 replaces the F1/F3 tiers for object raises), method/program GOBACK//EXIT RAISING identifier (SR4a discharged at COMPILE time — with SR4d no-universal and factory objects unable to enter typed references, the activated-side rule-1 check is STATICALLY true in v1; the D-EO5 note), the rule-4 EC-OO-EXCEPTION conversion (fatal; enters the F3 tiers — surviving needs RESUME, the standard fatal-EC protocol), SET … TO EXCEPTION-OBJECT (universal target copies; typed target runtime-narrows → EC-OO-UNIVERSAL). The EXCEPTION-OBJECT word is §2023:8.9-reserved 2002+; references in object-operand positions (objectReference / the SET re-route shape) are EXEMPT from the 0901 funnel — the reservation is what makes the reference unambiguous. Method declaratives are implemented (a method selects over its OWN USE statements through method-local selection machinery; CONDITIONS_EXCEPTIONS_DESIGN, METHOD-SCOPED SELECTION). Residue (0899-named): PROPAGATE ON; object VIEWS (§2023:8.4.3.5, EC-OO-CONFORMANCE) — MANDATORY per §2023:A.4.10 (not one of the three optional OO items), sequenced as the narrowing surface.
