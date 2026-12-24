// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Where the source writes an operand: the position a rule asked about the operand after it is bound reports at
/// (<see cref="WrittenPositions"/>).
/// <para>⛔ IT IS NO PART OF WHAT THE NODE IS. Every value equals every other, so the records that carry one keep comparing by what they
/// denote: two references to one item are equal wherever they are written. A <c>with</c> copy keeps it, so an operand rewritten on its way
/// to the statement node keeps the place it was written at.</para></summary>
public readonly struct WrittenAt(DiagnosticCursor cursor) : IEquatable<WrittenAt>
{
    /// <summary>The operand's first token; unset for a node the compiler made.</summary>
    public DiagnosticCursor Cursor { get; } = cursor;

    /// <inheritdoc />
    public bool Equals(WrittenAt other) => true;

    /// <inheritdoc />
    public override bool Equals(object? obj) => obj is WrittenAt;

    /// <inheritdoc />
    public override int GetHashCode() => 0;

    /// <summary>Always true (<see cref="WrittenAt"/>).</summary>
    public static bool operator ==(WrittenAt left, WrittenAt right) => left.Equals(right);

    /// <summary>Always false (<see cref="WrittenAt"/>).</summary>
    public static bool operator !=(WrittenAt left, WrittenAt right) => !left.Equals(right);
}
