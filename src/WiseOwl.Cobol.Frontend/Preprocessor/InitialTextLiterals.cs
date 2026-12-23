// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE LITERALS OF THE INITIAL TEXT THAT NO TOKEN STREAM HOLDS. "The following elements and the separators required to
/// distinguish them shall be syntactically correct in the initial source text and library text: COPY statements, compiler
/// directives, alphanumeric, boolean, and national literals, …" (§2002:7.1; §2014:7.2; §2023:7.2.1). A literal the lexer reads is
/// judged there; text manipulation takes four kinds of literal away before it, and each is judged where that happens, by the one
/// rule of a literal's closing and content (<see cref="LiteralScreen.ReportIncorrect"/>) and the one rule of its separators
/// (<see cref="SeparatorRule.LiteralViolations"/>):
/// <list type="bullet">
/// <item>the literals in the false path of an IF or EVALUATE directive (<see cref="FalsePathSyntax"/>);</item>
/// <item>the literals of a COPY or REPLACE statement, its pseudo-text included (<see cref="StatementCursor"/>);</item>
/// <item>the literals in the operand of a compiler directive (<see cref="OfDirectiveLine"/>);</item>
/// <item>the literals a replacing action of COPY or REPLACE changes, or whose neighbour it changes
/// (<see cref="ReportReplaced"/>): the rule is asked of the text before the action.</item>
/// </list>
/// COBOL-85 has no such sentence: "Except for COPY and REPLACE statements, the syntactic correctness of the source program text cannot
/// be determined until after all COPY and REPLACE statements have been completely processed" (§1985:XII.3.4 GR9), so there only the statements' own
/// literals are judged.
/// </summary>
internal static class InitialTextLiterals
{
    /// <summary>One rule a literal of the initial text breaks: what is reported, and the offset it is reported at.</summary>
    internal readonly record struct Violation(DiagnosticDescriptor Descriptor, string Message, int At);

    /// <summary>What the literal text-word <paramref name="word"/> breaks: that it is not closed, or the first content rule it
    /// breaks, or the separators missing beside it.</summary>
    public static List<Violation> Of(in TextWord word, EditionInfo edition)
    {
        var found = new List<Violation>();
        int start = word.Start;
        // An open literal has swallowed the rest of its line, so nothing beside it is its separator.
        if (!LiteralScreen.ReportUnterminated(word.Value, edition, (descriptor, message) => found.Add(new(descriptor, message, start)))) return found;
        LiteralScreen.ReportIncorrect(word.Value, edition, (descriptor, message) => found.Add(new(descriptor, message, start)));
        foreach (var (descriptor, message, at) in SeparatorRule.LiteralViolations(word.Source, start, word.End - 1, edition))
            found.Add(new(descriptor, message, at));
        return found;
    }

    /// <summary><see cref="Of(in TextWord, EditionInfo)"/> of a literal that text manipulation reads as a text-word, in pseudo-text or in
    /// text a replacing action is applied to. Its length there is the text-word's, "from 1 through 65,535 character positions"
    /// (§2023:7.2.3.3 SR9; §2014:7.2.2.2 SR11; "from 1 through 322" at §2002:7.1.2.2 SR11), which the statement checks, so the length of a
    /// literal in the processed text is not asked of it.</summary>
    public static IEnumerable<Violation> OfTextWord(in TextWord word, EditionInfo edition) =>
        Of(word, edition).Where(v => v.Descriptor != DiagnosticCatalog.LiteralTooLong);

    /// <summary>What the literals of <paramref name="text"/> break. A debugging line is left alone (without WITH DEBUGGING MODE it is a
    /// comment line, which the lexer's screens do not read either), and so is an embedded precompiler block, whose text is another
    /// language (§2023:4.2.14; <see cref="EmbeddedBlockEnd"/>).</summary>
    private static List<Violation> Of(string text, EditionInfo edition)
    {
        var found = new List<Violation>();
        int pos = 0;
        while (TextWordScanner.TryNext(text, ref pos, out var word, edition.HasCompilerDirectives))
        {
            if (word.Kind == TextWordKind.CharacterString) pos = Math.Max(pos, EmbeddedBlockEnd(word, edition));
            else if (word.Kind == TextWordKind.Literal && !TextCarrier.DebugLine.HoldsLineAt(text, word.Start)) found.AddRange(Of(word, edition));
        }
        return found;
    }

    /// <summary>The offset just past the embedded precompiler block <paramref name="word"/> opens (EXEC, a word naming the language,
    /// and the text through END-EXEC, with no separator period between them), or -1 when it opens none: the text-word reading of
    /// <see cref="EmbeddedBlockReading"/>'s closed block.</summary>
    public static int EmbeddedBlockEnd(in TextWord word, EditionInfo edition)
    {
        if (!word.IsWord("EXEC")) return -1;
        int pos = word.End;
        if (!TextWordScanner.TryNext(word.Source, ref pos, out var language, edition.HasCompilerDirectives)
            || language.Kind != TextWordKind.CharacterString) return -1;
        while (TextWordScanner.TryNext(word.Source, ref pos, out var inside, edition.HasCompilerDirectives) && !inside.IsSeparatorPeriod)
            if (inside.IsWord("END-EXEC")) return inside.End;
        return -1;
    }

    /// <summary>What the literals in the operand of the compiler directive line <paramref name="line"/> break; offsets are the line's.
    /// The PAGE directive's operand is comment-text, which "may contain any character" (§2023:7.3.19.3 SR1), so it holds no
    /// literal.</summary>
    public static List<Violation> OfDirectiveLine(string line, string directiveWord, EditionInfo edition)
    {
        if (CobolKeywords.Same(directiveWord, "PAGE")) return [];
        // The scanner reads a whole directive line as one element, so it is handed the line with its indicator blanked.
        int indicator = CompilerDirectiveLine.IndicatorIndex(line);
        return Of(string.Concat(line.AsSpan(0, indicator), "  ", line.AsSpan(indicator + CompilerDirectiveLine.Indicator.Length)), edition);
    }

    /// <summary>Report what the literals of <paramref name="initial"/>, the text a replacing action of COPY or REPLACE was applied to,
    /// break and those of <paramref name="replaced"/>, the text it gave, do not: the action removed the literal or changed the
    /// character beside it, so no later stage can see the fault. A fault that is still there is the later stage's to report.</summary>
    public static void ReportReplaced(MappedText initial, MappedText replaced, EditionInfo edition, Diagnostics.DiagnosticBag diagnostics)
    {
        if (!edition.HasCompilerDirectives) return;   // COBOL-85 states the rule of the COPY and REPLACE statements alone
        // The length is not asked: see OfTextWord.
        var before = Of(initial.Text, edition).FindAll(v => v.Descriptor != DiagnosticCatalog.LiteralTooLong);
        if (before.Count == 0) return;
        var after = Of(replaced.Text, edition).Select(v => (v.Descriptor.Code, v.Message, Place(replaced, v.At))).ToHashSet();
        foreach (var v in before)
        {
            if (after.Contains((v.Descriptor.Code, v.Message, Place(initial, v.At)))) continue;
            diagnostics.ReportError(v.Descriptor.Code, v.Message + " — " + Rule(edition) + "before the replacing actions of COPY and REPLACE",
                initial.LocateAt(v.At), default);
        }
    }

    private static (string File, int Line, int Column) Place(MappedText text, int at)
    {
        var location = text.LocateAt(at);
        return (location.FileName, location.Line, location.Column);
    }

    /// <summary>The rule that reaches the initial text, in the edition's numbering; the caller says which text it holds in.</summary>
    public static string Rule(EditionInfo edition) =>
        edition.Cite("§2023:7.2.1", "§2023:7.2.1", y2002: "§2002:7.1", y2014: "§2014:7.2")
        + ": the element shall be syntactically correct in the initial source text and library text, ";
}
