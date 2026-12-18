// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The kind of one operation of a migration-hatch recording (<see cref="UnconvertedStatements"/>, <see cref="UnconvertedExpr"/>, <see cref="UnconvertedMembers"/>):
/// the text a producer that is not converted yet renders, which the C# printer replays and the switchover deletes.</summary>
public enum RecordedKind : byte
{
    /// <summary>An indentation step.</summary>
    Indent,
    /// <summary>An outdentation step.</summary>
    Outdent,
    /// <summary>A line: <see cref="RecordedOperation.Text"/> is the line.</summary>
    Line,
    /// <summary>The line mapping hides unmapped lines: <see cref="RecordedOperation.Text"/> is the document root, or null.</summary>
    HideUnmappedLines,
    /// <summary>A statement's mapping begins: <see cref="RecordedOperation.Span"/> is where the statement is written.</summary>
    BeginStatement,
    /// <summary>The innermost statement's mapping ends.</summary>
    EndStatement,
    /// <summary>A converted statement: <see cref="RecordedOperation.Node"/> is a converted statement the printer prints where the recording stands.</summary>
    Statement,
    /// <summary>A converted member: <see cref="RecordedOperation.Member"/> is a converted member of the type the recording declares.</summary>
    Member,
}

/// <summary>One operation of a migration-hatch recording, in order.</summary>
/// <param name="Kind">Which call.</param>
/// <param name="Text">The line (<see cref="RecordedKind.Line"/>) or the document root (<see cref="RecordedKind.HideUnmappedLines"/>).</param>
/// <param name="Span">The statement's place (<see cref="RecordedKind.BeginStatement"/>).</param>
/// <param name="Holes">The converted nodes a <see cref="RecordedKind.Line"/>'s text stands for: the marker numbered n in the text is hole n (<see cref="EmitHole"/>); default when none.</param>
/// <param name="Node">The converted statement of a <see cref="RecordedKind.Statement"/>.</param>
/// <param name="Member">The converted member of a <see cref="RecordedKind.Member"/>.</param>
/// <param name="Family">The construct family of the statement a <see cref="RecordedKind.BeginStatement"/> begins.</param>
public readonly record struct RecordedOperation(RecordedKind Kind, string? Text = null, StatementSpan? Span = null, ImmutableArray<EmitNode> Holes = default,
    EmitStmt? Node = null, EmitMember? Member = null, EmitFamily Family = EmitFamily.None);
