// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>A COPY or REPLACE statement whose separator period has not been read yet.</summary>
/// <param name="Keyword">COPY or REPLACE.</param>
/// <param name="Begins">The line its keyword is written on.</param>
internal sealed record OpenStatement(string Keyword, SourceOrigin Begins)
{
    /// <summary>The line of the pseudo-text delimiter that opened the pseudo-text the text read so far ends inside; null outside
    /// pseudo-text. §2023:7.2.3.3 SR10 and §2023:7.2.4.3 SR10 bar a directive line from it.</summary>
    public SourceOrigin? PseudoTextOpens { get; set; }

    /// <summary>Whether a directive line inside the statement has been reported: the fault is the statement's, and is told once.</summary>
    public bool Reported { get; set; }
}

/// <summary>Says which COPY or REPLACE statement the text read so far ends inside: the question of each compiler directive line,
/// which may not stand "within a source text manipulation statement" (§2023:7.3.3 SR8b). A statement ends at its separator period
/// (§2023:7.2.3.4 GR6; both general formats of §2023:7.2.4.2 end with their period), and a period inside pseudo-text is a text-word of
/// the operand and ends nothing, so the walk is the statements' own: the same <see cref="TextWordScanner"/> words, a statement
/// opened by the keyword <see cref="StatementCursor.FindStatementKeyword"/> finds, the pseudo-text delimiters toggling. No text-word
/// crosses a line end, so the text is read a line at a time and each line once.</summary>
internal sealed class OpenStatementReader(EditionInfo edition)
{
    /// <summary>The statement the text read so far ends inside, or null when every statement it starts is finished.</summary>
    public OpenStatement? Open { get; private set; }

    /// <summary>Read the next line of the text.</summary>
    public void Read(string line, LineOrigin origin)
    {
        int pos = 0;
        while (TextWordScanner.TryNext(line, ref pos, out var word, edition.HasCompilerDirectives))
        {
            if (Open is null)
            {
                if (word.IsWord("COPY")) Open = new OpenStatement("COPY", origin.PointAt(word.Start).Origin);
                else if (word.IsWord("REPLACE")) Open = new OpenStatement("REPLACE", origin.PointAt(word.Start).Origin);
            }
            else if (word.Kind == TextWordKind.PseudoTextDelimiter)
                Open.PseudoTextOpens = Open.PseudoTextOpens is null ? origin.PointAt(word.Start).Origin : null;
            else if (Open.PseudoTextOpens is null && word.IsSeparatorPeriod) Open = null;
        }
    }
}
