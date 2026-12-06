// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE LOWERING'S RESULT, the root of the emit tree every back end prints (kb/Work PB6838, PB6839; the plan's §1, §2.5): the
/// bound compilation lowered ONCE, as one <see cref="EmitUnit"/> per emitted unit. While the emitters still write text through
/// the <see cref="CSharpRecorder"/> (the migration hatch), every unit holds its whole program as <see cref="UnconvertedStatements"/>,
/// which only the C# printer prints and which no other back end admits. A unit leaves the hatch as its family's builders make nodes
/// instead (kb/Work PB6838 decision 7).
/// </summary>
/// <param name="Units">The units in the order the program is written: the module header, each interface, class and program class, the
/// host entries and the module trailer.</param>
public sealed record EmitModule(IReadOnlyList<EmitUnit> Units);

/// <summary>One emitted unit of an <see cref="EmitModule"/>.</summary>
/// <param name="Name">What the unit is, for a reader of a recording or a refusal: <c>module</c>, <c>interface X</c>, <c>class X</c>,
/// <c>skeleton X</c>, <c>program X</c>, <c>host entries</c>, <c>module trailer</c>.</param>
/// <param name="Statements">The unit as the recording of its emitters' writer calls.</param>
public sealed record EmitUnit(string Name, UnconvertedStatements Statements);

/// <summary>
/// ⛔ THE MIGRATION HATCH (kb/Work PB6838 decision 7): the recording of an unconverted emitter's <see cref="CSharpRecorder"/> calls,
/// replayed verbatim by the C# printer. The CIL back ends never admit it. The set of members allowed to make one only shrinks
/// (<c>UnconvertedCSharpRatchetDriftTests</c>); the type is deleted when the set is empty.
/// </summary>
/// <param name="Operations">The calls, in the order they were made.</param>
public sealed record UnconvertedStatements(IReadOnlyList<RecordedOperation> Operations);
