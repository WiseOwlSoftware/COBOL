// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// Where a compiler directive and the words of its operand stand in the source. A report about the directive as a whole stands at its
/// indicator (<see cref="At"/>); a report about a word of the operand stands at that word, named by its place in the operand
/// (<see cref="OperandWord"/>) or, by a stage that holds the word and not its place, by its spelling (<see cref="Word"/>). It is the
/// directive stages' half of the rule every report follows: it takes its position from the operand it is about (kb/Work PB9225).
/// </summary>
/// <param name="at">Where the directive's indicator stands.</param>
/// <param name="directive">The parsed directive line.</param>
/// <param name="locate">The source position a number of columns after the indicator; null when only the directive's own position is
/// known, and every report then stands there.</param>
public sealed class DirectivePosition(SourceLocation at, CompilerDirectiveLine directive = default, Func<int, SourceLocation>? locate = null)
{
    /// <summary>The position of the directive: its indicator.</summary>
    public SourceLocation At { get; } = at;

    /// <summary>The position of word <paramref name="index"/> (0-based, as <see cref="CobolSpace.SplitSpaces"/> counts them) of the
    /// operand; the directive's own when the operand has no such word.</summary>
    public SourceLocation OperandWord(int index)
    {
        if (locate is null) return At;
        string operand = directive.Operand;
        for (int i = 0; i < operand.Length; i++)
            if (!CobolSpace.IsSeparator(operand[i]) && (i == 0 || CobolSpace.IsSeparator(operand[i - 1])) && index-- == 0)
                return locate(directive.OperandOffset + i);
        return At;
    }

    /// <summary>The position of the first word of the operand spelled <paramref name="written"/>; null when none is.</summary>
    public SourceLocation? Word(string written)
    {
        if (locate is null) return null;
        string operand = directive.Operand;
        for (int i = 0; i < operand.Length && (i = operand.IndexOf(written, i, StringComparison.OrdinalIgnoreCase)) >= 0; i++)
            if ((i == 0 || !IsOfWord(operand[i - 1])) && (i + written.Length == operand.Length || !IsOfWord(operand[i + written.Length])))
                return locate(directive.OperandOffset + i);
        return null;

        static bool IsOfWord(char c) => char.IsLetterOrDigit(c) || c is '-' or '_';
    }

    /// <summary>A sink for the reports of <see cref="CompilerDirectiveCatalog.CheckOperand"/>, whose cursor names a word of the operand
    /// by its 1-based number as the column, or the directive when it is unset.</summary>
    internal BagSink OperandSink(DiagnosticBag bag) => new(bag, (_, word) => word > 0 ? OperandWord(word - 1) : At);
}
