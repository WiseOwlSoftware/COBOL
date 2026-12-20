// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE DEBUGGING-LINE SYNTAX RULES (§1985:VI.7.3, §2002:6.2.7; docs/CONFORMANCE.md D-DEBUG), the one home of the rules of the
/// debugging-line presentation that are about a PROGRAM'S SYNTAX: where a debugging line may stand, after the paragraph the edition
/// names (<see cref="DebuggingLinePlacement"/>: OBJECT-COMPUTER at 85, COBOL7060; SOURCE-COMPUTER at 2002, COBOL9469), asked at every
/// edition that has debugging lines; and the COBOL-85 rule "a syntactically correct program is formed with or without the debugging lines
/// being considered as comment lines" (COBOL7061), asked only below COBOL-2002. The front end decides the half of that rule the grammar
/// can: it parses the other reading of the stream, and a parse that fails is COBOL7061 here. A reading that parses clean is handed on
/// (<see cref="OtherDebuggingReading"/>, <see cref="FrontendResult.OtherDebuggingReadings"/>) and the compiler binds it check-only, so
/// the syntax rules the binder enforces (a statement's format completed after the parse) judge it too (docs/rearchitecture/DESIGN-frontend-grammar.md,
/// "The other reading of the debugging lines goes to the binder too"). Stateless: each reporter is handed the stream and the parse it judges.
/// </summary>
internal static class DebuggingLineSyntax
{
    /// <summary>Each line <see cref="DebuggingLineRewriter.Rewrite"/> found before the paragraph of <paramref name="placement"/>, at
    /// the line: §1985:VI.7.3, "A debugging line is only permitted in the separately compiled program after the OBJECT-COMPUTER
    /// paragraph" (COBOL7060); §2002:6.2.7, "A debugging line is permitted anywhere in a compilation unit after the
    /// SOURCE-COMPUTER paragraph" (COBOL9469).</summary>
    internal static void ReportMisplaced(DebuggingLinePlacement placement, IReadOnlyList<IToken> misplaced, DiagnosticBag diagnostics,
        string sourcePath, SourceLineMap lineMap)
    {
        var descriptor = placement switch
        {
            DebuggingLinePlacement.AfterObjectComputer => Editions.Diagnostics.DiagnosticCatalog.DebuggingLineBeforeObjectComputer,
            DebuggingLinePlacement.AfterSourceComputer => Editions.Diagnostics.DiagnosticCatalog.DebuggingLineBeforeSourceComputer,
            _ => throw new ArgumentOutOfRangeException(nameof(placement), placement, null),
        };
        foreach (var marker in misplaced)
            diagnostics.ReportError(descriptor.Code, descriptor.Title, lineMap.Locate(marker.Line, marker.Column, sourcePath), default);
    }

    /// <summary>§1985:VI.7.3: "The content of a debugging line must be such that a syntactically correct program is formed with or
    /// without the debugging lines being considered as comment lines." The stream parsed clean as it stands, so ONE direction holds;
    /// the other is parsed here (this method: the lines <paramref name="sourceLines"/> are source, their unit declares WITH
    /// DEBUGGING MODE, and the program is parsed again with them HIDDEN as comment lines; <see cref="ReportBreakingTheProgramAsSource"/>:
    /// the lines of a unit without the mode, read as source). A program that then fails to parse is COBOL7061 at the last debugging line
    /// before the first syntax error (the one whose change left what the error found), or at the first when none precedes it.</summary>
    internal static OtherDebuggingReading? ReportBreakingTheProgram(CobolParserCore.CompilationUnitContext tree, IList<IToken> tokens,
        List<IToken> sourceLines, TokenRetypes retypes,
        EditionInfo edition, CobolWordsMap cobolWordsMap, string sourcePath, FixedFormAreas areas, DiagnosticBag diagnostics)
    {
        if (sourceLines.Count == 0) return null;
        var lineNumbers = sourceLines.Select(t => t.Line).ToHashSet();
        var hidden = tokens.Select(t => lineNumbers.Contains(t.Line) && t.Type != TokenConstants.EOF
            && t.Channel == TokenConstants.DefaultChannel
            ? new CommonToken(t) { Channel = CobolLexer.ABSENT_DEBUG_LINE }
            : t).ToList();
        // Only the units that hold one of the lines can read differently (DebuggingLineUnits).
        var slice = DebuggingLineUnits.Slice(tree, lineNumbers, hidden);
        var verdict = GroupParse.ParseCopyOf(slice ?? hidden, retypes, edition, cobolWordsMap, sourcePath, areas);
        ReportIfBreak(verdict.Clean, verdict.Offender?.Line ?? int.MaxValue, sourceLines, sourcePath, diagnostics, areas.LineMap);
        return verdict.Clean
            ? OtherReading(tree, slice is null ? verdict.Tree : null, hidden, sourceLines, retypes, edition, cobolWordsMap, sourcePath, areas)
            : null;
    }

    /// <summary>The other reading of a stream that parsed clean, handed to the binder (<see cref="OtherDebuggingReading"/>): the
    /// tree of the WHOLE group, since a unit of a slice can name another unit of the group (a sibling program's prototype, a
    /// class). <paramref name="wholeTree"/> when the parse just made was of the whole stream, else <paramref name="stream"/>
    /// parsed whole now. It carries the units' WITH DEBUGGING MODE as the main tree does: the reading changes which lines are
    /// source, not which units are in the mode.</summary>
    private static OtherDebuggingReading OtherReading(CobolParserCore.CompilationUnitContext tree,
        CobolParserCore.CompilationUnitContext? wholeTree, IList<IToken> stream, List<IToken> lines, TokenRetypes retypes,
        EditionInfo edition, CobolWordsMap cobolWordsMap, string sourcePath, FixedFormAreas areas)
    {
        var other = wholeTree ?? GroupParse.ParseCopyOf(stream, retypes, edition, cobolWordsMap, sourcePath, areas).Tree;
        other.DebuggingModeUnits = tree.DebuggingModeUnits;
        return new OtherDebuggingReading(other, lines);
    }

    /// <summary>COBOL7061 for a debugging-line direction whose parse failed: at the last of <paramref name="lines"/> at or before the
    /// first syntax error, else at the first line.</summary>
    private static void ReportIfBreak(bool clean, int errorLine, List<IToken> lines, string sourcePath,
        DiagnosticBag diagnostics, SourceLineMap lineMap)
    {
        if (clean) return;
        var at = lines.Where(t => t.Line <= errorLine).MaxBy(t => t.Line) ?? lines.MinBy(t => t.Line)!;
        var descriptor = Editions.Diagnostics.DiagnosticCatalog.DebuggingLineSyntaxBothWays;
        diagnostics.ReportError(descriptor.Code, descriptor.Title, lineMap.Locate(at.Line, at.Column, sourcePath), default);
    }

    /// <summary>§1985:VI.7.3, the other direction of "with or without": the stream parsed clean with the
    /// <paramref name="hiddenLines"/> (the debugging lines of a unit without WITH DEBUGGING MODE, which are comment lines) as
    /// they stand; here <paramref name="text"/> is lexed again with every debugging line SOURCE
    /// (<see cref="DebuggingLineRewriter.WithCarriersBlanked"/>), and a program that then fails to parse is COBOL7061 at the last
    /// hidden line before the first syntax error, or at the first when none precedes it. A source that holds an embedded
    /// precompiler block is not asked: its parse is not the program's.</summary>
    internal static OtherDebuggingReading? ReportBreakingTheProgramAsSource(CobolParserCore.CompilationUnitContext tree, string text,
        List<IToken> sourceLines, List<IToken> hiddenLines, TokenRetypes retypes, EditionInfo edition, CobolWordsMap cobolWordsMap, string sourcePath, FixedFormAreas areas,
        DiagnosticBag diagnostics)
    {
        if (hiddenLines.Count == 0) return null;   // every hidden line was a misplaced one, which COBOL7060 reports already
        var asSourceText = DebuggingLineRewriter.WithCarriersBlanked(text, sourceLines.Concat(hiddenLines));
        var lexErrors = new LexerErrorListener();
        // Every carrier is blanked, so the step has no region line left to send back: the stream stands as the rewriter leaves it.
        var (asSource, _) = CobolTokenStream.Prepare(asSourceText, edition, retypes, () => lexErrors,
            (lexed, _) =>
            {
                DebuggingLineRewriter.Rewrite(lexed, DebuggingLinePlacement.AfterObjectComputer,
                    ConstructRegistry.IsAvailable(edition, Constructs.UseForDebuggingRemoved2002));
                return null;
            },
            rewriteZero: true, CobolTokenStream.Retype.WholeText);
        if (EmbeddedBlockReading.Read(asSource, () => GroupParse.ParseCopyOf(asSource.GetTokens(), retypes, edition, cobolWordsMap, sourcePath, areas).Clean).Any)
            return null;
        var hiddenOn = hiddenLines.Select(t => t.Line).ToHashSet();
        // The screens source text gets, into a bag nothing reads: any error is a source-level refusal the line's being source causes.
        // Only an error ON a hidden line is that line's doing: one on a plain line is the program's own, reported by the main
        // pass, and must not blame a valid debugging line.
        int screenLine = lexErrors.FirstLineWhere(hiddenOn.Contains) ?? int.MaxValue;
        void Note(ScreenViolation v) { if (hiddenOn.Contains(v.Token.Line)) screenLine = Math.Min(screenLine, v.Token.Line); }
        GroupParse.ReportTokenScreens(asSourceText, asSource.GetTokens(), edition, Note);
        // Only the units that hold one of the hidden lines can read differently (DebuggingLineUnits).
        var slice = DebuggingLineUnits.Slice(tree, hiddenOn, asSource.GetTokens());
        var verdict = GroupParse.ParseCopyOf(slice ?? asSource.GetTokens(), retypes, edition, cobolWordsMap, sourcePath, areas);
        GroupParse.ReportArithmeticOperatorScreen(asSourceText, verdict.Tree, edition, Note);
        bool clean = verdict.Clean && screenLine == int.MaxValue;
        ReportIfBreak(clean, Math.Min(screenLine, verdict.Offender?.Line ?? int.MaxValue), hiddenLines, sourcePath, diagnostics, areas.LineMap);
        return clean
            ? OtherReading(tree, slice is null ? verdict.Tree : null, asSource.GetTokens(), hiddenLines, retypes, edition, cobolWordsMap,
                sourcePath, areas)
            : null;
    }
}
