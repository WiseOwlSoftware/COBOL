// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ANTLR4 error listener that feeds syntax errors into a <see cref="DiagnosticBag"/>: the errors the error strategy
/// diagnosed arrive TYPED (<see cref="IParseErrorSink"/>), any other one as ANTLR's generic COBOL0001; the
/// parse's errors are capped at <see cref="MaxErrors"/> to prevent cascading noise. The token screens report through its
/// typed entry, <see cref="Report(ScreenViolation)"/>, located the same way. Before each error it reports, the causes an
/// earlier stage may have given it are named beside it (<see cref="SyntaxErrorCauseNotes"/>: the margin-R cut,
/// a withdrawn word or a directing-statement synonym of a <c>&gt;&gt;COBOL-WORDS</c> directive).
/// </summary>
public sealed class CobolErrorListener(DiagnosticBag diagnostics, string sourcePath, SourceLineMap? lineMap = null,
    IMarginRCutLocator? cuts = null, EditionInfo? edition = null)
    : BaseErrorListener, IParseErrorSink
{
    /// <summary>How many syntax errors of one parse are reported. The first one past the limit is replaced by the notice that
    /// further syntax errors are not shown (COBOL0314), and nothing is said of the ones after it.</summary>
    public const int MaxErrors = 20;

    private int _errorCount;

    /// <summary>Start offsets of the offending tokens already reported as COBOL0901.
    /// ANTLR can raise TWO syntax errors on one offending token — the prediction failure and
    /// <c>CobolErrorStrategy</c>'s recovery message — and the strategy names the word's §2023:8.9 violation in both, so
    /// without this the user is told twice that the word is reserved. ISO §2023:8.3.2.1 SR1 is violated ONCE by one
    /// occurrence of the word, and that is how often it is reported; bounded by <see cref="MaxErrors"/>.</summary>
    private readonly HashSet<int> _reservedWordReported = [];

    /// <summary>The causes named beside each error, and the one location mapping of this listener's reports.</summary>
    private readonly SyntaxErrorCauseNotes _causes = new(diagnostics, sourcePath, lineMap, cuts, edition);

    /// <summary>A syntax error the error strategy diagnosed. ⛔ THE CODE IS THE STRATEGY'S:
    /// <c>CobolErrorStrategy</c> hands its diagnosis typed, through <see cref="CobolParserCoreBase.NotifyParseError"/>, and
    /// its code is filed as it stands. The §2023:8.9 arm, a syntax error on a reserved reservation-gated word written where a
    /// user-defined word stands (COBOL0901), is decided where every other diagnosis of the token is ranked
    /// (CobolErrorStrategy.ReservedWordUse), so a misplaced keyword's own diagnosis, a stray END-DISPLAY's COBOL0306, is never
    /// overwritten after the fact here. The parse's errors are capped at <see cref="MaxErrors"/>, the cascade one fault
    /// starts.</summary>
    public void ParseError(IRecognizer recognizer, IToken offending, ParseError error)
    {
        // A fault AT a virtual separator period is the missing period itself, reported once at the opening it precedes
        // (MissingPeriodStream.Violations): the construct that wanted an operand there meets it instead.
        if (MissingPeriodStream.IsVirtual(offending))
            return;

        // Dropped BEFORE the error is counted, so a suppressed duplicate does not eat a slot of the MaxErrors budget.
        if (error.Code == WiseOwl.Cobol.Editions.EditionCodes.ReservedWord && !_reservedWordReported.Add(offending.StartIndex))
            return;

        if (WithinTheLimit(offending.Line, offending.Column))
            Report(recognizer, offending, offending.Line, offending.Column, error.Code, error.Message);
    }

    /// <summary>A syntax error ANTLR reported itself, which no strategy diagnosis names: the generic COBOL0001, under the
    /// same cap.</summary>
    public override void SyntaxError(
        TextWriter output,
        IRecognizer recognizer,
        IToken offendingSymbol,
        int line,
        int charPositionInLine,
        string msg,
        RecognitionException e)
    {
        if (!MissingPeriodStream.IsVirtual(offendingSymbol) && WithinTheLimit(line, charPositionInLine))
            Report(recognizer, offendingSymbol, line, charPositionInLine, Diagnostics.DiagnosticDescriptors.COBOL0001.Code, msg);
    }

    /// <summary>Count one syntax error of the parse, found at <paramref name="line"/> and <paramref name="column"/>: is it one
    /// of the <see cref="MaxErrors"/> that are reported? The first that is not draws the notice (COBOL0314) in its place, so a
    /// list cut short never reads as the whole.</summary>
    private bool WithinTheLimit(int line, int column)
    {
        if (++_errorCount <= MaxErrors) return true;
        if (_errorCount == MaxErrors + 1)
            diagnostics.ReportError(DiagnosticCatalog.SyntaxErrorLimitReached.Code,
                $"Further syntax errors are not shown: the first {MaxErrors} are reported, and at least one more stands here. Correct those "
                + "reported and compile again.", _causes.Locate(line, column), TextSpan.Empty);
        return false;
    }

    /// <summary>⛔ ONE VIOLATION A TOKEN SCREEN FOUND, REPORTED AS AN ERROR AT ITS TOKEN: located, spanned
    /// and explained exactly as a syntax error is, its code taken from its descriptor. A screen's violations are each a
    /// rule of their own, not the cascade of one fault, so <see cref="MaxErrors"/> does not cap them.</summary>
    public void Report(ScreenViolation violation)
        => Report(null, violation.Token, violation.Token.Line, violation.Token.Column, violation.Descriptor.Code, violation.Message);

    /// <summary>Report <paramref name="message"/> under <paramref name="code"/> at <paramref name="offending"/>, after the
    /// notes that may explain it.</summary>
    private void Report(IRecognizer? recognizer, IToken? offending, int line, int charPositionInLine, string code, string message)
    {
        var location = _causes.Locate(line, charPositionInLine);
        var span = new TextSpan(offending?.StartIndex ?? 0,
            offending?.StopIndex ?? 0);
        // ⛔ A CAUSE READS BEFORE ITS EFFECT: the cut precedes the error it may explain.
        _causes.NoteCauses(recognizer, offending, location);
        diagnostics.ReportError(code, message, location, span);
    }
}
