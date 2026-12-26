// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ WHICH STATEMENTS NO CONTROL FLOW REACHES BY FALLING THROUGH: those that follow an unconditional STOP RUN or GOBACK in their paragraph (kb/Work PB6834 decision 11).
/// <see cref="CilPdbTests"/> excuses by it the sequence point such a statement has in a CIL image and lacks in the Roslyn
/// image (Roslyn drops the code after the throw that ends the run unit; the CIL lowering emits it).
/// </summary>
internal static class StatementReachability
{
    /// <summary>Every bound program of <paramref name="program"/> whose paragraphs hold statements: units, and each class unit's object and factory halves.</summary>
    internal static IEnumerable<BoundProgram> Programs(BoundCompilation program)
    {
        foreach (BoundUnit unit in program.Units) yield return unit.Bound;
        foreach (OoClassUnit cls in program.ClassUnits)
        {
            yield return cls.Bound;
            yield return cls.FactoryBound;
        }
    }

    /// <summary>Each top-level statement of <paramref name="bound"/>'s paragraphs, in order, with whether an unconditional STOP RUN or GOBACK precedes it in its paragraph.</summary>
    internal static IEnumerable<(BoundStatement Statement, bool AfterUnconditionalEnd)> Of(BoundProgram bound)
    {
        foreach (BoundParagraph paragraph in bound.Paragraphs)
        {
            bool ended = false;
            foreach (BoundStatement statement in paragraph.Statements)
            {
                yield return (statement, ended);
                ended |= statement is BoundStop or BoundGoback;
            }
        }
    }
}
