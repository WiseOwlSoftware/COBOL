// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE LOWERING'S RESULT, the root of the emit tree every back end prints (docs/rearchitecture/DESIGN-emit-tree.md): the bound
/// compilation lowered ONCE. <see cref="Declaration"/> holds the module's declarations as nodes and <see cref="Units"/> hold the rest, one per emitted unit, each a value
/// the program shell's builder states (<c>ProgramEmitter.Emit</c>, kb/Work PB6980): its declared types, and an empty body at the module's top level.
/// </summary>
/// <param name="Units">The units in the order the program is written: each interface, class and skeleton, each program class, the host entries, the module trailer and
/// the atom table.</param>
/// <param name="Declaration">The module's declarations.</param>
/// <param name="OoTypes">The object classes and interfaces a node may name as a <see cref="ModuleType"/> that are no <see cref="TypeDecl"/> of this module, each with the metadata
/// identity of the type it names in another assembly (<see cref="OoType"/>): the classes and interfaces imported from another assembly (<c>BoundCompilation.Imported</c>) with an
/// imported class's copy types, and an expansion written apart, by the local name it is imported under (the module's own class halves, class interfaces and skeletons are its
/// TypeDecls), as an object reference's type, a base class, a host entry's formal or a call's declaring type names them. The C# printer spells the name, which Roslyn resolves
/// against the referenced assemblies; the IL emitter references the type by its identity and reads its members from that assembly's metadata.</param>
public sealed record EmitModule(IReadOnlyList<EmitUnit> Units, ModuleDecl Declaration, ImmutableArray<OoType> OoTypes = default);

/// <summary>An object class or interface of another assembly that the tree names as a <see cref="ModuleType"/> (<see cref="EmitModule.OoTypes"/>; DESIGN-external-repository
/// §10.1, §10.2).</summary>
/// <param name="Name">The qualified name a <see cref="ModuleType"/> states it by.</param>
/// <param name="Home">Its metadata identity: the simple name of the assembly that declares it, its namespace there and its type name.</param>
public sealed record OoType(string Name, TypeRef Home);

/// <summary>One emitted unit of an <see cref="EmitModule"/>.</summary>
/// <param name="Name">What the unit is, for a reader of a recording or a refusal: <c>interface X</c>, <c>class X</c>, <c>skeleton X</c>, <c>program X</c>,
/// <c>host entries</c>, <c>module trailer</c>, <c>group atoms</c> (a fragment a test prints alone names its own).</param>
/// <param name="Body">The code the unit leaves at the module's top level: the empty block of a unit that only declares its <paramref name="Types"/>, the one body the IL emitter emits (a fragment a test prints alone may hold the statements it prints).</param>
/// <param name="SelfType">The qualified name of the type whose body the unit's code stands in, or null for a unit that stands in none (the module header and trailer): the context a
/// converted node's C# is spelled in, where a static field of that type is its bare name. The program class's units name it until the program shell converts and the declarations
/// state the context themselves (PB6838 P2).</param>
/// <param name="Types">The qualified names of the module's declared types (<see cref="ModuleDecl.Types"/>, a top-level one by its name) the unit prints AFTER its body, in this order: a
/// converted family's declarations stand in the unit that holds the text around them, so the program is written in the order it always was. Default for a unit
/// that prints none.</param>
public sealed record EmitUnit(string Name, EmitStmt Body, string? SelfType = null, ImmutableArray<string> Types = default);
