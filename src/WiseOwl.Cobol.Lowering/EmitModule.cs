// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE LOWERING'S RESULT, the root of the emit tree every back end prints (kb/Work PB6838, PB6839, PB6848; docs/rearchitecture/DESIGN-emit-tree.md): the bound
/// compilation lowered ONCE. <see cref="Declaration"/> holds the module's declarations as nodes (empty until the program shell converts, PB6838 package P2) and
/// <see cref="Units"/> hold the rest, one per emitted unit. While the emitters still write text through the <see cref="CodeWriter"/> (the migration hatch), every unit's
/// <see cref="EmitUnit.Body"/> is one <see cref="UnconvertedStatements"/>, which only the C# printer prints and which no other back end admits. A unit leaves the hatch as its
/// family's builders make nodes instead (kb/Work PB6838 decision 7).
/// </summary>
/// <param name="Units">The units in the order the program is written: the module header, each interface, class and program class, the
/// host entries and the module trailer.</param>
/// <param name="Declaration">The module's declarations.</param>
/// <param name="OoTypes">The object classes and interfaces a node may name as a <see cref="ModuleType"/> that are no <see cref="TypeDecl"/> of this module (kb/Work PB6912,
/// PB6927): the compilation's own classes, interfaces and published skeletons, which the OO emitter writes as text, and those it imported from another assembly
/// (<c>BoundCompilation.Imported</c>), as an object reference's type or a host entry's formal names them. Each is a reference type the tree states nothing more of; the
/// checker resolves the name and no other rule. Plan r2 P3 declares the module's own and names an imported one by its assembly, and deletes this.</param>
/// <param name="TextRecords">The record structs the data emitter still declares as text (<c>RecordStructEmitter</c>), each named as a <see cref="ModuleType"/> by its simple
/// name inside the program class that declares it (kb/Work PB6939): a converted statement that names one stands outside every recording once its sentence is nodes, and the
/// checker resolves the name and no other rule. It empties as the data families declare their records as <see cref="TypeDecl"/>s.</param>
public sealed record EmitModule(IReadOnlyList<EmitUnit> Units, ModuleDecl Declaration, ImmutableArray<string> OoTypes = default, ImmutableArray<string> TextRecords = default);

/// <summary>One emitted unit of an <see cref="EmitModule"/>.</summary>
/// <param name="Name">What the unit is, for a reader of a recording or a refusal: <c>module</c>, <c>interface X</c>, <c>class X</c>,
/// <c>skeleton X</c>, <c>program X</c>, <c>host entries</c>, <c>module trailer</c>.</param>
/// <param name="Body">The unit's statements: an <see cref="UnconvertedStatements"/> while its emitters write text.</param>
/// <param name="SelfType">The qualified name of the type whose body the unit's code stands in, or null for a unit that stands in none (the module header and trailer): the context a
/// converted node's C# is spelled in, where a static field of that type is its bare name. The program class's units name it until the program shell converts and the declarations
/// state the context themselves (kb/Work PB6863, PB6838 P2).</param>
/// <param name="Types">The qualified names of the module's declared types (<see cref="ModuleDecl.Types"/>, a top-level one by its name) the unit prints AFTER its body, in this order: a
/// converted family's declarations stand in the unit that holds the text around them, so the program is written in the order it always was (kb/Work PB6879). Default for a unit
/// that prints none.</param>
public sealed record EmitUnit(string Name, EmitStmt Body, string? SelfType = null, ImmutableArray<string> Types = default);
