// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ A SEPARATOR PERIOD FORGOTTEN BEFORE AN AREA-A OPENING IS A FACT OF THE TOKEN STREAM, NOT A PREDICATE ON EVERY OPERAND
/// (kb/Work PB6811, which moved it off the grammar; kb/Work PB6011, PB6018, which made it a rule). In the COBOL-85 reference
/// format a sentence, entry, phrase or clause is continued "by starting subsequent line(s) in area B" (§1985:IV.7.2.2) and
/// "successive sentences or entries either begin in area B" (§1985:IV.7.3.3), so a token that begins its fixed-form line in
/// area A is no more of what stands before it. Two arms, one per division whose text the areas govern:
/// <list type="bullet">
/// <item>in the DATA division an INTEGER in area A is the next entry's level-number (§1985:IV.7.4): <c>01 A PIC X VALUE "A"</c>
/// then <c>01 B PIC X.</c> has lost its period before the 01;</item>
/// <item>in a SENTENCE of the procedure division a word or integer in area A that writes a header (the separator period or
/// SECTION follows it) is the next paragraph's or section's name (§1985:IV.7.3.3, §1985:IV.7.3.2): <c>MOVE "B" TO A</c> then
/// <c>P1.</c> has lost its period before P1.</item>
/// </list>
/// The parse used to refuse such a token at every operand position with a left-edge <c>{!nextEntryOpensHere()}?</c>, which
/// made every decision whose alternatives can begin with a name adaptive (a third of the cold parse CPU). Here the stream
/// carries ONE virtual separator period immediately before the opening, so the entry or sentence ends there by the grammar's
/// own rule, and the missing period is reported once (<see cref="Violations"/>), where the reference format says it is
/// missing. A token of the virtual period is told by its empty span (<see cref="IsVirtual"/>); the error listener hears no
/// syntax error AT it, because a position that wanted an operand and finds the virtual period is the one fault already
/// reported. Nothing is inserted at an edition without areas (<see cref="CobolParserCoreBase.AreaAOpenings"/> is empty), so
/// the stream there is the lexer's.
/// <para>THE TOKEN-LEVEL READING OF "IN A SENTENCE". The parser asked inside the rule <c>sentence</c>; the stream asks the
/// same fact from its tokens: the procedure division's body begins at the separator period that ends the division header, a
/// sentence ends only at a separator period, so every token whose previous program-text token is no period is inside one.
/// The division is told by its header words (<c>PROCEDURE DIVISION</c> opens it; any other division header, or
/// <c>END PROGRAM</c>, closes it).</para>
/// </summary>
internal static class MissingPeriodStream
{
    /// <summary>Is <paramref name="token"/> a virtual separator period this pass inserted? Its span is empty: it stands at the
    /// start of the opening it precedes and covers no character.</summary>
    internal static bool IsVirtual(IToken token) => token.Type == CobolLexer.DOT && token.StopIndex < token.StartIndex;

    private enum Division { Elsewhere, ProcedureHeader, ProcedureBody, Data }

    /// <summary>Inserts the virtual periods into <paramref name="stream"/> (a filled stream that no parse has consumed) and
    /// answers the area-A openings of the stream as it stands after, and the number of virtual periods the stream now holds.
    /// Idempotent: an opening whose previous token is a period (a virtual one included) gets none.</summary>
    internal static (IReadOnlySet<int> Openings, int Periods) InsertInto(CommonTokenStream stream, IReadOnlySet<int> openings)
    {
        var tokens = stream.GetTokens();
        if (openings.Count == 0) return (openings, CountVirtual(tokens));

        var before = new List<int>();   // the index of each token a virtual period precedes
        var division = Division.Elsewhere;
        IToken? previous = null;
        // The program text as the parse reads it: the default channel, through the one reader of it (TokenSpan, kb/Work PB6241).
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF };
             token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (previous is { } p && p.Type != CobolLexer.DOT && openings.Contains(token.TokenIndex) && IsMissingBefore(stream, token, division))
                before.Add(token.TokenIndex);
            division = Next(division, previous, token);
            previous = token;
        }
        if (before.Count == 0) return (openings, CountVirtual(tokens));

        var merged = new List<IToken>(tokens.Count + before.Count);
        var remapped = new HashSet<int>(openings.Count);
        int next = 0;
        for (int i = 0; i < tokens.Count; i++)
        {
            if (next < before.Count && before[next] == i)
            {
                merged.Add(Period(tokens[i]));
                next++;
            }
            if (openings.Contains(tokens[i].TokenIndex)) remapped.Add(merged.Count);
            merged.Add(tokens[i]);
        }
        tokens.Clear();
        foreach (var token in merged) tokens.Add(token);
        for (int i = 0; i < tokens.Count; i++)
            if (tokens[i] is IWritableToken writable) writable.TokenIndex = i;
        stream.Seek(0);
        return (remapped, CountVirtual(tokens));
    }

    private static int CountVirtual(IList<IToken> tokens)
    {
        int count = 0;
        foreach (var token in tokens)
            if (IsVirtual(token)) count++;
        return count;
    }

    private static bool IsMissingBefore(ITokenStream stream, IToken token, Division division) => division switch
    {
        Division.Data => token.Type == CobolLexer.INTEGERLIT,
        // A header: the separator period or SECTION follows the name, as the parse reads the stream (TokenSpan, kb/Work PB6241).
        Division.ProcedureBody => ParserGrammarFacts.IsProcedureNameToken(token.Type)
                                  && TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.DOT or CobolLexer.SECTION },
        _ => false,
    };

    private static Division Next(Division division, IToken? previous, IToken token)
    {
        switch (token.Type)
        {
            case CobolLexer.DIVISION:
                return previous?.Type switch
                {
                    CobolLexer.PROCEDURE => Division.ProcedureHeader,
                    CobolLexer.DATA => Division.Data,
                    _ => Division.Elsewhere,
                };
            case CobolLexer.DOT when division == Division.ProcedureHeader:
                return Division.ProcedureBody;
            case CobolLexer.PROGRAM when previous?.Type == CobolLexer.END:
                return Division.Elsewhere;
            default:
                return division;
        }
    }

    /// <summary>The virtual period before <paramref name="opening"/>: at its line and column, with no characters.</summary>
    private static IToken Period(IToken opening)
        => new CommonToken(opening) { Type = CobolLexer.DOT, Text = ".", StartIndex = opening.StartIndex, StopIndex = opening.StartIndex - 1 };

    /// <summary>⛔ THE ONE REPORT OF EACH MISSING PERIOD (kb/Work PB6011, PB6018): at the opening that follows each virtual period
    /// of <paramref name="stream"/>, COBOL0307 "missing token before" the opening (the period IS the missing token, so the
    /// report says so rather than "cannot parse construct"), built by the one message construction every syntax error uses
    /// (<see cref="ParseErrorDiagnoses.BuildMessage"/>).
    /// <para>⛔ A FOREIGN RUN THE VIRTUAL PERIOD ENDS IS REFUSED BY NAME FIRST, in a report of its own (kb/Work PB4301, PB6811).
    /// With the period carried by the stream the entry before it parses whole, its run in the error production
    /// (<c>01 W-X PIC X FOO</c> then <c>05 W-Y</c> in area A), yet the missing period is a syntax error, so
    /// <c>ClosedFormatPass</c>, which only a unit that parsed reaches, never names it. The run is no clause whichever way the
    /// period goes, so it is refused here, as the pass would (<see cref="ClosedFormats.RefusalOf"/>) and as the parse layer
    /// does at an edition without areas, where the parse dies at the opening (<c>CobolErrorStrategy.Report</c>).</para></summary>
    internal static IEnumerable<(IToken At, ParseError Error)> Violations(ITokenStream stream, IParseTree tree, EditionInfo edition)
    {
        Dictionary<int, ParserRuleContext>? runsEndingAt = null;   // an error production node, by the index of its last token
        for (int i = 0; i < stream.Size; i++)
        {
            if (!IsVirtual(stream.Get(i)) || TokenSpan.NextDefault(stream, i) is not { } opening) continue;
            runsEndingAt ??= ErrorProductionsByStop(tree);
            if (TokenSpan.PreviousDefault(stream, i) is { } last && runsEndingAt.TryGetValue(last.TokenIndex, out var run))
            {
                var (diagnostic, message) = ClosedFormats.RefusalOf(run, edition);
                yield return (run.Start, ParseErrorDiagnoses.BuildMessage(run.Start, ErrorKind.UnwantedToken,
                    [new ParseErrorDiagnoses.DiagnosticHint(new DiagnosticDescriptor(diagnostic.Code, "{0}"), HintRank.Structural, [message + "."])]));
            }
            yield return (opening, ParseErrorDiagnoses.BuildMessage(opening, ErrorKind.MissingToken,
                [new ParseErrorDiagnoses.DiagnosticHint(DiagnosticDescriptors.COBOL0307, HintRank.LastGuess)]));
        }
    }

    /// <summary>Every error production node (<see cref="ClosedFormats.IsErrorProduction"/>) of <paramref name="tree"/>, by the
    /// index of its last token. The procedure division holds none (every row of <see cref="ClosedFormats.ByContext"/> is in
    /// another division), so it is not walked.</summary>
    private static Dictionary<int, ParserRuleContext> ErrorProductionsByStop(IParseTree tree)
    {
        var runs = new Dictionary<int, ParserRuleContext>();
        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            if (pending.Pop() is not ParserRuleContext node || node is CobolParserCore.ProcedureDivisionContext) continue;
            if (ClosedFormats.IsErrorProduction(node.RuleIndex))
            {
                if (node.Stop is { } stop) runs[stop.TokenIndex] = node;
                continue;   // nothing below an error production is another
            }
            for (int c = 0; c < node.ChildCount; c++) pending.Push(node.GetChild(c));
        }
        return runs;
    }
}
