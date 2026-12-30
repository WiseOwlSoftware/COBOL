# DESIGN — The §2023:8.13 external repository and the .NET host surface

**Status:** DESIGN (adopted shape). Owner decisions, kb/Work PB1099 Q3: **the repository IS ECMA-335
assembly metadata plus COBOL-specific custom attributes** (no bespoke file format); **COBOL-to-COBOL activation keeps
the existing boundary unchanged** — `ICobolProgram.Call(CobolArg[], CobolArg?)` behind `ProgramTable.CallProgram`,
with its instance model, GR3 d)/e)/f) checks, INITIAL/CANCEL and nonfatal dispatcher — and the repository's
signatures are what the COMPILER verifies; **every program and function gets a generated, typed .NET entry** that
packs `CobolArg`s and calls that one boundary, and that entry is the ONE host surface (the untyped host route is
retired when it lands; a trimmed or AOT application composes the programs it calls; every loss of a host value is
refused); and the two standing directives: **COBOL semantics are honored
regardless of cost**, and **otherwise the surface stays as close to .NET as possible** (strongly typed host calls,
ECMA-335 metadata and attributes, no bespoke formats). This is the "R44 design doc" that `docs/CONFORMANCE.md` rows
DOC-A.1-66/-67/-138/-161/-162 defer to; §9 carries the text those rows take. **Implementation:** every piece of §21 is in the tree.
The design describes the tree. Where the code settled a point differently and correctly the design adopts the code; where
following the approved text would have regressed a rule (the type of a restricted program- or function-pointer, §6.4) it
states the corrected mechanism. §6.2's encoding rules, §6.4, §8.0, §11.2, §17.1's case shape and §21's piece lists are the
parts the implementation follows.

**Scope:** the compile-time resolution of every REPOSITORY-paragraph specifier against information outside the
compilation group (ISO §2023:8.13, §2023:12.3.8); the metadata that carries that information; the two user mechanisms (update,
check); cross-assembly classes, interfaces, parameterized definitions and expansions; the run-time locator the
registry shares with the binder; the typed .NET host entry; the extension point for COBOL calling plain .NET.
Dimension: **binder repository resolution + backend metadata emission + the run-time locate + the host surface**.
Sibling docs own the data model (`DataItem`/`PicInfo`), the OO mapping (`docs/OO_DESIGN.md`), the
inter-program runtime (`docs/INTERPROGRAM_DESIGN.md`) and the backend seam
(`docs/rearchitecture/DESIGN-codegen-backend.md`); where this design changes what they describe, the change is stated
here and those documents are corrected to match it in the slice that makes the change (§20, §21).

**SSOT alignment:** `docs/DESIGN.md` §1 (typed-native only; one mechanism per job; phases one-directional;
backend-neutral bound tree) and §18. CLAUDE.md rule 4 governs the shape: ONE resolver behind which the compilation
group and the metadata-backed store are two providers; ONE activation boundary, which every COBOL CALL, every
pointer activation, every function activation and every .NET host entry crosses.

**Not in this design:** the BY REFERENCE aliasing of GROUP and REDEFINED formals (§2023:14.2.3 GR8 for a group passed
twice, or read by a callback while the callee is active) is the boundary's own obligation and is owned by
the boundary's cell carrier (the group is claimed by the existing `StorageCell` forcer and crosses as a cell + offset + width
area, the callee's formal a window over it). The cell carrier is the prerequisite for GR8 on group formals; nothing here
re-solves it, and the host entry inherits its carrier through the one argument renderer (§4.3). Because the cell
carries managed slots, the same carrier takes a strongly-typed group with an object-reference or
pointer leaf across the boundary; no leaf vector is on the program ABI (§21).

> **Reading guide.** §0 is the decision list. §2 maps every ISO obligation to the design element that satisfies it.
> §3 is the platform evidence, including the experiments. §4 is the activation boundary and the .NET host entry. §5–§11
> are the repository proper. §12 is the exact change to the current code. §17 is the test plan, §18
> rejected alternatives, §19 the decisions, §20 the sibling-document facts, §21 the landing-order constraints. The
> work notes are not in this document (CLAUDE.md rule 8: `kb/Work/` is the one register).

---

## 0. TL;DR — the decisions

1. **The repository is the compiled assembly.** Every assembly `cobol` produces carries, for every source unit it
   compiled — program, function, class, interface, program prototype, function prototype, parameterized class or
   interface, expansion — its §2023:8.13 information as ECMA-335 metadata (the CLR type/method/parameter where one exists)
   plus a versioned family of custom attributes in `WiseOwl.Cobol.Runtime.Repository` for every fact the CLR cannot
   express. The assembly-level `[CobolRepository]` attribute IS the per-assembly index; a directory of assemblies IS a
   repository directory (§7). It is read with `System.Reflection.Metadata` and never loaded (§3.1, r6-meta).
2. **The COBOL-to-COBOL boundary is the existing one, unchanged** (owner decision). A CALL — through a
   prototype from the group or from the repository, by literal, by data-name, through a program pointer — and a
   function activation all render `CobolArg[]` and cross `ProgramTable.CallProgram` (§4.1, §4.2). The repository
   adds COMPILE-TIME information only: a CALL through a repository prototype is bound and checked against the
   recorded signature exactly as a CALL through an in-group prototype is; at run time the program is located by
   name and GR3 d)'s run-time check runs as it does today.
3. **Prototype conformance across separately compiled units is the existing comparator over the recorded
   description tree** (§6.3, §8.2, §9.2): `PrototypeSignatures.Same` — §2023:13.7.3 SR2's "shall match the description",
   in which data-names and intermediate grouping take no part (golden
   `conformance-suite/cases/13.7-Linkage-section/pb1115_prototype_group_description`).
   Data-names are recorded for diagnostics and the host surface and are never part of signature identity; a
   type-name is (§2023:8.5.3.1, §6.3).
4. **The ONE .NET host surface, generated into the program's own assembly** (§4.3, §4.4; §2023:14.2.3 GR13 and A.1
   item 141 make its restrictions and mechanisms the implementor's): for every outermost program and every
   function — definition or prototype — one `public static class` in `Cobol.<assembly>` whose `Call` method takes
   typed .NET parameters derived from the formal's DESCRIPTION (integral numeric as `long`/`Int128`, scaled as
   `decimal`, character items as `string`, a group as a published record struct with `AsImage`/`FromImage`), and,
   for a program, a `Cancel` method. `Call` lands each host value EXACTLY or refuses it with an
   `ArgumentOutOfRangeException` before anything is activated (owner decision: every loss is refused), renders the
   `CobolArg`s a COBOL CALL renders for arguments of the formals' own descriptions, calls
   `ProgramTable.CallProgram`, and decodes the results by ONE validity rule. That method IS the repository anchor
   of the unit's signature (its parameters carry the formal attributes). It performs no activation step: GR3 b)–i)
   are the boundary's. It is a generated CALLER, not a layer over an older API, and the untyped host route
   (`ProgramTable.CallProgram` / `ICobolProgram.Call` named as a host API) is retired in the change that lands it
   (owner decision; §4.4).
5. **Identities, not words; signatures, not names.** Every fact in a record that names something outside the unit — a
   class or interface in an object-reference description, a RAISING object class, a skeleton's own REPOSITORY
   resolutions — is recorded by EXTERNALIZED identity and compared as one; a dynamic-length structure and a restricted
   data-pointer's type declaration by DEFINITION; a restricted program- or function-pointer by the SIGNATURE of its
   prototype (§2023:13.18.60.4 GR25 / GR26), recorded in full and compared by signature, never by name or identity (§6.4).
   Words are per source element: a per-source-element `RepositoryScope` maps them (§8.7).
6. **The schema is what the comparators read** (§6.3) — every `PicInfo` member by value, REDEFINES subordinates,
   type declarations, structures, referenced prototypes — and the round-trip tests of §17.2 hold that true.
7. **Attributes, not custom modifiers; Roslyn stays; direct IL stays a free axis** (§3.3, §3.9).
8. **ONE resolver, two providers, documented search order; first match wins; a differing shadowed entry warns**
   (§8.6). A specifier of any kind names its unit by EXTERNALIZED NAME (GR10/GR11 a)–c) literally);
   when that misses and the specifier writes no literal, the WORD is honored — the group's unit that declares it, then the repository's recorded word
   (§2023:12.3.8.3 SR10, SR14); whenever the externalized-name step selects one unit and a DIFFERENT unit carries the word,
   the externalized name wins, as GnuCOBOL 3.2 does for a function, with warning REPO-13 — in one group or across the repository
   (determination D-R3, §8.3; owner decision).
9. **Parameterized classes and interfaces cross assemblies, one CLR type per expansion (D3).** A skeleton publishes
   its post-text-manipulation source with its specifier RESOLUTIONS and its compile state; every expansion records
   an `ExpansionKey` — a hash of everything that decides what the expansion MEANS, never of bytes or MVIDs; an
   expander imports an existing expansion of the same name and key, even when that creates an assembly reference
   cycle with its own previous build (the CLR and Roslyn accept one); otherwise it expands, into its own
   deterministic assembly when the expansion's code references no class of the expanding group and into the group's
   assembly when it does. A same-name, same-identities expansion with a DIFFERENT key is stale and is named with
   every assembly that references it (§10.5).
10. **Mechanisms:** `--repository-update on|off` (default `on`), `--repository-check on|off` (default `on`;
    compares the previous build of this output AND every published prototype/definition of the same name in the
    search space), `--repository-definitions on|off` (default `off`: whether a published class that is not FINAL
    carries its definition, so a later module may copy it), `--repository DIR`, `--reference FILE.dll` (§9).
    A skeleton always carries its source (an expansion cannot be built without it); a class carries its own only
    when its publisher asks, because the carried definition is the publisher's source text. A module that copies an
    imported class into a subclass of several superclasses binds that definition again as the copy's source and records
    its digest; the copy's type initializer refuses a deployed class whose definition differs (docs/OO_DESIGN.md, "A copy
    of an imported class"; `CopiedDefinition`).
11. **One locator, one namespace per assembly, one version guard.** `RepositoryLocator` serves the binder and the
    run-time probe (§7.4, §11.2); every emitted type lives in the ONE-SEGMENT namespace `Cobol.<sanitized assembly
    simple name>` and generated code spells every foreign name `global::`-qualified (§4.5); every entry records the
    runtime `AssemblyVersion` major it compiled against (`PublicApiAnalyzers` tie it to the runtime's public surface)
    AND the compiler's call-ABI version (the crossing form and width of every boundary item), and both are refused
    on a mismatch at compile time, at the probe and at module registration (§15.4). Target .NET 10 LTS (§3.8).
12. **AOT and trimming are host-composed** (owner decision): with the dynamic probe switched off, the
    application's .NET host registers every COBOL assembly it composes through that assembly's one registration
    member, `__CobolModule.EnsureRegistered()`; no compile-time module reference is added (§7.3 stands; §15.5).

---

## 1. Purpose, scope, non-goals

### 1.1 Purpose
ISO §2023:8.13 says the external repository "contains all information required for activating programs, functions, or
methods and for checking conformance", and §2023:12.3.8 makes it the third source every REPOSITORY specifier may resolve
against. Without one, `REPOSITORY. PROGRAM NOSUCHPG. FUNCTION NOSUCHFN. CLASS NOSUCHCL.` would compile clean (it is
REPO-1, COBOL5962, at each specifier): each consumer
would read the clause its own way (a program prototype with a null signature, a refusal at a function's use,
COBOL0813/0821/0859 at a class's use, a silent property). And a .NET program could reach a COBOL program only through
the untyped `ProgramTable.CallProgram(name, callerPath, CobolArg[])`, which `docs/CONFORMANCE.md`
DOC-A.1-65/-116/-141/-167 document as the host API. This design gives the clause one reading and every program a typed
.NET entry over the one boundary, and makes that entry the only host surface.

### 1.2 Scope
- The REPOSITORY paragraph's five externally-resolvable specifier kinds (§2023:12.3.8.1 "allows specification of program
  prototype names, function prototype names, property-names, class names, and interface names that may be used
  within the scope of this environment division"). The intrinsic specifier resolves against §2023:8.11 and is out of scope.
- The information a compiled unit publishes, its carrier, how a later compilation finds and reads it, and how the
  result feeds the EXISTING conformance checks unchanged.
- The two implementor mechanisms and their user documentation; cross-assembly classes, interfaces, skeletons and
  expansions; the run-time locate.
- The generated .NET host entry per program and function (§4.3).
- The extension point for plain .NET types (§4.6).

### 1.3 Non-goals
- Any change to the COBOL-to-COBOL activation boundary (`ICobolProgram`, `CobolArg`, `ProgramTable.CallProgram`),
  including group-formal aliasing.
- A direct-IL backend (§3.9 says what it must emit; it is not started here).
- Parametric polymorphism ("Parametric polymorphism is an optional feature", §2023:9.3.5.3 GR7; A.4.10 item 3, not
  claimed) and multiple inheritance (A.4.10 item 1). Parameterized classes are NOT this and are in scope (§10.5).
- Implementing the plain-.NET provider of §4.6; the resolver and schema admit it, a later slice builds it.
- Incremental builds or a compiled-program cache.

---

## 2. The ISO obligation table

Each quotation was run through `cite.py --check`. **(group)** marks a row the in-group arm already satisfies.

| Clause | Obligation | Satisfied by |
|---|---|---|
| §2023:8.13 ¶1 | "The external repository contains all information required for activating programs, functions, or methods and for checking conformance" | §5, §6; activation information is the externalized name and the index entry (activation is by name, §11.2) |
| §2023:8.13 list | externalized name; type of source unit; "the description of the parameters of the source unit, if any, and the manner of receiving parameters (by reference or by value) and whether they are optional or not"; returning item; exceptions; "the entry convention of the source unit, if any"; object properties; methods; "type declarations required for the description of parameters and returning items"; DECIMAL-POINT IS COMMA; currencies; "any external locale identification for locales associated with formal parameters or returning items of the source unit"; "any other information that the implementor requires" | §5.3 |
| §2023:8.13 ¶2 | "This information about a source unit, excluding the externalized name of the source unit, is called its signature"; "Whether the information is taken from a prototype or a definition, the information stored in the external repository about the signature of a program or a function is the same" | §5.2, §6.3 — one record shape from `RepositoryRecord.Of(BoundUnit)` for both; identity is the description compare, in which data-names and intermediate grouping take no part and type-names do (§2023:8.5.3.1; §17.2) |
| §2023:8.13 ¶3 | "The implementor shall provide a mechanism that allows the user to specify whether to update the external repository when a compilation unit is compiled" | §9.1 |
| §2023:8.13 ¶4 | "whether to flag differences in prototypes and definitions in the compilation group from the information in the external repository" | §9.2, REPO-9 |
| §2023:8.13 ¶5 | "The details on the association of the name of a source unit with information in the external repository are specified in 12.3.8, REPOSITORY paragraph" | §8 |
| §2023:12.3.8.3 SR1 | "all the specifications for that name shall be identical" | (group) `DataBinder.CheckRepositorySpecification` |
| §2023:12.3.8.3 SR2 | literals "shall be alphanumeric literals or national literals and shall be neither figurative constants nor zero-length literals" | (group) `ExternalizedName.Screen` |
| §2023:12.3.8.3 SR3, SR4/SR7 | EXPANDS placement; operands declared in the same REPOSITORY | (group) `OoExpansion`; across assemblies §10.5 |
| §2023:12.3.8.3 SR5/SR8 | "references to object-class-name-1 are to that class definition and this class-specifier is ignored" | (group) `RepositoryScope.Build`; the group is asked first |
| §2023:12.3.8.3 SR6 | "If literal-1 is specified, there shall be information in the external repository for the class literal-1"; "If literal-1 is not specified, there shall be information in the external repository for the class object-class-name-1" | §8.4; REPO-1 |
| §2023:12.3.8.3 SR9 | "If literal-2 is specified, there shall be information in the external repository for the interface literal-2" (and the twin) | §8.4; REPO-1 |
| §2023:12.3.8.3 SR10 | the name shall be a prototype in the group, "the name of a function definition specified previously in this compilation group", or "the name of a function for which information exists in the external repository" | §8.3 (legality: all three alternatives honored), REPO-1 |
| §2023:12.3.8.3 SR11 | self-naming function specifier ignored | (group) `RepositoryPrototypeBinder.ResolveFunctions` (the `ContainingDefinitions` function member) |
| §2023:12.3.8.3 SR14 | the name shall be a prototype in the group, "the name of a program definition specified previously in this compilation group", or "the name of a program for which information exists in the external repository" | §8.2, REPO-1 |
| §2023:12.3.8.3 SR15 | self/containing-program specifier ignored | (group) `RepositoryPrototypeBinder.ResolvePrograms` |
| §2023:12.3.8.3 SR16 | "there shall be information in the external repository for the property property-name-1 that is part of one of the classes or interfaces that are declared in this REPOSITORY paragraph" (and the literal twin; §19 T1) | §8.5; REPO-1 |
| §2023:12.3.8.4 GR1/GR7 | "If object-class-name-1 is a class described with the USING phrase, object-class-name-1 may be specified only in the REPOSITORY paragraph" | (group) `ObjectClassNames`; an imported skeleton likewise (§10.5) |
| §2023:12.3.8.4 GR2 ¶1 | "The implementor shall specify when the AS phrase is required" | §8.1 D-R2 |
| §2023:12.3.8.4 GR2 ¶2 | the property literal "is the externalized name known to the operating environment for a method that implements the named property" | §8.5 D-R5 (§2023:11.7.4 GR1a: "If the PROPERTY clause is specified, the name is implementor-defined") |
| §2023:12.3.8.4 GR5/GR8 | "a class object-class-name-1 is created from the parameterized class object-class-name-2" | (group) `OoExpansion`; §10.5 |
| §2023:12.3.8.4 GR6 / GR9 | "It is implementor-defined how the information in the class specifier and the external repository are used to determine which class is used" / the interface twin (A.1 161/162) | §8.4, §9.4 |
| §2023:12.3.8.4 GR10a | IF "the externalized name of the program prototype is the externalized name of a program definition specified previously in the same compilation group" THEN "the details are taken from that program definition, which is the program that will be called, and the details in the external repository are ignored" | §8.2 step 1 (externalized name AND source order) |
| §2023:12.3.8.4 GR10b | "the details are taken from that program prototype definition and the details in the external repository are ignored" | §8.2 step 2 |
| §2023:12.3.8.4 GR10c | "the details are taken from the external repository for the program with the same name as the externalized name of the program prototype" | §8.2 step 3 — the record decoded from the entry's host-entry method (§5.3) |
| §2023:12.3.8.4 GR10 NOTE 1 | "Literal-3, if specified, is the externalized name of the program prototype; otherwise, the externalized name is program-prototype-name-1" | `ProgramSpecifier.ExternalizedName` |
| §2023:12.3.8.4 GR11 a)–c) | the function twin: "if the externalized name of the function prototype is the externalized name of a function definition specified previously in the same compilation group" … "the details are taken from the external repository for the function with the same name as the externalized name of the function prototype" | §8.3 (externalized name; SR10's word alternative when all three miss and no literal is written — determination D-R3) |
| §2023:12.3.8.4 GR12–GR14 | intrinsic precedence / keyword omission / ALL | (group) |
| §2023:12.3.8.4 GR15 | "Property-name-1 is the name of an object property that may be used throughout the scope of the containing environment division" | §8.5 |
| §2023:8.4.6.7 | "A user-function-name may be referenced in the REPOSITORY paragraph of any source element that follows that function definition" … "if the external repository is updated, in any subsequently-compiled source unit that specifies that user-function-name as a function-prototype-name in its REPOSITORY paragraph" | §8.3 D-R3 — the record carries the user-function-name beside the externalized name and the provider answers a word lookup (`FunctionsByWord`) when GR11 a)–c) miss for a specifier without a literal; REPO-13 when the externalized-name step and the word name different functions |
| §2023:13.7.3 SR2 | "The description of the formal parameters and the returning item that appear in the linkage section of a function prototype or a program prototype shall match the description of the formal parameters and the returning item in the corresponding function definition or program definition" | (group) `PrototypeSignatures.Same` → COBOL1513; across units the same comparator over the decoded record (§9.2, REPO-9) |
| §2023:10.6.3 GR1 | "Compilation of a program prototype definition or a function prototype definition generates information required for the external repository" | §7.2 — a prototype unit compiles to its host-entry class carrying the signature, and its index entry |
| §2023:10.6.2 SR2/SR3 | "If a compilation group contains both a program definition and a program prototype definition with the same externalized name, the signatures of these two compilation units shall be the same" (and the function twin) | (group) COBOL1513 — within ONE compilation group only; across groups a difference is §2023:8.13 ¶4's "flag differences" (REPO-9, §9.2), never an error |
| §2023:14.9.4.4 GR3 b)–i) | locate ("the runtime system attempts to locate the program being called"), GR3 d) conformance "if checking for it is enabled in both the activated program and activating runtime element", GR3 e) externals, GR3 f) recursion, GR3 i) "If the program was successfully called, after control is returned from the called program the ON EXCEPTION phrase, if specified, is ignored" | the existing boundary, unchanged (§4.1); the host entry crosses it with checking enabled on its side (§4.3) |
| §2023:14.2.3 GR8–GR10 | BY REFERENCE "operates as if the formal parameter occupies the same storage area as the argument"; BY CONTENT/BY VALUE "if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase" | the boundary (the cell carrier for group formals); the host entry lands host values by the same rule, refuses any landing that would lose a digit, a sign or a character (GR13), and gives one host variable passed twice one storage (§4.3) |
| §2023:14.2.3 GR6 NOTE 1 | "In COBOL, the storage for the returning item is allocated in the activating source unit" | the host entry allocates the RETURNING receiver, as a COBOL activator does (§4.3) |
| §2023:8.3.2.2 | "Within a run unit, all instances of a given name that is externalized to the operating environment shall identify the same kind of entity or item"; "when two or more source elements identify something with the same externalized name, they refer to the same instance"; "The implementor defines the formation and mapping rules of these names" | §8.6; `ExternalizedNames` (DOC-A.1-68); §4.3 (one host class per externalized name per assembly; every class activates the one program by name); §11.2 (a second module carrying an already-registered outermost name is refused) |
| §2023:14.2.3 GR13; A.1 141 | "When either the activating or the activated runtime element is other than a COBOL runtime element, the implementor shall specify the restrictions and mechanisms for all supported language products"; "Procedure division header rules when either the activating or the activated runtime element is not a COBOL element" | §4.3 (the host entry: parameter matching, representation, return of a value, omission, the refusals, the exception contract), §9.4 (DOC-A.1-141's text) |
| §2023:14.2.2 SR2 | BY VALUE data "shall be defined as a data item of class numeric, message-tag, object, or pointer" | §4.3's host-type table (no OPTIONAL BY VALUE; message-tag has no item, §4.3) |
| §2023:13.18.2.3 SR2/SR4 | ANY LENGTH only "in an elementary level 1 entry in the linkage section of a function, of a contained program, or of a method that is not a property method", and in a function "as a formal parameter with the BY REFERENCE phrase" | §4.3's host-type table (no ANY LENGTH RETURNING, ANY LENGTH only on a function's BY REFERENCE formal) |
| §2023:8.8.4.4.4 GR3n | the NUMERIC class test: "consists entirely of a valid representation for the usage" (and the display/national arm) | §4.3 — the ONE validity rule for write-back and RETURNING at the host door (`NumericImage.IsNumericImage`) |
| §2023:9.3.12 | "Within a run unit, two classes with the same externalized object-class-name that are created by expanding the same parameterized class with the same actual parameters are the same class instance. If two classes expand a parameterized class with different actual parameters, they are not the same class instance and shall not have the same externalized object-class-name." | §10.5 (D3: one CLR type per (name, triple) by reuse of the expansion of the same `ExpansionKey`; a superseded key is a stale caller REPO-9 names; the "shall not" is reported where the two will necessarily share a run unit) |
| A.1 66 / 67 / 161 / 162 | "External repository (mechanism for specifying whether checking and updating occur)"; "External repository information (other information beyond the required information)"; "how external repository and class-specifier determine which class is used"; "how interface specifier and external repository determine which interface is used" | §9 |

---

## 3. Platform facts and the emission axis

### 3.1 Facts verified (source in parentheses; unverified items marked)
- **Toolchain** (`dotnet --list-sdks/--list-runtimes`): SDKs 10.0.303, **10.0.401**, 11.0.100-preview.7; runtimes 10.0.11,
  10.0.12, 11.0.0-preview.7. The repo targets `net10.0`, `LangVersion 14`, `Nullable enable`, `TreatWarningsAsErrors`
  (`Directory.Build.props`). The runtime project's `AssemblyVersion` carries the runtime major and minor (§15.4; the major is raised whenever a shipped runtime
  member is removed or changed; DESIGN-runtime-library.md), on which §15.4 keys the ABI guard. The emitted assembly's simple name is the output file's base name
  (`CompilerDriver.Compile`); `BackendOptions.AssemblyName`'s remark "(the COBOL PROGRAM-ID)" is wrong and is
  corrected (§12).
- **Support policy** (dotnet.microsoft.com): .NET 10 is LTS; .NET 9 is STS; .NET 8 is LTS; "LTS releases get free support and patches for three years. STS releases
  get free support and patches for two years".
- **Measured — assemblies (scratchpad `circ/`, csc 10.0.401, runtime 10.0.12):** circular assembly references compile
  and run (two-pass build); mutual inheritance across assemblies runs; a second `LoadFromAssemblyPath` of one simple
  name in the Default ALC fails ("Assembly with same name is already loaded").
- **Measured — reading without loading (scratchpad `r6/meta/`):** an assembly `T.dll` whose public static class
  carries `[CobolUnit(Program, "P1GQDEF", "P1GQ")]` and whose `Call` method's parameter carries `[CobolFormal(0,
  "D-G")]` and four `[CobolDescription(ordinal, parent, …)]` attributes (the pb1115 definition's `D-G` / `D-S` /
  `D-A` / `D-B` tree), plus `[assembly: CobolRepository(1, "1.0.0", Units = …, Registrar = …)]`, is decoded by
  `PEReader(stream, PrefetchMetadata)` + `MetadataReader` + `CustomAttribute.DecodeValue` with a 20-line
  primitive/string/enum provider: every fixed and named argument is recovered, **with the attribute-defining assembly
  deleted from disk**, `T` and the attribute assembly are not loaded into the reading process, and `T.dll` is renamed
  and restored right after the read (no handle held). The provider cannot see an enum's underlying type without the
  defining assembly, so the schema fixes every enum as `int`-backed (§6.2).
- **Measured — the host entry over the boundary (scratchpad `r6/host/`, the worktree's `cobol` build):** `HSUB`
  (`USING LK-AMOUNT PIC S9(7)V99, LK-REC (LK-ID PIC 9(4), LK-NAME PIC X(10)), BY VALUE LK-FLAG PIC S9(4) COMP-5, BY
  REFERENCE OPTIONAL LK-NOTE PIC X(8) RETURNING LK-RESULT PIC S9(9)`) compiled by the current compiler, called from a C#
  host through a hand-written entry of exactly §4.3's shape (`Call(ref decimal, ref LK_REC, long, ref string?)` →
  `CobolArg[]` → `ProgramTable.CallProgram(…, callerPath: null, …, siteArgMismatchChecking: true)` → write-back):
  call 1 `amt=20.51 id=42 name='CHANGED   ' note='NOTED   ' result=1` (10.25 × 2 + 0.01 through a scaled `decimal`;
  the group through the record struct's `AsImage`/`FromImage`; the BY VALUE `1` landed by `CobolArgAdapt.LandForFormal`
  into the COMP-5 formal; RETURNING decoded); call 2 with `null` for the OPTIONAL formal prints `HSUB: NOTE OMITTED`
  (the callee's `IS OMITTED` true), `result=2` (one WORKING-STORAGE across two host activations — the boundary's
  instance model), `id=40` (BY VALUE `-2`); `HALIAS.Call(ref x, ref x)` with the callee's `MOVE 5 TO LK-A` / `DISPLAY
  LK-B` prints `LK-B=0005` and the host's `x=5` (one storage for one host variable, `HostFormals`); two distinct
  variables print `LK-B=0009`, `y=5 z=9`.
- **Measured — the host door's refusals and validity rule (scratchpad `r7/brk/`, the same build; entries written to
  §4.3's revised shape):** `HRET` (`PROCEDURE DIVISION RETURNING LK-R PIC S9(9)`, `LK-RX REDEFINES LK-R PIC X(9)`,
  `MOVE "ABC" TO LK-RX`) — a COBOL caller's receiver holds `[ABC      ]` and is NOT NUMERIC; the entry's one validity
  rule throws `FormatException` instead of returning a number (a plain decode returns `0`). `HAL2(ref x, ref x)` over formals `PIC
  9(4)` and `PIC 9(8)` is refused with `ArgumentException` before activation and `x` is unchanged (one shared storage
  would let the last write-back win, `x=1234`). Every loss is refused with `ArgumentOutOfRangeException` naming the
  parameter and nothing activated: `12345` into `9(4)` (high order), `-1` into unsigned `9(4)` (sign), `1.005m` into
  `S9(7)V99` (low order), `99999` and `40000` into a BY VALUE `S9(4) COMP-5` (the storage's capacity; the CALL lane's
  `LandForFormal(checking: true)` would have thrown `CobolSizeError` from inside the boundary), an 11-character name
  into `PIC X(10)`. Exact values (`32767`, `-32768`) pass; the entry's `Cancel()` resets WORKING-STORAGE (results
  `1 2`, after `Cancel` `1`).
- **Measured — published names (scratchpad `r7/names/`):** `PROGRAM-ID. CUSTP AS "CUST"` with `01 CUST (05 CUST, 05 F,
  05 F, 05 F-2, 05 G (10 X))` compiles, and a host built `-warnaserror` against the §4.3 naming rule (class `CUST`,
  record `CUST_Record` with `CUST`, `F`, `F_2`, `F_2_2`, `G`, `G_Record`) round-trips it (`MOVE 7 TO F-2` arrives in
  `F_2_2`); a record whose words are `AsImage`, `Equals`, `ToString`, its own name and `CALL` compiles as `AsImage_2`,
  `Equals_2`, `ToString_2`, `R`, `CALL`. The same words broke the INTERNAL record struct (a subordinate named
  `AsImage` or `Equals` drew CS0102 in `_T_0`, the internal allocator not being seeded with the struct's own
  members); the one seeded allocator of §4.5 removed that for the internal struct and serves the
  published one.
- **Measured — namespaces (scratchpad `r7/ns/`):** `PAY.dll` (type `Cobol.PAY.V2`) beside `PAY.V2.dll` (namespace
  `Cobol.PAY.V2`) fails a host compile with CS0434 (and a COBOL group's source type with CS0437); with the
  one-segment namespace `Cobol.PAY_u002E_V2` both compile clean under `-warnaserror`.
- **Measured — host composition (scratchpad `r7/compose/`):** `MAINP` does `CALL "LIBP"`; `LIBP` is compiled into
  `Lib.dll`, so the sibling probe (which loads `LIBP.dll`) cannot find it. A host that registers only `MAINP`'s module
  sees `MAINP: LIBP NOT FOUND` (ON EXCEPTION); one that registers both sees `LIBP SET W-N=0042` — registration by the
  host composes the run unit with no probe and no reference from `MAINP` to `Lib`.
- **Measured — Roslyn diagnostics on collisions and legal source (scratchpad `r6/warn/`, csc 10.0.401):** a source
  type or namespace that meets an imported type or namespace of the same full name draws **CS0436** (type vs imported type),
  **CS0435** (namespace vs imported type) and **CS0437** (type vs imported namespace) — each a WARNING by default, and
  each means the compile silently picked one of two declarations; `b == b` draws **CS1718** — the C# a legal COBOL
  `IF B = B` generates.
- **Measured — prototype conformance (scratchpad `r6/pb1115/`, the worktree's `cobol` build):** the golden
  `conformance-suite/cases/13.7-Linkage-section/pb1115_prototype_group_description` (prototype `L-G` / `L-A` / `L-B`, definition `D-G` / `03 D-S` / `D-A` /
  `D-B`) compiles and prints `A=07 B=XY` / `W-A=12 W-B=ZZ`; the negative `pb1115-prototype-group-subordinates` (the
  two fields swapped) draws COBOL1513. That comparator, fed the decoded record, is the cross-unit check (§9.2).
- **`MetadataBuilder` / `PersistedAssemblyBuilder` / `UnmanagedCallersOnly` / trimming** (learn.microsoft.com): as cited
  in §3.3–§3.7: `SignatureTypeEncoder.CustomModifiers()` exists; `AddParameter(ParameterAttributes, StringHandle, int)`;
  `ParameterAttributes.Optional/HasDefault`; `PersistedAssemblyBuilder` is .NET 9+ and "require[s] a fully trusted
  environment"; `UnmanagedCallersOnly` methods "Must be marked static", "Must not be called from managed code", "Must
  only have blittable arguments"; the trimming guidance: `IsTrimmable`, `IsAotCompatible`, `[RequiresUnreferencedCode]`,
  `[DynamicallyAccessedMembers]`, `[FeatureSwitchDefinition]` / `[FeatureGuard]` (.NET 9+), "Avoid reflection when
  possible".
- **C# cannot declare arbitrary `modreq`/`modopt`** (csharplang "ref-readonly-parameters"; dotnet/runtime #43088:
  "modreq can't be directly added to a method signature in C#").
- **Not verified on a page:** `MetadataReader`'s trim-safety (reasoned; see §17.5); Micro Focus directive defaults;
  .NET 11 GA date beyond trade press.

### 3.2 The precedent: the legacy compiler's direct emission
The legacy compiler's `CodeGen/CilEmitter.cs` (deleted from `main` by PHASE 15 Cut 2;
`docs/rearchitecture/LEGACY-ARCHIVE.md` names the tag that preserves it) emitted IL through Mono.Cecil; its ABI was `public static int
Entry(ManagedPointer[] args)` per program, static LINKAGE fields, alternate `Entry` methods for ENTRY, a name→delegate
registry. Reusable as technique: the by-name registry with factories, deterministic emission, one emitter per concern.
Must not come across: the byte `ProgramState`, static LINKAGE fields, the static entry, and Mono.Cecil (a direct
backend uses the in-box `System.Reflection.Metadata`; `DESIGN-codegen-backend.md` §2.0 is corrected, §20).

### 3.3 Custom modifiers versus attributes
A `modreq` makes a signature DIFFERENT for a binder that does not understand it: a `modreq(CobolOptional)` on a host
entry's parameter would stop a .NET caller that does not know it from calling at all, while OPTIONAL is nullability
and BY VALUE is the parameter's passing convention whatever the caller believes. C# source cannot declare them
(§3.1); emitting them means emitting every public type through direct metadata — the whole type-definition emission of
the backend (price: a direct backend, §3.9). **Decision: attributes for every fact the CLR signature does not carry;
no modifiers.** What the CLR signature of a host entry DOES carry: arity, order, the .NET type and passing convention
(`ref` for BY REFERENCE, by value for BY VALUE), OPTIONAL (nullability), return type, parameter names (display only).

### 3.4 Entry convention
§2023:11.9.7.4 GR2 — COBOL means "the naming convention and mapping of method-names and program-names are as specified in
8.3.2.2, User-defined words; other aspects of the entry convention are implementor-defined"; GR3 — "When
entry-convention-name-1 is specified, the meaning of the entry convention is implementor-defined"; GR4 — "the entry
convention is inherited from the first class specified in the INHERITS clause", otherwise "In all other cases, the
entry convention is COBOL". The CALL statement has no convention clause; `>>CALL-CONVENTION` (§2023:7.3.9.3 GR1 "The default
for the CALL-CONVENTION directive is" COBOL) governs name mapping; the `ENTRY` statement is a vendor extension this
compiler refuses (`StatementBinder`: "ISO/IEC 1989 defines no ENTRY statement") and this design keeps refusing: a
program has one entry. `OptionsBinder.ScreenEntryConvention` accepts only COBOL (A.1 item 64), so the bound OPTIONS
model carries no entry-convention field (the field it had was read by nobody). The repository records
`EntryConvention = "COBOL"` as a value; an imported base's value feeds GR4 inheritance, and the slice that records it
writes that constant, or adds a model field together with its consumer. `CallConv*`/`UnmanagedCallersOnly`
(native stack conventions, static blittable-only) are rejected as its home.

### 3.5 OPTIONAL
COBOL OPTIONAL means OMITTED is testable (§2023:8.8.4.8); a CLR optional parameter injects a default the callee cannot
distinguish. Rejected. On the host entry OPTIONAL is nullability: OPTIONAL is written only under BY REFERENCE
(§2023:14.2.1's using-phrase), so an OPTIONAL formal is `ref T?`; `null` is OMITTED and the entry passes the boundary's omitted argument
(`ManagedPointer.Null`, §2023:14.9.4.4 GR11), which the callee's omitted-argument condition reads as it does for a COBOL
`OMITTED` (r6-host call 2). `[CobolFormal(Optional)]` records which formals MAY be omitted (§2023:14.9.4.3 SR24 is
checked at bind).

### 3.6 Named arguments
"This correspondence is positional and not by name equivalence" (§2023:14.9.4.4 GR2; INVOKE §2023:14.9.23.4 GR3). Host-entry
parameter names are the sanitized COBOL words of the unit that published the entry (readable to a .NET caller,
display only); the COBOL word itself is in the attribute.

### 3.7 Other facilities (adopt / reject / defer)
| Facility | Decision | Reason |
|---|---|---|
| `System.Reflection.Metadata` reader | **Adopt** (the only reader) | no loading, no reflection (r6-meta) |
| A generated public host-entry class per program and function, in the program's assembly | **Adopt** | §4.3, §4.4 — the typed .NET surface and the repository anchor in one CLR member |
| `ref T` for BY REFERENCE on the host entry | **Adopt** | the .NET idiom for a value the callee may change; one variable passed to two formals of one description gets one storage (§4.3) |
| Feature switch `WiseOwl.Cobol.Runtime.DynamicProbe` | **Adopt** | the dynamic probe is the only reflection; switched off under AOT/trimming the runtime is analyzer-clean (§15.5) |
| `PublicApiAnalyzers` on `WiseOwl.Cobol.Runtime` | **Adopt** | ties the ABI major version to the public surface (§15.4) |
| Generic math | Reject | not a signature concern |
| `PersistedAssemblyBuilder` | Reject here; defer to a direct backend | `MetadataBuilder` is the better primitive |
| `MetadataBuilder` custom-attribute encoding | Adopt in the backend-independence test (§17.4) | backend independence |
| Source generators | Reject | one record family + a round-trip test |
| `IsTrimmable` on `WiseOwl.Cobol.Runtime` | Adopt | §15.5 |
| .NET 11 / C# 15 | Defer | STS, not GA; nothing needs it |

### 3.8 Target framework policy
Current LTS (`net10.0` until .NET 12 LTS), moving within the next LTS's first support year, never an STS for a shipped
release, no multi-targeting (no user base; the compiler deploys its own runtime).

### 3.9 The emission axis
Roslyn renders the host-entry classes, the record structs and every attribute as C# (`RepositoryAttributes` is the one place what an attribute states is decided; `RepositoryAttributeNodes` builds each application as emit-tree nodes, which the C# printer prints as attribute text and the IL emitter encodes as a blob, kb/Work PB6912). A direct backend emits the same types and the same `RepositoryRecord`
through `MetadataBuilder` (§17.4 proves equal decoding). The repository requires no direct emission; adopting one for
other reasons costs that backend's slices, not these.

---

## 4. The activation boundary and the .NET host surface

### 4.1 The boundary (unchanged)
A PROGRAM-ID becomes `internal sealed class {ClassName} : ICobolProgram` whose CALL entry is `void Call(CobolArg[]
args, CobolArg? returning)` (`ActivatedFormalEmitter.EmitCallMethod`), adopting each positional carrier into a `__lnk{Uid}`
field (`FormalAdopt`; `ManagedPointer<T>`, the accessor carrier of `INTERPROGRAM_DESIGN` D1). Activation is
`ProgramTable.CallProgram(name, callerPath, args, returning, notFoundEc, siteArgMismatchChecking)`, which performs the whole §2023:14.9.4.4 GR3 boundary around `inst.Call`: locate b) (the §2023:8.4.6.3
scope rules, then the sibling-module probe), recursion f), count/description/RETURNING d) over the registered
`BoundaryItem`s "if checking for it is enabled in both the activated program and activating runtime element",
`DescribeExternals` e), the instance model, `Modules.Push`, the checking-flag scope, the nonfatal dispatcher,
`EndStorage`, INITIAL's implicit CANCEL and the GR3 i) transfer mark. Every COBOL CALL — through an in-group or
repository prototype, by literal, by data-name, through `CallPointer` or `CallFunctionPointer` — and every function
activation cross it. **This design does not change it for a COBOL activator.** Its one host-only arm —
`callerPath: null`, an activator outside every program — gains what `ProgramTable.RunMain` already does for a COBOL
main: it is the outermost boundary, where a STOP RUN or a run-unit-terminating fatal condition ends the run unit
(owner decision R48, §4.3's exception contract). The program class stays `internal`; nothing outside the registry
constructs or calls an instance.

### 4.2 What the repository adds to a COBOL CALL
Only compile-time information. A CALL through a prototype the resolver took from the repository (§8.2 step 3) is
bound exactly as a CALL through an in-group prototype: `CallBinder` checks every argument against the recorded
formal's DESCRIPTION (§2023:14.8.2, `DiagnosticCatalog.CallArgumentConformance`), the BY VALUE landing uses the recorded
formal's description (`CobolArgAdapt.LandForFormal`, §2023:14.2.3 GR10), the RETURNING receiver is checked against the
recorded RETURNING item (§2023:14.8.3), and the site renders the same `CobolArg[]` it renders today. Nothing is referenced
from the callee's assembly: the program is located by name at run time (§11.2), and a callee recompiled with a
different signature after its callers is met by GR3 d) at run time — EC-PROGRAM-ARG-MISMATCH when checking is
enabled in both elements, the lenient positional adoption otherwise — and by REPO-9 at the callee's compile (§9.2).
**A site whose callee is compiled elsewhere describes its operands (determination).** GR3 d) — "If the resources are available and the program being called is a COBOL
program, the rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply" … "if checking for
it is enabled in both the activated program and activating runtime element" (§2023:14.9.4.4 GR3d, `cite.py --check` OK) — is
a RUN-TIME rule about the program actually activated. The compile-time check ran against a record of that program, which
the callee's later build can replace; only the activated program's own registered formals say what it is now. Today one
flag, `BoundCallProgram.CalleeSignatureKnown`, answers two different questions — "did the bind check §2023:14.8.2 against a
signature?" (it decides `CallSiteEmitter.LandsAtRunTime`: a site with no formal leaves GR9 / GR10's landing to the boundary)
and "can the activated program differ from that signature?" (it decides `CallSiteEmitter.DescribesOperands`) — and the two
part exactly at GR10 b) and c). Slice 7 splits it into `CalleeSignatureKnown` (the first question, unchanged: true for
AS NESTED, GR10 a), b) and c) once c) carries a record, and every user-defined function) and `CalleeCompiledHere` (the
second: true only when the activated element is a definition this compilation group compiles — AS NESTED and GR10 a) /
GR11 a)). `DescribesOperands` becomes `argMismatchChecking && !CalleeCompiledHere`, so a prototype-checked CALL whose
definition is compiled elsewhere — GR10 b) as much as c) — still states each operand's §2023:14.8.2 description for GR3 d);
`LandsAtRunTime` keeps reading `CalleeSignatureKnown`. The function lane takes the same rule through the same renderer
(a GR11 b) / c) function is compiled elsewhere). This changes no crossing form (the described argument is the form a
Format-1 CALL already uses), so it is no call-ABI change.
`BoundCallProgram.CalleeCompiledHere`, set by `CallBinder` (AS NESTED; a prototype whose
`ProgramPrototype.DefinitionCompiledHere` is true — GR10 a) or §2023:8.4.6.8's containing program — when the CALL writes no
target of its own or a literal naming that same program) and by `UdfBinder` (`UserFunctionSignature.DefinitionCompiledHere`;
never through a function-pointer); both lanes describe through `CallBinder.Described`. A described site that held a
signature also states its program-specifiers, so `ProgramTable.Activate` asks §2023:14.8.2.3.2 rule 2 of it, and lands its
arguments a second time through the activated formal's landing, which is the identity for the description the site
landed for. `ProgramTable.Activate` judges an activated FUNCTION by rule 2 always (rule 2 lists "a function"; the
program-specifier test answered rule 1 for every function, never reached until a function site described its operands).
Witnesses: `conformance:wiseowl/cases/14.9.4-CALL/pb2103_prototype_callee_compiled_elsewhere` (the CALL and RETURNING
arms) and `FunctionCompiledElsewhereTests` (the fatal function arm).
The DEFAULT is the lenient adoption: the activated program registers its formals' descriptions only when its own
source enables EC-PROGRAM-ARG-MISMATCH checking (`>>TURN`, §2023:7.3.25; `ModuleRegistrarEmitter.EmitEntryWrapper`), so without
that directive nothing is compared at run time and each argument is read through the callee's description. REPO-9
at the callee's compile is then the only signal; the manual says so (`docs/manual/dotnet-interop.md`).

### 4.3 The host entry
§2023:14.2.3 GR13 governs: "When either the activating or the activated runtime element is other than a COBOL runtime
element, the implementor shall specify the restrictions and mechanisms for all supported language products" (A.1
item 141, `docs/CONFORMANCE.md` DOC-A.1-141, whose text is §9.4's). This subclause is that specification for the one
supported non-COBOL language product, .NET. For every outermost program and every function unit with externalized
name `N` — definition or prototype — the compiler generates, in the group's own assembly, one public class:
```csharp
namespace Cobol.ACCT;
/// <summary>PROGRAM-ID ACCT-UPDATE (ISO §2023:11.10). Activates the program through the run unit's activation boundary
/// (§2023:14.9.4.4 GR3): one WORKING-STORAGE per run unit, RECURSIVE/INITIAL honored.</summary>
[global::WiseOwl.Cobol.Runtime.Repository.CobolUnit(RepositoryUnitKind.Program, "ACCT-UPDATE", "ACCT-UPDATE", EntryConvention = "COBOL")]
public static class ACCT_UPDATE
{
    /// <summary>01 LK-REC — the published record of the formal's description.</summary>
    public record struct LK_REC_Record
    {
        /// <summary>05 LK-ID PIC 9(4).</summary>   public long LK_ID { get; set; }
        /// <summary>05 LK-NAME PIC X(10).</summary> public string LK_NAME { get; set; }
        public readonly string AsImage();          // the record's character image; refuses a lossy member (below)
        public static LK_REC_Record FromImage(string image);   // decodes by the validity rule (below)
    }

    [return: CobolReturning, CobolDescription(0, -1, …)]
    public static long Call(
        [CobolFormal(0, "LK-AMOUNT"), CobolDescription(0, -1, …)]                          ref decimal LK_AMOUNT,   // PIC S9(7)V99
        [CobolFormal(1, "LK-REC"), CobolDescription(0, -1, …), CobolDescription(1, 0, …), …] ref LK_REC_Record LK_REC,
        [CobolFormal(2, "LK-FLAG", Mode = PassingMode.Value), CobolDescription(0, -1, …)]   long LK_FLAG,         // PIC S9(4) COMP-5
        [CobolFormal(3, "LK-NOTE", Optional = true), CobolDescription(0, -1, …)]            ref string? LK_NOTE)  // PIC X(8)
    {
        __CobolModule.EnsureRegistered();   // definitions only: this assembly's programs, once per run unit (§11.2)
        // 1. HostLanding: every host value landed EXACTLY into a detached storage of its formal's description, or
        //    ArgumentException — before anything is activated; one storage for one variable passed twice
        // 2. one CobolArg per formal from the CALL lane's argument renderer over that storage
        // 3. RunUnit.Current.Programs.CallProgram("ACCT-UPDATE", callerPath: null, args, returning,
        //        siteArgMismatchChecking: true)
        // 4. finally: every BY REFERENCE variable decoded back by the validity rule; then the RETURNING value decoded
    }

    /// <summary>CANCEL ACCT-UPDATE (ISO §2023:14.9.5) for this run unit.</summary>
    public static void Cancel();   // ProgramTable.Cancel("ACCT-UPDATE", callerPath: null)
}
```
- **Names.** The class, the record structs, their members and the `Call` parameters are named by the ONE allocator of
  §4.5 — `CsNames.Sanitize` of the word, then the smallest free `_2`, `_3`, … in source order — over a scope SEEDED
  with that scope's reserved names: the enclosing type's own name (CS0542), the fixed members (`Call` and `Cancel` in
  the class; `AsImage` and `FromImage` in a record struct), the record struct's synthesized members (`Equals`,
  `GetHashCode`, `ToString`, `Deconstruct`, `PrintMembers`, `EqualityContract`) and the imported type names (§4.5:
  a formal `HostLanding` publishes parameter `HostLanding_2`, a `PROGRAM-ID. HostLanding.` the class `HostLanding_2`). A group contributes a property and a
  nested record-struct type, named `<word>` and `<word>_Record` in the same scope. The `Call` parameters are claimed
  in the CLASS's scope beside its record structs, in source order (a formal's word, then its record's), because the
  `Call` body names each record type by its simple name and a parameter of that spelling would shadow it: `USING REC
  REC-Record` with `REC` a group publishes record `REC_Record` and parameters `REC` and `REC_Record_2`. So `01 CUST. 05 CUST … 05 F … 05 F
  … 05 F-2` of a program externalized "CUST" publishes class `CUST`, record `CUST_Record` and members `CUST`, `F`,
  `F_2`, `F_2_2` (r7-names): every legal description publishes a compilable surface, and the order rule makes the
  names deterministic. Names are display only; the COBOL word is in the attribute (§3.6).
- **Landing a host value — exact, or refused.** §2023:14.2.3 GR9 lands a BY CONTENT argument for an activator that names
  the program in its REPOSITORY paragraph into "a data item with the same description and the same number of bytes as
  the formal parameter" by "a COMPUTE statement without the ROUNDED phrase" if the formal is numeric, by "a SET
  statement" if it "is of class index, object, or pointer", and "otherwise, a MOVE statement"; GR10 lands BY VALUE by
  the same COMPUTE. The host entry lands every host value — BY REFERENCE initial content and BY VALUE alike — by that
  rule into a detached storage of the formal's description, with ONE restriction GR13 lets it state (owner decision):
  **the landing must lose nothing.** A number is landed only when the COMPUTE would store it exactly — no
  digit truncated at the high-order end, none at the low-order end (a value with more fraction digits than the scale,
  or nonzero digits in P positions), no sign dropped into an unsigned item, nothing beyond a binary item's capacity;
  a string only when it fits the item's character positions (it is space-filled as the MOVE fills it, on the left
  under JUSTIFIED) and holds only characters the item's class can hold (`0`/`1` for boolean); a group only when every
  member lands so and every OCCURS array has its declared length (an OCCURS DEPENDING ON array's length is the DEPENDING
  value and lies within its bounds). Anything else is refused with `ArgumentOutOfRangeException` naming the parameter
  (and the member, for a group) BEFORE anything is activated: a host site has no ON SIZE ERROR, and a silently
  narrowed amount is a wrong answer. One runtime class decides it, `HostLanding`, so the rule is written once (r7-brk:
  high-order, sign, low-order, COMP-5 capacity and string length each refused): `HostLanding.Land(value, formal's
  NumProfile, parameter, member)` for a number, one overload per numeric host type, which runs the runtime's own COMPUTE
  store (`FixedPointStore.TryStore`/`TryStoreU`) under `CobolRounding.Prohibited` — so "exact" is the capacity rule every
  COBOL receiver of that description obeys, and an inexact transfer is refused — and returns the formal's unscaled carrier
  value; `HostLanding.LandText` (fixed length) and `LandVariable` (DYNAMIC LENGTH up to its LIMIT, ANY LENGTH) for a
  string, through the MOVE's own alignment (`CobolString.Store`, space fill, zero fill for boolean, ISO §2023:13.18.32.4 GR2).
  An edited formal (numeric-edited, alphanumeric-edited) takes the host string as its character content under the
  same fit rule; a host that holds the number formats it.
- **The arguments are the ones a COBOL CALL renders.** For each formal the entry renders the `CobolArg` that
  `CallArgumentRenderer` produces for an argument of the FORMAL's OWN description passed by CONTENT over
  that detached storage, with the mode set to the formal's (`Reference` / `Value`). One renderer serves both
  (`ArgText`); a change to the CALL lane's carrier for a shape (the cell areas) is the host entry's change by
  construction. A BY VALUE value, already landed exactly, reaches `CobolArgAdapt.LandForFormal` in range, so that
  function's own size check never fires from a host call. The detached storage of a FIXED-POINT formal is
  IMAGE-STORED — its record image under its `NumProfile`, the TEXT crossing a COBOL CALL renders for an image-stored
  numeric argument — so the write-back sees the content the activated program left, including content no native cell
  could hold, and the validity rule below decides it; a floating-point or index formal crosses in its own native cell,
  a pointer or object-reference formal in its managed slot, a character formal as its character image. The fixed
  storage length and the §2023:14.8.2 description each argument states are the CALL lane's own
  (`BoundaryFacts.ArgumentLength(DataItem, CallCrossing)`, `ActivationDescriptions.Of`), stated as at a CALL site that
  checks EC-PROGRAM-ARG-MISMATCH.
- **One storage for one variable passed twice.** Two `ref` parameters that refer to the same variable (only parameters of
  one CLR type can) are given ONE storage when their formals' descriptions are the same (`OoConformance.SignatureDifference`
  is null both ways), so `Call(ref a, ref a)` is the host's `CALL … USING A A` and §2023:14.2.3 GR8 holds for it. When the
  descriptions differ (`PIC 9(4)` and `PIC 9(8)`, both `ref long`, or an index and a `PIC 99` item, whose storages are not
  even of one type) one storage cannot be both, and the call is refused with `ArgumentException` naming both parameters
  before anything is landed or activated, so a value that a formal would refuse (`123456` for the `PIC 9(4)` one) never
  reports the call's shape as a value error. The number of formals has no limit in the standard, so neither the binder nor
  the entry looks at each pair: the binder gives each formal the position of the first formal of its description
  (`BoundUnit.FirstOfDescription`), and the entry's one `HostFormals` finds equal variables by their addresses in one pass.
  An address holds only until the next garbage collection moves the object, so the entry reads the number of collections
  before the addresses and `HostFormals.Variables` compares it after them; when one ran, the entry reads the addresses again.
  A formal takes a storage already landed for its variable (`HostVariables.Landed`) or lands its own. Only a storage that
  exists is shared, so one null variable lands exactly as two null variables would: an OPTIONAL formal given null is omitted
  and lands none, and one that is not OPTIONAL lands the null by its own row (a text refuses it with
  `ArgumentNullException`, a data pointer's null is `NULL`).
  The arguments of more than 32 formals, and the registration's descriptions of them, fill their arrays block by block
  (`LongArray`), so `BodyDivision` moves them out of one frame: in one expression 2,000 overflow a host's main thread. The
  runtime runs no method of more than 8,192 parameters, so a program or function has at most 8,000 formals, and a method, of
  which each formal is three parameters, 2,500 (`SourceLimits`, COBOL9743).
  Each formal has its own record-struct type, so two group
  formals cannot be passed one host variable: a host cannot express that aliasing, and the restriction is
  DOC-A.1-141's. Distinct host variables are distinct storage in .NET; inside the activation every COBOL reference —
  the callee, its contained programs, a COBOL program it calls back — sees the boundary's storage exactly as for a
  COBOL activator.
- **Write-back and RETURNING — one validity rule.** In a `finally`, after the boundary returns or throws, each BY
  REFERENCE variable receives its storage's content decoded by the formal's description; after the try, the RETURNING
  receiver — allocated by the entry as an activating COBOL element allocates it (§2023:14.2.3 GR6 NOTE 1) — is decoded the
  same way and returned (`void` when the unit has none). A numeric content is decoded only when it is a valid
  representation of its description: the class test NUMERIC (§2023:8.8.4.4.4 GR3n) is true of it, as the runtime's one
  implementation of that test (`NumericImage.IsNumericImage`) answers — the content a REDEFINES alias, a reference
  modification or a non-conforming caller can leave there (§2023:14.8.2.3.2 rule 1 lets a COBOL activator's argument carry
  it). Content that fails it leaves that variable unchanged (or returns no value), and after every other write-back the
  entry throws `FormatException` naming the formal (or the RETURNING item, or the group member) and quoting the
  characters — the .NET exception for a text that does not parse as a number. The rule is the same function for a
  BY REFERENCE formal, a group member and the RETURNING item (r7-brk: `HRET`'s `[ABC      ]` is refused where a plain
  decode returns `0`). An exception already propagating from the boundary is not replaced. Decoding never
  narrows: the host type of a description holds every value its storage can hold (the table below).
- **Scaled numerics are never presented unscaled.** The host type is a function of the description (below); no member
  anywhere on the host surface exposes a fixed-point item's unscaled integer.
- **CANCEL.** A program's class has `Cancel()`, which performs §2023:14.9.5's CANCEL of that program in the current run unit
  through `ProgramTable.Cancel(name, callerPath: null)` — the one boundary's CANCEL (EC-PROGRAM-CANCEL-ACTIVE for
  an active program, §2023:14.9.5.4 GR5). A function has none: CANCEL names programs. With it the host has no reason to name
  `ProgramTable` (r7-brk: `Cancel()` resets WORKING-STORAGE).
- **The boundary is the registry's.** The entry passes `callerPath: null` — an activator outside every program, so
  only §2023:8.4.6.3's outermost-program rule applies — and `siteArgMismatchChecking: true`, so the ACTIVATING half of GR3
  d)'s "enabled in both" is always on. GR3 d)'s comparison then runs when the activated program enables EC-PROGRAM-ARG-
  MISMATCH checking itself (§4.2). That matters only for a PROTOTYPE library's entry, whose program lives in another
  assembly: against a changed definition it is EC-PROGRAM-ARG-MISMATCH when the definition enables the checking, and
  the lenient positional adoption — the definition reads the arguments through its own description — when it does not
  (the default); REPO-9 at the definition's compile is then the signal. A definition's own entry is compiled with the
  program and cannot disagree with it. GR3 b) locate, e) externals, f) recursion, the instance model, INITIAL's
  implicit CANCEL and the GR3 i) mark are `CallProgram`'s; the entry neither creates nor sees an instance. A
  function's entry passes `notFoundEc: "EC-FUNCTION-NOT-FOUND"`, the function arm of the same call (§2023:8.4.6.3's
  program/function discrimination, `ResolveVisible`'s `wantFunction`).
- **The exception contract — what leaves `Call` and why.** Exactly these, and the entry maps none of the boundary's:
  1. `ArgumentException` and its subclasses — `ArgumentOutOfRangeException` for a lossy value, `ArgumentNullException`
     for `null` in a parameter that is not OPTIONAL, `ArgumentException` for one variable given two formals of
     different descriptions or an array of the wrong length — thrown by the entry BEFORE anything is activated.
  2. `CobolCallException` — from the boundary: an activation attempt that failed (GR3 b)/d)/e)/f): EC-PROGRAM-NOT-FOUND,
     -ARG-MISMATCH, -RECURSIVE-CALL, EC-EXTERNAL-*, EC-FUNCTION-NOT-FOUND; `ControlTransferred` false), or such a
     condition propagating out of the activated program's execution (`ControlTransferred` true: `ProgramTable.
     CallProgram` marks every `CobolCallException` that crosses out of `inst.Call`, and only that type). `EcName`
     names it.
  3. The run-unit-ended result of owner decision R48 (DOC-A.1-167): a STOP RUN, or a fatal exception condition that
     terminates the run unit (§2023:14.6.13.1.3 GR7, "execution of the run unit is terminated abnormally"), performs the
     §2023:14.6.11 actions at the OUTERMOST activation boundary — `CallProgram` with `callerPath: null`, the host's
     counterpart of `ProgramTable.RunMain` — and leaves as the one documented exception carrying the exit status and
     whether the ending was normal or abnormal. `StopRun` and `CobolFatalException` (with its `CobolSizeError`) are
     the runtime's internal signals inside the run unit and never reach the host.
  4. `FormatException` — thrown by the entry after the boundary returned, for content the validity rule refuses.
  Nothing else: a host that catches these four has seen every outcome.
- **What the entry body contains** (§17.3): `__CobolModule.
  EnsureRegistered()` (definitions only); per formal one `HostLanding` landing call and the alias grouping; one
  `CobolArg` per formal from the CALL lane's renderer; exactly one `ProgramTable.CallProgram`; a `finally` of
  `HostLanding` decodes; the RETURNING decode. No `catch` clause, no `ICobolProgram`, `ProgramTable` or instance
  member, no test or mapping of an EC condition.

**The host type of a description** (`HostSurface.TypeOf(DataItem)` in `Binding/Model/HostSurface.cs`, one function,
used by the emitter, the published record struct and the record decoder; witnessed by `HostSurfaceTests`). It is keyed on
the BOUND description because §6.3's decoder binds a repository record into a codec-owned forest of `DataItem`s, so the
emitter and the decoder hold the same input and nothing is re-keyed (§21 item 3). It answers one occurrence; an OCCURS member's property is an array of it.

| COBOL description | Host type |
|---|---|
| fixed-point numeric, no positions right of the decimal point (`Scale ≤ 0`) | the first of `long`, `Int128`, `UInt128` that holds EVERY value the item's storage can hold: for display, national and packed forms the PICTURE's 9 positions times its P positions' scaling (a P position stores no digit, ISO §2023:13.18.40.4 GR14), so `long` to 18 value digits and `Int128` to 38; for a binary form whose truncation is by capacity (COMP-5, BINARY-CHAR … BINARY-DOUBLE) the container's exact range — a signed container of up to 8 bytes and an unsigned one of fewer are `long`, an unsigned 8-byte or a signed 16-byte one `Int128`, an unsigned 16-byte one (`PIC 9(20) COMP-5`, [0, 2^128)) `UInt128`; a 16-byte container with P positions is past 38 digits and takes `CobolDec` |
| fixed-point numeric with `Scale > 0` | `decimal` when the unscaled value has at most 28 digits (the PICTURE's for display, national and packed forms; the container's for a capacity-truncated binary form, so an 8-byte COMP-5 item's 19) and `Scale ≤ 28`; otherwise the runtime's `CobolDec`, exact for every signed storage (its significand is an `Int128`). ⚠ GR13 RESTRICTION: an UNSIGNED 16-byte capacity container with fraction or P positions reaches 2^128 units, past `CobolDec`'s significand; its content below 2^127 units decodes exactly and content at or above it is refused by the validity decode (`HostLanding.TryDec`, `FormatException`), never narrowed |
| floating-point (COMP-1/COMP-2, FLOAT-*) | the item's own CLR carrier (`float` / `double` / the decimal-float carrier) |
| alphanumeric, national, boolean, alphanumeric-edited, numeric-edited; DYNAMIC LENGTH | `string` |
| ANY LENGTH (a FUNCTION's BY REFERENCE formal only: §2023:13.18.2.3 SR2 allows it in a function, a contained program or a method, and SR4 makes it a function's BY REFERENCE formal) | `string`, whose length is the argument's length (§2023:13.18.2.4 GR1) |
| INDEX data item | `long` |
| POINTER / PROGRAM-POINTER / FUNCTION-POINTER | `ManagedPointer` / `ProgramPointer` / `FunctionPointer` |
| OBJECT REFERENCE | the referenced class's or interface's public CLR type; `CobolObject` when universal |
| message-tag (§2023:14.2.2 SR2 admits it BY VALUE) | none: the A.4 message-control facility is not provided and the DATA DIVISION refuses a message-tag item (`docs/CONFORMANCE.md` §4), so no formal has that class |
| fixed group | the published record struct: one property per named subordinate (FILLER kept privately so `FromImage` → `AsImage` round-trips), nested record structs for subordinate groups, an array property for OCCURS (its length checked at `AsImage`); for OCCURS DEPENDING ON whose data-name-1 is in the record (where §2023:13.18.38.3 SR20 places it before the table), the array's length is the DEPENDING ON value, which §2023:13.18.38.4 GR7 makes "the current number of occurrences", and for one whose data-name-1 is outside the record the array is the table's whole area, every occurrence the storage holds (§2023:8.5.1.8); a REDEFINES subordinate is not a member (the record is the first description; its other views are the image's) |
| strongly-typed group with an object-reference or pointer leaf | the published record struct with those members; packed as the CALL lane's carrier for that shape (the cell area with managed slots) |
| variable-length group — a dynamic-length elementary item or a dynamic-capacity table beneath it (§2023:8.5.1.12), whose current extent composes (`DataItem.CurrentExtentImageCapable`, the CALL lane's own gate) | the published record struct: a dynamic-length member is `string`, a dynamic-capacity table an array of its current capacity (never below its minimum capacity, "Integer-4 is the minimum capacity of the table", §2023:13.18.38.4 GR16); crosses as the CALL lane's variable-length carrier (`CobolVarGroup`); no `AsImage`/`FromImage`, because its storage has no single image (a dynamic-length item "may be located elsewhere", §2023:8.5.1.10.3). A group holding both such a component and a pointer or object-reference member (its current extent composing with each reference a fixed placeholder of its reserved positions, `DataItem.CurrentExtentTransferImageCapable`) has the same record and crosses as the CALL lane's cell AREA of its description, the form the COBOL boundary carries it in: the host class declares the DESCRIPTION'S own fresh cell (`__hs<n>`, `DataEmitter.FreshArea`, the factory the program's area formal takes, with the description's `_P_` profiles it names, so a prototype-only unit needs no program class and a dynamic-capacity table the area holds is created and initialized by the description, §2023:8.5.1.9.5); the record's carrier is distributed into that cell (`StorageCell.StoreVarGroupAt`, the store a formal's copy-in makes) and each reference set in its managed slot, a dynamic-capacity table's element cells included (`__PutSlots`); the argument states the group's §2023:8.5.1.12 atoms (`Shape`, `DynBase`) so the activated program's formal is laid over it (§2023:14.2.3 GR8: "operates as if the formal parameter occupies the same storage area as the argument"), and the write-back reads the area back by the inverse walk (`__TryGetArea`). There is no GR13 restriction on this shape |

The published record struct is rendered from the DESCRIPTION by `PublishedRecordEmitter` (a group
FORMAL has no internal record struct — the program reads it through windows over its area — so there is no member walk
to share; what IS shared is the storage geometry and the door rules):
- **Geometry.** Each member's place in the record image is `BitLayout.StartBitWithin`, the one §2023:8.5.1.6.3 placement walk
  (in bits, so two USAGE BIT members that share a byte are placed as the program places them, and a national member
  occupies its two bytes per position) that both the binder's class offsets and the record-struct image codec are laid
  out by; an occurrence's stride is `BitLayout.StrideBits`. Nothing re-derives an offset.
- **Members.** One property per named, non-redefining subordinate, in its `HostSurface.TypeOf` type (an array for
  OCCURS); a nested record struct per subordinate group. A REDEFINES view and FILLER are no members: the positions no
  member covers keep the image `FromImage` (or the entry's write-back) read, held privately, so an image round-trips; a
  record the host constructs holds spaces there (a group MOVE SPACES — national spaces in a national group, zero bits in
  a bit group). The parameterless constructor gives text members `""` (spaces in the image), tables their declared
  occurrences and nested records their own constructor, so `new R()` is a whole record.
- **Landing (`AsImage`, and the entry's landing).** Every member goes through `HostLanding` as an elementary formal of
  its description does — `Land` for a number (written in its storage form under its profile), `LandText` for a
  character, national or bit member, `RequireOccurrences` for a table — so a lossy member, a null member and an array of
  the wrong length are refused with `ArgumentException` naming the parameter and the member (`LK_SUB.LK_X`,
  `LK_TAB[1]`) before anything is activated.
- **Decoding (`FromImage`, and the write-back).** Every numeric member is decoded by the one validity rule
  (`HostLanding.TryDecode` through `HostEntryEmitter.NumericDecode`, the decode an elementary formal uses); a record any
  member of which fails it is not decoded at all — the host's variable is unchanged — and the `FormatException` names
  the first failing member (`LK_G.LK_N`). `FromImage` refuses an image that is not the record's width
  (`HostLanding.RequireImage`).
- **Crossing.** The record image is the group's storage; a bit or national group (§2023:13.18.29.4 GR1b/GR2b) crosses as the
  elementary item it is treated as, its boolean or national positions, exactly as the CALL lane's text crossing carries
  it (`BoundaryImages.BoundaryImage`). A record holding a pointer or object-reference member (a strongly-typed group,
  §2023:13.18.60.3 SR14) crosses as the CALL lane's cell area (`ArgumentFacts.AreaNode`): its storage is a
  `StorageCell` holding the image and each reference in its managed slot (`__Area`, `__PutSlots` through
  `CobolPtr.SlotWrite`), the argument states `Area: new CellPointer(cell, 0)` so the activated program's formal occupies
  that storage (§2023:14.2.3 GR8), and the write-back reads each slot back (`CobolPtr.SlotRead`). An image alone
  (`AsImage`/`FromImage`) holds no reference: `FromImage` leaves those members in their null state.
- **The variable-length carrier.** A record holding dynamic-length items or dynamic-capacity tables (§2023:8.5.1.12) crosses
  as the CALL lane's carrier of its description, `CobolVarGroup` (`__Var`; `ManagedPointer<CobolVarGroup>`, the
  `CallCrossing.VarGroup` arm), composed in the description's own shape so the activated program's formal takes it
  as a COBOL argument of the same description (`CobolArgAdapt.VarGroup`): its fixed run is the landed image with each
  table's one-element reservation cut out (`VarGroupRunCodec.RunOf`, the rule a cell-backed group's carrier is built by,
  `StorageCell.VarGroupAt`), and its components, in the order `CellComponents` numbers them (placed by
  `CellComponents.InLayout`, the same walk over `BitLayout` — a RETURNING item has no storage class to read offsets
  from), are each dynamic-length member's content landed by `HostLanding.LandVariable` (refused past the item's
  maximum size, §2023:8.5.1.10.1) and each dynamic-capacity table's occurrences — their images concatenated, or the
  occurrences' own carriers for a table whose elements hold components (`VarComponent.Elements`) —
  with the table's array required to be a capacity it can have (`HostLanding.RequireCapacity`). The write-back decodes
  the carrier the activated program left (`__TryGet(CobolVarGroup …)`: the fixed run back into the image by
  `VarGroupRunCodec.WindowOf`, then each component, a table one entry per occurrence it carries) by the same validity
  rule; components no member presents (FILLER) keep what the write-back read, as the image's positions do.

### 4.4 Why the host entry lives in the program's assembly, and why it is not a shim
**Placement.** The entry is generated into the assembly that compiled the unit because (1) the repository IS that
assembly's metadata, and the entry's method is the CLR member whose parameters carry the formal attributes — the
"CLR type/method/parameter where one exists" of §0 item 1 — so ONE unit's typed host surface and its repository record
are one declaration, never two that can disagree; (2) a .NET host references one assembly per COBOL library and gets
IntelliSense from the XML documentation generated from the COBOL descriptions; (3) no further file exists to deploy,
version or lose. Its public surface per externalized program or function is one static class, its nested record
structs, `Call`, and `Cancel` for a program; the program class itself stays `internal`, so a host has no instance to
call around the boundary. A prototype library and the definition's library each publish their own class for one
externalized name, in their own namespaces: two DISPLAY shapes of one signature (pb1115's prototype publishes `ref
L_G_Record`, its definition `ref D_G_Record` with a nested `D_S_Record`: names and grouping differ, the descriptions
are the same, §2023:13.7.3 SR2), which REPO-9 compares (§9.2) and both of which activate the one program by name.

**ONE host surface (owner decision).** The change that lands the host entry retires every other host
route: `docs/CONFORMANCE.md` DOC-A.1-65, -116, -141 and -167 stop telling a host to activate a program through
`ProgramTable.CallProgram` or `ICobolProgram.Call` and describe the entry instead (§9.4, §20);
`NonCobolActivatorReturnTests` — today a host through `ProgramTable.CallProgram(…, "", …)` — calls the generated
entries; a module is reached only through `EnsureRegistered()`, its one public registration member (`Register` is
private, §11.2, from §21's first slice on); and `ProgramTable`'s members carry `[EditorBrowsable(Never)]` with XML documentation stating that
they are the generated code's ABI, which generated code in other assemblies must be able to call and which carries
no contract for a hand-written caller. No test, sample or document outside the generated
code and the runtime names `ProgramTable.CallProgram`, `ProgramTable.Cancel` or `__CobolModule.Register` as a
host route (§17.3).

**It is not a wrapper, shim, forwarder, alias or compatibility layer (CLAUDE.md rule 4).** Rule 4 forbids keeping an
old API alive beside its replacement and forbids a second mechanism that re-does a job another already does. (1) The
host surface is ONE: the entry is the first typed .NET API, and the untyped route it would otherwise sit beside is
retired in the same change, not kept alive for compatibility. (2) It performs no activation step — no locate, no
recursion test, no instance, no checking scope, no mapping of the boundary's EC conditions — every one of which stays
in `ProgramTable.CallProgram`, the ONE boundary. (3) The job it does — converting a caller's values into storage of the
formal's description and back — is the job the generated code of a COBOL CALL statement does for a COBOL caller, done
by the same renderer; its refusals and its validity rule are GR13's restrictions, which exist only at this door, and
one runtime function (`HostLanding`) states them once. It is a generated CALLER, the .NET counterpart of a CALL
statement. (4) `ProgramTable.CallProgram` and `CobolArg` stay public only because generated code in other
assemblies calls them: an ABI, not a second host surface, and `ProgramTable`'s XML remarks say so (§12).

### 4.5 Namespaces and `__CobolModule`
Every emitted type lives in the namespace `Cobol.<S>`, where `<S>` is the assembly simple name made ONE identifier by
`CsNames.Sanitize` (each character a C# identifier cannot hold, `.` and `_` included, written `_uXXXX_`; a hyphen
written `_`; a leading digit prefixed with `_` — an INJECTIVE mapping, `CsNames.IdentifierCharacters`), `CsNames.ModuleNamespaceOf`; a segment that is a C# keyword stays bare in metadata (`Cobol.class`) and the
C# printer writes it `@`-escaped in the source (`CSharpTypeText.Namespace`), so
`PAY.V2.dll` is `Cobol.PAY_u002E_V2` and never meets a type `V2` in `Cobol.PAY` (r7-ns: the dotted form is CS0434 in
a host and CS0437 in a group), and `PAY-ROLL.dll` (`Cobol.PAY_ROLL`) and `PAY_ROLL.dll` (`Cobol.PAY_u005F_ROLL`) are
two namespaces and two registrars. No emitted type lives directly in `Cobol`, so a namespace never meets a type, and two
COBOL assemblies referenced by one host never collide on a program or class name or on `__CobolModule`; two needed
assemblies whose namespaces coincide are REPO-6. `[assembly: CobolRepository(…, Registrar = "Cobol.ACCT.__CobolModule")]`
tells the run-time probe which type to invoke.
**The one name allocator.** Every CLR name generated from a COBOL word — the internal record structs' members, the
host-entry classes, the published record structs and their members, the `Call` parameters, OO classes and interfaces
— comes from ONE function, `CsNames.Allocate(baseName, scope)` (`Binding/Model/CsNames.cs`): the base name (the
`CsNames.Sanitize`d word, or a synthesized base such as `_impliedRecordF`) when it is free, else the smallest free
`_2`, `_3`, … against the scope's claimed set, in source order. Each `CsNameScope` is SEEDED with its reserved names —
the members the emitter itself writes there and the ones C# synthesizes (a record struct: `AsImage`, `FromImage` and
the other image and leaf-vector members, `Equals`, `GetHashCode`, `ToString`, `PrintMembers`, …, in
`CsNames.RecordStructMembers`; a program class: the `ICobolProgram` surface `Call`, `CloseFiles`, `EndStorage`, …, in
`CsNames.ProgramClassMembers`; the published host-entry scopes add `Call`, `Cancel` and the enclosing type's name) —
so a legal word never collides with a generated member. **Every scope is also seeded with the imported type names:** the generated file's using directives import `System` and the runtime's namespaces
(`CsNames.ImportedNamespaces`, the ONE list) and the emitted C# names their types by SIMPLE name
(`CobolString.Store(…)`, `HostLanding.LandText(…)`, `Int128`), so a field, member, parameter or host class spelled like
one shadows it for every such reference in its scope (CS0236, CS0120, CS1061, CS0117 on legal COBOL).
`CsNames.ImportedTypeNames` — every public top-level type of those namespaces in the runtime assembly, and of `System`
in the core library — is DERIVED by reflection, never listed by hand, and each scope kind holds it shared beside its own
members, so a word spelled the same (case-sensitively, as C# is) takes the next free `_n`: `ModuleTypes` included, so a
`PROGRAM-ID. HostLanding.` gets host class `HostLanding_2` rather than capturing the runtime's `HostLanding` for the
namespace. The derivation is total: the using directives the emitter writes ARE
`ImportedNamespaces`; the runtime side equals what Roslyn sees; and no string the compiler holds names a framework
`System` type by simple name that the core-library derivation misses (`Console.Error.WriteLine` was one, now
`global::System.Console…`). OO class, interface, method and property names are `CsNames.WordIdentifier`'s UPPER-CASE
fold and so spell no imported type (the one all-capitals type, `BASE`, is the OO base class itself).
**Every scope is also seeded with the C# reserved keywords:** `CsNames.CSharpReservedKeywords`,
written in the model, which references no Roslyn, and equal to Roslyn's `SyntaxFacts` set, so a lowercase data-name `int` is allocated `int_2`. An allocated name is then the
same text in metadata and in C# — the names are the module's ABI, the same for a Roslyn-built and a CIL-built module
(DESIGN-backend-abstraction §2.4) — and a prefix or suffix joined to it stays an identifier (`_redef_int_2`; the `@int`
spelling it replaced made `_redef_@int`, refused by the C# compiler). OO names are upper-case and spell no keyword.
**The internal scopes:**
`DataBinder`'s private `Unique`, which left both unseeded (a subordinate named `AsImage` or `Equals` drew CS0102 in
`_T_0`, a record named `CloseFiles` in the program class), is deleted; a group's members are appended only through
`DataItem.AddMember`, which allocates in the group's own record-struct scope, and the class-level roots through the
program-class scope. Every member declaration the code generator writes, every member C# synthesizes for a record struct and every
`ICobolProgram` member is in one of the two seeds.
Within a run unit one externalized name identifies one kind of entity (§2023:8.3.2.2), so a program and a class never
legally share one. Generated code roots every name outside the unit's own namespace at `global::`: an assembly named
`System`, `Cobol` or `WiseOwl` makes `Cobol.System` (…) a member of `Cobol`, which would otherwise capture a written
prefix (CS0234 on legal source), and an assembly named after a runtime type (`CobolNum`) would capture that simple name
(CS0118). Two mechanisms root them, both in `ProgramEmitter.Emit`: the file's using directives sit INSIDE the
module's namespace and name their namespaces from `global::` (`using global::WiseOwl.Cobol.Runtime.Control;`), so a simple name is
found in the runtime before C# searches the enclosing `Cobol` namespace; and every QUALIFIED name the code generator
writes is `global::`-qualified (`global::System.Math.Max`, `global::WiseOwl.Cobol.Runtime.Exceptions.CheckedCondition`). The record precedes the namespace
(`[assembly: global::WiseOwl.Cobol.Runtime.Repository.CobolRepositoryAttribute(…)]`, C# requires it). `__CobolModule`'s one
public member is `EnsureRegistered()`, which registers this assembly's programs into the current run unit once
(§11.2); its `Register` body is private. A class-only or interface-only module emits a `__CobolModule` with nothing to
register, so the record's `Registrar` always names a type. 

### 4.6 COBOL calling plain .NET (the extension point)
A third provider behind the SAME resolver, `ClrTypeProvider`, answers a CLASS or INTERFACE specifier whose externalized
name is an assembly-qualified CLR type name (`CLASS SB AS "System.Text.StringBuilder, System.Runtime"`) and a PROGRAM
specifier whose name is `"Namespace.Type::Method"` (a public static method), after the metadata provider misses. It
builds an `OoClassSymbol`/`CalleeSignature` with `Origin = Clr` from the type's metadata through the same
`MetadataReader`: methods by name (INVOKE resolves the overload by arity, then by the marshaling table), constructors
as `NEW`, properties as GET/SET, static members on the factory side. Marshaling (COBOL ↔ CLR) is `HostSurface.TypeOf`
read in the other direction (§4.3's table): a group ↔ a `struct` only by `TYPE` declaration of the CLR struct's layout
(a later determination). Identities are CLR full names; `RepositoryUnitKind` reserves `ClrType` and `ClrMethod`. The
schema and resolver admit it; building it is a later slice.

### 4.7 What is checked when
| Fact | Home | Checked |
|---|---|---|
| a formal's description (PICTURE identity, scale, category, sign, usage, clauses, ANY LENGTH, DYNAMIC LENGTH, ALIGNED, locale, currency, DP-comma, strong type, group layout), mode, OPTIONAL; the RETURNING description | `[CobolFormal]` + the `[CobolDescription]` tree on the host-entry parameter / return value (§6) | bind — `PrototypeSignatures.Same` (prototype vs definition), `ParameterConformance` (argument vs formal, §2023:14.8.2), §2023:14.8.3 (RETURNING) — over the decoded record, exactly as for an in-group prototype |
| the signature the callee's previous build or a published prototype/definition carries | the same attributes in that assembly | `--repository-check` at the callee's compile (REPO-9, §9.2) |
| the activated program's formals and RETURNING at run time | `BoundaryItem` registration (unchanged) | GR3 d) when checking is enabled in both elements — every COBOL CALL, and every host entry (which enables it on its side) |
| a host's call | the host-entry method's CLR signature | by the C# compiler when the host compiles; by the CLR (`MissingMethodException`) when a host runs against a rebuilt assembly whose entry changed shape |

---

## 5. The repository model

### 5.1 Unit kinds
`RepositoryUnitKind { Program, Function, Class, Interface, ProgramPrototype, FunctionPrototype, ParameterizedClass,
ParameterizedInterface, Expansion, ClrType, ClrMethod }` (the last two reserved, §4.6). §2023:8.13 ¶2 holds: a prototype and
a definition publish the same record shape from one `RepositoryRecord.Of(BoundUnit)`, and the comparator that decides
"the same signature" reads descriptions, never data-names (§6.3, §17.2).

### 5.2 Per-kind signature contents
| Kind | Contents |
|---|---|
| Program, ProgramPrototype, Function, FunctionPrototype | on the host-entry class and its `Call` method: formals' descriptions, OPTIONAL/mode, returning description, RAISING (identities), entry convention, DP-comma, currencies, locales, referenced type declarations, structures and prototypes; the kind, the user word (program-name / user-function-name) and the externalized name in `[CobolUnit]` |
| Class / Interface | externalized name; FINAL; base and implements identities; rosters (per method: externalized name, formals, returning, RAISING, entry convention, OVERRIDE/FINAL, accessor role); properties |
| Expansion | the class record + `(definition identity, actual identities)`, its `ExpansionKey` and its placement (§10.5) |
| ParameterizedClass / ParameterizedInterface | formal list with kinds; the skeleton's post-text-manipulation source; its specifier RESOLUTIONS (word → identity, for every class/interface its own REPOSITORY declares); its `CompileState` (§6.1) |

### 5.3 The home of each §2023:8.13 item
| §2023:8.13 item | Programs / functions / prototypes | Classes / interfaces |
|---|---|---|
| externalized name, type of source unit | `[CobolUnit(Kind, Name, ExternalizedName)]` on the host-entry class; listed in the assembly's `Units` index | `[CobolUnit]` on the public CLR type (class, `__FACTORY`, interface) |
| parameters (description, mode, optional) | the `Call` method's Params: .NET type + `[CobolFormal]` + `[CobolDescription]` tree | the method's Params, likewise |
| returning item | the return type + `[return: CobolReturning]` + tree | same |
| exceptions | `[CobolUnit(Raising)]` identities | `[CobolMethod(Raising)]` |
| entry convention | `[CobolUnit(EntryConvention)]` | `[CobolUnit]`, `[CobolMethod]` |
| object properties | — | `[CobolProperty(Name, ExternalizedName, Get, Set)]` |
| methods | — | `[CobolMethod]` on each CLR method |
| type declarations | `[CobolTypeDeclaration]` trees on the class | same |
| DECIMAL-POINT IS COMMA, currencies | `[CobolUnit]` + folded into each `PictureClauseIdentity` | same |
| locale identification | `[CobolDescription(LocaleExternal, LocaleSize)]` | same |
| implementor information | §5.4 | §5.4 |

### 5.4 "Any other information that the implementor requires" (A.1 item 67)
1. `SchemaVersion`, the runtime ABI version (`RuntimeVersion`, the `AssemblyVersion` of `WiseOwl.Cobol.Runtime` the
   entry was compiled against; its MAJOR and MINOR are compared, §15.4) and the call-ABI version (`CallAbi`, the version of the
   compiler's boundary layout — each boundary item's crossing form, carrier type and width — that the entry was
   emitted with; compared exactly) — all three compared: REPO-7, §11.3, §15.4. `SignEncoding`, the convention the module stores a
   shared sign position by, stated only by a module that stores one: compared with the run unit's, REPO-14, §15.4.
2. `CompilerVersion`, `Edition` — named in diagnostics; never compared.
3. The per-assembly index: `Units` (kind-tagged externalized names of every unit the assembly publishes, each with its
   word) and `Registrar` (the `__CobolModule` full name) — the locator's answers. §17.4 asserts the index equals the
   record set. **Encoding:** `Units` is a `string[]` named argument of `[CobolRepository]`, one element per published
   unit in the record order of §6.5, each `<kind>:<externalized name>:<word>` — `<kind>` the `RepositoryUnitKind`
   value in decimal (§6.2 rule 1), `<externalized name>` as formed (DOC-A.1-68's formation, so the locator compares it
   by the Annex C fold), `<word>` the unit's user-defined word (the program-name, user-function-name, class-name or
   interface-name as declared), with every `:` and `\` inside either name written `\:` and `\\` so the three fields
   split unambiguously. The word field is what §7.4's word rows read and what the word searches of §8.3 (D-R3 steps 2 and 3)
   answer from without opening a unit's attributes; it equals `[CobolUnit]`'s `name` argument, and §17.4's test
   asserts that too. `RepositoryIndex` is the one reader of this encoding and `RepositoryAttributes` its one
   writer (`RepositoryAttributeNodes` builds it as emit-tree nodes, which the C# printer spells).
4. Data-names and the publishing unit's words: recorded for diagnostics, for the host surface and for `RepositoryScope`
   decoding; no comparator reads them (§6.3).
5. An expansion's triple, key and placement; a skeleton's source, resolutions and compile state (§10.5).
6. Structure definitions and referenced prototypes' signatures (§6.4).

---

## 6. The attribute schema

All attributes live in `WiseOwl.Cobol.Runtime.Repository`, are `sealed`, `Inherited = false`, with ONE constructor taking the
identity arguments and every other fact a named property of primitive / `string` / one-dimensional array of those /
`int`-backed enum type; none references a `System.Type`. The rules that turn the model of §6.1 into those arguments
are §6.2's "Encoding"; the codec (`RepositoryRecord` ↔ attributes, ↔ the bound `DataItem` forest) lives in the
compiler, the attribute types and their enum vocabulary in the runtime (the compiler references the runtime, never the
reverse).

### 6.1 The model
The program, function, prototype, class and interface records are in the tree (`src/WiseOwl.Cobol.Model/Binding/Model/RepositoryRecord.cs`); `Skeleton` and `Expansion` join `RepositoryRecord` in §21 piece 8, which carries them. The records are MODEL data:
the binder writes each published unit's record at the end of the bind (`RepositoryPublication.Publish`, under
`--repository-update on`) and the bound compilation carries it (`BoundUnit.Record`, `OoClassUnit.Record`,
`BoundCompilation.InterfaceRecords`), so a backend transcribes a value and never runs the codec (DESIGN-codegen-backend §2.2); the
codec, the vocabulary and the reader, which read the binder, stay in `Binding/Repository`. Every list is a
`RecordList<T>`, an immutable list that compares by its elements, so a record is a value (§17.4, §17.7).
```csharp
internal sealed record RepositoryRecord(
    RepositoryUnitKind Kind, string Name, string ExternalizedName,                            // the NAME part
    string EntryConvention, bool DecimalPointIsComma, RecordList<CurrencyRecord> Currencies,  // from here on: the SIGNATURE part (§2023:8.13 ¶2)
    RecordList<RaisingRecord> Raising, RecordList<FormalRecord> Formals, DescriptionRecord? Returning,
    RecordList<DescriptionRecord> TypeDeclarations, RecordList<StructureRecord> DynamicLengthStructures,
    RecordList<PrototypeRecord> ReferencedPrototypes, ClassRecord? Class = null);
    // + SkeletonRecord? Skeleton, ExpansionIdentity? Expansion (slice 8)
/// A class's or an interface's own facts (null for a program, a function, a prototype); an interface's Implements is its
/// INHERITS list. A class's or an interface's record has no formals, returning item or RAISING phrase of its own, and its
/// tables are the ones its methods' descriptions index (one encoder per record).
internal sealed record ClassRecord(bool Final, RecordList<string> Superclasses, bool Carried, RecordList<string> SuperSearches,
    RecordList<string> FactorySuperSearches, RecordList<string> Implements, RecordList<string> FactoryImplements,
    string? FactoryType, RecordList<PropertyRecord> Properties, RecordList<MethodRecord> Methods, string ClrName,
    string? EmittedBase = null);
internal sealed record PropertyRecord(string Name, string ExternalizedName, bool IsFactory, bool Get, bool Set);
internal sealed record MethodRecord(string Name, string ExternalizedName, bool IsFactory, RepositoryAccessor Accessor, string? PropertyName,
    bool Override, bool Final, string EntryConvention, RecordList<RaisingRecord> Raising, RecordList<FormalRecord> Formals,
    DescriptionRecord? Returning, string ClrName);
internal sealed record CurrencyRecord(char Symbol, string Text, RepositoryLiteralClass Class);
internal sealed record RaisingRecord(RepositoryRaisingKind Kind, string Identity, bool Factory);
internal sealed record FormalRecord(int Position, string Name, PassingMode Mode, bool Optional, DescriptionRecord Description);
/// By DEFINITION; the name is kept because today's comparators still compare it (slice 7 switches them to the definition).
internal sealed record StructureRecord(int Index, string Name, RepositoryPrefix Prefix, bool Delimited, string? PhysicalStructureName);
/// A prototype a restricted program- or function-pointer of this record names: its FULL signature, so the importer
/// types the pointer by signature (§6.4). Recursive references between referenced prototypes are by Index.
/// Every prototype carries its signature: none is resolved without one (§8).
internal sealed record PrototypeRecord(int Index, RepositoryUnitKind Kind, string ExternalizedName,
    RecordList<FormalRecord> Formals, DescriptionRecord? Returning);
internal sealed record ExpansionIdentity(string DefinitionIdentity, RecordList<string> ActualIdentities, string Key, RecordList<string> Parts,
    RecordList<string> Homes, bool OwnAssembly);
internal sealed record ResolutionRecord(string Word, bool IsInterface, string Identity);
/// A definition another compilation binds again (a skeleton's expansion, §10.5; a copy of an imported class, OO_DESIGN):
/// its post-text-manipulation source, its own REPOSITORY's class and interface resolutions, and the state it was compiled under.
internal sealed record CarriedDefinition(string Source, RecordList<ResolutionRecord> Resolutions, CompileState State);
internal sealed record SkeletonRecord(RecordList<string> Formals, RecordList<bool> FormalIsInterface, CarriedDefinition Definition);
/// ClassRecord (Binding/Model/RepositoryRecord.cs) ends with `CarriedDefinition? Definition`: a class's own definition, carried by a class
/// that is not FINAL under --repository-definitions on (CarriedDefinitions.OfClass), withheld with COBOL9437 when a directive inside it
/// changes its state; not part of the class's surface (ExpansionKey.Normalized).
/// EVERY compile-time input that changes what a carried definition's source MEANS (§10.5): the importer re-parses and re-binds under it.
/// It is exhaustive for every definition a module may carry (a skeleton, and a class definition from 2002 on,
/// whose own ENVIRONMENT DIVISION travels in its text).
/// The three text members are DIRECTIVE LINES (free-form source), so the one directive processor that read them the first time reads
/// them again (CompileInputs.At(line) is the one producer; CobolWordsMap.DirectiveText writes its words half, CobolWordsDirectiveProcessor.ReadRecorded reads it back).
internal sealed record CompileState(int Edition /* Options.Edition.Year */, bool Permissive, SignEncoding SignEncoding,
    bool FlagExtensions, RepositoryNumericDisplay NumericDisplay /* Options.NumericDisplay: DISPLAY / ACCEPT's numeric form */,
    string CobolWordsMap /* >>COBOL-WORDS lines, BindSession.CobolWords */,
    string DirectiveFolds /* the >>TURN, >>PROPAGATE, >>REF-MOD-ZERO-LENGTH and >>LEAP-SECOND lines in force at the definition's first line */,
    string CompilationVariables /* >>DEFINE lines in force at the definition's first line; a skeleton's adds each change inside it as "@k <directive line>", k the ordinal of the token it precedes (RecordedVariables): a constant's FROM */);
internal sealed record DescriptionRecord(
    int Level, string? Name, string? RedefinesTarget, int? Occurs, OccursRecord? Table,
    bool Justified, bool BlankWhenZero, RepositorySynchronized Synchronized, bool Aligned, bool AlignedAsLevelOne, bool AnyLength, bool Based,
    bool DynamicLength, int DynMaxSize, int? DynStructure,
    string? TypeName, bool Strong, bool External, bool IsTypedef, bool TypedefStrong, bool IsExternalTypedef, bool ExternalFromType,
    int? TypeDeclaration, RepositoryGroupUsage GroupUsage, PicRecord? Pic, RecordList<DescriptionRecord> Children);
/// OccursSpec: the bounds, the DEPENDING ON object, a DYNAMIC table's capacity phrases. The object is its word (or
/// "<outside>") AND, when it is in the record, DependingEntry: the preorder index of its entry in the description's tree
/// (the root 0), its identity, because a non-unique name is written qualified (ISO §2023:8.4.2.2.3 SR1) and no qualifier is kept.
internal sealed record OccursRecord(int Min, int Max, string? Depending, int? DependingEntry, bool Dynamic, string? Capacity,
    int? InitialCapacity, int? ExpectedMax, bool Initialized);
/// PicInfo BY VALUE — every member. The two restriction NAMES are kept as written by the publishing element (words: an
/// importer maps them through its RepositoryScope, §8.7) beside what they resolve to (a type declaration, a referenced
/// prototype's full signature); DigitPositions is its nullable backing.
internal sealed record PicRecord(
    RepositoryCategory Category, RepositoryUsage Usage, int Length, int Digits, int Scale, bool Signed, string SignKind, bool IsRecovery,
    string? RestrictedTypeName, int? RestrictedTypeDeclaration, string? RestrictedPrototypeName, int? RestrictedPrototype,
    bool PackedNoSign, bool FloatLittleEndian, bool IsFloatEdited,
    string? EditMask, string? CurrencyString, RepositoryLiteralClass? CurrencyClass, bool IsAlphabetic, int? DigitPositions,
    PictureClauseRecord? Clause, RecordList<EditRuleRecord>? EditingRules, LocaleEditRecord? LocaleEdit,
    ObjectReferenceKind ObjectRefKind, string? ObjectRefName, string? ObjectRefIdentity, bool ObjectRefFactory, bool ObjectRefOnly,
    bool ObjectRefFormal);
internal sealed record PictureClauseRecord(string CharacterString, string? CurrencyString, bool? DecimalPointIsComma, string? Editing);   // PictureClauseIdentity
internal sealed record EditRuleRecord(char Char1, string Neg, string Pos, bool SimpleInsertion, bool Floating);                         // CobolEdit.EditRule
internal sealed record LocaleEditRecord(string? LocaleName, string? External, bool FromLiteral, int Size, string Picture);             // LocaleEditSpec; External null = current locale
```
**Corrections the implementation made.**
SYNCHRONIZED is the clause's form (`RepositorySynchronized`: none, unqualified, LEFT, RIGHT), not a flag: the three forms are three clauses, which §2023:8.5.3.1 compares. OCCURS is `Occurs` plus an `OccursRecord` (the bounds and a
dynamic table's capacity phrases ride `OccursSpec`, which `IsDynamicTable` and the occurs-depending readers need), and the
DEPENDING ON object is decoded only through the binder's one admission (`DependingAdmission`), so a record
naming a forbidden object is refused, never a cycle. The object is recorded by its POSITION (`DependingEntry`, the preorder
index the attribute ordinals number) beside its word, and decoded from the position, never by looking the word up: the word
of `DEPENDING ON N OF B` is `N`, and the first `N` of the record may be another item that the admission also admits, so a
lookup by name decoded a counter the binder never linked. A REDEFINES object is
found by the binder's own placement rule, `DataItem.RedefinedEntry` (§2023:13.18.44.3 SR7 and NOTE 1: the nearest preceding
same-named sibling that is not itself a redefinition, else the nearest one, the chain COBOL1656 admits under --permissive),
since the placement makes its word unambiguous; both halves of the rule are that one function, so a record written for any
program the compiler accepts decodes to the entry the binder linked; the round trip
(`RepositoryCodecTests.Same`) compares both links as positions in the tree. `Based` (§2023:13.18.5) and `AlignedAsLevelOne` are recorded because the
description copy carries them. `TypedefStrong` replaces `DeclaresStrongType`, which is derived from it. RAISING kinds are the
persisted `RepositoryRaisingKind`, and a program's whole RAISING phrase rides `BoundProgram.Raising`. A record the decoder
cannot bind (an index past its table, a REDEFINES naming no original definition, a DEPENDING ON position past the tree or
whose word is not its entry's name, a forbidden link) is a
`RepositoryRecordException` naming the record (§15.3), which slice 7's reader reports as REPO-4.
The model is compiler-side and is written in the persisted vocabulary (§6.2's enums), so the ONE translation between
the compiler's own types and what is persisted is `RepositoryRecord.Of(BoundUnit)` and its inverse, and the attribute
renderer and reader are pure transcriptions of the model. It mirrors the compiler's types one to one (`PicInfo`,
`PictureClauseIdentity`, `CobolEdit.EditRule`, `LocaleEditSpec` with its `LocaleRef`, `ObjectRefDescriptor(Kind, Name,
Factory, Only, Formal)`), so every member has its field. `ObjectRefName` is the written class or interface word (diagnostics, and the
importer's mapping); `ObjectRefIdentity` the externalized name it resolved to in the publishing element (§6.4).
`ClassRecord` carries the base and implements identities, the properties and both rosters, the object methods then the
factory methods, each in roster order (`RepositoryCodec.Of(OoClassUnit)`, `RepositoryCodec.Of(OoInterfaceSymbol,
DataBinder)`). **Corrections the OO arm made.** A description's `TypeDeclaration` row is the declaration
the BINDER resolved where the TYPE clause was written (`DataItem.TypeDeclaration`, set by `TypeExpansion.ExpandType` beside `TypeName`
from the one lookup, the symbol table's `TypeDeclarationOf`, and carried by the description copy), never a second lookup by name in
the codec: a method's formal typed by a method-local TYPEDEF names that declaration (ISO §2023:11.7.4 GR5), and a referenced
prototype's formal typed by the prototype's own TYPEDEF names the prototype's, which the publishing unit's scope does not
hold (the codec's first form resolved it there and left the row out). An accessor's
`ExternalizedName` is its property's (ISO §2023:12.3.8.4 GR2: "Literal-5 is the externalized name known to the operating
environment for a method that implements the named property"; D-R5), while `Name` keeps the implementor-defined roster
name (`__GET_<P>`). A property record carries `IsFactory` (a factory's WORKING-STORAGE may hold a PROPERTY clause) and is
derived from the accessors, so it cannot disagree with them. `Override` is the bound fact (`OoMethodSymbol.OverrideOf`,
the one the CLR `override` is emitted from), not the source keyword. `ClrName` is the CLR method's own metadata name,
never an attribute argument. The accessor mark is persisted as `RepositoryAccessor` (`None`, `Get`, `Set`), translated
once in `RepositoryVocabulary`.
`CompileState` is exhaustive (slice 8): every member of
`CompilerDriver.Options` and every directive state `BindSession` carries is a `CompileState` field or is on an
explicit not-semantic list with its reason. Not semantic today: `SourcePath`, `OutputPath`, `NistTestName` (harness
naming), `CopyPaths` and `SourceFormat` (the recorded source is the post-text-manipulation token text, §10.5, so neither
the library search nor the reference format reaches it), `CheckOnly` (no output), `--run` (a CLI action, not an
option), `RepositoryUpdate` / `RepositoryCheck` / `RepositoryPaths` / `ReferencePaths` (what the build reads and
writes, not what the source means), `BindSession.DirectiveSites` (the positions the `>>TURN` / `>>PUSH` / `>>POP` bans
read, recorded in the source itself), `BindSession.Retypes` (re-derived from the edition and `CobolWordsMap` by the
re-parse) and `>>FLAG-02` / `>>FLAG-14` (`FlagState`: they add warnings and change no meaning).

### 6.2 The attribute types
| Attribute | Target | Constructor | Named properties |
|---|---|---|---|
| `CobolRepositoryAttribute` | assembly | `(int schemaVersion, string runtimeVersion, int callAbi)` | `CompilerVersion`, `Edition`, `Units`, `Registrar`, `HasSignatures`, `SignEncoding` (a `SignEncoding?` to its reader: absent in a module that stores no sign by it, written even when it is the zero member; schema version 7) |
| `CobolUnitAttribute` | host-entry class (programs, functions, prototypes) / OO class / interface | `(RepositoryUnitKind, string name, string externalizedName)` | `EntryConvention`, `DecimalPointIsComma`, the currencies as `CurrencySymbol` / `CurrencyText` / `CurrencyClass` and the RAISING phrase as `RaisingKind` / `RaisingIdentity` / `RaisingFactory` (parallel arrays, rule 3), `Final`, `Superclasses`, `Carried` (schema version 3), `Implements`, `FactoryImplements`, `FactoryType` (landed), `ExpandsDefinition`, `ExpandsActuals`, `ExpansionKey`, `ExpansionParts`, `ExpansionHomes`, `ExpansionOwnAssembly` (slice 8, landed) |
| `CobolSkeletonAttribute` | the `public static class` of a parameterized definition | `()` | `Formals`, `FormalIsInterface` (parallel arrays, rule 3) |
| `CobolDefinitionAttribute` | a carried definition (`CarriedDefinition`): the skeleton's `public static class`, always; a published class's type that is not FINAL under `--repository-definitions on` (`ClassRecord.Definition`, schema 5) | `(string source)` | `ResolutionWord` / `ResolutionIsInterface` / `ResolutionIdentity` (parallel arrays, rule 3), `Edition`, `Permissive`, `SignEncoding`, `FlagExtensions`, `NumericDisplay`, `CobolWordsMap`, `DirectiveFolds`, `CompilationVariables` |
| `CobolFormalAttribute` | parameter | `(int position, string name)` | `Mode`, `Optional` (with the position and the name, `CobolFormalFieldsAttribute`'s) |
| `CobolReturningAttribute` | return value | `()` | — |
| `CobolDescriptionAttribute` | parameter / return value, `AllowMultiple` | `(int ordinal, int parent)` | every `DescriptionRecord` + `PicRecord` field |
| `CobolTypeDeclarationAttribute` | the host-entry class / OO class, `AllowMultiple` | `(int declaration, int ordinal, int parent)` | the description fields |
| `CobolStructureAttribute` | the same | `(int index, string name)` | `Prefix`, `Delimited`, `PhysicalStructureName` |
| `CobolPrototypeAttribute` | the same | `(int index, RepositoryUnitKind kind, string externalizedName)` | — |
| `CobolPrototypeFormalAttribute` | the same | `(int prototype, int position, string name)` | `Mode`, `Optional` |
| `CobolPrototypeDescriptionAttribute` | the same | `(int prototype, int formal, int ordinal, int parent)`: `formal` is the formal's POSITION, `ReturningItem` (-1) for the returning item | the description fields |
| `CobolMethodAttribute` | method | `(string name, string externalizedName)` | `IsFactory`, `Accessor` (`RepositoryAccessor`), `PropertyName`, `Override`, `Final`, `EntryConvention`, the RAISING phrase as `RaisingKind` / `RaisingIdentity` / `RaisingFactory` (parallel arrays, rule 3) |
| `CobolPropertyAttribute` | the class's type (object properties), its factory type (factory properties) or the interface, `AllowMultiple` | `(string name, string externalizedName)` | `Get`, `Set` |
The description fields (every `DescriptionRecord` and `PicRecord` field, flattened by rule 3) are declared ONCE, on the
abstract `CobolDescriptionFieldsAttribute` that the three description carriers derive from, and a formal's on the abstract
`CobolFormalFieldsAttribute` of the two formal carriers; neither base is ever applied, so "every attribute is `sealed`"
holds of every attribute a module carries (a correction of this table, which
had listed the fields per attribute). Every property, settable or initialized by the constructor, is
written by the renderer and read by its reader, and no property is a type a reader that loads nothing cannot decode.
**The constructor states the positional half once**: each constructor parameter initializes the get-only
property of its name (`externalizedName` → `ExternalizedName`), and the renderer and the reader name every constructor
argument by that property (`nameof`), its position taken from the constructor by `SchemaConstructor`
(`Binding/Model/SchemaConstructor.cs`, model data both halves read: the writer is code generation, which may not depend on the binder, DESIGN-architecture-review §8.1) — never an index literal on either side. The renderer's `Application` places the
values it is given by name and refuses a missing, doubled or mistyped one, so a reordered or retyped constructor moves both
halves or fails the compilation that writes it. The runtime's `RepositoryIndex`, which uses no reflection (§15.5), reads the
assembly record's three arguments by position.
**Anchoring — one rule for programs and methods.** A formal's `[CobolFormal]` and its `[CobolDescription]` tree sit on
ONE CLR parameter; the RETURNING tree on the return value (`[return: CobolReturning, CobolDescription…]`); `ordinal` is
the preorder index within the tree, `parent` the parent's (`-1` at the root). The reader has one decoder keyed by
`(parameter or return, ordinal)`, and it finds the formals by `[CobolFormal]`, never by CLR position, so the CLR shape
around them is free; a tree is rebuilt from its ordinals, never from the order of the attribute rows, and a referenced
prototype's formals and entries are joined by the prototype's index and the formal's position:
- *A program or function* (definition or prototype): the host entry's `Call` parameter of that formal (§4.3: one CLR
  parameter per formal); the record's tables (type declarations, structures, referenced prototypes) on the host-entry
  class, in §6.5's order.
- *A method*: the cell carrier's method ABI crosses each formal as a TRIPLE — `ManagedPointer<T> <carrier>`,
  `CellPointer? <area>`, `bool <omitted>` (`OoSignatureNodes.Parameters`) — and the attributes sit on the
  CARRIER, the triple's first parameter, the one that names the formal; the area and the omitted flag carry nothing
  (both are functions of the formal's description and mode). The trailing `int __retLen` of a method whose RETURNING
  item is ANY LENGTH (`OoSignatureNodes.RetLenParam`, §2023:13.18.2.4 GR1b) carries nothing either: it is a fact of the
  RETURNING description, which the return value's tree records. So is the optional `ResultLength? __resultLength`
  (`OoSignatureNodes.TakesResultLength`), which a method has when its result crosses as characters, as a variable-length group's
  carrier or as a leaf vector. The last parameter `MethodInvocation? __invocation` of a method whose name can
  have a second signature (`OoMethodSymbol.TakesInvocation`; OO_DESIGN, "Method resolution") carries nothing: whether a method has it follows from
  the description of its formals and returning item, so an importing module derives it. Property accessors are methods and carry
  `[CobolMethod(Accessor, PropertyName)]` beside the same parameter attributes. An interface's members are emitted by the
  same `OoSignatureNodes` and carry the same attributes on the interface's own CLR methods. The covariant-return adapters
  (explicit interface implementations, §2023:9.3.8.2.3 5a / 5c2) are no COBOL method: they carry no `[CobolMethod]` and the
  reader skips every method without one. The FACTORY is its own CLR type (`OoClassSymbol.FactoryClrName`): the class's
  `[CobolUnit]` names it (`FactoryType`, a type-name string, never a `System.Type`), and each factory method carries
  `[CobolMethod(IsFactory = true)]` on the factory type's method.

**Encoding — what an attribute argument can hold.** ECMA-335 §II.23.3 custom-attribute arguments are primitives,
strings, `System.Type`, enums and one-dimensional arrays of those; a named argument is present only when the renderer
writes it. Four rules map the model of §6.1 onto that, and `RepositoryAttributes` (the ONE place an attribute is decided; `RepositoryAttributeNodes` builds it as emit-tree nodes, which the C# printer spells) and the reader (the ONE decoder) are their two halves:
1. **Enums are the runtime's own persisted vocabulary.** The compiler's model enums (`PicCategory`, `Usage`,
   `GroupUsage` in `PicInfo.cs`; `ObjectRefKind`, `DynamicLengthPrefix`, `NumericDisplayForm` in the compiler;
   `LiteralClass` in the Frontend) cannot type a property of an attribute in the runtime, which references neither. The
   schema's enums are therefore declared in `WiseOwl.Cobol.Runtime.Repository` with an explicit value on every member:
   `RepositoryUnitKind`, `PassingMode`, `RepositoryCategory`, `RepositoryUsage`, `RepositoryGroupUsage`,
   `RepositoryPrefix`, `RepositoryLiteralClass`, `RepositoryNumericDisplay`; the two the runtime already has are used
   as they are (`SignEncoding`; `ObjectReferenceKind`, whose `None` replaces a null kind). They are not aliases of the
   compiler's: they are the persisted format, whose values may never move, while the compiler's enums may be reordered
   by any refactoring. Each is `int`-backed (the reader decodes without the defining assembly and cannot learn an
   underlying type otherwise, r6-meta), and every persisted `Member = value` (of these and of the two the runtime
   already has) is fixed under the `CurrentSchemaVersion`: a value moved or a member renamed, added or removed raises
   the schema version (§6.6). The translation is written
   ONCE, in the codec's `RepositoryVocabulary`: one pair of switch expressions per enum, each listing every member and
   ending in a discard arm that throws `UnreachableException` (C# reports CS8524 on an enum switch without one, so a
   discard-free switch is not available under `TreatWarningsAsErrors`). Every member of every
   compiler enum round-trips through the pair. For `ObjectReferenceKind` the forward half already
   exists, `ObjectRefDescriptor.RuntimeKind`, and the vocabulary calls it rather than writing a second mapping.
   Every reader of a decoded record asks the pair too (the importer's `ImportedOoSymbols.MethodOf` for a
   method's accessor mark and RAISING kind), and no other compiler source writes a switch arm on a persisted member.
   The member names are persisted too: an attribute's named argument is written and read by its NAME, and an enum
   member's name is the COBOL word it stands for (`Float`, `Double`, `Pointer`, `Decimal`, `Signed`), so no analyzer's
   naming rule renames them. The runtime's `.editorconfig` turns CA1720 off for `Repository/**.cs`;
   a name changes only with a `CobolRepositoryAttribute.CurrentSchemaVersion` bump.
2. **Nullability is presence.** A named argument the renderer does not write decodes as null; so a nullable value
   (`Occurs`, `DigitPositions`, `DynStructure`, `TypeDeclaration`, `RestrictedTypeDeclaration`, `RestrictedPrototype`,
   `ClauseDecimalPointIsComma`, `CurrencyClass`, every nullable string) is written only when it has one, and attribute
   properties are never declared nullable (an attribute argument cannot be).
3. **A structured value is flattened into named arguments of the attribute that owns it, prefixed by its member name.**
   `Clause` (`PictureClauseIdentity`) is `ClauseCharacterString`, `ClauseCurrencyString`, `ClauseDecimalPointIsComma`,
   `ClauseEditing`, present exactly when the item has a clause. `LocaleEdit` (`LocaleEditSpec`) is `LocaleName`,
   `LocaleExternal`, `LocaleFromLiteral`, `LocaleSize`, `LocalePicture`: `LocalePicture` present exactly when the item has
   one, `LocaleExternal` absent for the current locale (`LocaleRef.Current`). `EditingRules` (an array of
   `CobolEdit.EditRule(Char1, Neg, Pos, SimpleInsertion, Floating)`) is five parallel arrays, `EditRuleChar1` (`char[]`),
   `EditRuleNeg`, `EditRulePos` (`string[]`), `EditRuleSimpleInsertion`, `EditRuleFloating` (`bool[]`), of one length,
   present exactly when the item has rules (an empty array is a present empty list). The reader refuses arrays of
   unequal length as malformed (REPO-4). The renderer writes each structure's
   PRESENCE MARKER whenever the structure exists — `Category` for the elementary entry's `Pic`, `OccursMax` for the OCCURS
   clause, `ClauseCharacterString`, `LocalePicture`, the `EditRule…` arrays — and a non-nullable number, flag or enum
   only when it is not its default (an absent one decodes as the default; a non-nullable string is always written).
4. **A reference inside a record is an index into the record's own tables** — `TypeDeclaration` /
   `RestrictedTypeDeclaration` into `TypeDeclarations`, `DynStructure` into `DynamicLengthStructures`,
   `RestrictedPrototype` into `ReferencedPrototypes` — and a reference outside the unit is an externalized identity
   (§6.4). Nothing in a record is a CLR type reference.

### 6.3 The schema is what the comparators read
Comparators (as the tree has them): `PrototypeSignatures.Same` →
`OoConformance.DescriptionDifference` (`SignatureDifference` + the SYNCHRONIZED clause) + `StrongTypeModel.SameElementaryLayout` (the latter for two plain groups only);
`OoConformance.SignatureDifference(DataItem, DataItem)` builds two run-time `ActivationDescription`s
(`ActivationDescriptions.Of`, with the group's class table for `ObjectClasses` / `ObjectInterfaces`) and asks the
runtime's ONE pair-mode relation, `ActivationSignature.SignatureDifference`; the description builder reads
`ItemDescriptions.ElementaryClauses` (its pointer clause is `PointerRestrictions.NamedRestriction`, the TO phrase
by the prototype it names; the description's content restriction is `PointerRestrictions.SignatureRestriction`,
the identity of the prototype's signature, which the pair-mode relation never reads: every pair-mode check and the signature graph compare the TO phrase by the prototype it names), `AnyLengthClausesOf`, `OfAddress`, `TypeIdentityKey`, `VariableLengthCompatibility.*` →
`Atoms`, `ImagelessGroup`, `OoClassTable.LeafCarried`, `PictureClauseIdentity.*`; §2023:8.5.3.1: `StrongTypeModel.SameType` →
`EquivalentTypeDeclarations` → `SameElementaryLayout` → `SameEssentialCharacteristics` →
`DescriptionClauses.AlignedOrDynamicLengthMismatch` + `SameAnalyzedProfile` — `PicInfo` record equality with
`EditingRules`, `RestrictedTypeName`, `RestrictedTypeDecl` and `RestrictedPrototypeName` set aside, then `EditingRules`
element-wise, then a restricted data-pointer by `StrongTypeModel.SameRestriction` (the declaration it names, GR23) and a
restricted program- or function-pointer by its USAGE clause's TO phrase, `PointerRestrictions.NamedRestriction` (the prototype
it names, folded; never its signature's identity, which only a compilation holding the signature computes), under the
enclosing comparison's `Comparison` assumption set; `BitLayout.*`; `DataItem.ImageWidth`/`ByteWidth`.
| Member read | Read by | Schema field |
|---|---|---|
| `IsGroup`, `Children`, `IsElementary` | all walkers | `Children`, `Level`, `Pic` null-ness |
| `RedefinesTargetName` on subordinates | `ByteWidth`, `ImageWidth`, `Atoms` (§2023:8.5.1.12.1: "any subordinate data items that specify the REDEFINES clause, and all data items subordinate to those data items, are ignored"), `BitLayout` | `RedefinesTarget` |
| `Occurs`, `OccursSpec.DependingOperand`, `IsDynamicTable` | `ByteWidth`, `Atoms`, `VariableLengthCompatibility` | `Occurs`, `OccursDepending` (word inside the record, else `"<outside>"`) with `OccursDependingEntry` (its entry's preorder index, present exactly when the word is inside the record), `OccursDynamic` |
| `IsDynamicLength`, `DynMaxSize`, `DynStructure` | `DescriptionClauses`, `Atoms`, `ImagelessGroup`, `IsImageCapable`, `ActivationDescriptions.Of` | `DynamicLength`, `DynMaxSize`, `DynStructure` → `StructureRecord` (definition) |
| `IsAnyLength`; `IsAligned`, `Justified`, `BlankWhenZero`, `Synchronized` | `SignatureDifference`, `ItemDescriptions.AnyLengthClausesOf`, `DescriptionClauses`, `ItemDescriptions.ElementaryClauses`, `SameEssentialCharacteristics` | the five booleans |
| `StrongType`, `TypeName`, `IsTypedef`, `DeclaresStrongType`, `IsExternalTypedef`, `ExternalFromType`, the TYPE anchor | `StrongTypeModel.*` | the six facts + `TypeDeclaration`; `TypeDeclarations` |
| `GroupUsage`, `IsAsIfElementary`, `AsIfPic` | `ActivationDescriptions.Of` (as-if-elementary arm) | `GroupUsage` |
| `HasBitDescendant`, bit positions; `IsImageCapable`, `BoundaryImageCapable`, `CurrentExtentImageCapable` | `ByteWidth`, `SameType`, `SameElementaryLayout`; Tier-C arms, `ActivationDescriptions.Of`, `LeafCarried` | derived at decode from the recorded tree |
| `Pic` — every member, including `ObjectRef` (`Kind, Name, Factory, Only, Formal`), `RestrictedTypeName/Decl`, `RestrictedPrototypeName`, `_digitPositions`, `EditingRules`, `LocaleEdit`, `Clause` | `SameAnalyzedProfile`, `ItemDescriptions.ElementaryClauses` arms (the object-reference and pointer clauses included), `ClrTypeName` | `PicRecord`: every member; the restriction names as written beside `RestrictedTypeDeclaration` and `RestrictedPrototype` (indexes, §6.2 rule 4); `ObjectRefName` beside `ObjectRefIdentity` (§6.4); `DigitPositions` nullable so the backing round-trips (`SameAnalyzedProfile` and the key read the resolved `DigitPositions`, never the backing) |
| `DataItem.RestrictedPrototype`, `PointerRestrictionIdentity` (a restricted program- / function-pointer's resolved prototype and the identity of its signature) | `PointerRestrictions.NamedRestriction`, `SignatureRestriction`, `StampContentRestrictions` | not recorded as such: rebuilt at decode from `RestrictedPrototype` → `ReferencedPrototypes` and stamped (§6.4) |
| `Renames` | `AtomsOf` | not applicable (a formal is level 01/77, §2023:14.2.2 SR1) |
| `CobolName` | diagnostics; REDEFINES/ODO targets inside the record | `Name` |
Not recorded (emitter facts): `ClrName`, `Uid`, carrier field names, `StoreAsImage`, `RedefinesClass` tiers, VALUEs,
condition-names, index names. The decoded tree is bound into a codec-owned throw-away forest so derived members answer
as on a bound item (`UsageInheritancePass`, `InheritSignClauses`, group-usage classification, `BitLayout`, and the
pointer-restriction stamp of §6.4). Invariant (§17.2): `Decode(Encode(x))` is indistinguishable from `x` to every
comparator and derived quantity. Synthesized `PicInfo` record equality cannot itself hold on the decoded twin and is
not the invariant: `RestrictedTypeDecl` is a `DataItem` reference (the twin's is another object of the decoded forest),
and decoded for ANOTHER element the restriction names are that element's words (§8.7). The invariant is the
normalization `SameAnalyzedProfile` already applies — the four restriction members set aside, every other member
record-equal (so `_digitPositions` and every future member are seen), `EditingRules` element-wise, and the
restrictions equal by their relations (`SameRestriction`, `PointerRestrictions.NamedRestriction` and
the two pointers' `PointerRestrictions.SignatureRestriction`s equal) — plus, for the activation
description, `ActivationSignature.SignatureDifference` null in both directions (an `ActivationDescription` holds arrays,
so record `==` is reference equality on them). **Data-names and intermediate grouping are recorded and never
compared:** `Name` fields serve diagnostics, the host surface and the REDEFINES/ODO targets inside one record;
`PrototypeSignatures.Same` reads the descriptions (§2023:13.7.3 SR2; pb1115, r6-pb1115). A TYPE-NAME is not a data-name: §2023:8.5.3.1 makes it part of type
identity ("Two type declarations are considered equivalent when they have the same type-name", compared by
`StrongTypeModel.EquivalentTypeDeclarations`), so `TypeName` and the type declarations' names ARE compared, as in
the group.

### 6.4 Identities, not words; signatures, not names
- **Object references.** In the tree the object-reference description travels as folded WORDS:
  `ActivationDescriptions.Of` writes `ObjectName = CobolNames.Fold(d.Name)` (the written class or interface word) and the
  class facts `ObjectClasses` / `ObjectInterfaces` (the class and its ancestors; the implements closure),
  derived ONCE by `ObjectReferenceFacts.SetOperand` and read by the run-time SET table (`ObjectReferenceSet.Refusal`) and §2023:9.3.6
  match rule 6. A word is per source element, so across assemblies the identity is the EXTERNALIZED name.
  *Slice 4* records, per object-reference description, `ObjectRefName` (the written word) and `ObjectRefIdentity` (the
  externalized name of the class or interface it resolved to in the publishing element, through that element's class
  table), and does NOT record the class facts: they are a property of the class's own record (base and implements
  identities, `ClassRecord`), so recording them in every description that names the class would be a second statement
  of one hierarchy that can go stale against it. The decoder re-derives them through `ObjectReferenceFacts.SetOperand` over the
  symbol the identity resolves to. In slice 4 the codec decodes only in the publishing element's own scope (the round
  trip), where every identity resolves. *Slice 7* decodes for other elements: an identity resolves through the
  importer's `RepositoryScope` to a group class or interface; one that resolves to nothing is REPO-11 (§14), because the
  resolver's class arm is slice 8's. Source cannot reach that state with a conforming argument, since an argument of an
  external class needs the importer's own class specifier, which also needs slice 8 (§2023:12.3.8.3 SR6).
  *Slice 8* imports the class (`Origin`, §10.1); `ObjectRefDescriptor` gains `Target` (the resolved symbol) beside
  `Name`, and the run-time description's `ObjectName`, `ObjectClasses` and `ObjectInterfaces` become the folded
  EXTERNALIZED names of their classes and interfaces instead of words, so two separately compiled groups describe one
  class with one spelling. That changes the text every module's descriptions carry and the run-time relations compare:
  a call-ABI bump (§15.4) in slice 8. The emitted type is `Target.ClrName`, a
  `ClrTypeName`, which holds its namespace. ACTIVE-CLASS carries its containing class's identity (excluded from equality by §2023:9.3.8.2.3 GR2d as
  today). the run-time description's class facts —
  `ActivationDescriptions.Of` reads `ObjectReferenceFacts.DescribedOperand`, `SetOperand`'s one derivation with every class and
  interface spelled by its externalized name, while the compile-time SET table keeps the words of its one scope — under
  call-ABI 5 (`ObjectReferenceIdentityDescriptionTests`). No run-time case can show the difference yet: two groups'
  classes are distinct CLR types until a class is imported, so a cross-group argument of a class the callee did not
  define already fails its carrier (`CallAbi.Slot`); the identity spelling is what lets an IMPORTED class, named by
  another word, conform. **Correction (layering):** `Target` cannot be the symbol — `ObjectRefDescriptor` is in
  `Binding.Model`, which may not reference `Compiler.Oo` — so it is the resolved IDENTITY
  (the class's or interface's externalized name, set where `OoDataBinder.DescribeNamedReference` resolves the word),
  which also lets the readers that build a description with no class table (`PrototypeSignatures.Identity`'s
  `ActivationDescriptions.Of(item, classes: null)`) spell the identity. `ObjectRefDescriptor` has `Identity` (the resolved class's or interface's externalized name, set in
  `OoDataBinder.DescribeNamedReference` and by the decoder from the record) and `ClrName` (a `ClrTypeName`: null for a class of the group,
  the type's name and its module's namespace for an imported one, so `ObjectRefDescriptor.Class` — and the factory beside it,
  `NamingConvention.FactoryClassName`, a sibling in that namespace — names the imported type). Both are functions of
  `Name` over the one class table, so they are excluded from the description's equality; `ActivationDescriptions.Of(item, null)`
  spells `Identity`, so a prototype's `SIG` identity (`PrototypeSignatures.Identity`) is the same text in every group.
  **Correction (§8.7, names in descriptions):** a description's `Name` is already the RESOLVED definition's name in the group's
  one class table, not the word written (`OoDataBinder.DescribeNamedReference`), so the importer needs no
  per-element word to decode a record into: an imported class's `Name` is its table key `class "<identity>"`
  (`OoClassSymbol.ImportedKey`; a quote and a space are in no COBOL word, so it is neither a group class's word nor another
  identity's), and `RepositoryCodec.Names` is the ONE derivation of what the importing group calls each identity a record names
  (the resolver's provider and `--repository-check` both read it). `RepositoryScope` (the renamed `OoRepositoryScope`) therefore
  maps a written word to an identity only; the reverse map and the program-prototype and structure rows this section's first
  text gave it have no reader — a restricted pointer's prototype is identified by its signature's identity (§6.4, slice 7), a
  structure by its definition — so they are not built.
- **Restricted data-pointers**: `POINTER TO type` → `RestrictedTypeName` (the word as written) and the type
  DECLARATION it resolves to (`RestrictedTypeDeclaration`, an index into `TypeDeclarations`); the decoder sets
  `PicInfo.RestrictedTypeDecl` to the decoded declaration, and the type is compared by `StrongTypeModel.SameRestriction`
  / `EquivalentTypeDeclarations` ("both shall be restricted and of the same type", §2023:14.8.2.3.2), as in the group.
- **Restricted program- and function-pointers: what they may CONTAIN is the SIGNATURE; their USAGE clause is the NAME.**
  §2023:13.18.60.4 GR25: "A restricted program-pointer shall contain only the predefined address NULL or the address of a
  program with the same signature as that identified by the specified program-prototype-name" (`cite.py --check` OK,
  25)), and GR26 is its function-pointer twin, so the SET relation (and the rules that send to it) admits two pointers
  restricted to two differently named prototypes of one signature. Every other relation —
  §2023:14.8.2.3.2's "of the same type", §2023:9.3.6 3) e), §2023:14.8.3.3, §2023:8.5.3.1's type-declaration equivalence, the pair-mode
  conformance of §2023:9.3.8.2.3 rules 3 and 6 and the signature itself (§2023:8.13 "the description of the
  parameters", §2023:13.7.3 SR2) — compares the USAGE clause's TO phrase by the prototype it NAMES, its folded
  externalized name (`PointerRestrictions.NamedRestriction`; docs/CONFORMANCE.md D-RP1). So the §2023:8.5.3.1
  keys two compilations compare (`ActivationDescription.StrongType`, `PointerType`) are the same text whether or not a
  compilation holds the prototype's signature, and a signature describes its pointer formals by name — the TO phrase and,
  for a typed formal, the type declaration it references (`PointerType`; §2023:8.13 "type declarations required for the
  description of parameters") — which makes it a function of its own text: two prototypes that name each other are two signatures, and no fixed point is computed. The
  approved text of this design replaced `PicInfo.RestrictedPrototypeName` by an identity field; the code keeps the written
  name and records the signature beside it, because the SET relation needs the signature and a written word is not an
  identity:
  - The record keeps the restriction NAME (`RestrictedPrototypeName`, the publisher's word, for diagnostics and
    `RepositoryScope` mapping; the code keeps it on `PicInfo` deliberately, because a new `PicInfo` field would change the
    strong-type key text) and the prototype's FULL signature (`RestrictedPrototype` → a `PrototypeRecord` in
    `ReferencedPrototypes`, whose own restricted-pointer formals index other `ReferencedPrototypes` rows, so a recursive
    prototype records as a finite graph). The encoder writes one row per prototype and ORIGIN
    (`RestrictedPrototype.Origin`, a `PrototypeOrigin` per decoded row, null for a group prototype), so two records'
    prototypes of one name, or a decoded prototype and the group's, never share a row.
  - The decoder rebuilds what the binder builds: `DataItem.RestrictedPrototype` =
    `RestrictedPrototype(Function, ExternalizedName, the decoded CalleeSignature, a PrototypeOrigin of its own)`, and
    stamps each decoded pointer with what it may contain (`PrototypeSignatures.StampContentRestrictions`), the identity
    of its DECODED signature, never of the group prototype of that name: a decoded `P` whose signature differs from the
    group's `P` has another identity, and a round trip that dropped or changed a `ReferencedPrototypes` formal does not
    pass unseen (`RepositoryCodecTests.ARecordThatDroppedAReferencedPrototypesFormal_FailsTheRoundTrip`).
  - *The identity is canonical and group-independent.* What a pointer may contain is
    `PrototypeSignatures.Identity`, `SIG <hex>`: the SHA-256 of the prototype's namespace and its
    `PrototypeSignatures.SignatureKey` — the mode, OPTIONAL and `DescriptionKey` of each formal and the RETURNING item's
    presence and key, a restricted pointer formal written as its TO phrase (the folded externalized name of the prototype
    it names; §2023:8.3.2.2: one name, one program in the run unit), data-names and intermediate grouping omitted (§2023:13.7.3
    SR2). `DescriptionKey` is `Same`'s description half as a key, read by the arm `ActivationSignature.SignatureDifference`
    takes and, for a group that is not a bit or national group, `StrongTypeModel.ElementaryLayoutKey`. Two facts the
    relation answers false of even against themselves (an item with no crossing form, a group whose items cannot be
    placed) are keyed by name, and the LOCALE identification is keyed as written, as `TypeIdentityKey` keys it. A group
    describes a method's `RETURNING PROGRAM-POINTER TO P1` and a separately compiled group its receiver `TO P2` of one
    signature with ONE content identity, so the run-time relations (`ActivationClauses.MaySet`, rule 6's SET validity,
    GR3 d)'s argument check) admit the pair GR25 admits, a universal INVOKE and a dynamic CALL included, which import
    nothing. No key holds another identity (`SIG `); a renamed or regrouped twin compiled in another group keeps the
    identity, and pointer formals naming two prototypes of one signature, or each other, share it. The display-only member is
    `ActivationDescription.ClausePhrases`: a pointer's phrase spells `TO` and the prototype as written (an address
    identifier's through `BoundProgramAddress.Prototype`), never compared.
  - *Every prototype has a signature.* Every prototype resolves with a signature or draws REPO-1
    (§8.2 step 4), so there is no "unknown signature" state: no external restriction prefix, no nullable
    `RestrictedPrototype.Signature`, no unresolved arm of `ActivationClauses.SamePointerRestriction`. The run-time screen
    `ProgramTable.FunctionSignatureMatches` stays: its question is the target a function-pointer holds at run time.
  - **ABI.** The content restriction every module's descriptions carry is the identity above, so a change to what the
    key writes is a call-ABI bump (§15.4): 3 introduced `SIG <hex>` (with a runtime-major bump for the removed external-restriction members), 6 wrote a pointer formal by the
    prototype it names. A module compiled before a bump is refused by REPO-7 at compile time and by the
    probe and `RegisterModule` at run time, never misread.
- **Dynamic-length structures**: compared by DEFINITION (`StructureRecord` minus name) in `DescriptionClauses` AND in
  the activation description `ActivationDescriptions.Of` builds (the definition's canonical text replaces
  `DynStructure?.Name`), which `SignatureDifference` reads, so the compile-time and run-time answers stay one. The tree
  compared the folded NAME in both places (`DescriptionClauses.cs`, `ActivationDescriptions.cs`'s `|DYNAMIC LENGTH`
  clause). The record holds the definition (`StructureRecord`) and every comparison uses it: `DynamicLengthStructure.DefinitionKey` (the PREFIXED phrase, DELIMITED, the physical structure; never the
  name) is what `DescriptionClauses.AlignedOrDynamicLengthMismatch`, `ItemDescriptions.ClausesOf` and
  `StrongTypeModel.EssentialCharacteristicsKey` compare, inside the same call-ABI bump as the restriction identity; the
  phrase a reader sees keeps the name.
- **RAISING, INHERITS, IMPLEMENTS, expansion actuals, skeleton resolutions**: externalized identities;
  `ClassRaisingCovered` walks from the `RaisingTarget`'s resolved symbol.
Identity is the externalized name (the Annex C fold): §2023:8.3.2.2 makes one externalized name one instance within a run
unit; §8.6 keeps the compile-time search space to one entry per identity.

### 6.5 Determinism and size
Fixed emission order (assembly attribute; per unit `[CobolUnit]`, type declarations, structures, referenced
prototypes, formals by position, descriptions by ordinal, returning, methods, properties; arrays sorted ordinally);
deterministic PE → byte-identical entries from one compiler; §10.5's expansions are identified by
their `ExpansionKey`, never by bytes. A description
is ~45 primitive arguments; a skeleton's source is a string the size of the class. Reader caps: §15.2.

### 6.6 Schema versioning
`SchemaVersion` increments on any constructor or named-property meaning change, a persisted enum member's name or value
among them (§6.2 rule 1); the reader implements one version; any
other version is REPO-7, EXCEPT the previous build of this output in §9.2, which is skipped with an informational
REPO-12 ("previous build carries schema v; not compared"). No compatibility layer; the cure is recompiling.
**Version 1 → 2 in slice 4.** Every module since slice 1 carries `CobolRepositoryAttribute.CurrentSchemaVersion = 1`, a
record with `Registrar` and nothing else. Slice 4 adds `Units`, `HasSignatures`, `CompilerVersion`, `Edition` and the
unit and description attributes, so it sets `CurrentSchemaVersion = 2`. A version-1 module is treated as any other
version: at compile time REPO-7 (REPO-12 for the previous build of this output); at run time the slice-5 locator reads
the schema version with the rest of the header and does not take a module of another version as the answer of either
step (the named file or the directory index), recording "schema v1; recompile" as the probe's failure reason, which the
EC-PROGRAM-NOT-FOUND message carries. A module a host or the emitted `Main` registers through `EnsureRegistered()`
needs no record and is unaffected (`RegisterModule` compares the runtime version and the call ABI, not the schema).
**Version 2 → 3.** A class's unit records every superclass in INHERITS order (`Superclasses`, which
replaced the one `BaseIdentity`) and whether a class of its compilation carries it as a copy (`Carried`), so an
importer sees a multi-superclass class's whole lineage and types a reference to a carried class by its class
interfaces. That typing is a fact of the class, not of a description: the importer sets the imported class's `IsCarried`
when it makes the symbol, and `RepositoryCodec.Names` hands it to the decoder with the class's name
(`IdentityName.Carried`), so every decoded reference to the class, in any record, takes the interface type its binder
gives it. A version-2 module is any other version, as above.
**Version 3 → 4 (the SUPER contract).** A class's unit records the class of its lineage its type derives
from when that is not the first superclass (`EmittedBase`, an externalized name: a superclass or, when no superclass's
lineage serves, another ancestor such as BASE; the reader refuses it on a class of fewer than two superclasses, and the
importer, once the lineage is complete, when it names no class of the lineage, COBOL5965), so an
importer knows which classes of an imported class's lineage its module emitted as copies inside that class's type, and
so where each method's body is. The contract an imported class's module keeps, and an importer relies on without a
record of it: (1) every type of a published class's derivation (the class's own type and every copy in it) renders,
for each method it defines, a public non-virtual SUPER TARGET `__SUPER_<n>_<OWNER>_<METHOD>` (`NamingConvention.SuperTargetName`,
OWNER the class's externalized name in its one upper-case spelling, `CobolNames.UpperFold`, written by the injective
`CsNames.IdentifierCharacters`: `NamingConvention.SuperClassKey`, never the C# type name, which two modules' classes on one
lineage may share) that runs the method's body, and the runtime's BASE renders `__SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___New` and
`__SUPER_44_WISEOWL_u002E_COBOL_u002E_RUNTIME_u002E_BASE___FactoryObject`; (2) every class that is not FINAL declares, in the type that renders its definitions,
a `protected virtual` SUPER ENTRY `__SUPERCALL_<n>_<CLASS>_<METHOD>` (`NamingConvention.SuperEntryName`, CLASS the class's `SuperClassKey`) for each name of
its `SuperSearches` and `FactorySuperSearches`, whose default body reaches the method its superclass resolves the name
to, and every unqualified SUPER of the class calls it. What an importer overrides: a subclass in another module, as the
runtime class, overrides each SUPER entry of an imported lineage class whose §2023:8.4.3.8.4 GR3 answer it changes, and
reaches that answer by a base call or by a SUPER target cast to the type that holds the body. A version-3 module is any
other version, as above (the reader implements one).
**Version 4 → 5 (carried definitions, docs/OO_DESIGN.md "A copy of an imported class").** A skeleton's source, resolutions and `CompileState` move from
`[CobolSkeleton]`, which keeps the formals, to `[CobolDefinition]`, which a published class that is not FINAL also carries on its type
under `--repository-definitions on` (`ClassRecord.Definition`), so a later module can bind it again as a copy (docs/OO_DESIGN.md, "A copy
of an imported class"). Every class that is not FINAL is `Carried`: it emits its class and factory interfaces and every reference to it
that is not ONLY is typed by them, since any later module may copy it. A version-4 module is any other version, as above.
**Version 5 → 6 (USAGE COMPUTATIONAL).** A description's `Usage` adds `RepositoryUsage.Computational = 26`: USAGE
COMPUTATIONAL (COMP) is its own usage (§2023:13.18.60.3 SR6, §2023:13.18.60.4 GR6), recorded as declared, where version 5
recorded it as `Binary`. Its representation is unchanged (Wise Owl COBOL represents COMPUTATIONAL as BINARY), and the clause
identity an importer compares reads the representation, so a COMP formal still matches a BINARY argument. A version-5
module is any other version, as above.
**Version 6 → 7 (the module's sign encoding).** `[CobolRepository]` states `SignEncoding` in a module that stores a sign by it (§15.4). A module of version 6 cannot say
whether it stores one, so it is any other version, and the call ABI rises with it (10) for the modules that are reached without their record.
**Version 7 → 8 (class interfaces).** A class interface declares the methods its own class defines, extends no other and states what it conforms to (`[ConformsTo<T>]`), and
`__Create` returns `BASE` in every class (`OO_DESIGN.md`, "A class interface extends nothing"). An INTERFACE-ID's interface extends those its INHERITS clause names. An importer lists in its class every interface of the closure, calls an inherited method through the interface
that declares it, and overrides `__Create` by that one signature. A module of version 7 has neither shape, so it is any other version.

---

## 7. Assemblies and layout

### 7.1 One assembly per compilation group
Every group assembly carries `[assembly: CobolRepository(schema, runtimeVersion, callAbi, Units = [...], Registrar = "…")]` and
every unit's `[CobolUnit]` unconditionally. With `--repository-update on` the description attributes, the class,
interface, skeleton and expansion records are emitted (`HasSignatures = true`); with `off` they are not — the group
still runs, its host entries still work and it is locatable by name (§11.2), but no later compilation can bind
against it (REPO-8).

### 7.2 What each build emits, and the library shape
A group's build writes its assembly `<out>.dll`. Every outermost program or function unit AND every program or
function prototype unit in it contributes its host-entry class (§4.3): a definition's entry registers this assembly's
programs (`EnsureRegistered`) before activating; a PROTOTYPE unit's entry activates by name and registers nothing —
the definition is located at run time (§11.2) — so a prototype library is a compile-time repository entry and a
callable typed surface at once. A PARAMETERIZED definition emits `public static class {Cs}` with
`[CobolUnit(Kind = ParameterizedClass)]` + `[CobolSkeleton]`. A group holding both a prototype and its definition
(§2023:10.6.2 SR2/SR3) emits one host-entry class (the definition's); the two are paired by `ExternalizedNames.Same`, the one
mapping rule (DOC-A.1-68), never by an ordinal compare (the entry-unit selection, now `RepositoryPublication.EntryUnitsOf`, compared
ordinally, so a prototype `psub` beside a definition `PSUB` published two classes).
**Every outermost unit publishes its entry, and therefore its record (slice 4).** The record of a program or function is
anchored on its host-entry class, so a unit without an entry would leave the repository silently. `HostEntryEmitter`'s
`Published` filter (an outermost unit is skipped when some group formal or RETURNING item has no published record,
`PublishedRecordShape.Renders`) is a withholding no legal source reaches (the binder refuses every variable-length shape the member law refuses, COBOL0853 / COBOL0854). Slice 4
deletes the filter: `EntryUnits` is every outermost unit except a prototype its group also defines, and a group item
`Renders` refuses is an internal compiler error (`InvalidOperationException` naming the unit and the item), never a
missing entry. Every outermost unit has exactly one entry class, and the pairing is folded. Should a future shape need a GR13 restriction, it
is a DOC-A.1-141 row AND a refusal at compile time, never a silent withholding.
A group with no main program unit emits
`OutputKind.DynamicallyLinkedLibrary`, no `Main`, no `runtimeconfig.json`. An expansion whose code references no class of the group
emits its own assembly (§10.5).

### 7.3 Who references whom
A unit that resolves a PROGRAM or FUNCTION from the repository takes NO reference to the entry's assembly: the
signature is read from metadata at compile time and the program is activated by name at run time. A unit that
resolves a CLASS, INTERFACE, skeleton or expansion references that assembly (its types appear in the generated code).
A .NET host references the assemblies whose host entries it calls and, in a composed (trimmed or AOT) run unit, every
COBOL assembly of the run unit (§11.4); no COBOL caller ever references its callee's. Mutually calling program groups therefore compile
in any order once each side has a prototype or definition published (§2023:10.6.3 GR1); mutually referencing CLASS groups
compile two-pass (§10.4).

### 7.4 Repository directories and the locator
`RepositoryLocator.Find(directory, kind, externalizedName)`: (1) **the named file** — `<folded name>.dll` in the
directory, read with `PEReader(stream, PEStreamOptions.PrefetchMetadata)` and closed; if its index lists `kind:name` it
is the answer and nothing else is read; (2) otherwise **the directory index** — every `*.dll` (files only, no recursion,
no reparse points, sorted ordinally) read the same way once per process, cached by `(fullPath, length,
lastWriteTimeUtc)` as `(kind, word, externalized name, type handle)` rows; a file that is not a managed PE or carries no
`[CobolRepository]` is remembered as "not an entry". Two DIFFERENT assemblies (different MVIDs) carrying one `kind:name`
found by step 2 are a collision (`Collision` in the answer); identical copies (same MVID) are one entry. The word rows
answer the compiler's word searches (§8.3), over the one listing `RepositoryLocator.Entries` gives of a directory. The same locator serves `--repository DIR` at compile time and
`AppContext.BaseDirectory` at run time.
**Where the reading code lives.** The run-time probe needs the header (`[CobolRepository]`: schema, runtime version,
call ABI, `Registrar`, `Units` and their words) without loading the assembly, and the runtime cannot reference the
compiler; the description decode needs the compiler's model (`DataItem`, `PicInfo`, the binder passes). So the reading
is split once, by what each half needs:
- **Runtime, `WiseOwl.Cobol.Runtime.Repository`:** `RepositoryIndex` (one prefetched `PEReader` + `MetadataReader`
  read of the assembly attribute: the header and the `Units` rows, and the `AssemblyRef` table's names for §10.5's
  stale scan) and `RepositoryLocator` (§7.4 over `RepositoryIndex`). `System.Reflection.Metadata` is part of the shared
  framework, so this adds no package. Both are public — the runtime grants no `InternalsVisibleTo` to the compiler —
  and carry `[EditorBrowsable(Never)]` with the remark that they are the compiler's and the probe's ABI, as
  `ProgramTable` does (§4.4). Slice 4 lands `RepositoryIndex` (the slice
  that writes `Units`); slice 5 lands `RepositoryLocator` and moves the probe onto both. 
  `RepositoryLocator.Find(directory, kind, externalizedName)` answers a
  `RepositoryFind` — the `RepositoryEntry` (path, MVID, schema, runtime version, call ABI, registrar, the unit's row), or
  none with the `Reason` the file named after the unit was no answer (not a managed assembly, no record, another schema,
  malformed, too large, or "does not carry the program X": a plain miss has no reason), and the `Collision` path of a
  second assembly (another MVID); `SkippedForSize(directory)` lists the files over 256 MiB for REPO-1's tail. What reading
  a file established is cached per process by path, length and last write time, a documented process-lifetime store; equal stamps are taken as the same build except for a build a caller has proved gone (the
  re-locate below). The named file is `<externalized name as formed>.dll`, opened by that name (a name no file
  can have, an AS literal holding `/`, skips step 1 and is found by its row); the extension is compared exactly (a
  Windows `*.dll` pattern also matches `x.dllx`). A schema other than the runtime's is no entry: a named file of one is
  the reason "it carries repository schema 1 and this build reads schema 2; recompile it". **Whether an entry is usable by this
  build is judged in one place:** `RepositoryCompatibility.SchemaSkew` (the schema) and `RepositoryCompatibility.Skew`
  (the schema, then `RuntimeAbi.Skew`: the runtime version and the call ABI), whose sentence the locator, `RepositoryReader`,
  `RepositoryCheck` and `RepositoryIndexCache` all give. The locator asks only the schema half: a runtime-skewed file is an
  entry, located and counted for a collision, whose reader reports it unusable (REPO-7), never a silent miss.
- **Compiler:** `RepositoryReader`, which reads through the same prefetched `RepositoryIndex` and decodes the unit, description, type-declaration, structure, prototype, class, method,
  property and skeleton attributes into a `RepositoryRecord`, and the codec that binds a record into the throw-away
  `DataItem` forest (§6.3). Repository metadata is read only through those two halves (§17.3). **The located build is the read build:** the
  locator lets the file go after its header (§7.5, no lingering handle), so `RepositoryIndexCache.Load` opens it again to
  decode the signatures; a reopened index of another module version id is another build the locator never judged, so the file is
  located again and that entry is judged and loaded, and the hit's origin names the build that answered. The re-locate passes the
  located build's MVID (`FindInFile(..., replacedBuild)`): the per-process facts are keyed on length and last write time, and a
  same-length replacement written inside one tick of the file system's clock keeps both, so cached facts of a build the caller has
  proved gone are read again from the file, never answered from (`RepositoryRelocateTests` checks the same-tick
  case by setting the stamp back). A file replaced a second time meanwhile is reported unreadable (REPO-3), to be compiled again; so is a re-located file that
  no longer carries the unit, is a managed assembly with no `CobolRepository` record, or has passed 256 MiB.
  **For programs, functions and prototypes:** `RepositoryReader.Read(RepositoryIndex)` returns
  every unit's record in the index's order, or a typed `RepositoryReadFailure` (`OtherSchemaVersion` for REPO-7,
  `NoSignatures` for REPO-8, `Malformed` with the reader's words for REPO-4: an argument of another type, an index naming
  no row, ordinals that form no tree, parallel arrays of unequal length, two formals at one position, a unit the index
  does not list or a row with no unit); it names the schema's attributes and decodes them through
  `RepositoryIndex.SchemaAttributeName` / `DecodeSchemaAttribute`, the index's own provider. **The OO arm:** a class's or an interface's record
  from its type — the unit's facts from `[CobolUnit]`, each method from the CLR method carrying its `[CobolMethod]` (a
  formal or description on a method without one is `Malformed`), each property from `[CobolProperty]`, the factory's from
  the type `FactoryType` names in the class's namespace (one such type, else `Malformed`; a class that names none and an interface that names one are `Malformed` too); the `Units` index lists every
  interface, then every class, then every host entry, in emission order. The skeleton record joins with slice 8.

### 7.5 The file protocol
Lands in slice 7, with the first compilation that reads a directory builds write into (the resolver and §9.2's read of
the previous output). Writing: emit to `{output}.{Guid:N}.tmp`, `File.Move(…, overwrite: true)` with a bounded retry (10 × 50 ms on
`IOException`/`UnauthorizedAccessException`), then loud failure naming the file; a failed emit deletes its temp;
`AssemblyPackager` likewise; an expansion assembly whose target already carries the same `ExpansionKey` is not
rewritten (§10.5).
Reading: never a lingering handle (prefetched metadata, stream closed; r6-meta). A loaded assembly cannot be replaced
from inside its process (circ5): the compiler never loads a repository entry, and the stale-caller tests run the
callee out of process.

### 7.6 Determinism
Identical sources, options and repository → identical answers, diagnostics and bytes (sorted listing, pure decode,
documented order).

---

## 8. Resolution

### 8.0 The resolver and its providers
```csharp
internal interface IRepositoryProvider
{
    // `position` is BoundUnit.SourcePosition, the character offset the group provider's private search (`GroupRepositoryProvider.Candidates` / `Find`) takes ("specified
    // previously"); the metadata provider ignores it — the repository has no source order.
    ProgramAnswer? Program(string externalizedName, int position);                 // GR10 a) / b) in the group; c) in metadata
    FunctionAnswer? Function(string externalizedName, int position);               // GR11 a) / b); c)
    IEnumerable<NamedUnit> Declaring(RepositoryFamily family, string word, int position);      // D-R3 steps 2 and 3: the WORD (§8.3)
}
internal sealed record ProgramAnswer(string ExternalizedName, CalleeSignature Signature, RepositoryOrigin Origin) : IRepositoryAnswer;
internal sealed record FunctionAnswer(UserFunctionSignature Signature, RepositoryOrigin Origin) : IRepositoryAnswer;
/// RepositoryOrigin: the group unit (BoundUnit), or a repository entry (path, MVID, kind:name), or a CLR type (§4.6).
internal readonly record struct NamedUnit(string ExternalizedName, string Description);          // a unit that declares a word
internal sealed record SpecifiedUnit(string? ExternalizedName, IReadOnlyList<NamedUnit> Others); // what a specifier names (§8.3)
internal sealed record RepositoryResolution<T>(SpecifiedUnit Unit, T? Answer) where T : class, IRepositoryAnswer;
internal sealed class RepositoryResolver(GroupRepositoryProvider group, RepositoryIndexCache external, ClrTypeProvider? clr, EditionContext edition)
{
    public RepositoryResolution<ProgramAnswer> ResolveProgram(string word, string externalizedName, bool byLiteral, int position);
    public RepositoryResolution<FunctionAnswer> ResolveFunction(string word, string externalizedName, bool byLiteral, int position);
    public GroupRepositoryProvider Group { get; }                                                     // FunctionsVisibleAt, below
    …
}
```
D-R3 is ONE rule across both providers and every kind of specifier, so it lives once, in `RepositoryNameRule`
(`Binding/RepositoryNameRule.cs`): `Select` turns a specifier into the externalized name of the unit it names (step 1 asks the
group then the metadata by externalized name, step 2 all the units of the group and the metadata that declare the word, step 3
which of them is another unit), and the reports of its outcomes are beside it, each with the rule number of the kind and the
edition: step 3's warning (COBOL2969, REPO-13), the refusal of a word several units declare (COBOL1508, REPO-15) and REPO-1's
sentence. The details are then taken by the selected externalized name, GR10's and GR11's a), b), c), so a unit reached by its
word is read as one reached by its name. `RepositoryResolver` supplies the searches of programs and functions, and
`ExpansionNames.Specified` those of classes and interfaces, the parameterized definitions with the others (§8.4); no provider
repeats the rule. `FunctionsVisibleAt(position)` — every function the element sees by
WORD without a specifier, in D-R3 step 2's order (the symbol table's `RepositoryPrototypeBinder.ResolveFunctions` keeps each word's first; listing
step 6b slice 7 made it a sequence the table keys, where it was a name-keyed table, `FunctionsAt`) — is the group's alone: a
later-compiled unit reaches a repository function only through a REPOSITORY specifier (§2023:8.4.6.7), so the metadata provider
has no counterpart, and the table reads it from `resolver.Group` (no resolver member re-states it).
`RepositoryIndexCache` opens nothing until the first specifier the group cannot answer; `ClrTypeProvider` is
§4.6's slot.
`GroupRepositoryProvider` (`Binding/GroupRepositoryProvider.cs`) answers `Program`, `Function` and `Declaring` — the word's candidates in the rule's own order
(every definition before the position, then every prototype: the one ordered `Candidates` enumeration `Find` takes the
first of). `RepositoryIndexCache.Declaring` reads the word and the externalized name of each unit in the entries' indexes, opens no
record and reports nothing: an entry that cannot be read declares its word all the same, and its fault is a finding only when the
specifier names it. `RepositoryResolver` (`Binding/RepositoryResolver.cs`) holds its providers in search order
(`IRepositoryProvider`: the group, then the metadata provider) and is `BindSession.Repository`;
`RepositoryOrigin` is a closed hierarchy: `GroupUnitOrigin(BoundUnit)`, with
`IsDefinitionCompiledHere` (§4.2) and `Describe` (the REPO-13 wording, COBOL2969), and `RepositoryEntryOrigin`. Classes,
interfaces, skeletons and expansions are the importer's (`IOoImporter`, §8.4), over the same `RepositoryIndexCache`: a class and a
parameterized class are one family of its searches, by name and by word. `RepositoryIndexCache`
is the resolver's second provider (`RepositoryResolver(group, external)`); `RepositoryEntryOrigin(Path, Mvid, Kind,
ExternalizedName)` is the hierarchy's second member (never `IsDefinitionCompiledHere`); the provider caches every answer per
name, reports each reader finding once at the specifier that first asked, and says when a miss was a refusal of its
own (`Refused`), so the resolver adds REPO-1 (`ReportUnanswered`) only for a true miss, naming what it searched (`Searched`).

### 8.1 D-R2 — when the AS phrase is required
Exactly when the externalized name differs from the declared word (spelling, or a non-COBOL name); without AS the word
IS the externalized name under `ExternalizedNames`' fold (DOC-A.1-68).

### 8.2 Program specifier (SR14, GR10)
The steps of determination D-R3 (§8.3), for a program:
1. GR10 a): an outermost program DEFINITION whose EXTERNALIZED name equals the specifier's and whose source element
   PRECEDES the specifier's → its `CalleeSignature`. (the group provider's `Candidates` / `Find` (the class was `GroupRepository`)
   replaced the order-blind `BuildProgramDetailsTable`. A later definition is neither a) nor c), because the output being produced is never in the search space
   (§9.3); a specifier naming only a later definition with no prototype is REPO-1 — SR14.) Derivation: SR14 admits
   "the name of a program definition specified previously in this compilation group" and a program "for which
   information exists in the external repository"; a definition that FOLLOWS the specifier is the first only if it
   precedes it, and the second only through a repository entry. The previous build of the output being produced is
   the information this compilation UPDATES (§2023:8.13 ¶3), not information it resolves against, so the legality of a
   source text never depends on whether an earlier build of it exists. The corpus programs that name a later
   definition with no prototype (named here by case id; they now live under `conformance-suite/cases/<clause>/`, the
   2002 and 2014 corpus directories having moved there, DESIGN-conformance-suite.md; 2002 `pb237_program_prototype`, `pb239_call_address_identifier`,
   `pb549_program_address_identifier`, `pb609_call_restricted_program_pointer`, `pb817_restricted_program_pointer`,
   `pb1063_restricted_pointer_by_content`, `l1c24_repository_self_program_specifier`,
   `w66g_pb1475_strong_type_locale_identification`; 2014 `pb848_pointer_usage_to_optional`; negatives `pb237-call-
   prototype-argument-count`, `pb609-call-restricted-program-pointer-signature`, `pb817-set-program-pointer-signature`,
   `pb970-pointer-by-content-prototype-alnum-formal`, `pb1063-program-pointer-by-content-sr22`,
   `w66g-pb1475-strong-type-dpc-differs`) were therefore non-conforming as written; slice 6 gave each a program
   prototype definition of its callee ahead of every other unit (§2023:10.6.2 SR1), which keeps each test's subject — a
   prototype-checked CALL, pointer or argument — under GR10 b) (the expectation files hold codes and output, not line
   positions, so none needed re-pinning; §21 slice 5 is not involved).
2. GR10 b): a program PROTOTYPE definition in the group (prototypes precede all other units, §2023:10.6.2 SR1).
3. GR10 c): `RepositoryIndexCache.Program(externalizedName)` → the first entry of `P:name` in the search order,
   its signature decoded from that entry's host-entry `Call` method (§5.3).
4. Without a literal, the program whose PROGRAM-ID declares the word (SR14: "the name of a program prototype specified in this
   compilation group", "the name of a program definition specified previously in this compilation group"): the group's definition
   that precedes the specifier, else its prototype, else the repository entry whose recorded word it is. `ProgramPrototype`'s
   externalized name is that program's, so CALL, CANCEL and ADDRESS OF PROGRAM reach it, and the run-time list of the programs that have a
   program-specifier (`ConfigurationFacts.ProgramSpecifierNames`, §2023:14.2.3 GR9) holds it. A program selected by its
   externalized name while another declares the word draws REPO-13.
5. None → REPO-1; the prototype is not registered (a CALL, CANCEL or CALL … AS through it is COBOL1760, whose sentence says the word is declared but unanswered — `CallTargetResolver.ResolvePrototype` — not that it is undeclared).
`ProgramPrototype.Signature` is non-nullable (every prototype is resolved with a signature, c) included). The CALL it
binds is the existing one (§4.2), describing its operands when the callee is compiled elsewhere.
A CALL or CANCEL through the prototype locates that ONE program, not its name in the scope of the calling program: it passes
`ProgramPrototype.ScopePath`, the path of the program that directly contains the named one, as the run-time table's `callerPath`. The path is
empty for an outermost program, so a contained or COMMON program of the same name is never reached (GR10 a), and it is the container's path for
a containing definition that is itself contained (§2023:8.4.6.8). `CALL literal-1 AS program-prototype-name-1` calls the program the LITERAL reaches
(§2023:14.9.4.4 GR3b); the call counts as one of the prototype's own definition only when `ProgramNameVisibility.ReachedFrom` reaches that definition.
ADDRESS OF PROGRAM takes the address of an outermost program only (§2023:8.4.3.13.4 GR2), so a prototype whose `ProgramPrototype.Container` is not null,
which is a containing definition that is itself contained, is refused there with COBOL2157.

### 8.3 Which unit a specifier names — determination D-R3 (function: SR10, GR11)
The rule is stated here for a function, the kind the owner decided it for, and holds with the same steps for a program
(SR14, GR10; §8.2), a class (SR6, GR6), an interface (SR9, GR9) and a parameterized definition (§8.4), because the rules of
the four specifiers have one shape: "Literal-n, if specified, or" the word "if literal-n is not specified". It is written
once, in `RepositoryNameRule` (§8.0).
GR11 reads literally, keyed by EXTERNALIZED NAME: a) "if the externalized name of the function prototype is the
externalized name of a function definition specified previously in the same compilation group" (NOTE 2 makes a no-AS
prototype's externalized name its word); b) a function prototype definition in the group with that externalized name;
c) "the details are taken from the external repository for the function with the same name as the externalized name
of the function prototype". SR10 states LEGALITY with three alternatives of "Literal-5, if specified, or
function-prototype-name-1, if literal-5 is not specified": with a literal the three ask the literal and the word names
nothing; without one the WORD may be "the name of a
function definition specified previously in this compilation group". The two can part: `FUNCTION F` with the group
definition `FUNCTION-ID. F AS "G"` is SR10-legal by its second alternative, yet GR11 a) fails ("F" ≠ "G"), b) has no
prototype, and c) has details only if some repository function is externalized "F".
Two ISO clauses then meet at one word. GR11 takes the details from the function EXTERNALIZED "F" — in the group by
a), in the repository by c). §2023:8.4.6.7 lets the user-function-name F be referenced "in the REPOSITORY paragraph of any
source element that follows that function definition" and "in any subsequently-compiled source unit that specifies
that user-function-name as a function-prototype-name in its REPOSITORY paragraph" — the WORD of `F AS "G"`. When both
a function externalized "F" and a different function whose word is F exist — in one compilation group, or one in the
group and one in the repository, or both in the repository — the two clauses name different functions and the
standard does not rank them; that is latitude, settled by the precedence ISO → GnuCOBOL (CLAUDE.md rule 1).
**GnuCOBOL 3.2.0 was probed (cobc, WSL):** with `FUNCTION-ID. FX AS "F"` and `FUNCTION-ID. F AS "G"` both
present — in one compilation group, or as separately compiled units linked together — `FUNCTION F` calls the function
externalized "F" (prints 1); with only `F AS "G"` present, in either arrangement, it fails at run time ("user-defined
FUNCTION 'F' not found"): GnuCOBOL resolves by externalized name only and has no repository or word lookup, so on the
conflict it answers, and on the word-only case it has nothing to follow and ISO governs.
**Determination D-R3 (owner decision):**
1. GR11 a)–c) are applied exactly as written, keyed by externalized name. Whichever of them hits names the function
   (GnuCOBOL's answer and the standard's text).
2. When all three miss, the specifier writes no `AS` literal, and it is legal by SR10's word alternative or by §2023:8.4.6.7, the details are taken
   from the function the WORD names: the group definition (specified previously) whose user-function-name is F, the group
   prototype of that name (SR10's first alternative — the same word's other legal reading), or the repository entry whose
   recorded word is F (every entry carries the word beside the externalized name, §5.3) — so `FUNCTION F` in a later-compiled
   unit never draws REPO-1 on legal source. Its externalized name "G" is what is activated, and GR11 a)–c) are applied to it.
   Units of one externalized name are one unit (§2023:8.3.2.2). When units of DIFFERENT externalized names declare F, in the group,
   in the repository or one in each, no clause says which is meant, and the specifier is refused (**REPO-15**, COBOL1508) naming
   each and the literal that selects it; two such functions or programs are themselves legal in a group. A
   specifier with a literal that names nothing is REPO-1 whatever carries its word (the same in every edition:
   §2002:12.2.7.2 SR10 and §2014:12.3.7.2 SR10 call the literal literal-3). The class, interface, program and property
   specifiers state the same split (SR6, SR9, SR14, SR16), a parameterized definition included: `CLASS P AS "X"` names the
   parameterized class externalized "X", never the one whose word is P (`ExpansionNames.Specified`).
3. **Whenever step 1 selects a function and a DIFFERENT function whose user-function-name is F exists** — in the
   compilation group (preceding the specifier) or in the repository — the compile warns **REPO-13** naming both
   functions and both clauses ("`FUNCTION F` activates the function externalized "F" (§2023:12.3.8.4 GR11); the function
   `F AS "G"` of … is reachable only through a prototype `F AS "G"` (§2023:8.4.6.7)"). The rule is one rule wherever the
   two functions live; `--repository-check` is not involved (two different functions, not one signature in two
   states). A literal that selects one of the units the word names draws no warning: it says which.
The word alone is legal (SR10) when one unit has it, and it is tested as this determination in
`conformance-suite/wiseowl/cases/12.3.8-REPOSITORY/`: `dr3_function_named_by_its_word` (a prototype and a definition of the
group), `dr3_program_named_by_its_word` (its program twin), `pb2103_function_word_in_repository` and
`dr3_program_word_in_repository` (a function and programs of the repository), `doc163_class_and_interface_named_by_word` and
`dr3_class_word_in_repository` (the class, interface and parameterized forms, §2023:12.3.8.4 GR6 and GR9). A portable test writes the AS phrase (`FUNCTION PB303FN AS
"PB303FNX"`), because GR11 gives no details for the word and another compiler may determine otherwise. Goldens
check REPO-13 in one group (`FX AS "F"` and `F AS "G"` both preceding `FUNCTION F`), REPO-13 across the repository (a
repository "F" beside `F AS "G"`), the word reaching a later-compiled unit (`F AS "G"` in a library, `FUNCTION F` in a
program compiled against it), and the group-only word case. REPO-1 for a function specifier cites SR10 only when NONE
of its alternatives and not §2023:8.4.6.7 holds. The refusal of a word several units have is
`dr3-program-word-of-two-programs` and `RepositoryWordOfSeveralUnitsTests`, and `dr3_units_of_one_word_by_literal` runs both
units of one word by their literals. `docs/CONFORMANCE.md` §3 carries this determination as **D-R3**, covering
every kind of specifier, in the group and in the repository (§9.4); GR-12.3.8.4-11 is an inventory rule id, not a CONFORMANCE.md row.

### 8.4 Class and interface specifiers (SR6/SR9, GR6/GR9)
1. EXPANDS → §10.5. 2. By identity (`lit ?? word`, GR2): the group (`FindByExternalizedName`), then
the repository, first match in the documented order (§8.6); a hit imports the symbol (§10.1) under the importer's word
(§8.7). The group wins a tie. 3. Without a literal, by the word (D-R3 step 2, §8.3): the one definition of the group or entry of
the repository that declares it, under its own identity (`IOoImporter.Declaring`); several identities are COBOL1508.
4. The standard class BASE, or one of its two interfaces, when the name stated is the one §2023:16.1 or §2023:16.2 gives it
(`ExpansionNames.Specified`, `OoStandardClasses.IdentityOf`). 5. `ClrTypeProvider` (§4.6). 6. None → REPO-1. A class selected by identity while another declares the word draws REPO-13.
The specifier of the containing definition's own name is ignored (SR5, SR8) and names that definition.
Step 4 follows steps 2 and 3, so a program that defines a class BASE, by its word or by its literal, means it whether its units are compiled together or apart. The standard class's IDENTITY,
which records and run-time descriptions name it by, is `WiseOwl.Cobol.Runtime.BASE` (`OoStandardClasses.BaseIdentity`) and never the word: no program's class can have
it, because a CLASS-ID or INTERFACE-ID whose AS literal begins with `WiseOwl.Cobol.Runtime.` is refused (COBOL1794, DOC-A.1-68).
**One answer for every asker.** `ExpansionNames.Specified` answers a specifier once, over the plain and the parameterized
definitions together, for the EXPANDS phrases (`OoExpansion`, before the class table is built) and for every reference
(`ObjectClassNames`): with a class externalized `T` and another whose word is T, one of them parameterized, `CLASS T` is the
first in an EXPANDS phrase and in an INVOKE alike. An EXPANDS phrase whose target names a plain definition is COBOL2240 (GR5, GR8);
a reference outside the REPOSITORY paragraph to a word that names a parameterized one is refused under GR1 and GR7
(`ObjectClassNames.ParameterizedGround`). The identity of an actual parameter, which is part of the expansion's own (§10.5), is
the same answer. A parameterized definition of the repository answers a specifier that no EXPANDS phrase
uses (§2023:12.3.8.3 SR6: "there shall be information in the external repository for the class").

### 8.5 Property specifier (SR16, GR2 ¶2, GR15) — determination D-R5
An accessor method's externalized name is its property's externalized name (`__GET_<P>`/`__SET_<P>` are CLR member
names, not externalized names). `PROPERTY p [AS lit]` is satisfied when a declared class or interface (group or
imported; base chains and implemented interfaces included) has an accessor pair whose property externalized name is
`lit ?? p`. None → REPO-1.

### 8.6 Search order, shadowing, duplicates, case
Order: `--repository` directories in the order given (within one, §7.4), then `--reference` assemblies in order. **The
first entry of `kind:name` wins.** A later DIFFERENT entry (another MVID) of the same `kind:name` is REPO-2, a warning,
when its record differs (the §9.2 compare), and so is a different assembly of the SAME directory that carries the program or
function when neither file is named after it (§7.4), whatever its record: the run time finds both there and takes neither (§11.3). Identical copies (one MVID in two places) are one entry. §2023:8.3.2.2's "same
instance" sentence is run-unit scoped and licenses no compile-time error. Within the group: unchanged. Cross-kind: a
specifier finds only its kinds. Two NEEDED class/interface/expansion assemblies sharing one assembly simple name →
REPO-6 (one assembly per simple name per load context). Comparisons: `ExternalizedNames.Same`; file-system case is
irrelevant (the locator compares folded names over the listing).

### 8.7 Decoding into the importer's name space — the `RepositoryScope`
Words are per source element (§2023:8.4.6.4): P1 `CLASS ACCT AS "BankAccount"` and P2 `CLASS ACCT AS "Ledger"` are two
words for two identities. `OoClassTable` therefore stores IMPORTED symbols by IDENTITY only (group-wide, one symbol per
identity: `ImportClass`, `ImportedClasses`), and each source element's `RepositoryScope` (the renamed `OoRepositoryScope`,
built by the ancestor walk of its REPOSITORY paragraphs) maps a written word to the identity its specifier states
(`literal ?? word`, §2023:12.3.8.4 GR2). The names a description carries are the class
table's keys, not per-element words (a description names the RESOLVED definition, `OoDataBinder.DescribeNamedReference`), so
an imported symbol's `Name` is the key `class "<identity>"` (`OoClassSymbol.ImportedKey`) and decoding a record for any
element needs no per-element word: `RepositoryCodec.Names` maps every identity a record names to the table's name for it
(importing the class on the way). The reverse map this section first gave the scope, and the program-prototype and
structure rows, have no reader (a restricted pointer's prototype is identified by its signature's identity, a structure by its
definition, §6.4) and are not built.

### 8.8 Nesting, COMMON and §2023:8.4.6
Unchanged: a REPOSITORY paragraph lives only in an outermost program, a function, a class or an interface
(§2023:12.3.3), and §2023:12.3.4 GR1 makes its entries "apply to each directly or indirectly contained source unit". Resolution
runs once per paragraph in the outermost element's bind; contained units inherit the RESOLVED prototypes. `AS NESTED`
never consults the repository (§2023:14.9.4.3 SR15); the run-time scope rules 1–3 answer a name the statement writes, and a prototype states its own
scope (§8.2). Contained programs are not
externalized (§2023:8.3.2.2) and have no host entry.

---

## 9. The two mechanisms and the documented determinations

### 9.1 Update — `--repository-update on|off` (default `on`)
ON emits the description and OO records; OFF emits only the index, the `[CobolUnit]`s, the registrar and the host
entries (`HasSignatures = false`). Why ON: §2023:8.4.6.7's "if the external repository is updated" is the state in which
separately compiled units reference each other. `CompilerDriver.Options.RepositoryUpdate`.

### 9.2 Check — `--repository-check on|off` (default `on`)
Compares every outermost program/function definition and prototype, class and interface of the group
(`Binding/RepositoryCheck.cs`) by the ONE signature compare (`PrototypeSignatures.FirstDifference` over the decoded record —
descriptions, modes, OPTIONAL, RETURNING; never names or intermediate grouping) and the unit's other signature facts (`UnitSignatureFacts`, §2023:8.13: the
entry convention, DECIMAL-POINT IS COMMA, the currency symbols and their strings, and the RAISING phrase), for a class or an interface over each method of its roster beside its
FINAL phrase, superclasses and interfaces (its record against the record the group would publish, decoded alike; the CLR names
are not compared), against (a) the
PREVIOUS BUILD OF THIS OUTPUT (the file callers were compiled against; one prefetched read before the rename) and (b)
every entry in the search space that publishes the name of a prototype or a definition (a definition that
differs from a published prototype, a prototype that differs from a published definition), whether or not a specifier of the
group names it. "The type of the source unit - program, function, class, or interface" is information of §2023:8.13 too, so an
entry of the same externalized name and another kind is a difference by itself, whatever else it records. A group whose own prototype answers its specifiers asks the resolver nothing (`RepositoryIndexCache.Publishing`).
The same two comparisons hold a prototype and its definition in one group to §2023:10.6.2 SR2 / SR3 (COBOL1513). A parameterized definition is compared through its expansions' keys (§10.5). The check runs over the finished bind; a
group with an error compares the signatures of its programs and functions only, because no record is encoded over a tree the
binder refused. It runs at every edition: 1985 has no repository, and a program compiled there is a legal callee of a later
edition's prototype (§13), so its entry goes stale alike. A difference is **REPO-9,
a warning** naming the entry and the first differing position ("callers compiled against that entry are checked at
run time by §2023:14.9.4.4 GR3d when checking is enabled in both, and adopt the arguments positionally otherwise;
recompile them"). An old-schema previous build is REPO-12 (informational) and skipped. Why a warning: a signature
change is a normal event, this compile is the update, and §2023:10.6.2 SR2/SR3's "shall" is scoped to one compilation
group. Cost: one listing of the search space with one header read per assembly in it (§7.4's index; measured at 0.1 s for a
directory of 1,000 assemblies), the records of the entries that publish a compared name, and the previous output when it exists.
`CompilerDriver.Options.RepositoryCheck`. **Recorded inputs.** The previous build is the
compilation's own output path, which the compilation then replaces, so its existence is no recorded probe; a finding
against it (REPO-9 or REPO-12) marks `CompilationInputs.ReadsRepository`, and the compiled-program cache replays a
stored result over an existing output only when that output is the stored one byte for byte, where a cold compile
finds nothing to report. The default directory of §9.3 (the output directory) is not probed either: a missing one is
an empty repository. A specifier's question of it marks the record; the check's listing marks it only when an entry there
publishes a compared name, so the cache replays a stored result only into a directory that holds no other repository entry. A named `--repository`
directory and a `--reference` file are probed through the record (`IRepositoryInputs`, the binder's view of it).

### 9.3 Naming the repository
The output's own earlier build is excluded from both options (`RepositoryLocator.SameFile`), so `--reference` may name it and the compilation replaces it.
`--repository DIR` (repeatable, in order; default: the output directory); `--reference FILE.dll` (repeatable, after the
directories). The output being produced is never consulted for RESOLUTION (its previous build only by §9.2). Spelling
precedent: A.1 item 66's own words; Micro Focus `REPOSITORY` directive family (spelling only).

### 9.4 The user documentation and the `docs/CONFORMANCE.md` rows (verbatim)
**Where the manual text goes (determination).** The user manual
is `docs/manual/` (DESIGN-USER-DOCUMENTATION.md section 3 and 4). The chapter "Calling a Wise Owl COBOL program from .NET",
with the trimmed/AOT paragraph, is `docs/manual/dotnet-interop.md`, and this document does not carry it. The chapter
"Separately compiled units and the repository" is `docs/manual/separately-compiled-units.md` (`--repository`,
`--reference` and `--repository-check`); the draft below is its origin and the page is the text in force.
The `docs/CONFORMANCE.md` rows below are written by the pieces named in
section 21.
**Manual, "Separately compiled units and the repository":**
> A Wise Owl COBOL assembly is the external repository entry for every program, function, class, interface, program
> prototype, function prototype, parameterized class or interface and expansion it compiled (ISO §2023:8.13). When your
> REPOSITORY paragraph names a program, function, class, interface or property this compilation group does not
> define, the compiler looks in the repository: first the `--repository DIR` directories, in order (by default the
> output directory), then the `--reference FILE.dll` assemblies, in order. The first entry found is used; a later
> differing entry is a warning (REPO-2); none is an error (REPO-1). A program or function found there is checked at
> compile time exactly as one defined in your compilation group, and is activated at run time by name from the
> assembly in the run unit's application directory that carries it. A class or interface found there is referenced
> directly, and its assembly must be deployed beside the run unit. **Updating:** `--repository-update on` (default)
> records this compilation's signatures in the assembly it produces; `off` produces an assembly other units cannot
> be compiled against (it can still be called by name at run time). **Checking:** `--repository-check on` (default)
> warns (REPO-9) when a unit compiled here differs in signature from the previous build of the same output or from
> a prototype or definition of the same name in the repository; `off` suppresses it. A caller compiled against an
> earlier signature is checked at run time when EC-PROGRAM-ARG-MISMATCH checking is enabled in both programs.

**Manual, "Calling a Wise Owl COBOL program from .NET":** `docs/manual/dotnet-interop.md`.
A change to the host entry's surface, its marshaling, its exceptions or the trimmed/AOT switch updates that page in the
same change set.

**`docs/CONFORMANCE.md`, DOC-A.1-141 (the §2023:14.2.3 GR13 determination, verbatim):** "**Supported non-COBOL language
products: any .NET language, and only as the ACTIVATING element.** No non-COBOL element can be activated: a CALL, a
program-pointer or `ADDRESS OF PROGRAM` resolves only Wise Owl COBOL programs. **Mechanism:** every outermost program
and every user-defined function — definition or prototype — has a generated public class `Cobol.<assembly>.<name>`
in the assembly that compiled it, whose static `Call` method activates
it through the same boundary a COBOL CALL crosses (§2023:14.9.4.4 GR3), and, for a program, a static `Cancel` method
(§2023:14.9.5). This is the only host interface.
**Parameter matching:** positional (§2023:14.2.3 GR2), one `Call` parameter per USING formal in order; the C# compiler
checks the count and the types; a prototype library's `Call` against a changed definition is EC-PROGRAM-ARG-MISMATCH
when the definition enables that checking. **Data type representation:** a numeric item without decimal places is
`long`, or `Int128` (`UInt128` for an unsigned 16-byte binary item) when its storage can hold more than `long` can; one with decimal places is `decimal` (the
runtime's `CobolDec` beyond 28 digits or 28 places); a floating-point item is its own CLR type; an alphanumeric,
national, boolean or edited item is `string`; an index is `long`; pointers are `ManagedPointer`, `ProgramPointer`,
`FunctionPointer`; an object reference is its class's CLR type; a group is a generated record struct with
`AsImage`/`FromImage`; in a group that holds a dynamic-length item or a dynamic-capacity table (a variable-length
group, §2023:8.5.1.12) a dynamic-length item is `string` and a dynamic-capacity table an array of its current capacity, and
the record has no image methods, its storage having no single image (§2023:8.5.1.9.1, §2023:8.5.1.10.3). Values are landed by
§2023:14.2.3 GR9/GR10's COMPUTE, SET or MOVE, and a value that the landing would change in any way — a digit lost at either
end, a sign dropped, a character beyond the item's length or a dynamic-length item's LIMIT, a dynamic-capacity table's
array below its minimum capacity — is refused with `ArgumentOutOfRangeException` (`ArgumentException` for the array)
before the program is activated. BY REFERENCE is a C# `ref` parameter:
the program operates on a storage of the formal's description, and the variable receives its content when the call
ends; two `ref` parameters given one variable share one storage when their formals have one description and are
refused with `ArgumentException` otherwise. **Return of a value:** the RETURNING item is the return value; numeric
content that is not a valid representation of its description (the NUMERIC class test, §2023:8.8.4.4.4) — in the
RETURNING item or in a BY REFERENCE formal — is never converted: that variable keeps its value and `FormatException`
is thrown after the other write-backs. GOBACK and EXIT PROGRAM return normally (item 65); STOP RUN and a fatal
condition that terminates the run unit end the run unit as item 167 states. **Omission of parameters:** an OPTIONAL
formal is a nullable `ref` parameter, and `null` passes OMITTED (§2023:14.9.4.4 GR11). Same in every edition."

**`docs/CONFORMANCE.md` §3, D-R3.** Its text follows §8.3's statement, for every kind of specifier, over the group and the
repository.

**DOC-A.1-66:** the determination above with the four options and defaults; the repository is the compiled assembly's
metadata; witnesses: §17.1. **DOC-A.1-67:** §5.4; schema version and runtime version and call ABI compared (REPO-7); nothing else.
**DOC-A.1-138** gains: "An expansion is published with its (definition, actuals) identity and a key that hashes what
it means — the skeleton's post-text-manipulation source, its compile state and specifier resolutions, and the published
form of every class it names — and a skeleton with its source and specifier resolutions. A compilation group that
expands a parameterized class first looks for an expansion of the same name and key and, finding one, uses it (one
class instance per run unit, §2023:9.3.12), even when that expansion's assembly references the group's own earlier build.
Otherwise the expansion is compiled into its own deterministic assembly named by its externalized name when its code
names no class of the expanding group, and into the group's assembly when it does. An expansion of the same name and
actual parameters with a different key is out of date: the compiler warns, naming it and every assembly built against
it, which are recompiled as any out-of-date caller is." **DOC-A.1-161:**
"Within the compilation group the specifier names the definition by its declared word, or by its externalized name
when `AS literal-1` is written; a group definition takes precedence. Outside it,
the class is the first entry in the documented search order whose externalized name equals the specifier's (the
Annex C fold, DOC-A.1-68), imported under the specifier's word with its assembly referenced; a later differing entry
warns (REPO-2); none is the standard class BASE for that name and otherwise an error (REPO-1); an EXPANDS specifier first imports an existing expansion of the same name
and identity and otherwise creates the class." **DOC-A.1-162:** the same for interfaces, the standard's two
(§2023:16.2) in the place of BASE.

---

## 10. Classes and interfaces across assemblies

### 10.1 Importing a class
`ImportedOoSymbols.Class(identity)` decodes the TypeDef's attributes into a `ClassRecord` and builds an
`OoClassSymbol { Origin = Imported(path, simpleName, fullName) }` (`OoSymbolOrigin { Source, Standard, Imported, Generated, Clr }`
replaces `OoClassSymbol.IsStandard`, today `ctx is null`, and every reader of it; `Ctx` already throws on the standard
class and throws on an imported one too; `Generated` is the origin of a PROPERTY clause's accessor, a method symbol's only —
`OoMethodSymbol.Origin` pairs the class symbol's and its `Ctx` throws on every origin but `Source`): `ClrName` = the TypeDef's full name (namespace included); `FactoryClrName`; `IsFinal`;
`Base`/`Implements` resolved by identity through the same provider (transitively; the standard class → `StandardBase`;
unreachable → REPO-11); one `OoMethodSymbol` per `[CobolMethod]` over decoded `DataItem`s; `OverrideOf` re-linked;
accessors; `Raising`. `OoClassTable.Import(symbol)` registers by IDENTITY (§8.7). Downstream — INVOKE binding,
`ActivationDescriptions.Of`, `__CobolInvoke` (virtual on `CobolObject`), typed `OBJECT REFERENCE`, IMPLEMENTS and override
checks — reads the symbol as a source one.
`OoSymbolOrigin` is the class symbol's origin
(`OoClassSymbol.Origin`; `Imported` carries `ImportedFrom(path, mvid, module namespace)`). The class table asks an
`IOoImporter` (implemented by `ImportedOoSymbols` over `RepositoryIndexCache`, built by `CompilationGroupBinder.Bind` BEFORE the table and handed to
`OoClassTableBuilder.Build`) for an identity no group definition and no earlier import claims: `ImportClass` registers the
symbol before `Complete` decodes it (a method that takes its own class names the identity being imported), so the import
is transitive and recursive-safe. The module namespace is the registrar type's (`Cobol.<S>.__CobolModule`, §4.5), the class's
type name `ClassRecord.ClrName` (the TypeDef's metadata name, like `MethodRecord.ClrName`), so the symbol's `ClrName` is a
`ClrTypeName` of the two, whose full name is `Cobol.<S>.<TYPE>`; the C# printer writes it `global::Cobol.<S>.<TYPE>`, a keyword segment
escaped (`CSharpTypeText`). The CLR signature of an imported method is computed from the decoded descriptions by the rule its
publisher used (`ActivationCrossing.MethodCrossesAsCharacters`, OO_DESIGN D6 item 4), which reads the description alone: the record
holds no storage form, and none is needed. A class or interface a RAISING phrase of a record names is its symbol
(`RaisingTarget.Class`/`Interface`), resolved by the recorded identity, so a rule never looks up the word another source element
wrote. Every superclass and inherited interface of the record is linked in its order, and what the binder derives from a source class's records it derives
from an imported one's (`OoClassTable.DescribeImports`): the resolution signature of each method, without which a method of the second superclass is not told from one of the first, and
the prototype an interface presents of several it inherits (§2023:11.6.3 SR5). A class specifier no entry answers is REPO-1 at the specifier (§2023:12.3.8.3 SR6, `RepositorySpecifierAnswers.UnansweredClassSpecifier`;
an interface specifier's twin is step 2's, with the interface import); REPO-6 is COBOL5976, two imports whose module
namespaces coincide or one equal to the compilation's own output's. Interfaces an imported class implements are REPO-11
until step 2 imports them.

### 10.2 References and Roslyn diagnostics
`BackendOptions` gains `RepositoryReferences` (every assembly a class, interface, skeleton or expansion was taken from;
not `ReferenceAssemblies`, which is `RoslynBackend`'s private framework-reference set) and `RoslynBackend.Compile` appends
their `MetadataReference`s to that set. `OutputKind` is a parameter of `RoslynBackend.Compile(…, OutputKind)` chosen from `ModuleRegistrarEmitter.MainUnit`
(a group with no main unit is a library), reported back as `BackendArtifact.Library`, so `BackendOptions` carries no
`OutputKind`. Imported types are named by full name
under `global::`, so a source `ACCOUNT` and an imported `ACCOUNT` never meet and two imports of one ClrName are
distinct. **Warnings.** The driver surfaces only `Error` diagnostics from the backend, because generated C# for legal
COBOL draws warnings no emitter change can remove (CS1718 for `IF B = B`, r6-warn), so a warning-free corpus is not a
property a test can assert. Three warnings are escalated to errors on generated code (`SpecificDiagnosticOptions`):
**CS0435, CS0436, CS0437** — a source namespace or type meeting an imported type or namespace of the same full name
(r6-warn), each meaning the compile silently chose one of two declarations, which in this design is a repository
defect that must stop the compile. Collisions the C# compiler already reports as errors (an ambiguous imported type,
CS0433) stay errors. No `.diag.txt` changes. `BackendOptions.RepositoryReferences` is
`ImportedTypes.Assemblies` (`BoundCompilation.Imported`, the classes and interfaces the bind imported), which `CompilerDriver` passes and `RoslynBackend.Emit` hands to `Compile`; the three
escalations are `RoslynBackend`'s `SpecificDiagnosticOptions` (`ImportedTypeCollisionTests`). A run needs the imported
assembly beside the application (§11.4: the CLR loads it by simple name).

### 10.3 What crosses
An inter-assembly INVOKE emits what an in-group one emits (the method convention of `OO_DESIGN.md`); strong
groups cross as leaf vectors.

### 10.4 Bootstrap order for classes
Mutually referencing groups compile two-pass (circ4) — A without the classes that need B, then B, then A — or merge
into one group, or break the cycle through an interface in a third group. The first compile with a specifier the
search space cannot answer is REPO-1 naming the identity; no other diagnostic is involved.

### 10.5 Parameterized classes and interfaces across assemblies — D3
In-group, `OoExpansion.Expand` re-parses a skeleton's token run with each formal replaced by its actual ("An
expansion of a parameterized class is treated in all respects the same as if it were a class that is not a
parameterized class", §2023:9.3.12; DOC-A.1-138/-201). §2023:9.3.12 then fixes identity: "Within a run unit, two classes with
the same externalized object-class-name that are created by expanding the same parameterized class with the same
actual parameters are the same class instance" — ONE CLR type per (externalized name, definition identity, actual
identities) among the groups compiled against one meaning of that triple, by reuse of an existing expansion keyed by
that meaning; a group compiled against a superseded meaning is a stale caller that REPO-9 names (below).
- **A skeleton publishes itself** (§7.2): formals with kinds; the SOURCE (the on-channel token text after text
  manipulation, from `CLASS-ID`/`INTERFACE-ID` to the end marker); its specifier RESOLUTIONS — every class/interface
  word its own REPOSITORY declares, resolved in the DEFINING group to an identity (so `CLASS NODE` inside the skeleton
  means the defining group's NODE wherever it is expanded); its `CompileState` (§6.1): edition, `--permissive`,
  `--sign-encoding`, `--flag-extensions`, the `CobolWordsMap`, the TURN/PROPAGATE/REF-MOD-ZERO-LENGTH folds at the
  definition and its compilation variables — every compile-time input that changes what the source means, kept exhaustive (§6.1). A compilation variable is POSITIONAL (§2023:7.3.11.4 GR1: a definition governs the "text that follows" it; GR2's OFF, GR3's
  OVERRIDE and a POP change it), and the recorded source holds no directive line, so the record (`RecordedVariables`, written by
  `CompileInputs.AtDefinition`) states the table at the first token and then every change inside the definition at the ordinal of the
  token it precedes (`SkeletonText.Tokens`). Each line states its name's VALUE as a literal, never the operand as written: a name
  defined AS an arithmetic expression "references the resultant value" (§2023:7.3.11.4 GR6) of an expression whose operands may name
  variables the record states at other values, so every line stands alone. An expansion's tokens carry that ordinal (`ExpansionToken.Ordinal`): a group that binds an
  expansion of a skeleton read from the repository reads a constant entry's FROM at its entry's ordinal (`CompilationVariableScope`), and
  the expansion's own compilation is given the changes back as directive lines at their places in its text.
  The importer re-parses the recorded source UNDER the recorded state (`FragmentParse.ParseTokens` takes it as an
  argument and the binder's option-dependent arms read it, not the importer's options), substitutes the ACTUALS'
  identities (not the importer's words) and binds the skeleton's own words to the recorded identities through a scope
  seeded from `Resolutions` — so an expansion means the same thing in every group, and the `ExpansionKey` (below) is
  a complete statement of that meaning.
- **An expansion publishes its identity and its key** `[CobolUnit(ExpandsDefinition, ExpandsActuals, ExpansionKey,
  ExpansionOwnAssembly)]` — identities, not words. The `ExpansionKey` is a SHA-256 over the canonical record encoding
  (§6.5) of everything that decides what the expansion MEANS: the definition's identity, the skeleton's recorded
  source, its formals with their kinds, its `CompileState`, its resolutions each with the resolved class's or
  interface's recorded record, and the actuals' identities each with its recorded record. Bytes, MVIDs, file names and
  the compiler version are not in it: two expansions with one key are the same class text over the same published
  surfaces of everything it names. Where those surfaces live is not in it either, so `ExpansionHomes` records, beside the key, the
  assembly each class it names lived in when it was made (each resolution, then each actual), and either expansion serves a
  compilation whose classes live in those same assemblies.
- **`CLASS N [AS lit] EXPANDS P USING A1…An`** — one sequence in every group: (1) P is the group's skeleton, else the
  repository's (REPO-1 if neither); A1…An are in-scope classes/interfaces (group or imported); arity/kind checks as
  in-group (COBOL2240). (2) The key K is computed. (3) **Import before expand:** an expansion in the search space
  with externalized name `lit ?? N` and key K is imported (§10.1) and its assembly referenced — also when that assembly
  references this group's own previous build. That is an assembly reference cycle, which the CLR and Roslyn accept
  (circ: circular assembly references compile and run); the existing expansion was compiled against the members this
  group published, and any change to them that matters to it changes K. **Only an expansion compiled against the classes this
  compilation names is imported:** K hashes a class's record, not where the class lives, so an expansion with the key may have been
  compiled against another assembly's `BOX` than the one this compilation holds (another library's identical copy, or a `BOX` this
  group writes itself); its recorded `ExpansionHomes` must equal this compilation's, position by position — this group's output
  name for a class written here (the cycle above), the assembly an imported class came from, the file that holds a named expansion,
  empty for a class the standard supplies. (The `AssemblyRef` table cannot say it: an actual or a resolution the expansion's code does not
  use leaves no reference.) Otherwise it is neither stale nor another class and nothing is reported. (4) Otherwise the expansion is made here:
  (a) when its code references no class or interface of THIS group (every actual and every resolution lies outside
  it), as its OWN compilation — the skeleton's recorded source under its recorded state, the referenced assemblies as
  references — into `<externalized name>.dll` beside the group's output, deterministically (§6.5, §7.6); an existing
  file of that name and key is left as it is, whatever its bytes, so two groups that expand one key write one file and
  the CLR loads one assembly of that simple name — one class instance, as §2023:9.3.12 says; (b) when its code references a
  class or interface of this group, in the group's assembly: a separate assembly would need this group's NEW assembly,
  which does not exist while the group compiles. `ExpansionOwnAssembly` records which.
- **Stale expansions.** An entry with name `lit ?? N` and the same (definition, actuals) identities but another key
  was built from a skeleton source, a compile state or a dependency's record that has since changed. It is never
  imported; the expander proceeds to (4) and warns **REPO-9** naming the stale entry, the first differing key
  component (skeleton source, compile state, a resolution's record, an actual's record) and every assembly in the
  search space that references the stale entry (read from each `AssemblyRef` table, nothing loaded). Those groups were
  compiled against the earlier class and are its stale callers, recompiled as any stale caller is (§15.4). A
  placement-(a) target file of the same name with another key is overwritten (this compilation is the update) under
  the same REPO-9; one whose schema, runtime version (another major, or a newer minor) or call ABI does not fit is overwritten under REPO-12. Nothing compares
  MVIDs, so a legitimate rebuild — a later compiler, an unchanged key — reuses the file, and REPO-4 has no role here.
- **The sequence that crosses groups.** G1 publishes the skeleton P, whose source names G1's class NODE. G2 writes
  `CLASS PA EXPANDS P USING A3` (A3 in G3): PA's code references NODE and A3, no class of G2, so (4a) writes `PA.dll`
  referencing G1 and G3, key K. G1 later writes the same expansion: (3) computes K from G1's current P and NODE; if
  neither changed it equals `PA.dll`'s and G1 imports it (the G1 ↔ `PA.dll` cycle above) — one CLR type. If G1 changed
  P's source or NODE's published surface, the key is K′: (4b) expands PA in G1 (its code references NODE, a G1 class)
  and REPO-9 names `PA.dll` and G2; G2, recompiled, imports PA from G1's assembly (key K′). Until it is, the run unit
  carries G2 bound to the earlier PA — the stale-caller case the warning names, since §2023:9.3.12's one class instance
  cannot hold between a class and a superseded edition of it.
- **The "shall not" of §2023:9.3.12** ("If two classes expand a parameterized class with different actual parameters, they
  are not the same class instance and shall not have the same externalized object-class-name") is a run-unit rule. It
  is reported as an ERROR (COBOL2240) only where the two classes will NECESSARILY share a run unit: the same-name,
  different-triple expansion is in an assembly THIS GROUP REFERENCES (an actual's or the definition's), or it is the
  existing `<name>.dll` that placement (a) would overwrite with a different class. A same-name, different-triple
  expansion that is merely elsewhere in the search space is REPO-2 (a warning), as every other same-name difference
  is (§8.6).
- An imported skeleton is `IsParameterized` in the importer's table (GR1's message applies to a misuse).

**As built.**
- *The skeleton* is `SkeletonSource` (`Oo/ExpansionOrigin.cs`): the definition's context, its identity (the AS literal, else the name),
  its text (`SkeletonText.Of`: the on-channel token text with touching tokens touching and every other pair one space apart, because a
  picture string and a subscript are lexed by adjacency), its `CompileState` (`CompileInputs.At(ctx.Start.Line)`, the one producer) and the
  specifiers of its own REPOSITORY paragraph that are not formals. `OoExpansion` collects one for each parameterized definition of the
  group; `ExpansionPlacementPass` states it (`RepositoryCodec.Of(name, identity, isInterface, skeleton)`: kind `ParameterizedClass` /
  `ParameterizedInterface`, the identity every specifier resolves to) and `ClassUnitEmitter.EmitSkeletonUnit` emits its `public static class`.
  The importer re-lexes the recorded text through `FragmentParse.ParseUnit` (a miniature of the frontend's whole-group parse: the lexer
  primed with the recorded words map, the reservation-gate and ZERO-sign fixpoint, the re-lex when a declaration changes a subscript
  trigger), NOT through `ParseTokens` — token types are not recorded, since the same lexer and the same decisions produce them again.
  Every token of the expansion carries the line of the EXPANDS entry, so a directive fold reads the place the expansion was asked for;
  its column stays the token's own in the recorded text (one line), and a diagnostic about it is printed at the entry (below).
- *The actual's identity rides into the expansion's text.* The formal's own specifier in the definition's REPOSITORY paragraph
  becomes the actual's (`CLASS ELEM` → `CLASS BOX AS "lit"` when the actual's specifier states `AS "lit"`), so the expansion names the
  class the actual names wherever it is made, and the specifier's own `AS literal-1` externalizes the EXPANSION (§2023:12.3.8.4 GR2: a
  `CLASS N AS "lit" EXPANDS …` entry keeps its literal).
- *The key is computed after the group is bound, not before it is expanded.* A class's record is its surface, which exists only once its
  data and method headers are bound, and an actual may be a class of this group. So the group expands and binds every expansion as before,
  and `ExpansionPlacementPass` then computes `ExpansionKey.Of(definition, skeleton, resolutions, actuals)` — a SHA-256 over the canonical
  text of the records (`ExpansionKey`: positional records in member order, no member named `Name` or `ObjectRefName`, a named class's
  record in its surface form: `Expansion` removed, an expansion's kind read as a class's, so the record a group computes for its own class
  equals the one read back from the assembly that published it). The labeled digest of each component (`definition`, `skeleton source`,
  `compile state`, `resolution <word>`, `actual <identity>`) is published beside the key as `ExpansionParts`, which is how a later
  compilation names the first component that changed (REPO-9).
- *Import before expand is import before EMIT.* An entry of the search space with the expansion's name, the same definition and actuals,
  the same key and the same surface (`ExpansionFileInspector.ExpansionsNamed`, every entry, not the first) is the class: the group's
  module emits nothing for its own bound copy and names the existing types by a `using` alias of the symbol's simple names
  (`using HOLD_BOX = global::Cobol.<S>.<TYPE>;` and the factory's), so everything already bound against the symbol needs no second
  spelling, and the existing assembly is a `RepositoryReferences` entry. That includes an assembly that references this group's own
  previous build (the reference cycle), and only an expansion made over the assemblies this compilation's classes live in
  (`ExpansionPlacementPass.Place`: `HomeOf` per named class, equal to the recorded `ExpansionIdentity.Homes`): the same key over a
  `BOX` of another assembly is the same class by ISO §2023:9.3.12 but another CLR type, so it is not imported, and where it holds the file
  placement (a) would write (`targetHeldElsewhere`) the expansion is made in the group's assembly instead of over that file. A copy whose surface differs under one key (a later compiler naming members differently) is stale
  by "members".
- *Placement (a) is a compilation of its own* (`ExpansionAssemblies`): the expansion's text (`ExpansionOrigin.Text`), preceded by the
  directive lines of its `CompileState`, goes through `CompilerDriver.Compile` as a source of its own, in free form, against the group's
  search space plus each expansion written before it; `CompilerDriver.Options.PublishAs` (internal; the one member that changes no
  meaning) tells that compilation the identity and key its one class or interface publishes under, since the text cannot
  state the specifier that asked for it. The file is `<externalized name>.dll` beside the output and is written BEFORE the group's module,
  which references it. A file of that name that is an expansion (stale: REPO-9) or of another schema, an incompatible runtime version or another call ABI (REPO-12)
  is replaced; anything else is COBOL2240, never overwritten. Placement (b) is the group's module, with the identity and key published
  on the class (`[CobolUnit(Kind = Expansion, …)]`).
- *Stale expansions* (`ExpansionPlacementPass.ReportStale`): REPO-9 names the stale entry, the first component of its key that changed and
  every assembly of the search space whose `AssemblyRef` table names it (`RepositoryLocator.ReferencersOf`, nothing loaded). A same-name
  expansion of another definition or other actuals (`ReportSameName`) is COBOL2240 where it is an assembly this group references (the
  definition's, an actual's or a resolution's) or the `<name>.dll` placement (a) would overwrite with a different class, and REPO-2
  anywhere else in the search space (the expansion is then made as usual). The COBOL2240 refusal stops the compilation before any
  file is written, so the existing `<name>.dll` stays as it was.
- *Placement (a)'s text is written as free-form lines* (`ExpansionAssemblies.FreeForm`): a line breaks at a space BETWEEN words, never at
  one inside a literal, and a literal too long for the rest of a line is continued with the floating literal continuation indicator
  (§2023:6.2.3.1, §6.5 8)). §2023:6.4.2 requires "at least one alphanumeric character, national character, or hexadecimal digit of the literal
  content ... on the continued line and on each continuation line" and a doubled quotation symbol "on the same line", so the indicator
  never follows the opening delimiter: a continuation line opens with the quotation symbol and a whole content unit, and a literal
  whose FIRST unit does not fit the line it opens on (delimiter at position 197 and a doubled symbol, at 198 and any unit) moves, prefix
  letters included, to a line of its own (`ExpansionFreeFormTests` sweeps every kind at every column).
- *Placement (a) reports where the expansion was asked for*: every diagnostic of the sub-compilation, error and warning
  alike, is returned by `ExpansionAssemblies.Write` relabelled by `AtTheEntry` to the EXPANDS entry (`ExpansionToWrite.RequestedAt`, the
  file, line and column the user's source names) with `[in the expansion 'NAME']` after the message, never to the throw-away file the
  text was compiled from. The warnings ride `CompilerDriver.Result.Diagnostics` on every outcome, and the CLI names the generated source of a
  backend failure only when that file exists.
- *Who answers for the text of an expansion*. The group binds the text of every expansion it makes, to type
  its callers, wherever the expansion is placed; so a text that another compilation also compiles, or already compiled, is bound twice.
  The rule is ONE, and it is a property of the TEXT, carried by the `DiagnosticRegion` every token of the expansion's text names
  (`ExpansionToken`; the diagnostic cursor carries it, `DiagnosticCursor.Region`, set by `DiagnosticCursorAt.At` and kept by every pass
  that replays a captured cursor):
  - *A skeleton written in this group* is the user's own text. The expansion's tokens keep the skeleton's positions, the group reports a
    diagnostic of it where the user wrote it, once for all its expansions (`EditionContext.AddOnce`, one fact per position), and the parse-
    tree screens of the written tree have already asked it. That holds wherever the expansion lives: an own-assembly expansion's
    compilation reports the same facts under the same state, so `ExpansionAssemblies.Write` keeps its errors and drops its warnings, and an
    imported expansion of it leaves the group's report standing.
  - *A skeleton read from the repository* (`SkeletonSource.From`) is a text this compilation never read as a file. Its region carries the
    EXPANDS entry (`DiagnosticRegion.ReportedAt`), and `EditionContext.Render` prints every diagnostic of it there, with
    `[in the expansion 'NAME']` after the message (`DiagnosticRegion.InTheExpansion`, the one spelling, which `ExpansionAssemblies.AtTheEntry`
    uses for the sub-compilation's report too). The once-key is the place in the text (`EditionContext.KeyOf`: the token's own column in the
    recorded line), so two places that raise the same words are two reports in every placement, as the expansion's own compilation, which
    reads the text at its own positions, reports them. Only the compilation that COMPILES the text answers for its warnings: the group for
    placement (b); the sub-compilation for placement (a), after which `ExpansionAssemblies.Write` calls `EditionContext.WithdrawWarningsOf`
    (a `CheckOnly` compilation runs none and keeps the group's report); and, for an expansion imported from the repository, the
    compilation that made it, so `ExpansionPlacementPass` withdraws the group's report as it places the import (§2023:9.3.12: an expansion "is
    treated in all respects the same as if it were a class that is not a parameterized class", and a compilation reports nothing of a class
    it imports). Errors are never withdrawn (an error of the group's bind stops the compilation before any sub-compilation runs).
  - *The text of a repository skeleton is screened as the written tree is* (`GroupBindContext.Texts`, built by `SourceUnitForest.Collect`:
    the written tree, then each such expansion whose recorded state binds as the group's at the entry, `CompileState.BindsAs`). The
    edition pass's parse-tree arm (COBOL0903 for NEXT SENTENCE), the expression-formation, declined-facility and closed-format screens walk
    every member, so placement (b) reports what placement (a)'s own compilation reports; under another state the group's screens would not
    say what the skeleton's own compilation said, and such an expansion is never compiled here (its own assembly, an import, or COBOL2240).
    A screen's state belongs to ONE text: the parse-tree arm walks each member with a walker of its own, so its once-per-word reports
    (COBOL0901, COBOL1567) are once per text, as each text's own compilation makes them; a set shared across `Texts` let a report the group
    later withdraws (an expansion compiled apart or imported) hide the same word in the written tree or in a placement-(b) text.
    The `>>FLAG` walk stays on the written tree (the directives bracket lines the user wrote, and `CompileState` does not carry them), and
    the pre-bind screens (level numbers, integer operands, procedure formats, end markers, areas, directive placement) run before any
    expansion exists; they are error-only, and the published skeleton passed them under the same state. Every other walk
    is on `Texts`. The frontend's two token screens (`LiteralScreen`, `WordCharacterScreen`) are screens of the text too:
   `ValidationSchedule` runs each over every member of `Texts`, and they position a report by
    `ExpansionToken.CursorOf(token)`, the one token-to-cursor rule (in the frontend, beside the screens; `DiagnosticCursorAt.At` asks it
    too), so a repository text's report is printed at its entry naming the expansion and the group can withdraw it. The COBOL-2023
    removal of a word character, a warning under `--permissive`, is the report of this kind that exists: both placements print it, placement (a) from the
    expansion's own compilation and placement (b) because the screen walks every member of `Texts`. The word screen's
    once-per-word rule is per text, each member a walk of its own (`WordCharacterScreen.RunOnTree` builds its set per call). The literal
    screen's gates are introductions and its rules errors, which the published skeleton passed under the same state, so it reports nothing of
    such a text today and asks it so that the next warning-severity gate needs no site. Every screen of the text skips the tokens the client wrote into it, asked
    of ONE type, `ClientWrittenTokens.Contains` (the two frontend screens, and the word-length and reserved-word funnel of
    `CobolWordGate.CheckCobolWord`). A token of a text the group parsed carries the answer
    (`ExpansionToken.ClientWritten`, set by `OoExpansion.SubstitutedTokens` on each actual, the renamed header and END header, and the
    externalized-name phrases of the entry and of an actual). The text of an expansion compiled in an assembly of its own is lexed again from a
    file, so its tokens carry none: `ExpansionOrigin.ClientWritten` records the texts of the client's tokens, `ExpansionToWrite` carries them,
    and the compilation is handed them (`Options.ClientWritten`, read through `EditionContext.ClientWritten`). Those are the written tree's own
    words, which the walk of the written tree screens at the place the client wrote them, so a fault of the client's is one report in every
    placement and the EXPANDS entry carries only the skeleton's own words.
  *Ownership:* the duplicate was two owners of one text, so ownership is decided where the diagnostic is raised, and the driver's one
  list (`CompilerDriver.Result.Diagnostics`) needs no de-duplication.
- *Residual, stated:* an expansion of a skeleton published under another `CompileState` than this group's whose code also names a class of
  this group can live neither in an assembly of its own nor, bound under this group's state, in the group's module: it is COBOL2240. So is
  an expansion of such a skeleton whose own assembly's file (`<externalized name>.dll`) already holds the same expansion made over other
  assemblies' classes (`targetHeldElsewhere`; the refusal says so). And
  an expansion of such a skeleton is BOUND in the group under the group's state (its surface — method names and descriptions — is a
  function of the text) while its code is compiled under the recorded state in its own assembly.

### 10.6 Interfaces
`[CobolUnit(Kind = Interface)]` on the public CLR interface; `Prototypes` from `[CobolMethod]`s; `Inherits` from
`Implements`. An interface's literal-1 is externalized for real.

---

## 11. Interaction with the run-time registry

### 11.1 What stays as it is
The whole activation boundary (§4.1): CALL by prototype, literal or data-name, program and function pointers, CANCEL,
the instance model, the §2023:8.4.6.3 scope, EC-PROGRAM-NOT-FOUND, GR3 d)'s run-time check.

### 11.2 The locate step, module registration and the lookup
Outermost nodes live in a per-kind dictionary keyed by `CallName` (`ExternalizedNames.Comparer`) beside `_order`: rule
4, `EntryOf` and `FunctionAddressOf` are O(1). **One module-registration set per run unit, one registration member
per module:** every assembly's `__CobolModule` has exactly one public registration member, `EnsureRegistered()`, whose
body is `ProgramTable.RegisterModule(registrar, runtimeVersion, callAbi, Register, references, signEncoding)` with this module's compiled-against
versions emitted as constants and its private `Register` as the action, and, when its code names a type of another module, the
registration members of those modules (§15.4). The emitted `Main`, a host entry, a host
composing a run unit (§11.4) and the probe all reach a module through that member, so there is one way in.
`RegisterModule`:
1. returns at once when the registrar's full name is already in the run unit's set (a module a host registered is
   never registered again by a probe, and vice versa — a second `Register` would duplicate every node);
2. refuses a module whose runtime major differs from the running runtime's, whose runtime minor is newer, or whose call ABI differs from the
   runtime's, or whose code names a type of such a module (§11.3, §15.4);
3. runs `Register` into a STAGING list and commits it only when none of the module's outermost names is already
   registered by another module, as a program or as a function: "Within a run unit, all instances of a given name that
   is externalized to the operating environment shall identify the same kind of entity or item", and two source
   elements naming one externalized name "refer to the same instance" (§2023:8.3.2.2 2), so a second module carrying it is
   refused whole, naming both modules, and nothing of it is registered. `ProgramTable.Register` writes only into the
   staging list of the `RegisterModule` call that is running, and throws outside one, so `RegisterModule` is the only
   writer of the registration set.
   Every unit's run-unit key, its PATH, is formed by `ProgramTable.OutermostPath` (an outermost unit: its EXTERNALIZED
   name, escaped so an AS literal holding `/` never meets a containee's path) and `ProgramTable.ContainedPath` (a
   containee: its outermost program's path and its program-name, which is unique within that outermost program,
   §2023:8.4.6.3), so once no outermost name repeats no path does: two modules
   that each DECLARE `PROGRAM-ID. WORKER`, one `AS "X"`, keep two nodes. A repeated path, in the
   module or across modules, is a registrar defect and is refused loudly (`InvalidOperationException`), never a
   replaced node. A CLASS's run-unit keys have the same root: `ProgramTable.ClassPath` (its EXTERNALIZED name, escaped
   the same way, behind a leading `/` that no program path can begin with) roots its factory and object file connectors
   and SORT stores, and `ProgramTable.ClassHalfPath` (`.../OBJECT`, `.../FACTORY`) is each half's EXTERNAL describer
   identity, so two modules that each DECLARE `CLASS-ID. ACCT` (one `AS "LEDGER-ACCT"`) share no connector and no
   describer. A CALL or CANCEL written in a METHOD names no program as its calling path
   (`ElementEmissionScope.NoProgramPath`), never its class's name.
A refusal is a `CobolCallException` with EC-PROGRAM-NOT-FOUND and the reason, the condition the activation that
needed the module raises anyway, so `CarriedNames` is unchanged; reached from the probe it is the probe's failure
reason (below). The probe is its own type, `SiblingModuleProbe`, the run unit's one reader of the feature
switch for the locate step; `ProgramTable.ProbeSiblingModule` asks it and looks the unit up again among the outermost ones.
```csharp
public bool TryRegister(string name, bool wantFunction)                         // SiblingModuleProbe
{
    if (!_probedNames.Add(ProbeKey(name, wantFunction))) return false;         // one probe per name and kind per run unit
    if (RuntimeFeatures.DynamicProbe) return LocateSiblingModule(name, wantFunction);   // the feature switch (§15.5)
    return ProbeFailed(name, wantFunction, "the dynamic probe is disabled (trimmed or ahead-of-time application): the host registers every module it composes");
}

private bool LocateSiblingModule(string name, bool wantFunction)               // behind the feature switch (§15.5)
{
    var found = RepositoryLocator.Find(AppContext.BaseDirectory,                // the named file first; the directory index only on a miss
        wantFunction ? RepositoryUnitKind.Function : RepositoryUnitKind.Program, name);
    if (found.Entry is not { } hit) return found.Reason is { } why && ProbeFailed(name, wantFunction, why);   // a plain miss has no reason
    if (found.Collision is { } other) return ProbeFailed(name, wantFunction, $"'{hit.Path}' and '{other}' are different assemblies that both carry the {kind} {name}");
    // an entry is of the runtime's own schema (§6.6: the locator answers no other); the record is read before anything loads:
    if (RuntimeAbi.Skew(hit.RuntimeVersion, hit.CallAbi) is { } skew) return ProbeFailed(name, wantFunction, $"'{hit.Path}': {skew}");
    try
    {
        var asm = AssemblyLoadContext.Default.LoadFromAssemblyPath(hit.Path);
        var ensure = asm.GetType(hit.Registrar)?.GetMethod("EnsureRegistered", Public | Static, Type.EmptyTypes);
        if (ensure is null) return ProbeFailed(name, wantFunction, $"'{hit.Path}' has no registrar … with an EnsureRegistered() member");
        ensure.Invoke(null, null);                                              // → RegisterModule, the one way in
        return Outermost(name, wantFunction) is not null || ProbeFailed(name, wantFunction, $"'{hit.Path}' did not register the {kind} {name}");
    }
    catch (Exception e) when (IsCodeLoadFailure(e) || e is IOException or UnauthorizedAccessException or TargetInvocationException or ArgumentException)
    { return ProbeFailed(name, wantFunction, $"'{hit.Path}': {e.GetBaseException().Message}"); }   // never escapes the CALL (§2023:14.9.4.4 GR3b)
}
```
The named file is loaded without a directory scan (`PAY.dll` beside `PAY - Copy.dll` keeps working); the index is read
only on a miss, so a program whose assembly is not named after it is found too. the catch list
is the probe's plus the CLR's code-load failures (`IsCodeLoadFailure`: `TypeLoadException`,
`TypeInitializationException`, `FileNotFoundException`, `FileLoadException`, `BadImageFormatException`,
`MissingMemberException`): `IOException` covers `FileNotFoundException` (a file removed between the listing and the load)
and `FileLoadException`; `UnauthorizedAccessException` a file the process may not read; `ArgumentException` a registrar
name `Assembly.GetType` cannot parse (a hand-made or damaged record); a registrar fault arrives wrapped in
`TargetInvocationException` around the `CobolCallException` `RegisterModule` made of it. The locator's header read throws
nothing: `RepositoryIndex.Open` returns an unreadable or malformed file as a failure outcome (the outcomes the
compile-time reader turns into REPO-3 / REPO-4), and a named file that fails so is the probe's recorded reason, a scanned
one is skipped as "not an entry" (§7.4). The probe's case-insensitive file scan and its reflection read of the
record (`GetCustomAttributesData` after the load) are gone: `RepositoryLocator` and `RepositoryIndex` read the record
before anything is loaded. A module a hand-made fixture (or another compiler) builds is located by its `Units` index like
any other: a record with no row for the name is a module that does not carry it.
`_probeFailure[key]` is appended to the not-found message every locating path raises (`NotLocatedReason(name,
wantFunction)`): CALL and a function reference, and the address-identifiers `ADDRESS OF PROGRAM`, `SET … TO ENTRY` and
`ADDRESS OF FUNCTION` through `AddressNotLocated`, so a disabled probe, a collision, a version skew, a load failure, a
duplicate name or a missing registrar is diagnosable instead of silent. The key is the externalized name AND the kind
of unit asked for (the same key as `_probedNames`): a program lookup and a function lookup of one name are two probes
with two reasons, and the second must not overwrite the first's.
`--repository-update off` assemblies are reached (the index is unconditional).
**Every fault on the way to an activation is one of the CALL's own conditions (determination).** §2023:14.9.4.4 GR3b: "If the program cannot
be located or identifier-1 references a zero-length item, the EC-PROGRAM-NOT-FOUND exception condition is set to exist"
(`cite.py --check` OK, located under 3)); GR3 c): "If the program is located but the resources necessary to execute the
program are not available, the EC-PROGRAM-RESOURCES exception condition is set to exist … The runtime resources that are
checked in order to determine the availability of the called program for execution are defined by the implementor"
(OK, 3) c)); Table 13 makes both fatal ("Called program not found", "Resources not available for called program",
§2023:14.6.13.1.6, OK); §2023:8.4.3.2.4 GR6 b) / c) are the function twins. The boundary between the two is where
`docs/CONFORMANCE.md` DOC-A.1-14 / DOC-A.1-89 already put it: **a program is LOCATED when it is registered in the run
unit** — its name matches a node a module's committed registration created. So:
- *Not located → EC-PROGRAM-NOT-FOUND (EC-FUNCTION-NOT-FOUND for a function) with the reason.* No file; a file that does
  not load; no record, another schema, a runtime-major or call-ABI skew; a collision; a disabled probe; no registrar;
  and EVERY registrar fault — a `RegisterModule` refusal (a duplicate outermost name), and equally a registrar that
  throws for any other reason (a static storage object whose creation throws, the containee-before-container guard, any exception out of
  `Register`): `RegisterModule` commits the staged nodes only after `Register` returns, so a module whose registrar
  faults registered nothing, and nothing of it is located. This is what the probe does (its
  `TargetInvocationException` arm) and what `FunctionLocateResourceWitnessTests.ThrowingRegistrarSiblingModule_…` checks;
  `RegisterModule` itself makes the classification (`ProgramCatalog.Stage` / `Commit`: any
  exception out of the registrar body, the containee-before-container and namespace guards, a name twice in one module, or a static storage object
  whose creation throws, all before any node is committed so the module registers nothing, is a `CobolCallException`
  EC-PROGRAM-NOT-FOUND naming the module and the fault), so every route to a module sees it: the probe, the emitted
  `Main` (the abnormal termination of §2023:14.6.12) and a host's `EnsureRegistered()`, whose generated entry has no catch of
  its own (it is a `CobolCallException` the host handles, R48's contract at the host door, §4.3). A repeated path stays
  loud: it ends the run unit with its reason, and is never a replaced node.
- *A registered program whose CODE cannot be loaded is not located either → EC-PROGRAM-NOT-FOUND.* The approved text of
  this subsection said a program class that fails to load inside the instance creation is EC-PROGRAM-NOT-FOUND and
  that `FunctionLocateResourceWitnessTests` witnesses it. The classification was right and the witness claim was not: the
  witness loads a MODULE that does not load, and `ProgramTable.CallProgram` lets a failure of `n.Factory(…)`
  escape as the CLR's own exception, an escaping fatal of a kind the standard does not name. The answer is already
  recorded: GR3 c)'s checked resources are the implementor's, so CLAUDE.md rule 1 sends the question to GnuCOBOL, and
  DOC-A.1-14 (CALL) and DOC-A.1-89 (a function; item 102, a method) take GnuCOBOL's answer — "A module file that
  exists but cannot be loaded (a truncated or foreign image, or a dependency the registrar itself needs) or whose
  registrar throws … has therefore NOT been located", EC-PROGRAM-NOT-FOUND, as libcob's resolver sets it for a module
  found but not loadable. The CLR loads a program's class and its dependencies lazily, so the SAME missing or broken
  assembly can fail inside the registrar or later inside `n.Factory(…)`; the condition must not depend on when the CLR
  happens to load it. Slice 5 therefore catches the CLR's load and initialization failures at the instance creation —
  `TypeLoadException`, `TypeInitializationException`, `FileNotFoundException` / `FileLoadException` /
  `BadImageFormatException` for a dependency, `MissingMemberException` — and raises EC-PROGRAM-NOT-FOUND
  (EC-FUNCTION-NOT-FOUND for a function) with the loader's message as the reason, the activation not successful,
  execution continuing per GR3 h): the program's code is not available, so it is treated as not located, exactly as a
  module the probe cannot load is. An exception the program's own code throws while it executes is not a load failure
  and keeps its own meaning. DOC-A.1-14 / -89 need no new determination; slice 5 adds this case to their text and a
  witness for it (a registered program whose dependency assembly is missing; one whose class's static initializer
  throws). `ProgramTable.Create` is the one instance creation of an activation (`Activate`,
  `ActivateMain`) and makes the classification; the entry's own `EnsureRegistered` delegate, a member the CLR compiles on its
  first call, is classified the same way in `RunOnThisThread` (a module whose code or dependency cannot be loaded). A
  host's own call to a generated entry is compiled in the host's process, where the CLR's failure to load a COBOL assembly
  the host references is the host's own (§11.4: a host references what it composes). Witnesses:
  `RunTimeLocateFaultTests` (a throwing registrar through the probe and through a host's `EnsureRegistered()`, a missing
  dependency, a throwing static initializer, a module of schema v1, a file that is no assembly, the switch off) and
  `ModuleRegistrationTests.ARegistrarFault_IsEcProgramNotFound_AndRegistersNothing`.
- *Located, and the activation's resources are not available → EC-PROGRAM-RESOURCES* — only where DOC-A.1-14 / -89 and
  the standard put it: the ONE checked resource is the stack an activation needs (`ActivationStack.IsAvailable`). This design adds no other.
- *Never an escaping fatal of another kind.* No fault between the CALL and the first statement of the activated program
  leaves the boundary as anything but these conditions.

### 11.3 Collision and version skew at run time
Step 2 finding two different assemblies carrying one `kind:name` → EC-PROGRAM-NOT-FOUND naming both; an assembly whose
`RuntimeVersion` has another major than the running runtime's or a newer minor, or whose `CallAbi` differs from the runtime's
`RuntimeAbi.CallAbi`, → EC-PROGRAM-NOT-FOUND naming both versions (loading it would fail later, inside the callee, as
a `MissingMethodException`, or read argument images the two sides lay out differently, §15.4). `RegisterModule`
applies the same refusal to every module however it is reached — the emitted `Main`, a host entry, a composing host —
because the versions are its own parameters. The schema version is the locator's check only (§6.6): a module of
another schema is no answer to the probe, while one a host registers needs no record.

### 11.4 The three resolutions and the deployment contract
(1) Compile time: the locator over the `--repository`/`--reference` space. (2) Run time, programs/functions: the
locator over `AppContext.BaseDirectory` while the probe is on, and in every case the modules already registered — by
the emitted `Main`, by a host entry's own `EnsureRegistered`, or by a host that composes the run unit. (3) Run time,
assemblies referenced statically (classes, interfaces, expansions; a host's COBOL assemblies): the CLR loader by
assembly simple name, and for what it does not find the locator over the same directory (`SiblingAssemblies`, §15.4). (2) and (3) agree by
construction: a module in the directory has its programs and its classes, whatever the form of the application. (1) agrees with them by the
deployment contract the manual states: a build's output deploys in the run unit's directory. A missing program is EC-PROGRAM-NOT-FOUND with the
probe's reason, and a missing class assembly is EC-OO-METHOD at the statement that needs a method of the class (§15.4).
**A composed run unit (trimmed or AOT; owner decision).** With the probe switched off nothing loads an
assembly by path, and a COBOL main's assembly does not reference its callees' (§7.3), so a COBOL main alone cannot
reach another assembly's program: its CALL is EC-PROGRAM-NOT-FOUND with the reason "the dynamic probe is disabled". The
application is then a .NET host that references every COBOL assembly of the run unit, calls each one's
`__CobolModule.EnsureRegistered()` inside `RunUnit.Run`, and activates the main program through its host entry
(`Cobol.APP.MAINP.Call()`); every COBOL CALL inside then finds its callee registered (r7-compose: the CALL fails with
only the main's module registered and succeeds with both). The static references root every program class for the
trimmer, and no reflection is involved.

### 11.5 `argMismatchChecking`
Unchanged in meaning (the activated unit's EC-PROGRAM-ARG-MISMATCH enablement at its PD header). The manual adds: a
callee recompiled with a different signature after its callers is met at run time by EC-PROGRAM-ARG-MISMATCH when
checking is enabled in both, and otherwise — the default, since a unit registers its formals' descriptions only when its
own source enables the checking (§4.2) — by the lenient positional adoption; `--repository-check` warned at its
compile. A host entry always enables the check on its side (§4.3).

---

## 12. The code that carries this design

Each row names a piece of code, what it is, and its callers. The tree has no wrapper, shim or forwarder for any of it, and no
second mechanism for a job a row names (CLAUDE.md rule 4): there is no group-local repository class beside
`GroupRepositoryProvider`, no null-signature state, no order-blind or word-keyed table, no per-scope unseeded name allocator,
no public global-namespace `Register()` and no documented untyped host route. The planner holds a group only where running
work edits the same member.

| Code | What it is | Callers |
|---|---|---|
| `ModuleRegistrarEmitter.EmitEntryWrapper` | The one-segment `namespace Cobol.<S>` (§4.5); `[assembly: CobolRepository(schema, runtimeVersion, callAbi, Registrar)]` (`RepositoryAttributes.ModuleAttribute`, a node by `RepositoryAttributeNodes`); `Register` private, `EnsureRegistered()` the one public member (through `RegisterModule`; the emitted `Main` calls it, so no path registers a module twice); `Main` only with a main unit (`ModuleRegistrarEmitter.MainUnit`), a library otherwise; `global::` on every foreign name | `ProgramTable.ProbeSiblingModule`, `RoslynBackend.Compile`, `AssemblyPackager.Package` |
| `RepositoryAttributes.ModuleAttribute` | The one place the module record is decided (§3.9). The assembly record carries `Units` (`HostEntryEmitter.EntryUnits`), `CompilerVersion` and `Edition` (`BoundCompilation.Edition`), and every host entry its `[CobolUnit]` (`RepositoryAttributes.UnitAttribute`); with `--repository-update on` it carries `HasSignatures` and the signature attributes of every host entry: `UnitRecord` with the unit facts, `TableRecords` (type declarations, structures, referenced prototypes) on the class, `FormalRecord` on each `Call` parameter and `ReturningRecord` on its return value, each a transcription of `RepositoryCodec.Of`. For the OO arm, `[CobolUnit]` sits on every class and interface (and their rows in `Units`, `IndexOf`), and with signatures `UnitRecord`'s class facts, `MethodRecord` on each method, accessor and interface prototype (`OoSignatureNodes.WithRecord`; the formals on the carriers through `OoSignatureNodes`) and `PropertyRecords` on the type of the accessors | `ProgramEmitter` (its one caller), `HostEntryEmitter`, `ClassUnitEmitter` |
| `CobolRepositoryAttribute` and the schema attributes | The schema version (§6.6) and the named properties `Units`, `HasSignatures`, `CompilerVersion`, `Edition` (§6.6); the schema enums of §6.2 rule 1 (`RepositoryEnums.cs`); `CobolUnitAttribute`; `RepositoryIndex` (§7.4: the header, the `Units` rows and the `AssemblyRef` names read without loading the assembly, the 65,536-unit cap as a typed `RepositoryReadFailure`). The signature attributes of programs, functions and prototypes (`CobolSignatureAttributes.cs`: `CobolFormalAttribute`, `CobolReturningAttribute`, `CobolDescriptionAttribute`, `CobolTypeDeclarationAttribute`, `CobolStructureAttribute`, `CobolPrototypeAttribute`, `CobolPrototypeFormalAttribute`, `CobolPrototypeDescriptionAttribute`, over the two never-applied field bases `CobolDescriptionFieldsAttribute` and `CobolFormalFieldsAttribute`), `CobolUnitAttribute`'s signature properties, `RepositoryReadFailure.NoSignatures` / `OtherSchemaVersion`, and `RepositoryIndex.SchemaAttributeName` / `DecodeSchemaAttribute` (the one decoding provider the compiler's `RepositoryReader` shares). The OO arm: `CobolMethodAttribute`, `CobolPropertyAttribute`, `CobolUnitAttribute`'s `Final`, `Superclasses`, `Carried`, `Implements`, `FactoryImplements` and `FactoryType`, and `RepositoryAccessor` | `PublicAPI.Unshipped.txt` |
| `ProgramTable` | `ProbeSiblingModule` over `RepositoryLocator` / `RepositoryIndex` (§11.2: no case-insensitive scan, no reflection read of the record); the per-kind `CallName` dictionaries (`_programs`, `_functions`, filled where `RegisterModule` commits); `RuntimeFeatures.DynamicProbe`; the §11.2 classification (`RegisterModule` makes every registrar fault EC-PROGRAM-NOT-FOUND; `Create` classifies a registered program whose class or a dependency cannot be loaded or initialized as EC-PROGRAM-NOT-FOUND with the loader's message, as DOC-A.1-14 / -89 classify a module that cannot be loaded). `RegisterModule(registrar, runtimeVersion, callAbi, register)` is one registration set per run unit, with the version refusal and the staged commit refusing a duplicate outermost name (§11.2); `_probedNames` / `_probeFailure` are keyed by `ProbeKey` (the kind letter and the name); the probe reads `Registrar` from the record. `callerPath` is `string?` in `CallProgram` and `Cancel`, and the null arm (`CallFromHost`) is the outermost boundary that turns a STOP RUN or a run-unit-terminating fatal condition into the run-unit-ended result `RunUnitEndedException(ExitStatus, Abnormal)` after the §2023:14.6.11 actions | `ProgramTable`, `RuntimeFeatures`, `RunUnit` |
| `ProgramTable`, as an ABI | `[EditorBrowsable(Never)]` on the type; its remarks state that it is the generated code's ABI, callable from generated code in other assemblies, with no contract for a hand-written caller (§4.4) | — |
| `ProgramEmitter.Emit` | Every outermost program, function and prototype yields its host-entry class (§4.3) through `HostEntryEmitter` and `PublishedRecordEmitter`; the OO arm's records (classes, factory types, methods, accessors, interfaces; `ClassUnitEmitter` transcribes `OoClassUnit.Record` and `BoundCompilation.InterfaceRecords`); each host entry's record attributes when the unit carries its record (`BoundUnit.Record`, written at bind time under `--repository-update on`); the assembly attribute's index and the `[CobolUnit]`s always; `HostEntryEmitter.EntryUnits` pairs a prototype with its definition by DOC-A.1-68's one mapping rule, the Annex C fold (§7.2). A skeleton is a `[CobolSkeleton]` class and an expansion follows §10.5's steps | `HostEntryEmitter`, `RepositoryAttributeRenderer`, `CompilerDriver` (an expansion assembly is a second emission) |
| `CsNames.Allocate(baseName, scope)` | The ONE allocator for internal and published names: the Sanitized base, then the smallest free `_n`, over a scope seeded with the emitter's own members in that scope and the imported type names (§4.5). `NameAllocator` (the `__`-prefixed temporaries, which no COBOL word can spell) is a separate mechanism | `DataBinder` (every caller), `RecordStructEmitter`, `HostEntryEmitter`, `PublishedRecordEmitter`, `ClassUnitEmitter` |
| `CallArgumentRenderer.Arg` | The one argument renderer is callable for "an argument of description D passed by CONTENT over a detached value" (`CallArgumentRenderer.Described`, `ArgumentLength`), so the host entry renders through it | `HostEntryEmitter` |
| `PublishedRecordEmitter` | A group FORMAL has no internal record struct (the program reads it through windows over its area), so there is no member walk to share with `RecordStructEmitter`; the emitter renders the published record from the DESCRIPTION over the shared geometry (`BitLayout`) and the door rules (§4.3) | `HostEntryEmitter` |
| `HostLanding` (runtime, `[EditorBrowsable(Never)]`) | The exact landing that refuses every loss (`ArgumentOutOfRangeException`), the alias grouping (`ArgumentException`), the validity decode (`NumericImage.IsNumericImage`; `FormatException`): one implementation of §4.3's door rules | `HostEntryEmitter`, `PublishedRecordEmitter` |
| `BindSession.Repository : RepositoryResolver` | The resolver over `GroupRepositoryProvider` (its `Find` answers the provider interface; `ResolveProgram` / `ResolveFunction` apply `RepositoryNameRule`'s D-R3) and the metadata provider (§8.0) | `CompilationGroupBinder.Bind`, `BuildGroupRepository`, `UserFunctionsOf`, `ProgramPrototypesOf`, `BindUnitProcedure`, `OoDriver` |
| `ProgramPrototypesOf(…, repository, position)`; `ProgramPrototype(…, CalleeSignature Signature)` | Resolver-driven: a specifier no provider answers is REPO-1 and registers no prototype; `ProgramPrototype.Details` and `Signature` are non-nullable; `PrototypeSignatures.Same` is `FirstDifference is null`, the one comparison; a name a binder's table does not hold raises no second fault (`PrototypeSignatures.Differ`). There is no `HasSignature` flag on `PrototypeRecord` or `CobolPrototypeAttribute`; an old module's "EXTERNAL TO" description text is refused by its runtime major first (§6.4) | `CallBinder`, `SetBinder`, `PtrBinder`, CANCEL arm, `CheckPrototypeSignaturePairs`, `ActivationClauses.MaySet` |
| `BoundCallProgram.CalleeSignatureKnown`, `CalleeCompiledHere` | `CalleeSignatureKnown` says "checked at bind time"; `CalleeCompiledHere` says "cannot differ at run time"; a site whose callee is compiled elsewhere describes its operands for GR3 d) (§4.2) | `CallBinder`, `UdfBinder`, `CallSiteEmitter` (`DescribesOperands` / `LandsAtRunTime`) |
| `ObjectRefDescriptor`; `ActivationDescriptions.Of`'s `ObjectName` / `ObjectClasses` / `ObjectInterfaces` | `Target` on the descriptor; `ClrTypeName` over `Target`; the description's class facts are folded EXTERNALIZED names (§6.4) | `PictureAnalyzer`/`DataBinder` (sets `Target`), `ObjectReferenceFacts.SetOperand`, `OoSignatureNodes.ReturnProjection`, `OoConformance`, `SetBinder` Format 5 |
| `DescriptionClauses`, `ActivationDescriptions`, `RaisingTarget` | A dynamic-length structure compares by its DEFINITION key (§6.4, `DynamicLengthStructure.DefinitionKey`); `ClassRaisingCovered` reads `RaisingTarget.Target` | `StrongTypeModel`, `OoConformance`, `RaisingTarget` |
| `DataItem.RestrictedPrototype`, `DataItem.PointerRestrictionIdentity`, `PointerRestrictions.NamedRestriction` / `SignatureRestriction` / `Identity` | Attached by `DataBinder.ResolveRestrictedPrototypes` and stamped by `PrototypeSignatures.StampContentRestrictions` from `PointerRestrictionResolver.Resolve`, before every signature check. What a restricted program- or function-pointer may CONTAIN is its prototype's SIGNATURE (§2023:13.18.60.4 GR25 / GR26), read through `ActivationDescription.ContentRestriction` by the SET relation alone; every other relation, the signature itself included, reads the TO phrase by name through `ActivationDescription.Clauses`; `PicInfo.RestrictedPrototypeName` is the written name. `RepositoryCodec.Decode` rebuilds `RestrictedPrototype` from `ReferencedPrototypes` with a `PrototypeOrigin` per row, so a decoded pointer may contain what its decoded SIGNATURE allows (§6.4). The content identity is canonical, `SIG <hex>`, group-independent, equal exactly when `Same` holds; a signature describes a pointer formal by the prototype it names, so the identity is a hash of the signature's own key | `ActivationDescriptions` (`ElementaryClauses`, `OfAddress`), `OoConformance`, `SetObjectReferenceBinder`, `CompilationGroupBinder`, `OoDriver` |
| `OoClassTableBuilder.Build`; `OoClassSymbol.Origin`; `RepositoryScope` | `OoSymbolOrigin` (`Imported` carries `ImportedFrom(path, mvid, module namespace)`); `ObjectClassNames.ImportClass` / `ImportedClasses`, `ImportedTypes.Assemblies` on `BoundCompilation.Imported`; `RepositoryScope` maps words to identities only (§8.7); `IOoImporter` | `ObjectClassNames`, `ClassUnitEmitter.EmitClassUnit` (skips imported), `ResolveOverrides`, `OoExpansion` |
| `OoExpansion.Expand` | Resolver-driven; imported skeletons re-parsed under their recorded `CompileState` with recorded resolutions; the `ExpansionKey`; import by key; placement (4a)/(4b); stale detection (REPO-9 with the referencing assemblies); publishes keys and skeleton records (§10.5) | `CompilationGroupBinder`, `FragmentParse.ParseTokens` (a `CompileState` parameter), the binder's option-dependent arms, `CompilerDriver`, `RepositoryIndex` (`AssemblyRef` listing) |
| `BinderDriver.ProgramPrototypesOf` / `UserFunctionsOf` | Every PROGRAM and FUNCTION specifier resolves here; `ResolvePointerRestrictions` asks for every forest before any signature is compared or any body binds, and REPO-1 is reported once per specifier (`RepositoryResolver.ReportUnanswered`, keyed by the specifier a contained program inherits). `ResolveRepositorySpecifiers` is not a separate pass: it would be a second walk of the same tables. `ProgramSpecifier` carries its entry (`At`) as `FunctionSpecifier` does | `CompilationGroupBinder`, `OoDriver.BindClassData` |
| `OoNameResolution.Resolve` message | "no … is defined in this compilation group" adds "and no information exists for it in the external repository" | — |
| `RoslynBackend.Compile(csharp, path, name, OutputKind)` | A library for a group with no main unit; `RepositoryReferences` appended to the framework set; CS0435/CS0436/CS0437 escalated to errors (§10.2); GUID temp + retrying rename (§7.5), `Backend.CSharp/OutputFileProtocol.Replace`, which `AssemblyPackager`'s runtime copy and runtimeconfig write take too; a failed Emit leaves the previous build in place | `RoslynBackend.Emit`, `CompilerDriver`, `AssemblyPackager` |
| `BackendOptions`; `CompilerDriver.Options` | `BackendOptions.RepositoryReferences`; `Options.RepositoryPaths`, `ReferencePaths`, `RepositoryCheck = true`, `RepositoryUpdate = true` and the options `--repository`, `--reference`, `--repository-check on|off`, `--repository-update on|off` (`CliOptions`; the one on/off parser `Program.TryParseOnOff`); the driver builds the bind's `RepositorySearchSpace`; `--repository-update` reaches the binder through `EditionContext.RepositoryUpdate` and is stated as `BoundCompilation.PublishesSignatures`; `BackendOptions.AssemblyName` is the output file's base name. `OutputKind` is `Compile`'s parameter, not an option (§10.2) | `WiseOwl.Cobol.Cli BuildParser`, test harnesses |
| `WiseOwl.Cobol.Runtime.csproj` | `<AssemblyVersion>`, whose major and minor are the runtime interface's and are apart from the package version; `RuntimeAbi.Version` reads it; `RuntimeAbi.CallAbi`, the call-ABI integer (§15.4); `Microsoft.CodeAnalysis.PublicApiAnalyzers` on `WiseOwl.Cobol.Runtime` with `PublicAPI.Shipped.txt` | `CobolRepositoryAttribute`, `ProgramTable.RegisterModule`, `EmitModuleRegistrar` (emits both versions) |
| `WiseOwl.Cobol.Runtime.csproj` | `IsTrimmable`, `EnableTrimAnalyzer`; `RuntimeFeatures.DynamicProbe` (`[FeatureSwitchDefinition("WiseOwl.Cobol.Runtime.DynamicProbe")]`; no `FeatureGuard`, see §15.5) guarding `ProbeSiblingModule` (§15.5) | — |
| 14 characterization snapshots (`tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_*.g.cs.txt`) | They record the namespace line, `global::`, the registrar attribute and `EnsureRegistered`, the host-entry class of each program, and the record attributes (`HasSignatures`, the `[CobolUnit]` signature properties, the description attributes) | — |
| `NonCobolActivatorReturnTests`, `FunctionLocateResourceWitnessTests`, `InterProgramFileDifferentialTests` | Reach the module through `EnsureRegistered` named by `[CobolRepository(Registrar)]` (the witness fixture carries the record and a throwing `EnsureRegistered`); the activator test is a host of the generated entries (`Cobol.L1HSTGB.L1HSTGB.Call()` inside `RunUnit.Run`) | — |
| `docs/CONFORMANCE.md` DOC-A.1-65, -116, -141, -167 | Describe the host entry (§9.4's DOC-A.1-141 text; the other three name the entry, `EnsureRegistered` and the exception contract) | — |
| Goldens pinning specifier resolution (§8.3 D-R3) | The in-group REPO-13 (COBOL2969) goldens, and REPO-13 across the repository and the word reaching a later-compiled unit as Wise Owl multi-unit cases (§17.1) | — |
| `OoStandardClasses` comment; XML remarks in `PrototypeSignatures`, `RestrictedPrototype`, `CompilationGroupBinder`, `ProgramPrototype`, `GroupRepositoryProvider`, `BoundCallProgram`, `ProgramTable` | State this design: the registry is not the repository, and the signature class is group-independent | — |

---

## 13. Editions

| Edition | REPOSITORY paragraph | Resolution | Emission |
|---|---|---|---|
| 85 | every specifier kind is refused at recognition with COBOL0900 (the `repository-*-2002` rows) | never consulted (`--repository-check` compares, §9.2); a Format-1 CALL is the boundary as always (§2023:14.8.2.3.2 rule 1, "the formal parameter shall be of the same length as the corresponding argument", is its run-time screen) | the host entry and the records ARE emitted (an 85 program is a legal callee of a 2023 prototype and of .NET); `Edition = 85` |
| 2002 / 2014 / 2023 | all five kinds; EXPANDS | §8, §10.5 | all |
No new gate; §17.1's 85 arm proves introduction gating fires before any REPO-* diagnostic.

---

## 14. Diagnostics (placeholders; codes taken from `session_probe.py`'s next free code by the slice that first reports them)

Which slice reports each: **slice 7** allocates and reports REPO-1, -2, -3, -4, -5, -7, -8, -9, -10, -11 (for a program or
function record whose description names a class or interface identity nothing in the group answers, §6.4) and -12 — the
first compilations that READ an entry are the resolver's and §9.2's. Slice 4's reader produces REPO-3/-4/-5's
conditions (an unreadable PE, a malformed or oversized record or index under §15.2's caps, a description the codec
cannot rebuild) and REPO-7's (another schema, an incompatible runtime version or another call ABI) as typed outcomes of `RepositoryReader` /
`RepositoryIndex.Read` that its tests check; slice 7 maps each outcome to its code, so no code exists before a compilation
can report it. REPO-6 is **COBOL5976**, and REPO-11 covers imported bases, implemented interfaces and skeleton
resolutions (the class arms: an imported class's superclass, its methods' object references and RAISING elements). REPO-13 is COBOL2969. REPO-1 COBOL5962, REPO-2
COBOL5963, REPO-3 COBOL5964, REPO-4 COBOL5965, REPO-5 COBOL5966, REPO-7 COBOL5967, REPO-8 COBOL5968, REPO-9 COBOL5969,
REPO-10 COBOL5970, REPO-11 COBOL5971, REPO-12 COBOL5972, REPO-14 COBOL9742, REPO-15 COBOL1508 (`DiagnosticCatalog`). A finding about a class or an interface is reported at the
REPOSITORY entry that names it, whichever reference asks for it first, and what completing it finds (its superclass's entry) at the same entry. REPO-12's "Info" is a warning: the compiler
reports errors and warnings only, and a warning never fails a compilation. REPO-10 is reported before any source position,
when the provider is built (an existence probe per named place, no listing).

| Placeholder | Severity | Condition | Clause |
|---|---|---|---|
| REPO-1 | Error | a specifier (or an EXPANDS definition; a CLASS specifier since slice 8 step 1) that neither the group, the repository nor the CLR provider answers — "… names no {kind}: not {group alternatives}, and no information exists for it in the external repository (searched: …)" | §2023:12.3.8.3 SR6/SR9/SR14/SR16; SR10 only when none of its three alternatives nor §2023:8.4.6.7's word holds (§8.3) |
| REPO-2 | Warning | a later different entry of the chosen `kind:name` whose record differs; another assembly of one directory that carries the chosen program or function; a same-name different-triple expansion elsewhere in the search space | §2023:8.13 ¶4; §2023:9.3.12 |
| REPO-3 | Error | a named or scanned entry unreadable as a managed PE, with no `CobolRepository` record or over 256 MiB, or a file replaced during the compilation by a build that does not carry the unit | §2023:8.13 |
| REPO-4 | Error | a malformed or oversized record / index | §2023:8.13 |
| REPO-5 | Error | a description the codec cannot rebuild | §2023:8.13 |
| REPO-6 | Error | two needed class/interface/expansion assemblies with one assembly simple name, or whose one-segment namespaces coincide (§4.5) | §8.6 |
| REPO-7 | Error | schema version ≠ the reader's, runtime version of another major or a newer minor than this compiler's runtime, or call ABI ≠ this compiler's | §2023:8.13; §5.4 |
| REPO-8 | Error | a specifier resolves to a `HasSignatures = false` entry | §2023:8.13 ¶3 |
| REPO-9 | Warning | `--repository-check`: a unit differs from the previous build's record, or from a prototype/definition of its name in the search space; an expansion of the same name and identities with another `ExpansionKey` is stale (naming it, the first differing key component and every assembly that references it, §10.5) | §2023:8.13 ¶4 |
| REPO-10 | Error | `--repository DIR` does not exist / cannot be enumerated | — |
| REPO-11 | Error | an imported symbol's base, implemented interface or referenced identity is in no entry | §2023:12.3.8.4 GR6 |
| REPO-12 | Info | the previous build of this output, or an own-assembly expansion target of the same name, carries another schema, an incompatible runtime version or another call ABI; not compared / overwritten (§10.5) | §2023:8.13 ¶4 |
| REPO-14 | Error | the module of a definition an entry names (program, function, class, interface, expansion; never a prototype), or of an expansion compiled under its definition's state, stores signs by another `--sign-encoding` and the group's data descriptions hold such an item (§15.4) | §2023:13.18.52.4 GR4 |
| REPO-13 (COBOL2969, slice 6) | Warning | a specifier (`FUNCTION F`, `PROGRAM P`, `CLASS C`, `INTERFACE I`) whose externalized name selects one unit while a different unit of the kind declares the word, in the compilation group or in the repository; the externalized name is used (D-R3) | §2023:12.3.8.4 GR6/GR9/GR10/GR11; §2023:12.3.8.3 SR6/SR9/SR10/SR14 |
| REPO-15 (COBOL1508) | Error | a specifier without a literal whose word units of different externalized names declare, in the compilation group, in the repository or one in each, when none is externalized as the word (D-R3 step 2) | §2023:12.3.8.3 SR6/SR9/SR10/SR14; §2023:8.4.2.1 |
Existing codes keep their roles: 1761 (SR1/SR2), 1760, 1505, 0813/0821/0859 (unreachable for a declared name), 1513 (a
definition vs a prototype in ONE compilation group, §2023:10.6.2 SR2/SR3), 2240 (expansion identity reuse; the §2023:9.3.12
"shall not" where the two classes necessarily share a run unit, §10.5), 0900. No exception condition is new and
`CobolCallException.CarriedNames` is unchanged: a stale caller meets GR3 d)'s EC-PROGRAM-ARG-MISMATCH (when checking
is enabled in both); a missing, colliding, duplicate or version-skewed module meets GR3 b)'s EC-PROGRAM-NOT-FOUND with
the probe's or `RegisterModule`'s reason. The host door's own refusals are .NET exceptions, not EC conditions:
`ArgumentException` (and `ArgumentOutOfRangeException`, `ArgumentNullException`) before activation, `FormatException`
for content the validity rule refuses, and R48's run-unit-ended exception at the outermost boundary (§4.3).

---

## 15. Robustness and security

### 15.1 Reading without loading
`PEReader` + `MetadataReader` + `CustomAttribute.DecodeValue` with a primitive/string/`int`-enum-only provider
(anything else is REPO-4). The compiler loads no repository entry (r6-meta).

### 15.2 Limits
Files > 256 MiB skipped by the search (listed in REPO-1's tail; REPO-3 where the compilation loads such a file as an entry it located); > 65,536 description rows, a skeleton source > 16 MiB or an index >
65,536 units → REPO-4; no recursion, no reparse points; `Path.GetFullPath` canonicalization. The caps on what is READ
(rows, source size, index size) land with the reader in slice 4 (`RepositoryIndex.Read`, `RepositoryReader`, as typed
outcomes, §14); the file-size skip and the directory rules land with the locator in slice 5.

### 15.3 Malformed and hostile metadata
Every decode failure is a diagnostic naming the file; a stray unreadable DLL the scan found is skipped and listed.

### 15.4 Stale entries and version skew
The record describes its own assembly; a CALLER goes stale: (1) `--repository-check` warned at the callee's compile;
(2) GR3 d) at run time when checking is enabled in both (otherwise the lenient adoption, §4.2). **Version skew is
guarded on both sides of the boundary, each by a recorded version.**
- **The runtime side — the .NET rule.** `WiseOwl.Cobol.Runtime` carries an `AssemblyVersion` of its own (its project file; the
  package version is another number); its MAJOR changes exactly when its public surface or a codec's image layout changes
  incompatibly, and its MINOR with each public member added. A module records the version it was compiled against
  (`RuntimeAbi.Version`), and a run unit refuses one of another major, and one of a newer minor, which can use a member this
  runtime lacks and would meet a `MissingMethodException` at it (`RuntimeAbi.Skew`). `RuntimeAbi.pin` holds both numbers beside the
  hashes of the shipped and the added surface, and `scripts/abi_pin.py bump --runtime-major` or `--runtime-minor` raises them.
- **The compiler side — the call ABI.** The crossing of each boundary item is a COMPILER decision: its crossing arm
  and carrier type (`ActivationCrossing.Of`, `ActivatedFormalEmitter.FormalCarrierType`), the
  `NumProfile`/width it registers (`BoundaryItemNodes.RegisterFormal`, `RegisteredReturning`) and the BY VALUE landing
  (`LandForFormal`'s arguments). A compiler-only change there keeps the runtime's surface and major and still makes a new
  caller and an old callee disagree. So the runtime declares `RuntimeAbi.CallAbi`, an integer naming the boundary
  layout it adopts; the compiler emits it into every module's `[CobolRepository(callAbi)]` and `EnsureRegistered`;
  the compiler refuses an entry of another call ABI (REPO-7) and the probe and `RegisterModule` refuse such a module
  (§11.3). A change to the crossing of any item raises `CallAbi`; a change to a codec's image layout raises the runtime major.
- **A reference to a type is a reference to its module.** A CALL and a function identifier reach another module by name, through
  the probe. A class, a factory, an interface and an exception object are .NET type references, which the CLR binds with no
  run-unit step, so the module that names one states the module it lives in: `EnsureRegistered` passes `RegisterModule` the
  registration member of every module whose types its code names (`ProgramEmitter.Emit` takes them from the homes of
  `EmitModule.OoTypes`, the one table through which a type of another module can be named). `RegisterModule` asks each of
  them, and the modules they name in turn, for its versions (`ProgramCatalog.Admit`), and refuses the module when one is
  refused, with that one's name and both versions. A module asked this way is not registered: naming a class makes no
  program available. The check runs once per module of the run unit and costs a reference, an INVOKE or a CALL nothing.
- **The representation the options chose.** `--sign-encoding` chooses the characters of an operational sign that shares a position with
  a digit (§2023:13.18.52.4 GR4 leaves them to the implementor), and the modules of a run unit read each other's storage: an argument passed by reference and its
  formal parameter, an external item, a record of a file, a group whose subordinate items neither side sees described. So a run unit has ONE convention. A module
  that stores such a sign states its convention where it registers (`RegisterModule`'s `signEncoding`) and in its record; the first that states one fixes the run
  unit's, and a module that states the other is refused as one of another call ABI is, with both options named (`ModuleRepresentation.Conflict`): a CALL gets
  EC-PROGRAM-NOT-FOUND, and a program whose code names a type of such a module ends before it begins. The modules a module names are asked with it, before anything is registered,
  and a refused registration fixes nothing.
  - *Who states it.* `ModuleSignEncoding` reads the module's emitted tree: a `NumProfile` of a zoned item whose sign is fused, or a call that is handed the encoding. A
    module without one (its signs are SEPARATE, binary, packed, or absent) reads nothing by the option and runs with either convention.
  - *At compile time* the group is refused at the REPOSITORY entry (REPO-14, `RepresentationCheck`) when its data descriptions hold such an item: the same fact, told where it can
    be corrected. A pair the descriptions do not show (a numeric literal argument) is refused by the registration. A prototype's module is not a module of the run unit, so its convention is not asked.
  - *Why not convert.* A conversion at the boundary needs the description of every item that crosses. A group, a REDEFINES, a data-pointer and an EXTERNAL record carry characters whose
    description one side does not have, and BY REFERENCE is one storage area, not two (§2023:14.2.3 GR8), so a conversion would be right for some items and silent for the others.
  - *Cost.* One comparison per module registration, none per activation, and nothing where a module states none.
  - *The other options.* `--sign-encoding` is the only one that changes what is stored; `CompileStateDriftTests` classifies every member of `CompilerDriver.Options`, so a new one that
    does is added to the statement. Byte order, usage, national form, collating sequence and currency are the source's, and the conformance rules compare them (§6.3).
  - *A file outlives the run unit* and records no convention: what wrote it decides, and the user's documentation says so (DOC-A.1-177).
- **"Deployed" has one meaning.** A module is deployed when it is in the application or in `AppContext.BaseDirectory`, where the probe of a CALL looks
  (§11.2). The CLR's own search is narrower for an application with a `.deps.json` (a .NET host) and for a single-file one: it finds
  the assemblies the application was built with and no others. So before a module's references are asked for, `ProgramCatalog.Admit` has
  its load context ask `SiblingAssemblies` for what the CLR does not find (`AssemblyLoadContext.Resolving`), and the answer is the COBOL module of
  the directory whose assembly has the name (`RepositoryLocator.FindAssembly`: the file of that name first, then the directory's index, as for a
  program). It is loaded in the default context, where the probe loads it, so a class and a program of one module are of one
  assembly. Of two different builds of the name neither is used. The assembly is a COBOL module or it is no answer, so a host's own optional assemblies are as absent as before.
  The compiler's repository directories (`--repository`) say nothing at run time, and CANCEL unloads no assembly.
- **A module that is not deployed is stood in for.** §2023:14.9.23.4 GR7b makes a method whose module is absent EC-OO-METHOD when
  the INVOKE is executed, and the CLR resolves a type where it compiles the .NET method that names it, which holds the whole
  paragraph range. So the absence is found by the same walk, before that code is compiled: the reference to the module's registration
  member fails with `FileNotFoundException`, and `ModuleStandIns.Supply` loads, in the load context of the module that names it, an assembly
  of the absent one's identity (`ModuleStandIn`). It holds the types and methods the deployed modules name, read from their
  metadata with their exact signatures, and each method's body throws what `ProgramTable.StandInReached` answers, EC-OO-METHOD.
  The program then runs as compiled: a USE procedure and RESUME work as for any other fatal condition of the statement, a null reference
  to the class and the test of an exception object against it have their ordinary values, and a deployed module pays nothing.
  - *What it holds.* The needs of every COBOL module loaded or in the directory the probe reads (`DeployedModules`), not of the
    one that met the absence: an assembly is bound once, and a module a later CALL loads must find what it names. A module that comes from
    elsewhere and names something more is refused, with the reason (`ModuleStandIns.Refusal`), and a CALL of a program of a module that is deployed after
    its stand-in was made is EC-PROGRAM-NOT-FOUND with the reason (`ModuleStandIns.LateReason`).
  - *Class or interface.* A reference does not say which. A type that a module derives from or constructs is a class, of `BASE`'s
    half its name tells; any other is an interface. A deployed class that implements an absent interface loads and answers with its own methods. The stand-in cannot say what the absent interface inherits, and it need not: a class
    lists every interface it has, the inherited ones too (`OO_DESIGN.md`, "A class interface extends nothing"), so an object
    keeps the interfaces above the absent one (§2023:9.3.10).
  - *A statement with no such condition.* SET of the class's factory object has no exception condition for it (§2023:14.9.39.4). It ends the run unit whatever checking is on, and the
    message says that SET has none.
  - *A deployed class whose superclass is absent.* The CLR loads it, because each method of an interface has a body (the next item). Its factory object cannot be created, because the
    inherited constructor is the absent module's, so each INVOKE of it, `New` included, is EC-OO-METHOD.
- **Every method of a generated interface has a body, which raises EC-OO-METHOD.** An interface is a class's (`__CLASSIF_`, `__FACTORYIF_`) or an INTERFACE-ID's, and it states the methods that its class or interface defines; a call names the interface that
  declares the method, and a method that has moved to another class of the chain is searched for (the next item). The CLR loads a class only when each method of its interfaces has an implementation. The body is that implementation for a class whose superclass, in another module, is absent or was compiled again without the method, and for a class that
  implements an interface that was compiled again with a method more. The class is loaded, everything it has can be used, and only the invocation of what it lacks is EC-OO-METHOD (`MethodLinks.NotInClass`, whose text names the superclass's module when that is absent). A class of a complete deployment implements every method, so the body is never executed there.
- **A member that is gone is found at the statement that names it.** The deployed module may have been compiled again without the method, or with another description of it. The CLR resolves
  every member a .NET method names when it compiles that method. So the call of a member another module declares is in a .NET method of its own, its LINK
  (`MethodLinkTable`; `OtherModules.Linked` is the one way a statement, a SUPER call, an adapter or a universal dispatch makes such a call): the module's class `__MethodLinks` has the link `__Link<n>`, and the
  `Call<n>` that the statement calls, which calls the link in a `try`. When the CLR does not find what the link names, it reports so where the link is called, and the filter of the `catch` asks `MethodLinks.Lacks` whether the report is of this link. A complete deployment asks nothing, has no table and does nothing at its start.
  - *What is asked.* `Lacks` resolves the methods that the IL of the link names (`Module.ResolveMethod`). A link that resolves is not what the report is of: the report came from inside the method that was executed, and it passes. A link that does not resolve was not executed, so nothing of the
    invocation has been done and the arguments keep their values. The answer is the same in a process whose code was compiled ahead of time (ReadyToRun), where the CLR reports a missing member when the call is executed.
  - *A method that moved.* The search for a method begins in the class of the object (§2023:9.3.6), whichever class declared it when the program was compiled. So `MethodLinks.Invoke` looks for a method that a link does not find, by name and signature, in the class of the
    receiver, a factory object's included, and for a SUPER in the class's superclasses (§2023:8.4.3.8.4 GR3). When there is none the invocation is EC-OO-METHOD. The link also asks the object whether it is of the class or interface that declares the
    method (`MethodLinks.Receiver<T>`), when the receiver is described with another: a class compiled again without that superclass is searched in the same way, and a call is never made of an object that is not of the method's type.
  - *One link per member and factory object.* Statements that name one member share its link; a factory method that two classes inherit has a link for each class named, because the link reads the class's factory object.
  - *A base call* is allowed only in the class itself, so its link and guarded call are private methods there, and `__MethodLinks` has a call of the same method that only `Lacks` reads. A call within the module is as it was. The links are ordinary declarations; the emit tree has no node for them.
- **The .NET name of a method states its description.** The CLR finds a method by its name and its .NET parameter types, and `PIC 9(4)` and `PIC 9(2)V99` are one .NET type. An invocation binds only a method whose parameters and returning item match it (§2023:9.3.6), so the name of a method that has any ends with a digest of
  their descriptions, `SHOW_s1a2b3c4d5e6f7081` (`NamingConvention.DescribedMethodName`): the first sixteen hexadecimal digits (64 bits) of the SHA-256 of `MethodSignatureKey.Of`. A module compiled against another description names a method that does not exist, and that is the case of the member that is gone, above: found at the first use, looked for in the class of the object,
  and otherwise EC-OO-METHOD. An INVOKE, an inline invocation, a property, SUPER and an override in another module are told in the one way, and a call that finds its method pays nothing.
  - *Methods that conform have one digest.* An override and the method it overrides, and a method and the prototype it implements, are one .NET member, so the key is what the conformance between interfaces compares (§2023:9.3.8.2.3), made by the same function (`ItemDescriptions.OfInterfaceConformance`): the number of parameters; for each, BY VALUE or BY REFERENCE,
    OPTIONAL and the description. In a description the clauses are normalized (`PIC XX` is `PIC X(2)`, `COMP-3` is `PACKED-DECIMAL`), the currency string and the decimal point are resolved, names are left out, and an alphanumeric group is the item `PIC X(n)` of its length. A strongly-typed group is keyed by its type, a variable-length group by the place and kind of its variable-length items, an object
    reference by its class or interface and the FACTORY and ONLY phrases. SYNCHRONIZED is not in the key, because the rules do not compare it. The clauses are described as the newest edition does at every edition, so a class compiled at another edition keeps its names.
  - *A slot has one name.* `OverrideResolver.NameMethodSlots` names an override chain and the prototypes it implements together, so an override always has the name of what it overrides, also when that is a method of an imported class, whose name its module has fixed.
  - *Overloads.* Methods of one name in a class differ in their parameters and so in their digests, except where one has a group and the other the item of its length; those differ in what `MethodSelector` asks, as before.
  - *An expansion* (§2023:9.3.12) is described with its actual classes.
  - *What is told more strictly than a new compilation would.* An argument passed BY CONTENT or BY VALUE need only be one that a MOVE admits, so must a returning item, and an OPTIONAL parameter at the end can be left out (§2023:9.3.6 match rules 1, 4, 5 and 7), so the statement could match the changed method if it were compiled again. The compiled program
    converts to and from the description it was compiled with, which the method no longer has, so it cannot execute that method: the resources for it are not available (GR7b, DOC-A.1-102), and the condition is raised where a wrong value would be the alternative.
  - *A returning object reference* of a class or an interface may be of a subclass in an override (§2023:9.3.8.2.3 rule 5 c), so its key says only that it is one; the .NET return type tells the class or interface, FACTORY and ONLY. ACTIVE-CLASS is in the key, with its FACTORY phrase, because rule 5 d) requires it of both methods and its .NET type is that of a class-name.
  - *What is not told* is a change whose two descriptions have one digest. Nothing would report it, and the call would have the value of the other description. The probability that a given change is such a one is 1 in 2^64, about 5 in 10^20. Among n descriptions of one method that are all compared with each other it is about n^2 / 2^65, 3 in 10^14 for a thousand of them. The digest tells
    of accidents: two descriptions made to collide can be searched for in about 2^32 trials, and nothing here is a defence against a module built to deceive.
  - *Programs and functions* are not reached by links. A CALL and a function reference find the unit by name and compare the two descriptions when it is activated (§11): EC-PROGRAM-ARG-MISMATCH, where checking is on in both units (§2023:14.9.4.4 GR3 d).
- **A class that is something else now ends the run unit with the reason.** Outside the links the code names types: an item's class, the target of a conversion, the superclass of a class of the module. No rule gives a statement a condition for a class
  that is there and differs in this way; the resources that make a method unavailable are the implementor's to define (§2023:14.9.23.4 GR7b, DOC-A.1-102), and this implementation defines them as the module and the method.
  - *A class that no longer inherits from, or implements, what an object of it is converted to.* The compiler proved the conversion, and a back end does not test what was proved. So each conversion of a reference between two types of which one is another module's is `CobolObject.Conforming<T>` (`ForeignConversions`, one pass over a module that names
    another's types), which returns a true conversion as it is and otherwise ends the run unit at that statement, with the names of the class and both modules. A conversion is asked of the object itself, so there is no list of conversions that could hold a false one.
  - *A type that is gone or that the CLR cannot load* (a module compiled again without one of its classes, a superclass or an overridden method that is FINAL now). The CLR reports it when it compiles the paragraph range that names the type, before any statement of the range is executed. A program
    that a CALL activates is then not located, EC-PROGRAM-NOT-FOUND, when none of its statements has been executed (`CodeLoadFaults.HasStatements`), as when its class cannot be loaded at all; otherwise the run unit ends with the CLR's text, which names the type and the module (`ProgramTable.EndingText`).
  - *A file whose headers and metadata can be read and whose code cannot.* It is loaded like any other, and the CLR finds the damage where it compiles the damaged method. The run unit ends there with a message that says so (`ProgramTable.EndingText`). The exception has no name of the method or of the file, so it cannot be told apart from damage in the program itself.
- **The stand-in for a damaged module is in a load context apart.** An assembly given to the application's context cannot take the place of a file that is there: the CLR's own search finds the file first, for each reference and for the assembly given to the context, and answers with
  its failure; no event is raised in which another assembly could be named. A context of its own is therefore the only place for the stand-in of a file that is there and cannot be loaded (`ApartContext`), and a module that names it, directly or through another module, is loaded and registered there
  (`ModuleStandIns.RegisterApart`). Every other assembly is the application's own, the runtime first of all.
  - *No module runs in both contexts*, or a class would have two factory objects (§2023:8.6.4). A module runs apart when its metadata names a damaged module, directly or through others, which depends on the files alone and is decided before any of its code but the registrar runs. For a module that already
    runs in the application's context the answer cannot become another: `ProgramCatalog.Admit` has bound every module it names there, and a binding is never undone. `ModuleStandIns.Admit` keeps the context of each module of the process and refuses a module that would run in the second.
  - Only a damaged file starts the context: a module that can be loaded is never set aside for what it has.
  - A module with no file of its own (one inside a single-file application) cannot be loaded there and is refused with the reason.
- **What a complete deployment pays.** Nanoseconds per INVOKE of a method with no statement or one (Release, 10,000,000 INVOKEs per form, the least of eight runs; the caller is a program called 1,000 times), and the least time of 21 runs of a whole process, which includes the start of .NET and varies by more than the 4 ms of the first of them:
  | | without links | with links |
  |---|---|---|
  | factory method, no operand | 26 | 26 |
  | object method, no operand | 20 | 19 |
  | factory method, BY CONTENT and RETURNING | 92 | 87 |
  | object method, BY REFERENCE | 93 | 90 |
  | through an interface | 19 | 20 |
  | an override that invokes SUPER in another module | 51 | 53 |
  | a program that invokes 3 methods of another module, the process | 56 ms | 60 ms |
  | a program that invokes 401 methods of another module once each, the process | 67 ms | 80 ms |

  The first INVOKE of each method has two small methods more to compile, about 0.03 ms, and twice that on a machine that is busy with other work. After that the JIT expands them in the statement. An INVOKE whose method moved goes through the CLR's report each time, about 80 microseconds, until the program is compiled again.
- The compiler refuses another major or call ABI at compile time (REPO-7), the locator and `RegisterModule` refuse it
  at run time (§11.3), and the CLR loader itself refuses a statically referenced assembly OLDER than the reference. A
  rebuild with an unchanged surface, unchanged layouts and an unchanged call ABI strands nothing. No compatibility
  layer.

### 15.5 Trimming and AOT
`WiseOwl.Cobol.Runtime` is `IsTrimmable` and analyzer-clean. The dynamic probe and the stand-in for a module (§15.4) are the ONLY reflection
(`LoadFromAssemblyPath`, `LoadFromStream` and `Assembly.GetType(string)` are IL2026 sites; `GetMethod` on an unannotated `Type` is
IL2075) and both sit behind the feature switch `WiseOwl.Cobol.Runtime.DynamicProbe` (`RuntimeFeatures.DynamicProbe`, a
`[FeatureSwitchDefinition]` property whose value is the application's runtime-configuration setting, else ON). The default is NOT `RuntimeFeature.IsDynamicCodeSupported` (a trimmed self-contained application threw `TypeLoadException` on it), so a native-AOT application must set the switch off itself; one that does not reaches `LoadFromAssemblyPath`, whose `PlatformNotSupportedException` the probe classifies (`SiblingModuleProbe.ProbeFaultReason`) as EC-PROGRAM-NOT-FOUND with the reason to set the switch (a CALL with no sibling file in that application is the plain miss, with no reason). Also: the property cannot also be a `[FeatureGuard(typeof(RequiresUnreferencedCodeAttribute))]`: the analyzer (IL4000)
accepts no body for a switch the application sets at run time, so `LocateSiblingModule` carries
`[UnconditionalSuppressMessage]` for IL2026 and IL2075 whose justification is the switch, and `ModuleStandIns` (`Supply`, `RegisterApart` and its load context) and `SiblingAssemblies.Find` carry one each with the same; these are the runtime's
suppressions. `MethodLinks` reads the IL of the links and looks for a method by its name behind the same switch. An application with the switch OFF was linked with every module it names, so none can be absent.
With the switch ON (the default) the probe runs and a trimmed publish must root what a dynamically located callee can use: the WHOLE runtime **and the
assemblies of the .NET library a compiled program names**, since ILLink removes from each what the application itself does not use, the forward of `System.Object` in `System.Runtime` included, and then
no assembly beside the application can be loaded. The list is `RuntimeFeatures.TrimmerRoots`, one `<TrimmerRootAssembly Include="..." />` item for each: `WiseOwl.Cobol.Runtime`, `System.Runtime`,
`System.Private.CoreLib`, `System.Collections`, `System.Console`, `System.Linq` and `System.Memory`. It costs about 3 MB in a self-contained application, and the trimmer's own warning IL2104 about `System.Private.CoreLib`.
A callee that asks for a type that was trimmed is EC-PROGRAM-NOT-FOUND, and the reason names the type and the list (`SiblingModuleProbe.ProbeFaultReason`). With the switch OFF (an application sets it in its project with
`<RuntimeHostConfigurationOption Include="WiseOwl.Cobol.Runtime.DynamicProbe" Value="false" Trim="true" />`, which the trimmer
and the native-AOT compiler read; a native-AOT application sets it so) the probe is removed and the trim analyzer sees no
IL2026 at any CALL; the run unit is then **host-composed** (owner decision; §11.4): the application is a
.NET host that references every COBOL assembly of the run unit and calls each one's `__CobolModule.EnsureRegistered()`
— the one registration member — before activating the main program through its host entry. No compile-time module
reference is added, so §7.3 stands: a COBOL caller never references its callee's assembly. A COBOL main published
trimmed or AOT by itself reaches only the programs of its own assembly; its CALL to any other is EC-PROGRAM-NOT-FOUND
naming the disabled probe. Host entries are reflection-free.

### 15.6 Cross-platform
Folded-name comparison over the enumerated listing; CI's Linux legs run the multi-unit harness (§17.1).

---

## 16. Performance and efficiency

- **No REPOSITORY paragraph / group answers everything:** the resolver lists and opens nothing. `--repository-check` (on by
  default) lists the search space once per compilation, whatever the number of units, reads the header of each assembly there
  (cached per process) and the records of the entries that publish a compared name (§9.2); `--repository-check off` pays
  nothing. Tested (§17.6). One exception for the resolver: a specifier the group answers by externalized
  name still asks the repository's WORD rows for D-R3 step 3 (§8.3: a different unit carrying the word "in the
  compilation group or in the repository"), so a group with a REPOSITORY specifier lists the search space once (the index
  of each file is cached per process). A look that finds nothing in the default search space reads no entry, and the
  compilation does not count as one that read the repository.
- **First external miss:** one listing + one prefetched header read per DLL, cached per process by `(path, length, mtime)`.
- **COBOL CALL:** unchanged — the repository adds no run-time work; the probe's index is read only when the named file
  misses, once per name per run unit.
- **Host entry:** one detached storage per distinct BY REFERENCE variable, one `CobolArg[]`, the boundary, and the
  decode per BY REFERENCE variable at return — the cost of a COBOL CALL by data-name plus one encode/decode per formal.
- **Backend:** attribute text proportional to the LINKAGE; one host-entry class per outermost program or function;
  per-compilation references only when a class, interface or expansion was imported; an expansion assembly is one
  extra small compilation per expansion whose code references no class of the expanding group, and none when an
  expansion of the same key is imported.

---

## 17. Tests

### 17.1 Goldens and the multi-unit harness (per edition 2002/2014/2023; an 85 arm)
- **Where the multi-unit cases live (determination).** The corpus is the conformance suite
  (`conformance-suite/`, DESIGN-conformance-suite.md); `tests/conformance/` is gone. A case that compiles more than one
  compilation group separately is Wise Owl-specific — how separately compiled units find each other is §2023:8.13's
  implementor mechanism, not a portable program — so it is a Wise Owl conformance case under
  `conformance-suite/wiseowl/cases/<clause>/`, in the suite's one case format, run by the suite's runners, never a
  C# test written per case and never a second harness. C# keeps only what is not a COBOL program: the host harness
  below (a C# host), the patched-metadata fixtures (skew, malformed records) and the schema tests.
  **The multi-unit case shape (rule 5: the next case is a metadata line, not code).** One new optional header field,
  `build`, an ordered flow list of compilation steps, each a QUOTED `"<declared file>"` or `"<declared file> > <output base
  name>"` (the header's value syntax reads an unquoted `>` or `{self}` as separate tokens or a map), with `"{self}"`
  standing for the case's own source (appended last when the list omits it): for example
  `*> build: ["LIBP.cbl > Lib", "{self}"]`, or a stale caller `["CALLEE1.cbl > CALLEE", "{self}", "CALLEE2.cbl > CALLEE"]` (the
  callee rebuilt after its caller), or `["PAY.cbl > PAY", "PAY.cbl > PAY - Copy", "{self}"]`. **A unit's extension is
  `.cbl`, never `.cob`** (the generator reads every `*.cob` of a clause folder as a test). Every step's file is in `files`
  (the generator's existing check). The generator (`harness/generate.py`, the ONE reader of headers) validates the field
  — a step naming an undeclared file, an output named twice before `{self}` is compiled, an output equal to the case's
  own id, `{self}` twice, `build` outside `wiseowl/cases/` — and writes it into the manifest entry as `build`: the steps in
  order, each `{file, output, options}` (`file` and `output` null for the case's own source). **The one runner of a `wiseowl/cases/` case is Wise Owl's in-process runner** (`ConformanceSuiteRunner`, over the
  `wiseowl` manifest): `harness/run.py` reads the per-edition manifests of `cases/` alone and never sees a multi-unit case, so
  there is no `compile-unit` adapter operation (nothing would execute it) and `run.py` has no multi-unit step. The runner
  executes the steps in list order in the case's one fresh working directory: each declared unit compiled to
  `<output>.dll` with the step's options, and `{self}` through the case's own compile AT ITS PLACE IN THE LIST — not
  deferred to the end — so steps after it compile against, and overwrite outputs beside, the already-built program (the
  stale-caller case: CALLEE v1, then the caller, then CALLEE v2 into the same `CALLEE.dll`). The run follows the last step,
  out of process as every case's is (`dotnet {program}.dll`, one process per case), which circ5 requires: an in-process
  reload of one simple name is refused. Every step's output lands in the working directory, which is the default
  repository search space (D1, §9.3: the output directory) and the run unit's application directory (§11.4), so no
  repository option is written per case; a step that needs one (`--repository-update off`; `--repository-check off` and a
  second directory with slice 7) takes it from `wiseowl/options/<id>.<step file>.json` (`repository-update` is
  landed; so is `std`, the edition that one unit compiles at, for a program of an older edition called through a newer one's prototype). An expected compile refusal of a step (REPO-1, REPO-9, …) is `wiseowl/diagnostics/`'s under the same file name:
  its first consumer is slice 7's first refusal case, and the key lands with it, as the readers of that directory take a
  test's own file today (one file per test).
  **Slice 5 lands the shape**, because its run-time cases are the first that need two separately compiled groups (a
  program whose assembly is not named after it, two assemblies carrying one name, `PAY - Copy.dll` beside `PAY.dll`: landed
  as `conformance-suite/wiseowl/cases/A.1-…/pb2101_locate_*`, witnesses of DOC-A.1-14; a missing callee, a host-registered
  module reached again by the probe and the patched-metadata fixtures are C#, `RunTimeLocateFaultTests` and
  `ModuleRegistrationHostTests`); slices 7 and 8 add cases, not mechanism.
  Cases (slice 7 unless marked): program prototype resolved from a
  prototype-only build (BY VALUE default from the formal, §2023:14.9.4.4 GR9b; from a definition's build; the pb1115
  shape split across two units (prototype names and grouping differ from the definition's: compiles, runs, no
  REPO-9); a caller's argument that does not conform to the repository formal → the §2023:14.8.2 argument diagnostic;
  function prototype (word and AS; the GR11 c)-hit order); a restricted program-pointer formal of a repository
  prototype passed a pointer restricted to a differently named prototype of the same signature (one type, GR25), and a
  universal INVOKE across two groups whose returning items are such pointers (no EC-OO-METHOD); a prototype-checked
  CALL (GR10 b)) to a definition rebuilt with another signature, under checking in both → EC-PROGRAM-ARG-MISMATCH
  (§4.2's operand description); slice 8: class imported (INVOKE, NEW, INHERITS/IMPLEMENTS, typed
  reference, property via PROPERTY specifier, a different importer word, an anonymous identity in a signature);
  interface by literal-1; a skeleton imported and expanded under its recorded edition/word map; an expansion imported
  instead of re-expanded; two groups expanding one library triple → ONE assembly file, one CLR type observed at run
  time; an in-group expansion reused by a later group; the cross-group sequence of §10.5 (G2 first, then the
  skeleton's own group imports `PA.dll` through the reference cycle; then, after a change to the skeleton, re-expands
  in-group with REPO-9 naming `PA.dll` and G2); a rebuild by a later compiler with an unchanged key reusing the file;
  slice 7 again: a prototype-only library; an 85 program
  called through a 2023 prototype; slice 8: the two-pass build of mutually referencing classes; slice 7: CALL by
  data-name and a program pointer to a repository program; slice 5: a program whose assembly is not named after it
  (found by the index).
- **The host harness** (out of process; it runs on Linux too): a C# host compiled against an emitted assembly calls its entries —
  scaled `decimal` in and out; `long` / `Int128` boundaries; a group through the record struct; BY VALUE landed by GR10;
  an OMITTED OPTIONAL formal (the callee's omitted condition true); RETURNING of each host type; one variable passed
  to two `ref` parameters of one description (one storage) and of two descriptions (`ArgumentException`, nothing
  activated); one WORKING-STORAGE across two host calls and a COBOL CALL; `Cancel()` re-initializing it, and
  EC-PROGRAM-CANCEL-ACTIVE for an active program; INITIAL re-initialized; RECURSIVE refused with
  EC-PROGRAM-RECURSIVE-CALL; every loss → `ArgumentOutOfRangeException` with nothing activated (high order, low order,
  sign, P positions, binary capacity, string length, a group member, an OCCURS array of the wrong length); non-numeric
  content left in a numeric BY REFERENCE formal, in a group member and in the RETURNING item (`HRET`) →
  `FormatException` after the other write-backs, the variable unchanged; STOP RUN and a terminating fatal condition →
  R48's run-unit-ended exception with the files closed; a prototype library's entry against a changed definition →
  EC-PROGRAM-ARG-MISMATCH when the definition enables checking and the lenient adoption when it does not; the
  published names of a colliding description (`CUST`/`F`/`F`/`F-2`/`AsImage`) compile `-warnaserror`; two COBOL
  assemblies `PAY` and `PAY.V2` referenced by one host; a host-composed run unit whose main CALLs a program in an
  assembly not named after it (r7-compose); an 85 program called from .NET (r6-host and r7-brk are the seeds).
- Negative: every REPO-* with its message fragment; 0900 before REPO-1 at 85; `--repository-update off` → REPO-8; a
  shadowed differing entry → REPO-2 and the first used; same-simple-name pair → REPO-6; schema/version skew → REPO-7
  (patched fixtures); `--repository-check` → REPO-9 against the previous build and against a differing published
  prototype / absent with `off` / REPO-12 on an old schema; a specifier naming only a LATER definition → REPO-1; a
  function specifier none of SR10's alternatives satisfies → REPO-1; REPO-13 in one group and across the repository; a
  same-group prototype/definition difference → COBOL1513; a same-name different-triple expansion in a referenced
  assembly → COBOL2240, elsewhere → REPO-2.
- Run-time (out of process; slice 5 unless marked): a stale caller → EC-PROGRAM-ARG-MISMATCH when checking is enabled
  in both, a lenient adoption when not, ON EXCEPTION taking the former (slice 7); a module whose registrar throws,
  reached through the probe and through a host's `EnsureRegistered()` → EC-PROGRAM-NOT-FOUND naming the fault; a
  registered program whose class's static initializer throws, and one whose dependency assembly is missing →
  EC-PROGRAM-NOT-FOUND with the loader's message (§11.2, DOC-A.1-14 / -89); a version-1 module beside the caller → EC-PROGRAM-NOT-FOUND with "schema v1" (§6.6); a
  missing callee → EC-PROGRAM-NOT-FOUND; two different assemblies
  carrying one name → EC-PROGRAM-NOT-FOUND naming both; a runtime-major-skewed and a call-ABI-skewed assembly → naming
  both versions, through the probe and through `EnsureRegistered`; a second module carrying an already-registered
  outermost name → refused whole, naming both modules; `PAY - Copy.dll` beside `PAY.dll` → the named file is used; a
  load failure (and a file removed after the listing) → its message in the EC message; a module registered by a host
  and then reached by a probe is registered once.
- Existing goldens keep their expectations (the three function-resolution goldens included) except the SR14 cases
  that carry prototypes, and the corpus programs whose FUNCTION-ID definition precedes the program that names it (a
  definition that follows is COBOL5962 at the specifier without a prototype).

### 17.2 Round-trip and schema tests
- **The corpus these tests enumerate** (slice 4): every case of the Wise Owl manifest that `harness/generate.py` writes
  (`suites/wiseowl/manifest.json`: `conformance-suite/cases/**` with `_unassigned/`, and
  `conformance-suite/wiseowl/cases/**`), bound at EVERY edition the case accepts — 85 included, since an 85 program is a
  legal callee and publishes its record (§13) — through the in-process bind the corpus runner already uses; per program,
  every outermost unit's LINKAGE formals and RETURNING item, every type declaration and every prototype a restricted
  pointer names.
- For every LINKAGE root of the corpus: `Decode(Encode(x))`, decoded in the publishing element's own scope, satisfies
  `OoConformance.SignatureDifference == null` both ways (that is, `ActivationSignature.SignatureDifference` over the two
  `ActivationDescriptions.Of` descriptions — never record `==`, which compares their arrays by reference),
  `SameElementaryLayout`, `SameType`, `Signature`, `Layout`, `ImageWidth`, `ByteWidth`, `ExtentBits`, AND the
  `SameAnalyzedProfile` normalization of `PicInfo` (§6.3): record equality with `EditingRules`, `RestrictedTypeName`,
  `RestrictedTypeDecl` and `RestrictedPrototypeName` set aside (the synthesized `==`, so `_digitPositions` and every
  future member are seen), `EditingRules` element-wise, the two restriction names equal as written (one scope), and
  `SameRestriction` true and the two `PointerRestrictions.SignatureRestriction`s equal, so the decoded pointer's `PointerRestrictionIdentity` equals
  the original's — the identity of the DECODED signature (§6.4), so equal identities say "same signature", never "same
  name". Beside it, for every `ReferencedPrototypes` row,
  `PrototypeSignatures.Same(original prototype's signature, decoded signature)` holds. A record that dropped, reordered
  or changed a formal of a referenced prototype FAILS both: `Same` compares the formal count, modes and descriptions,
  and the decoded prototype founds a block of its own whose identity differs (part 3). The perturbation test checks it:
  a fixture record with one `ReferencedPrototypes` formal removed must fail the round trip.
- **Parameter types** (slice 4; §17.3's host-entry Fact, which needs the records): each host entry's parameter and
  return types equal `HostSurface.TypeOf` of the DECODED descriptions.
- A perturbation of each recorded description property — `TypeName` and the type declarations' names included
  (§2023:8.5.3.1) — makes some comparator fail; a perturbation of a DATA-NAME or of intermediate grouping makes none fail
  (§2023:13.7.3 SR2).
- For every §2023:10.6.2 SR2/SR3 pair in the corpus (pb1115 included): `PrototypeSignatures.Same(Decode(Of(prototype)),
  Decode(Of(definition)))` holds, and `Same` against the in-group bound pair agrees (landed:
  `RepositoryRoundTripCorpusTests.PrototypeDefinitionPairs`, over the one enumeration `RepositoryRoundTripCorpusTests.Corpus`).
- **The vocabulary** (slice 4): every member of every compiler enum the codec persists round-trips through its `RepositoryVocabulary` pair (§6.2 rule 1).
- **The encoding** (slice 4): for each structured value, a fixture item with it and one without it round-trips
  (§6.2 rules 2–3: a clause with a null `DecimalPointIsComma`, a current-locale and a named-locale `LocaleEdit`, an
  empty and a non-empty `EditingRules`); unequal `EditRule*` arrays decode as malformed.

### 17.3 Resolver, host-entry and boundary tests
- Every specifier of a bound group is resolved before any body binds (slice 7).
- **The signature identity** (slice 7, §6.4): `Same(a, b)` iff
  `Identity(a) == Identity(b)` over every pair of prototypes in §17.2's corpus and over a perturbation
  fixture; two separately compiled groups that restrict pointers to differently named prototypes of one signature emit
  one content restriction; no key holds another identity; every relation stays off the written name and every
  signature description off the content restriction.
- Identity tests (slice 8 for classes, slice 7 for structures): two descriptions with different words and one identity
  compare equal through `OoConformance.SignatureDifference`, `ClassRaisingCovered` and `DescriptionClauses`; one word
  and two identities do not.
- **Every outermost unit has its entry** (slice 4, §7.2): over §17.2's corpus, each
  outermost unit except a prototype its group defines has exactly one host-entry class and one record, and a prototype
  and its definition whose externalized names differ only in case are one; every class and interface carries exactly
  one `[CobolUnit]` on its type, and the module's `Units` index lists the units in emission order.
- **The host entry is a caller:** every host-entry `Call` body consists of exactly the parts §4.3 lists —
  `EnsureRegistered` (definitions only), one `HostLanding` landing per formal and the alias grouping, one `CobolArg` per
  formal from the CALL lane's renderer, exactly one `ProgramTable.CallProgram`, a `finally` of `HostLanding` decodes
  and the RETURNING decode — with no `catch` clause, no `ICobolProgram` or `ProgramTable` member, no instance and no
  EC-name test; `Cancel` is one `ProgramTable.Cancel`; and its parameter types equal `HostSurface.TypeOf` of the
  recorded descriptions.
- **The door rules are one function:** every landing, alias and validity decision in emitted code is a `HostLanding`
  call (no inline range test); `HostLanding.Land` refuses every row of a loss fixture (high order, low order, sign, P
  positions, each binary capacity, string length, boolean characters) and accepts the exact boundary values; the
  validity decode agrees with `NumericImage.IsNumericImage` on a fixture of valid and invalid images per byte form.
- **Names**: for every LINKAGE root of the corpus (each
  compiled by its own golden, which a CS0102/CS0542/CS0111 in its entry classes fails) plus a collision fixture (a word
  twice in one record, words equal to the enclosing type, to `AsImage`/`FromImage`/`Equals`/`ToString`/`GetHashCode`,
  a program whose host class spells a formal's record type, a formal that spells another formal's record type,
  `F` beside `F-2`; `Call` and `Cancel` are reserved words and
  cannot be data-names), the internal and published record structs and the host class compile, every name is produced
  by `CsNames.Allocate`, and two compiles give the same names.
- **One renderer**: what a host entry's
  argument states for §2023:14.9.4.4 GR3d — its storage length and its description — is rendered by the CALL lane's
  `CallArgumentRenderer.Described`, from the builders a CALL argument's facts come from (`BoundaryFacts.ArgumentLength`,
  `ActivationDescriptions.Of`); the entry composes neither fact itself, and every described argument of the emitted
  fixture is in that renderer's form.
- **One registration set:** `__CobolModule.EnsureRegistered` is every module's only public registration member,
  `RegisterModule` is the only writer of the registration set, and a module carrying an already-registered outermost
  name, or an incompatible runtime version (another major, or a newer minor) or another call ABI, registers nothing.
- **The warning policy is mechanical:** a fixture provoking CS0435, CS0436 and CS0437 asserts each is reported as an
  error; a fixture provoking CS1718 (`IF B = B`, legal source) asserts a clean compile (§10.2).

### 17.4 Backend-independence
Slice 4, **landed (`RepositoryBackendIndependenceTests`)**. A fixture record set (the encoding fixtures,
the codec's program group, a class, an interface and their program) written (a) by `RepositoryAttributes`, built as nodes by `RepositoryAttributeNodes` and printed through
Roslyn and (b) by `MetadataBuilder` + the ECMA-335 custom-attribute encoders decodes equal; `Units` equals the record set.
What makes (b) a second backend rather than a second statement of the encoding: the writer has two layers, two classes. `RepositoryAttributes` (the compiler's, `Compiler/Backend`) has the
`…Attribute` / `…Attributes` members, which turn a record into `AttributeApplication` values (type, constructor arguments, named
arguments in order) and hold every rule of §6.2; `RepositoryAttributeNodes` builds those values as emit-tree attribute nodes, which the C# printer spells, and the
metadata writer encodes the same values. A `CilBackend` takes the first class as it is.

### 17.5 Trim and AOT tests
`WiseOwl.Cobol.Runtime` builds analyzer-clean. A caller is published trimmed with the probe switch ON and
a `TrimmerRootAssembly` item for each of `RuntimeFeatures.TrimmerRoots`, an untrimmed callee deployed beside it, the probe path runs out of process and
the CALL succeeds. A second publish with the switch OFF and no root is a HOST-COMPOSED application (§11.4): a .NET
host referencing the main program's assembly and the callee's, calling both `EnsureRegistered()` and then the main's
host entry; it is asserted analyzer-clean (no IL2026 at any CALL), and the main's COBOL CALL into the other assembly
succeeds; the same host without the callee's `EnsureRegistered()` gets EC-PROGRAM-NOT-FOUND naming the disabled
probe. A trimmed .NET host calling host entries is analyzer-clean.
**State:** the runtime's analyzer-cleanliness is a fact of every build of it (`IsTrimmable`,
`EnableTrimAnalyzer`, warnings as errors). The publishes themselves were measured by hand on the landing (a self-contained
trimmed host with the probe off and the runtime rooted: no trim warning, no `LoadFromAssemblyPath` left in the trimmed runtime,
and a CALL nothing registered reports the disabled probe; the probe on with `RuntimeFeatures.TrimmerRoots` rooted: an untrimmed callee beside the
application is located and runs; with the runtime alone rooted it is not, and the reason lists the assemblies to root). They are not automated, for two reasons: a `dotnet publish
-p:PublishTrimmed` restores the SDK-matched `Microsoft.NET.ILLink.Tasks` and runtime pack, which a host without network access
to NuGet does not have, and a host project that referenced an emitted
COBOL assembly would not compile if the assembly referenced `System.Private.CoreLib` (CS0012). The second does not apply: the backend compiles every program against the targeting pack's reference assemblies, which the compiler's build
deploys at `reference-assemblies/` (`AssemblyPackager.ReferenceAssemblyPaths`), and the host tests compile their host
against exactly that set.

### 17.6 Zero-cost-when-unused; 17.7 Determinism
As §16: no listing/open when the group answers every specifier (slice 7, with the resolver); two compiles →
byte-identical assemblies — formals and a host entry with its records (slice 4); an imported class, a skeleton, an
expansion assembly from two different expanding groups (slice 8).

---

## 18. Rejected alternatives

| Alternative | Why rejected |
|---|---|
| Bespoke JSON/binary repository file; separate signature database | a second artifact that can be missing/stale/mismatched; the CLR already ships a versioned, deterministic container with the assembly (owner decision) |
| The run-unit registry as the repository | no details at compile time; nothing to update or check |
| Documenting a determination only | §2023:8.13's two "shall provide" sentences |
| Loading entries with `Assembly.Load`/reflection | executes module initializers, pins one simple name per ALC (circ5), defeats trim analysis |
| A typed COBOL-to-COBOL activation (typed entry per program, a prototype interface per signature, typed cells as formals) | owner decision: COBOL-to-COBOL calls keep the existing `CobolArg` boundary; a typed door must re-establish every GR3 obligation and §2023:14.2.3 GR8 for every storage form on a second path beside the one that already has them, and the repository's job — compile-time information and checking — needs none of it |
| The host entry in a separate assembly per program or per signature | a second file to deploy, version and lose; two declarations of one signature (the entry's and the repository record's) that can disagree; the program's own assembly already carries the record |
| A public program class (or a public `ICobolProgram` instance) for hosts | bypasses the boundary: a second WORKING-STORAGE, no GR3 f), no INITIAL cancel, no contained-program construction — the reason program classes stay `internal` |
| Host BY REFERENCE parameters as cells (`ManagedPointer<T>`, `StrongBox<T>`) | not the .NET idiom for an in/out value; an image a host type cannot hold would still need a decision at the same point; `ref` plus `Unsafe.AreSame` gives one storage to the one aliasing a .NET caller can express (a variable passed twice) |
| A scaled numeric as its unscaled integer (`long` with an implied scale) | a host reading `1000` for 10.00 is a wrong answer waiting to happen; `decimal` is the .NET type of a scaled fixed-point value |
| COBOL's COMPUTE truncation at the host door (high-order refused, low-order and sign silently dropped) | owner decision: every loss is refused; a host site has no ON SIZE ERROR, and a silently narrowed amount is a wrong answer |
| Non-numeric write-back content as `CobolCallException` with EC-DATA-INCOMPATIBLE | the program completed normally, so no activation failed; it would add a name to `CarriedNames`; `FormatException` is the .NET exception for a text that does not parse as a number, and one rule serves BY REFERENCE and RETURNING |
| Decoding an invalid RETURNING image to a number | a REDEFINES alias can leave `[ABC      ]` in a numeric RETURNING item; returning `0` for it is a wrong answer (r7-brk) |
| One storage for one variable passed to formals of different descriptions | one storage cannot be both a `9(4)` and a `9(8)`; the last write-back would silently win (r7-brk) |
| A compile-time module reference so a COBOL main composes its callees under AOT | overrides §7.3 (a caller never references its callee's assembly) and binds a CALL by name to an assembly at compile time; owner decision: AOT is host-composed |
| Keeping `ProgramTable.CallProgram` / `ICobolProgram.Call` documented as a host API beside the entry | two host surfaces for one job (CLAUDE.md rule 4); owner decision retires it |
| Moving `ProgramTable` to a `CompilerServices` namespace to retire the untyped route | churns every emitted line and enforces nothing a public type does not already allow; the documentation, `[EditorBrowsable(Never)]` and the one-surface scan (§17.3) retire the route |
| A dotted namespace `Cobol.<simple name>` | `PAY.V2.dll` meets a type `V2` of `PAY.dll` (CS0434/CS0437 on legal source, r7-ns) |
| Including data-names or intermediate grouping in signature identity | §2023:13.7.3 SR2 asks the descriptions to match, and §2023:8.5.3.1's essential characteristics do not include names or grouping; pb1115's prototype and definition differ in both and are one signature |
| Fixing the emitter until the corpus compiles with zero Roslyn warnings | CS1718 is reported on legal `IF B = B` (r6-warn); a warning-free corpus is not reachable by emitter changes alone, and surfacing warnings would change every `.diag.txt` |
| COBOL1513 for a definition that differs from a prototype in another group | §2023:10.6.2 SR2/SR3 are scoped to one compilation group; across groups the standard asks for flagging (§2023:8.13 ¶4), which REPO-9 is |
| `modreq`/`modopt`; `CallConv*`/`UnmanagedCallersOnly`; CLR `[Optional]` | §3.3, §3.4, §3.5 |
| Recording the callee's words as identity | §6.4 |
| Refusing parameterized classes across assemblies | §2023:9.3.12 is core OO (DOC-A.1-138) |
| A warning for two independently expanded copies of one triple | ships a known §2023:9.3.12 violation (two CLR types for one class instance); D3 imports an existing expansion of the same key instead |
| Every expansion in its own assembly, in-group references included | the expansion would need the expanding group's NEW assembly, which does not exist while that group compiles |
| Comparing expansion assemblies by MVID or bytes | a rebuild by a later compiler changes both without changing the class; the `ExpansionKey` names what the expansion means |
| Refusing an expansion whose existing home references the expanding group | the CLR and Roslyn accept the reference cycle (circ), so importing it keeps one class instance without refusing legal source |
| A compile-time error for two entries of one name | §2023:8.3.2.2 is run-unit scoped; identical copies are normal |
| Extern aliases for imported types | a per-assembly namespace plus `global::` solves the same collision for .NET hosts too (two `__CobolModule`s) |
| The runtime's deterministic MVID as the version key | any rebuild of the runtime — a comment, a message — would strand every deployed callee; the `AssemblyVersion` major with `PublicApiAnalyzers` is the .NET rule and changes only when the surface or the ABI does |
| A hash of the callee in the caller; reversible file-name mangling; a source generator; emitter facts in the record | second compares, second mappings, a build step for what a test catches, backend dependence |

---

## 19. Decisions

**Decided (recorded so they are not re-asked):**
- **The repository is assembly metadata plus attributes** (owner, PB1099 Q3).
- **COBOL-to-COBOL activation is the existing boundary, unchanged** (owner decision, "option 1"); the repository
  supplies compile-time information and checking only (§4.2). Group-formal aliasing is the cell carrier's, and its managed
  slots carry the leaf values.
- **The .NET host surface: one generated public class per outermost program and function, in the program's own
  assembly, whose `Call` method is both the typed host entry and the repository anchor, with `Cancel` for a program**
  (§4.3, §4.4). Cost: one public class, its record structs and two methods per externalized unit; one landing and one
  decode per formal per host call.
- **Retire the untyped host path when the typed host entry lands** (owner decision): ONE host surface. The slice
  that lands the entry rewrites DOC-A.1-65/-116/-141/-167, rewrites `NonCobolActivatorReturnTests` onto the entries,
  makes `__CobolModule.Register` private and marks `ProgramTable` as the generated code's ABI (§4.4, §17.3). Cost: those rewrites; nothing is kept alive beside the entry.
- **AOT scope: host-composed only** (owner decision): with the probe switched off, the application's .NET host
  registers every COBOL assembly it composes through `__CobolModule.EnsureRegistered()`, the one registration member;
  the probe stays for dynamic CALLs when the switch is on; no compile-time module reference overrides §7.3 (§11.4,
  §15.5). Cost: a COBOL main cannot be published AOT by itself; its application is a .NET host of a few lines.
- **Host value loss: refuse every loss** (owner decision): high-order, low-order, sign, scale/P-position, binary
  capacity and character-length losses are all refused with `ArgumentOutOfRangeException` before activation; no
  silent narrowing at the host door (§4.3, r7-brk). Cost: a host that wants COMPUTE truncation does it itself.
- **D-R3 — the specifier's unit** (§8.3; owner decision for a function, one rule for every kind): the externalized name; the
  word when it misses and no literal is written (the one unit of the group or of the repository that declares it; several are
  refused, COBOL1508); whenever the externalized-name
  step and the word name different units, the externalized name, as GnuCOBOL 3.2.0 does for a function, with REPO-13 — in one
  group or across the repository.
- **Q4 — AS-literal comparison: the Annex C fold everywhere** (owner decision; DOC-A.1-68). **Q5 — a Format-1 `CALL "LIT"` does not consult the repository to warn on arity** (owner:
  no; a vendor extension under §2023:4.2.10). **Q6 — no second typed shape for groups** (owner decision: no;
  the published record struct with `AsImage`/`FromImage` serves the host).
- **R48 — a STOP RUN or terminating fatal condition under a .NET host ends the run unit only** (owner decision;
  DOC-A.1-167): the host entry's exception contract applies it at the outermost boundary (§4.3).
- **D1 — the default search space is the output directory** (§9.3): compile time and run time agree by default (the
  probe's directory). **D1 (data) — groups cross as record images** on the host surface.
- **D3 — one CLR type per expansion meaning** (§10.5): an expansion of the same name and `ExpansionKey` is imported,
  through an assembly reference cycle when it references the expanding group; otherwise a deterministic own assembly
  when its code references no class of the expanding group, the group's assembly when it does; a superseded key is a
  stale caller named by REPO-9. Cost: one small extra compilation and file per own-assembly expansion; the key and
  placement flag in the record.

**Determinations this design makes under the standard's own latitude** (each derived from the cited clause, none an
owner question): the host door's restrictions and its exception contract (§2023:14.2.3 GR13, §4.3); the one validity rule
for write-back and RETURNING, `FormatException` (§2023:8.8.4.4.4 GR3n, §4.3); one storage only for formals of one
description (§4.3); the forward-reference reading of SR14 — the output being produced is not repository information
(§8.2); the one-segment namespace (§4.5); the call-ABI version (§15.4).

**Determinations (none an owner question):**
- **(a) User-manual text.** The host chapter is `docs/manual/dotnet-interop.md`, and the repository chapter is its own page
  of `docs/manual/` (§9.4).
- **(b) A fault on the way to an activation is one of the CALL's own conditions** (§2023:14.9.4.4 GR3 b) / c), §2023:8.4.3.2.4
  GR6 b) / c)), as `docs/CONFORMANCE.md` DOC-A.1-14 and DOC-A.1-89 already determine them under CLAUDE.md rule 1
  (GR3 c)'s checked resources are the implementor's; GnuCOBOL's resolver sets EC-PROGRAM-NOT-FOUND for a module found
  but not loadable): a program whose code cannot be made available — no file, a file or dependency that does not load,
  a refused module, EVERY registrar fault, and a registered program whose class or dependency fails to load or
  initialize at instance creation — is not located, EC-PROGRAM-NOT-FOUND (EC-FUNCTION-NOT-FOUND) with its reason, so
  one missing assembly never gives a different condition depending on when the CLR loads it; EC-PROGRAM-RESOURCES
  stays where those rows put it, the activation's stack; never an escaping fatal of another kind (§11.2).
- **(c) Multi-unit repository tests are Wise Owl conformance cases** under `conformance-suite/wiseowl/cases`, through
  the suite's `build` field, run by the in-process runner (§17.1).
- **The type of a restricted program- or function-pointer stays its SIGNATURE** (§2023:13.18.60.4 GR25 / GR26):
  the record carries the full signature, and the class identity is a group-independent
  canonical key over the minimized signature graph rather than the classes being deleted (§6.4); a comparison "by identity" alone would regress GR25.
- **A CALL whose callee is compiled elsewhere describes its operands for §2023:14.9.4.4 GR3d** — §2023:12.3.8.4 GR10b as well as c), and the
  function twin (§4.2).
- **The schema's enums are the runtime's own persisted vocabulary**, structured values are flattened, nullability is
  presence, and a method's attributes sit on the carrier of the parameter triple (§6.2); `RepositoryIndex` and
  `RepositoryLocator` are runtime, `RepositoryReader` compiler (§7.4); a module of another schema version is another version (§6.6); every outermost unit publishes its entry (§7.2).

**Open:** none.

**T1 (transcription, for the spec-reconcile lane):** §2023:12.3.8.3 SR16a prints "the property literal-5" where the
specifier's literal is literal-4; §2023:12.3.8.4 GR11c is run into b)'s paragraph (cite.py reports 11) b)).

---

## 20. The sibling documents this design governs

- `docs/INTERPROGRAM_DESIGN.md`: the program-prototype resolution paragraph states that every prototype is resolved with a
  signature, from the group or from the repository, and checked at compile time (§8); the sibling-module probe paragraph
  states §11.2 (the registrar attribute, the one registration set, `EnsureRegistered` and the version and call-ABI
  refusal; the index, the locator, the feature switch, the host-composed run unit and the NOT-FOUND classification of load
  faults); the operand description of a CALL whose callee is compiled elsewhere is §4.2's; and the host entry is a caller
  of the D2 boundary (§4.3). Its D1 (the `ManagedPointer` accessor carrier) and D2 (`ICobolProgram`/`CobolArg` as the
  uniform ABI) stand as written.
- `docs/OO_DESIGN.md`: an `OoClassSymbol` may be imported (`Origin`); words are per-element (`RepositoryScope`);
  descriptors compare identities, and the run-time description's class facts are externalized names; a restricted
  program- or function-pointer's type is the canonical signature identity (§6.4); every emitted type lives in
  `Cobol.<assembly>` and foreign names are `global::`-qualified; parameterized definitions cross assemblies with D3's
  key-based reuse and placement rule (§10.5).
- `docs/rearchitecture/DESIGN-conformance-suite.md`: the `build` header field and the per-step file of `wiseowl/options/`
  (§17.1); the per-step file of `wiseowl/diagnostics/` serves the refusal cases.
- `docs/rearchitecture/DESIGN-codegen-backend.md` §2.0: `RoslynBackend` has `OutputKind`, per-compilation references,
  a temp-and-rename emit, the §10.2 warning policy and a second emission per own-assembly expansion; the
  `CilBackend` line is "(`System.Reflection.Metadata` → IL)"; every backend renders the `RepositoryRecord` (§3.9, §17.4).
- `docs/DESIGN.md` §0.5 (the row for this document) and §9/§10's condensed views (one sentence each pointing
  at §4/§8/§10 here); `docs/DOC_INDEX.md` (the row).
- `docs/CONFORMANCE.md` DOC-A.1-66/-67/-138/-161/-162: §9.4's text; DOC-A.1-68 unchanged. §3's **D-R3** bullet states §8.3's
  determination. DOC-A.1-14 and -89: their not-located
  determination covers a registered program whose code fails to load at instance creation, and a registrar fault reached
  through `EnsureRegistered()` (§11.2); their one checked resource, the stack, is unchanged. DOC-A.1-141: §9.4's text. DOC-A.1-65, -116 and -167: the host
  activates through the generated entry and composes a run unit through `EnsureRegistered()`.
- A strongly-typed group with a pointer or object leaf crosses as a cell area with managed slots, BY REFERENCE, BY CONTENT
  (a detached copy of the area) and RETURNING (a store into the receiver's area) alike, with no leaf vector on the program
  ABI.
- `docs/VERSION_CHANGE_REFERENCE.md`: the REPOSITORY rows' witnesses include §17.1's 85 arm.
- `src` XML remarks listed in §12's last row.

---

## 21. The pieces and their dependencies

Architecture-level only: which pieces of the design cannot be separated, in dependency order. Each piece lands once the
pieces it depends on have landed, and carries the sibling-document corrections its change makes true
(CLAUDE.md rule 6). Work items are `kb/Work/` notes (CLAUDE.md rule 8); the REPO-n codes are allocated with
`session_probe.py`'s next free code by the piece that first reports them (§14). The dependency graph has no cycle: 1, 2
and 6 stand alone; 3 needs 1, 2 and the boundary's cell carrier; 4 needs 3; 5 needs 4; 7 needs 4, 5 and 6; 8 needs 7. A
piece that finds this list incomplete makes the restructuring and corrects the list (CLAUDE.md rule 5).

1. **Namespace, registration and the version guard.** `CsNames.ModuleNamespaceOf`;
   `RepositoryAttributes.ModuleAttribute` (built as a node by `RepositoryAttributeNodes`) / `ProgramTable.RegisterModule`; `ModuleRegistrarEmitter.EmitModuleRegistrar`; `RuntimeAbi`
   (`Version`, `CallAbi`, `Skew`); `WiseOwl.Cobol.Runtime.Repository.CobolRepositoryAttribute`; `ProgramTable.RegisterModule`
   and the attribute-reading `ProbeSiblingModule` (over the locator), whose failure reasons the not-found messages carry;
   the tests `ModuleRegistrationTests` and `ModuleRegistrationHostTests`. The shape: the one-segment `namespace Cobol.<S>` and `global::` on every emitted type;
   `[assembly: CobolRepository(schema, runtimeVersion, callAbi, Registrar)]`; `__CobolModule.EnsureRegistered()` as the
   module's one public registration member, `Register` private; `ProgramTable.RegisterModule(registrar, runtimeVersion,
   callAbi, register)` with the version refusal and the staged duplicate-name refusal; `ProbeSiblingModule` reading
   `Registrar` from the loaded assembly's attribute and invoking `EnsureRegistered` (a sibling CALL never meets a
   registrar it cannot find), its catch including `FileNotFoundException`; the runtime project's `AssemblyVersion`,
   `RuntimeAbi.Version`, `RuntimeAbi.CallAbi`. No prerequisite.
2. **The one name allocator.** `CsNames.Allocate` with seeded scopes is the allocator at every caller (the class-level
   roots through `CsNameScope.ProgramClass()`, a group's members through `DataItem.AddMember`); the collision fixture
   `conformance-suite/cases/_unassigned/pb2093_member_names_like_generated_members` (subordinates named `AsImage`,
   `Equals`, `ToString`, `F` beside `F` and `F-2`, a record named `CloseFiles`, and a TYPE clone of a type with such
   members) compiles and runs. The published scopes of piece 3 reuse
   the allocator with their own seeds.
3. **The host entry and the one host surface.** The runtime boundary: `ProgramTable.CallProgram`/`Cancel` take
   `string? callerPath`, the null arm `ProgramTable.CallFromHost` is the outermost boundary, `RunUnit.EndForHost` performs
   the §2023:14.6.11 actions and replaces the host's ambient run unit, and `RunUnitEndedException(ExitStatus, Abnormal)`
   is the run-unit-ended result, witnessed by `HostRunUnitEndingTests`. The door rules and the type table: `HostLanding`
   in the runtime, witnessed by `HostLandingTests` on §17.3's loss and validity fixtures, and `HostSurface.TypeOf(DataItem)`
   in the binder's model, witnessed by `HostSurfaceTests`; `TypeOf` is keyed on the bound description, not on §6.1's
   `DescriptionRecord`, because §6.3's decoder binds a record into a throw-away forest of `DataItem`s, so the schema's
   producer of that input re-keys nothing. `HostEntryEmitter` emits `Call` and `Cancel` for every outermost unit, witnessed
   by the host harness `HostEntryTests`. A GROUP formal or RETURNING item is its
   published record struct (`PublishedRecordEmitter`, §4.3) for every group whose members the record image holds: an
   OCCURS DEPENDING ON table (an array of the DEPENDING ON value's entries, `HostLanding.LandedOccurrences`/`TryOccurrences`,
   witnessed by `HostEntryTests`' OCCURS DEPENDING Fact), a strongly-typed group holding pointer or object-reference members
   (the CALL lane's cell area, `PublishedRecordShape.HoldsSlots`, witnessed by the pointer Fact), a variable-length group
   (the CALL lane's variable-length carrier, `PublishedRecordEmitter.EmitVar`, witnessed by `HostEntryTests`'
   variable-length Fact), and a group holding both a variable-length component
   and a reference (the description's own cell area). A group with no main program is a
   library (`ModuleRegistrarEmitter.MainUnit` null: `OutputKind.DynamicallyLinkedLibrary`, no `Main`, no
   `runtimeconfig.json`, §7.2; witnessed in `HostEntryTests`). There is no untyped host route: every host test calls the
   generated entries, and DOC-A.1-65/-116/-141/-167 describe the entry. `HostEntryEmitter` renders
   over the CALL lane's renderer; the host harness (§17.1) runs on Linux too; the snapshots carry the host-entry classes.
   Docs: the manual's "Calling a Wise Owl COBOL program from .NET" (`docs/manual/dotnet-interop.md`); INTERPROGRAM (the host
   entry as a caller of D2, the outermost host arm); codegen-backend (`OutputKind`). Depends on 1, on 2 (the published
   names), and on the boundary's cell carrier, whose managed slots carry the strongly-typed groups with pointer or object
   leaves, so every program has a complete host entry.
4. **The schema, the renderer, the reader.** In the runtime: the attribute family of §6.2 and its persisted enum
   vocabulary (rule 1), `CobolRepositoryAttribute` at the current schema version (§6.6) with `Units`, `HasSignatures`, `CompilerVersion`,
   `Edition` (§6.6), and `RepositoryIndex` (the prefetched header, `Units` and `AssemblyRef` read, with §15.2's read caps as
   typed outcomes; §7.4), public with `[EditorBrowsable(Never)]`. In the
   compiler: `RepositoryRecord` (§6.1, in the persisted vocabulary) with `RepositoryRecord.Of(BoundUnit)` and its inverse
   into the throw-away `DataItem` forest (§6.3), the `RepositoryVocabulary` translation, `RepositoryAttributes` and `RepositoryAttributeNodes`
   on host entries (the `Call` parameters and return value, §6.2 anchoring) and on OO
   classes, their factory types, methods (the carrier of the parameter triple), accessors and interfaces, and
   `RepositoryReader` (§7.4's compiler half), whose failures are typed outcomes (REPO-3/-4/-5/-7's conditions, §14). The
   restricted-pointer and object-reference records of §6.4 (the decoder rebuilds `DataItem.RestrictedPrototype` with a
   `PrototypeOrigin` per row, so a decoded pointer may contain what its decoded signature allows). The entry units
   (`RepositoryPublication.EntryUnitsOf`, `BoundCompilation.EntryUnits`) pair by `ExternalizedNames.Same`; a `Renders`
   refusal is an internal error (§7.2). `--repository-update on|off` (`Options.RepositoryUpdate`,
   `EditionContext.RepositoryUpdate`, `BoundCompilation.PublishesSignatures`; `HasSignatures`). Tests: §17.2's corpus
   enumeration, round-trip (the normalized invariant), parameter types = `HostSurface.TypeOf` of the decoded descriptions,
   perturbation (data-names inert, `TypeName` compared), SR2-pair, the vocabulary and encoding Facts, the
   every-unit-has-its-entry Fact (§17.3), §17.4's backend-independence fixture, §17.7's
   byte-identical records. Docs: codegen-backend (`RepositoryRecord`, the `CilBackend` line); this design's §12 rows.
   Depends on 3 (a program's record is anchored on its host entry). `CompileState` belongs to piece 8: a
   skeleton is their only carrier.
5. **The locator and the run-time probe.** `RepositoryLocator` over `RepositoryIndex` (named file, directory index with
   word rows, collisions, the schema-version check, §15.2's file-size skip and directory rules); `ProbeSiblingModule` over
   it (§11.2's snippet); the per-kind `CallName` dictionary; the feature switch, the disabled-probe reason and the trim/AOT
   tests including the host-composed application (`IsTrimmable`, §15.5); determination (b) of §19: a registrar fault
   reached through a host's or the emitted `Main`'s `EnsureRegistered()` is EC-PROGRAM-NOT-FOUND with its reason, and so is
   a registered program whose class or a dependency cannot be loaded or initialized at `n.Factory(…)` (DOC-A.1-14 / -89's
   determination covers the case, a witness for each); the multi-unit case shape of §17.1 (`build`, the per-step option
   key; the in-process runner) and the run-time cases of §17.1. Docs: INTERPROGRAM's probe paragraph (index-based); the
   manual's trimmed/AOT paragraph. Depends on 4 (the `Units` index and `RepositoryIndex`) and, through it, 3 (the composed
   application activates its main through a host entry).
6. **The group provider.** Inside the group tables: externalized-name keys and source order for GR10/GR11 a)/b), the word
   → definition map, D-R3 step 2's group arm and step 3's in-group REPO-13 (COBOL2969), with their goldens. The order-blind
   tables are `GroupRepositoryProvider`'s one `Find`. The corpus programs that name a later program definition with no
   prototype (§8.2's list) carry a prototype of the callee, so no golden depends on an order-blind table or on a
   null-signature arm. No prerequisite (no repository is consulted).
7. **The resolver and the metadata provider.** `RepositoryResolver` over the group and metadata providers with §8.0's
   interface (`GroupRepositoryProvider`, D-R3 written once), `ResolveRepositorySpecifiers` (not a pass of its own, §12's row); there is no
   null-signature state (§6.4, §12), because every prototype resolves with a signature or draws REPO-1. The resolver over
   the group provider (§8.0), the `CalleeSignatureKnown` / `CalleeCompiledHere` split (§4.2), the canonical signature
   identity (`PrototypeSignatures.Identity`, a hash of the signature's key) and the
   dynamic-length structure's definition key (§6.4) sit under one call-ABI bump and one runtime-major bump. `RepositoryIndexCache` (`Binding/Repository/RepositoryIndexCache.cs`, with its two readers `ImportedOoSymbols` and `ExpansionFileInspector` beside it) joins the resolver's
   providers after the group's, over `RepositorySearchSpace` (the driver's `--repository` directories, else the output
   directory, then `--reference` files; the output is never resolved against, `RepositoryLocator.Find(…, excluding)`).
   REPO-1 … -12 are COBOL5962 … COBOL5972 (§14), REPO-1 reported by `RepositoryResolver.ReportUnanswered`, each REPO code
   reported only by a compilation that READS an entry. `--repository` / `--reference` / `--repository-check` and
   `RepositoryCheck` (§9.2; REPO-9 by `PrototypeSignatures.Same` over the decoded record); §7.5's file protocol
   (`OutputFileProtocol`); §17.6's zero-cost test
   (`ExternalRepositoryResolutionTests.AGroupThatAnswersEverySpecifier_ReadsNoRepository`, over
   `CompilationInputs.ReadsRepository`, which also keeps a repository-reading compilation out of the compiled-program
   cache); §17.1's multi-unit cases (`pb3677_format1_sdidi_expression` / `_function_value`: a definition's build;
   `pb2103_structure_compared_by_definition`: the stale caller) and `ExternalRepositoryResolutionTests` for the layouts and
   damaged files no manifest case states. REPO-4 (a damaged record and a damaged index), REPO-5, -7 and -12 are
   `ExternalRepositoryResolutionTests` Facts over a same-length byte patch of a compiled library
   (`RuntimeVersionSkew.Patch`, `RenameNamedArgument`, `RedirectRedefinition`, `BreakIndexRow`); the cross-repository
   REPO-13, the word reaching a later-compiled unit, the pb1115 split and an 85 program called through a prototype are
   `wiseowl/cases/12.3.8-REPOSITORY/pb2103_*`. A corpus case names a definition that follows the paragraph only through a
   prototype ahead or the callee as a build step (SR14 / SR10). Docs: INTERPROGRAM's prototype paragraph, SR20/SR22 note and
   the operand description; OO_DESIGN's restricted-pointer sentence; CONFORMANCE DOC-A.1-66/-67 and §3's D-R3 bullet; the
   manual's page `docs/manual/separately-compiled-units.md`; DESIGN §0.5/§9/§10 and DOC_INDEX rows. Depends on 4, 5 and 6.
8. **OO across assemblies, in two steps.** First `Origin` on `OoClassSymbol`, `RepositoryScope`, class import,
   `ObjectRefDescriptor.Target` and the run-time description's class facts as externalized names (§6.4), REPO-6 and REPO-11's
   class arms, `BackendOptions.RepositoryReferences` and the §10.2 warning escalation; then interfaces, properties,
   skeletons with `CompileState` (§6.1), the `ExpansionKey`, import by key (with
   the reference cycle), the two placements with the second emission, and stale-expansion REPO-9 over the `AssemblyRef`
   scan (`RepositoryIndex`); §17.7's OO arms. §10.5 records the shape. Docs: OO design (import, identity, D3); CONFORMANCE
   DOC-A.1-138/-161/-162; codegen-backend (the expansion emission). Depends on 7.
