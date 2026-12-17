// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE LOWERING'S RESULT, the root of the emit tree every back end prints (docs/rearchitecture/DESIGN-emit-tree.md): the bound
/// compilation lowered ONCE. <see cref="Declaration"/> holds the module's declarations as nodes and <see cref="Units"/> hold the rest, one per emitted unit, each a value
/// the program shell's builder states (<c>ProgramEmitter.Emit</c>, kb/Work PB6980). A unit whose emitters still write text through the <see cref="CodeWriter"/> (the
/// migration hatch) has that text as its <see cref="EmitUnit.Body"/>, an <see cref="UnconvertedStatements"/> or a block of them, which only the C# printer prints and which
/// no other back end admits. A unit leaves the hatch as its family's builders make nodes instead (kb/Work PB6838 decision 7).
/// </summary>
/// <param name="Units">The units in the order the program is written: each interface, class and skeleton, each program class, the host entries, the module trailer and
/// the atom table.</param>
/// <param name="Declaration">The module's declarations.</param>
/// <param name="OoTypes">The object classes and interfaces a node may name as a <see cref="ModuleType"/> that are no <see cref="TypeDecl"/> of this module: the classes and interfaces imported from another assembly (<c>BoundCompilation.Imported</c>) with an imported class's copy types, and an expansion written
/// apart, by the local name it is imported under (the module's own class halves, class interfaces and skeletons are its TypeDecls), as an object reference's type or a host entry's formal names them. Each is a reference type the tree states nothing more of; the
/// checker resolves the name and no other rule. Plan r2 P3 declares the module's own and names an imported one by its assembly, and deletes this.</param>
/// <param name="TextRecords">The record structs the data emitter still declares as text (<c>RecordStructEmitter</c>), each named as a <see cref="ModuleType"/> by its simple
/// name inside the program class that declares it: a converted statement that names one stands outside every recording once its sentence is nodes, and the
/// checker resolves the name and no other rule. It empties as the data families declare their records as <see cref="TypeDecl"/>s.</param>
public sealed record EmitModule(IReadOnlyList<EmitUnit> Units, ModuleDecl Declaration, ImmutableArray<string> OoTypes = default, ImmutableArray<string> TextRecords = default);

/// <summary>One emitted unit of an <see cref="EmitModule"/>.</summary>
/// <param name="Name">What the unit is, for a reader of a recording or a refusal: <c>interface X</c>, <c>class X</c>, <c>skeleton X</c>, <c>program X</c>,
/// <c>host entries</c>, <c>module trailer</c>, <c>group atoms</c> (a fragment a test prints alone names its own).</param>
/// <param name="Body">The code the unit leaves at the module's top level: its producer's run of text (<see cref="UnconvertedStatements"/>), a <see cref="Block"/> of such runs (a class's type halves), or the empty block of a unit that only declares its <paramref name="Types"/>, the one body the IL printer prints.</param>
/// <param name="SelfType">The qualified name of the type whose body the unit's code stands in, or null for a unit that stands in none (the module header and trailer): the context a
/// converted node's C# is spelled in, where a static field of that type is its bare name. The program class's units name it until the program shell converts and the declarations
/// state the context themselves (PB6838 P2).</param>
/// <param name="Types">The qualified names of the module's declared types (<see cref="ModuleDecl.Types"/>, a top-level one by its name) the unit prints AFTER its body, in this order: a
/// converted family's declarations stand in the unit that holds the text around them, so the program is written in the order it always was. Default for a unit
/// that prints none.</param>
public sealed record EmitUnit(string Name, EmitStmt Body, string? SelfType = null, ImmutableArray<string> Types = default);
