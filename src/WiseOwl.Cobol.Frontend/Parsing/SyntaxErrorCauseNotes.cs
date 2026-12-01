// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE CAUSES AN EARLIER STAGE MAY HAVE GIVEN A SYNTAX ERROR, NAMED BESIDE IT (kb/Work PB6461): each cause reader
/// looks at the error's offending token and the token before it for the evidence another stage left (the reference format's
/// margin-R cut, kb/Work PB2555; a word a <c>&gt;&gt;COBOL-WORDS</c> directive withdrew, PB4360; a synonym of a word that
/// begins a compiler directing statement, PB4488) and reports a warning beside the error, once per cause, before it (a cause
/// reads before its effect, PB4131). The readers share one location mapping (<see cref="Locate"/>) and one once-per-cause
/// set; <see cref="CobolErrorListener"/> owns one and asks it before each error it reports.</summary>
internal sealed class SyntaxErrorCauseNotes(DiagnosticBag diagnostics, string sourcePath, SourceLineMap? lineMap,
    IMarginRCutLocator? cuts, EditionInfo? edition)
{
    /// <summary>One cause reader: report the cause it finds for the error at <paramref name="errorAt"/>, if any.</summary>
    private delegate void CauseReader(SyntaxErrorCauseNotes notes, IRecognizer? recognizer, IToken offending, SourceLocation errorAt);

    /// <summary>The readers, in the order their notes precede the error.</summary>
    private static readonly CauseReader[] Readers =
        [(n, r, t, at) => n.NoteMarginRCut(r, t, at), (n, r, t, at) => n.NoteWithdrawnWord(r, t, at),
         (n, r, t, at) => n.NoteDirectingStatementSynonym(r, t, at)];

    /// <summary>The causes already named (a cut's physical line, a directive): one note per cause, however many syntax errors
    /// stand beside it.</summary>
    private readonly HashSet<object> _noted = [];

    /// <summary>⛔ THE ONE LOCATION MAPPING of this listener's reports. A resultant line and column (ANTLR's, which count the
    /// text after the reference-format conversion, COPY, REPLACE and continuation joins) are mapped to the file, physical
    /// line and column the user edits (a copybook's own path and line, kb/Work PB82; the column of the physical line, not
    /// of the program-text area the fixed-form conversion kept, kb/Work PB1688, PB1801).</summary>
    public SourceLocation Locate(int line, int column)
        => lineMap?.Locate(line, column, sourcePath) ?? new SourceOrigin(sourcePath, line).ToLocation(column);

    /// <summary>Name every cause the readers find for the syntax error at <paramref name="offending"/>, reported at
    /// <paramref name="errorAt"/>.</summary>
    public void NoteCauses(IRecognizer? recognizer, IToken? offending, SourceLocation errorAt)
    {
        if (offending is null) return;
        foreach (var reader in Readers) reader(this, recognizer, offending, errorAt);
    }

    /// <summary>⛔ A WORD A &gt;&gt;COBOL-WORDS DIRECTIVE WITHDREW IS NAMED BESIDE THE SYNTAX ERROR IT MAY CAUSE (kb/Work
    /// PB4360; ISO §2023:7.3.10.4 GR3, GR4). After <c>&gt;&gt;COBOL-WORDS UNDEFINE "DISPLAY"</c> the word DISPLAY "shall no
    /// longer be reserved or restricted in any way", and any syntax requiring it "shall not be available for use in this
    /// compilation group": <c>DISPLAY "X"</c> is a user-defined word and a literal, not a statement, and the bare COBOL0001
    /// at the literal said nothing of the directive that made it so. The withdrawn word stands at the offending token or
    /// right before it (the statement it would begin failed at its first operand), the evidence the margin-R note reads
    /// too; <see cref="CobolWordsMap.RemovedBy"/> names the directive, as COBOL5776 does for an intrinsic function name
    /// (kb/Work PB4309). Reported once per directive, as a warning beside the error, at the directive.</summary>
    private void NoteWithdrawnWord(IRecognizer? recognizer, IToken offending, SourceLocation errorAt)
    {
        if (recognizer is not CobolParserCoreBase { CobolWords: { IsEmpty: false } words }) return;
        foreach (var token in (ReadOnlySpan<IToken?>)[offending, PreviousToken(recognizer, offending)])
        {
            // The word the SOURCE wrote: a synonym of a word the lexer has a token for carries its original's text
            // (kb/Work PB4573), and SHOW is no withdrawn DISPLAY.
            if (token is null || WrittenSource.Of(token) is not { } written || words.RemovedBy(written) is not { } op) continue;
            if (!_noted.Add(op)) return;
            string word = CobolKeywords.Spelling(written);
            diagnostics.ReportWarning(DiagnosticCatalog.WordWithdrawnBeforeSyntaxError.Code,
                $"{WithdrawnWordNote.Cause(op, word)}: '{written}' is a user-defined word in this compilation group, and syntax that requires the "
                + $"word {word} is not available in it. The syntax error at {errorAt} may be this.",
                Locate(op.At.Line, op.At.Column), TextSpan.Empty);
            return;
        }
    }

    /// <summary>⛔ A SYNONYM OF COPY OR REPLACE IS NAMED BESIDE THE SYNTAX ERROR IT MAY CAUSE (kb/Work PB4488; ISO §2023:7.3.10.4
    /// GR6). "A COBOL-WORDS directive does not affect any Compiler directing statements or Compiler directives", and the
    /// compiler directing statements are the COPY and REPLACE statements (§2023:7.2.2.2;
    /// <see cref="CobolWordsMap.CompilerDirectingStatementWords"/>), found and applied in Steps 1 to 3 of §2023:7.2.1, before the
    /// directive's actions in Step 4. After <c>EQUATE "COPY" WITH "CPY"</c> the line <c>CPY BOOK.</c> is no COPY statement:
    /// CPY is a synonym for a word that begins no statement of the compilation stage, and the syntax error at BOOK said "a
    /// period may be missing" of a sentence that has its period. The error stands (the source is not legal); the synonym
    /// stands at the offending token or right before it, the evidence <see cref="NoteWithdrawnWord"/> reads too, and
    /// <see cref="CobolWordsMap.DirectingStatementSynonymOf"/> names the directive. Reported once per directive, as a warning
    /// beside the error, at the directive.</summary>
    private void NoteDirectingStatementSynonym(IRecognizer? recognizer, IToken offending, SourceLocation errorAt)
    {
        if (recognizer is not CobolParserCoreBase { CobolWords: { IsEmpty: false } words }) return;
        foreach (var token in (ReadOnlySpan<IToken?>)[offending, PreviousToken(recognizer, offending)])
        {
            if (token is null || WrittenSource.Of(token) is not { } written || words.DirectingStatementSynonymOf(written) is not { } op) continue;
            if (!_noted.Add(op)) return;
            (string verb, string joiner) = op.Action == CobolWordsAction.Equate ? ("EQUATE", "WITH") : ("SUBSTITUTE", "BY");
            diagnostics.ReportWarning(DiagnosticCatalog.DirectingStatementSynonymBeforeSyntaxError.Code,
                $">>COBOL-WORDS {verb} \"{op.Existing}\" {joiner} \"{op.New}\": a COBOL-WORDS directive does not affect a compiler "
                + $"directing statement (ISO §2023:7.3.10.4 GR6), so '{written}' begins no {op.Existing} statement; a {op.Existing} "
                + $"statement is written with the word {op.Existing}. The syntax error at {errorAt} may be this.",
                Locate(op.At.Line, op.At.Column), TextSpan.Empty);
            return;
        }
    }

    /// <summary>Name the margin-R cut that may be why the syntax error at <paramref name="errorAt"/> stands there (kb/Work
    /// PB2555; ISO §2023:6.3.1: the program-text area ends at margin R, which the implementor fixes, so the text past it is not
    /// program text and the reference format drops it). The error is the cut's effect in three shapes, each with its evidence
    /// in the token stream, and only where the cut text may have been program text (<see cref="MarginRCut"/>):
    /// <list type="bullet">
    /// <item>the OFFENDING token ends the program text of its line AT margin R and the cut text begins right there
    /// (<see cref="LocatedMarginRCut.EndsAtMarginR"/>): a word the margin cut in two, <c>END-SEN</c> for <c>END-SEND</c>;</item>
    /// <item>the token BEFORE the offending one is the last of a physical line that was cut and the offending token stands on
    /// a later line: the statement the line began ended early and the parse failed at the next one, <c>STOP</c> after a
    /// <c>CALL</c> whose last arguments lay past margin R;</item>
    /// <item>a line BETWEEN the two tokens holds text ONLY past margin R: its program-text area is blank, so it reads as blank
    /// and a statement written there vanished wholly (kb/Work PB4372). A line between the tokens that HOLDS program text and
    /// yet no token is one a later stage consumed (a directive, a COPY statement), and a line the compiler never read is
    /// likewise no cut's effect, however little program text it holds (kb/Work PB4412): one a text stage OMITTED (a false
    /// conditional-compilation branch, ISO §2023:7.3.16.4 GR 3: "all lines of text-1 are omitted from the resultant text", which
    /// <see cref="IMarginRCutLocator.MarginRCutAt"/> answers null for) or a debugging line compiled without debugging mode
    /// (<see cref="DebuggingLineRewriter.AbsentLines"/>). Neither is asked about.</item>
    /// </list>
    /// Reported once per cut, as a warning beside the error.</summary>
    private void NoteMarginRCut(IRecognizer? recognizer, IToken offending, SourceLocation errorAt)
    {
        if (cuts is null) return;
        if (offending.StopIndex >= offending.StartIndex
            && cuts.MarginRCutAt(offending.Line, offending.Column + (offending.StopIndex - offending.StartIndex)) is { } inWord
            && inWord.EndsAtMarginR && !inWord.Cut.IsSequenceNumber)
        {
            ReportMarginRCut(inWord, $"the word '{WrittenSource.Of(offending)}' ends at position {inWord.Cut.LastProgramTextPosition} and the text after it "
                + "was cut, so the word may have been longer", errorAt);
            return;
        }
        if (PreviousToken(recognizer, offending) is not { } previous) return;
        if (cuts.MarginRCutAt(previous.Line, previous.Column + (previous.StopIndex - previous.StartIndex)) is { } before
            && !before.Cut.IsSequenceNumber
            && (before.At.FileName, before.At.Line) != (errorAt.FileName, errorAt.Line))
            ReportMarginRCut(before, "the statement that line began may have continued past it", errorAt);
        // A line between the two tokens holds no token, so none anchors a question about it. One that holds text ONLY past
        // margin R reads as blank, and a statement written there vanishes wholly (kb/Work PB4372). A line that HOLDS program
        // text and yet stands tokenless is one a stage after the reference format consumed (a directive, a COPY statement),
        // so it is not asked about. Nor is a line the compiler never read, which holds no program text either (kb/Work
        // PB4412): one a text stage OMITTED (a false >>IF branch; the locator answers null for it, LineOrigin.Omitted) or a
        // debugging line without debugging mode (a comment line: the rewriter's decision, read from the token stream).
        // The column is immaterial: the question is of the line.
        var absentDebugging = previous.Line + 1 < offending.Line && recognizer is Parser { TokenStream: { } stream }
            ? DebuggingLineRewriter.AbsentLines(stream, previous.TokenIndex, offending.TokenIndex)
            : null;
        for (int line = previous.Line + 1; line < offending.Line; line++)
            if (absentDebugging?.Contains(line) != true
                && cuts.MarginRCutAt(line, 0) is { } between && !between.Cut.HoldsProgramText && !between.Cut.IsSequenceNumber
                && (between.At.FileName, between.At.Line) != (errorAt.FileName, errorAt.Line))
                ReportMarginRCut(between, "the statement written on that line vanished, so the parse failed at the next one", errorAt);
    }

    private void ReportMarginRCut(LocatedMarginRCut cut, string consequence, SourceLocation errorAt)
    {
        if (!_noted.Add((cut.At.FileName, cut.At.Line))) return;
        diagnostics.ReportWarning(DiagnosticCatalog.ProgramTextPastMarginR.Code,
            $"{cut.Cut.AccountAt(edition ?? throw new InvalidOperationException("a listener that names a margin-R cut is given the edition whose rule it cites"))} The syntax error at {errorAt} may be this: {consequence}. {cut.Cut.Remedy}", cut.CutLocation,
            TextSpan.Empty);
    }

    /// <summary>The token before <paramref name="token"/> on the parser's default channel, or null when there is none or no
    /// stream to ask (a report made outside a parse).</summary>
    private static IToken? PreviousToken(IRecognizer? recognizer, IToken token)
    {
        if (recognizer is not Parser { TokenStream: { } stream } || token.TokenIndex <= 0) return null;
        for (int i = token.TokenIndex - 1; i >= 0; i--)
            if (stream.Get(i) is { Channel: TokenConstants.DefaultChannel, StopIndex: var stop, StartIndex: var start } found
                && stop >= start)
                return found;
        return null;
    }
}
