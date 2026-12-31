// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The literals of the initial text that no token stream holds. "The following elements and the separators required to
/// distinguish them shall be syntactically correct in the initial source text and library text: COPY statements, compiler
/// directives, alphanumeric, boolean, and national literals, …" (§2002:7.1; §2014:7.2; §2023:7.2.1). A literal the lexer reads is
/// judged there; text manipulation takes four kinds of literal away before it, and each is judged where that happens, by the one
/// rule of a literal's closing, format and content (<see cref="LiteralScreen.ReportIncorrect"/>) and the one rule of its separators
/// (<see cref="SeparatorRule.LiteralViolations"/>):
/// <list type="bullet">
/// <item>the literals in the false path of an IF or EVALUATE directive (<see cref="FalsePathSyntax"/>);</item>
/// <item>the literals of a COPY or REPLACE statement, its pseudo-text included (<see cref="StatementCursor"/>);</item>
/// <item>the literals in the operand of a compiler directive (<see cref="OfDirectiveLine"/>);</item>
/// <item>the literals a replacing action of COPY or REPLACE takes away, or whose neighbour it changes: the rule is asked of the
/// text before the action, of a literal's content by <see cref="ReplacedElementSyntax"/> and of the separators by
/// <see cref="ReportReplaced"/>.</item>
/// </list>
/// COBOL-85 has no such sentence: "Except for COPY and REPLACE statements, the syntactic correctness of the source program text cannot
/// be determined until after all COPY and REPLACE statements have been completely processed" (§1985:XII.3.4 GR9), so there only the statements' own
/// literals are judged.
/// </summary>
internal static class InitialTextLiterals
{
    /// <summary>One rule a literal of the initial text breaks: what is reported, the offset it is reported at, and the flag of an
    /// edition gate.</summary>
    internal readonly record struct Violation(string Code, DiagnosticSeverity Severity, string Message, int At, EditionFlag? Flag = null);

    /// <summary>What the literal text-word <paramref name="word"/> breaks: that it is not closed, that the edition has no such
    /// literal or the first content rule it breaks, and the separators missing beside it. The length
    /// of a literal of pseudo-text is a text-word's.</summary>
    public static List<Violation> Of(in TextWord word, EditionInfo edition, bool pseudoText = false)
    {
        var found = new List<Violation>();
        int start = word.Start;
        // An open literal has swallowed the rest of its line, so nothing beside it is its separator.
        if (!LiteralScreen.ReportUnterminated(word.Value, edition, (descriptor, message) => found.Add(new(descriptor.Code, descriptor.Severity, message, start)))) return found;
        LiteralScreen.ReportIncorrect(word.Value, edition, (code, severity, message, flag) => found.Add(new(code, severity, message, start, flag)), pseudoText);
        found.AddRange(Separators(word, edition));
        return found;
    }

    /// <summary>What a literal of a COPY or REPLACE statement, its pseudo-text included, breaks: that it is not closed or the separators
    /// missing beside it and, from COBOL-2002 on, its format and content, under the rule of the initial text: the statement is part of
    /// that text whether or not the literal matches or lands anywhere. At COBOL-85 the content is judged in the text the statement
    /// gives.</summary>
    public static IEnumerable<Violation> OfStatement(in TextWord word, EditionInfo edition, bool pseudoText)
    {
        var found = new List<Violation>();
        int start = word.Start;
        if (!LiteralScreen.ReportUnterminated(word.Value, edition, (descriptor, message) => found.Add(new(descriptor.Code, descriptor.Severity, message, start)))) return found;
        if (edition.HasCompilerDirectives)
            LiteralScreen.ReportIncorrect(word.Value, edition, (code, severity, message, flag) =>
                found.Add(new(code, severity, message + " — " + FalsePathSyntax.InitialTextRule(edition), start, flag)), pseudoText);
        found.AddRange(Separators(word, edition));
        return found;
    }

    /// <summary>The literals of <paramref name="text"/>. A debugging line's are left out (without WITH DEBUGGING MODE it is a comment line,
    /// which the lexer's screens do not read either), and so are those of an embedded precompiler block, whose text is another
    /// language (§2023:4.2.14; <see cref="EmbeddedBlockEnd"/>).</summary>
    private static List<TextWord> Literals(string text, EditionInfo edition)
    {
        var literals = new List<TextWord>();
        int pos = 0;
        while (TextWordScanner.TryNext(text, ref pos, out var word, edition.HasCompilerDirectives))
        {
            if (word.Kind == TextWordKind.CharacterString) pos = Math.Max(pos, EmbeddedBlockEnd(word, edition));
            else if (word.Kind == TextWordKind.Literal && !TextCarrier.DebugLine.HoldsLineAt(text, word.Start)) literals.Add(word);
        }
        return literals;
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
        string operand = string.Concat(line.AsSpan(0, indicator), "  ", line.AsSpan(indicator + CompilerDirectiveLine.Indicator.Length));
        return [.. Literals(operand, edition).SelectMany(word => Of(word, edition))];
    }

    /// <summary>Report the separators missing beside a literal of <paramref name="initial"/>, the text a replacing action of COPY or
    /// REPLACE was applied to, and not in <paramref name="replaced"/>, the text it gave: the action took the literal away or changed the
    /// character beside it, so no later stage can see the fault. A fault that is still there is the later stage's to report. The
    /// content of a literal the action takes away is <see cref="ReplacedElementSyntax"/>'s.</summary>
    public static void ReportReplaced(MappedText initial, MappedText replaced, EditionInfo edition, Diagnostics.DiagnosticBag diagnostics)
    {
        if (!edition.HasCompilerDirectives) return;   // COBOL-85 states the rule of the COPY and REPLACE statements alone
        var before = Separators(initial.Text, edition);
        if (before.Count == 0) return;
        var after = Separators(replaced.Text, edition).Select(v => (v.Message, Place(replaced, v.At))).ToHashSet();
        foreach (var v in before)
            if (!after.Contains((v.Message, Place(initial, v.At))))
                diagnostics.Report(v.Code, v.Severity, v.Message + " — " + FalsePathSyntax.InitialTextRule(edition)
                    + ", before the replacing actions of COPY and REPLACE", initial.LocateAt(v.At), default);
    }

    private static List<Violation> Separators(string text, EditionInfo edition) =>
        [.. Literals(text, edition).Where(word => !CobolLiteral.IsUnterminated(word.Value))
            .SelectMany(word => Separators(word, edition))];

    private static IEnumerable<Violation> Separators(in TextWord word, EditionInfo edition) =>
        SeparatorRule.LiteralViolations(word.Source, word.Start, word.End - 1, edition).Select(v =>
        {
            var relaxed = SeparatorRule.RelaxedBy(v.Descriptor);
            return new Violation(v.Descriptor.Code, EditionSeverityPolicy.For(relaxed, edition), EditionSeverityPolicy.Words(relaxed, edition, v.Message), v.At);
        });

    private static (string File, int Line, int Column) Place(MappedText text, int at)
    {
        var location = text.LocateAt(at);
        return (location.FileName, location.Line, location.Column);
    }
}
