// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>
/// ⛔ THE COMPILATION-VARIABLE TABLE A PARAMETERIZED DEFINITION IS PUBLISHED WITH (the skeleton's <c>CompileState.CompilationVariables</c>;
/// ISO §2023:7.3.11.4 GR1, GR2, GR3). A variable's value is POSITIONAL: a definition is in force in "text that follows" its DEFINE (GR1)
/// until a later DEFINE of the name replaces it (GR3) or ends it (GR2, the OFF phrase), or a POP restores an earlier table
/// (§2023:7.3.20.4 GR1/GR3), so a constant entry FROM the name reads the value in force where the entry stands. The skeleton's text
/// (<see cref="SkeletonText"/>) carries no directive line, so the record states the table at the definition's first token and then each
/// change inside the definition at the token it precedes, one directive line each:
/// <list type="bullet">
/// <item><c>&gt;&gt;DEFINE name AS operand OVERRIDE</c>: a name defined at the first token;</item>
/// <item><c>@k &gt;&gt;DEFINE name AS operand OVERRIDE</c> or <c>@k &gt;&gt;DEFINE name OFF</c>: the name's state from the token at
/// ordinal <c>k</c> on, its index among the text's tokens (<see cref="SkeletonText.Tokens"/>, <see cref="ExpansionToken.Ordinal"/>).</item>
/// </list>
/// <see cref="CompileInputs.AtDefinition"/> writes it; <see cref="Timeline"/> reads it for a group that binds an expansion of the skeleton
/// read from the repository, and <see cref="WithDirectives"/> writes its changes back into an expansion's text for the compilation that
/// makes the expansion's own assembly. <c>ExpansionCompilationVariablesTests</c> holds the three to one another.
/// </summary>
internal static class RecordedVariables
{
    private const char At = '@';

    /// <summary>The record of <paramref name="atStart"/> (the directive lines in force at the first token) and <paramref name="changes"/>
    /// (each change inside the definition: the ordinal of the token it precedes and its directive line), in text order.</summary>
    public static string Write(string atStart, IEnumerable<(int Ordinal, string Directive)> changes)
    {
        var text = new StringBuilder(atStart);
        foreach (var (ordinal, directive) in changes)
            text.Append(At).Append(ordinal.ToString(CultureInfo.InvariantCulture)).Append(' ').Append(directive).Append('\n');
        return text.ToString();
    }

    /// <summary>The directive lines of <paramref name="recorded"/> in force at the definition's first token: the source an expansion's own
    /// compilation is preceded by, before the text's first line.</summary>
    public static string AtStart(string recorded) => string.Concat(Lines(recorded).Where(l => l.Ordinal is null).Select(l => l.Directive + "\n"));

    /// <summary>The table <paramref name="recorded"/> states, read under the recorded edition, each event placed at the ordinal of the token
    /// it precedes (an event in force at the first token at 0): <see cref="SiteOf"/> a token is where a use of a name there reads it.</summary>
    public static DirectiveTimeline<CompilationVariableEvent> Timeline(string recorded, int dialectLevel, bool permissive)
    {
        var lines = Lines(recorded).ToList();
        return CompilationVariableTimeline.FromDirectiveLines(string.Concat(lines.Select(l => l.Directive + "\n")), dialectLevel, permissive,
            line => lines[line - 1].Ordinal ?? 0);
    }

    /// <summary>Where a use at <paramref name="token"/> of an expansion's text reads <see cref="Timeline"/>: past every change made before
    /// its own ordinal or at it (a change is placed at the ordinal of the token it precedes, and a timeline reads the events strictly
    /// before the site).</summary>
    public static int SiteOf(IToken token) => token is ExpansionToken expansion ? expansion.Ordinal + 1
        : throw new InvalidOperationException($"the token '{token.Text}' at {token.Line}:{token.Column} is not a token of an expansion's text, "
            + "so it has no place in a recorded compilation-variable table");

    /// <summary>The text of <paramref name="tokens"/> (an expansion's, <see cref="SkeletonText.OfTokens"/>) with each change of
    /// <paramref name="recorded"/> on a line of its own before the first token at or past its ordinal, so the compilation of the text reads
    /// each variable where the definition did.</summary>
    public static string WithDirectives(IReadOnlyList<IToken> tokens, string recorded)
    {
        var changes = Lines(recorded).Where(l => l.Ordinal is not null).ToList();
        if (changes.Count == 0) return SkeletonText.OfTokens(tokens);
        var text = new StringBuilder();
        var run = new List<IToken>();
        int next = 0;
        foreach (var token in tokens)
        {
            int ordinal = ((ExpansionToken)token).Ordinal;
            if (next < changes.Count && changes[next].Ordinal <= ordinal)
            {
                Flush();
                for (; next < changes.Count && changes[next].Ordinal <= ordinal; next++) text.Append(changes[next].Directive).Append('\n');
            }
            run.Add(token);
        }
        Flush();
        for (; next < changes.Count; next++) text.Append(changes[next].Directive).Append('\n');
        return text.ToString().TrimEnd('\n');

        void Flush()
        {
            if (run.Count > 0) text.Append(SkeletonText.OfTokens(run)).Append('\n');
            run.Clear();
        }
    }

    private static IEnumerable<(int? Ordinal, string Directive)> Lines(string recorded)
    {
        foreach (string line in recorded.Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            if (line[0] != At) { yield return (null, line); continue; }
            int space = line.IndexOf(' ');
            yield return (int.Parse(line.AsSpan(1, space - 1), NumberStyles.None, CultureInfo.InvariantCulture), line[(space + 1)..]);
        }
    }
}
