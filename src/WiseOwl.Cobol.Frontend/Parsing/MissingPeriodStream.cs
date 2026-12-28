// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Handles a separator period whose absence the parse cannot see, as a fact of the token stream. Three places have one: before an
/// area-A opening, before an entry that follows the operands of a VALUE clause (<see cref="ValueOperandRun"/>, every edition
/// and both reference formats), and after the header paragraph or the end marker of a definition (<c>METHOD-ID. M</c>, <c>END METHOD M</c>,
/// ISO §2023:10.7.2) that the next header or end marker follows, which no format of either takes.
/// <para>In the COBOL-85 reference
/// format a sentence, entry, phrase or clause is continued "by starting subsequent line(s) in area B" (§1985:IV.7.2.2) and
/// "successive sentences or entries either begin in area B" (§1985:IV.7.3.3), so a token that begins its fixed-form line in
/// area A is no more of what stands before it. Two arms, one per division whose text the areas govern:
/// <list type="bullet">
/// <item>in the DATA division an INTEGER in area A is the next entry's level-number (§1985:IV.7.4): <c>01 A PIC X VALUE "A"</c>
/// then <c>01 B PIC X.</c> has lost its period before the 01;</item>
/// <item>in a SENTENCE of the procedure division a word or integer in area A that writes a header (the separator period or
/// SECTION follows it) is the next paragraph's or section's name (§1985:IV.7.3.3, §1985:IV.7.3.2): <c>MOVE "B" TO A</c> then
/// <c>P1.</c> has lost its period before P1.</item>
/// </list></para>
/// The grammar does not refuse such a token with a left-edge predicate at every operand position, which would make every decision
/// whose alternatives can begin with a name adaptive (a third of the cold parse CPU). Instead the stream
/// carries one virtual separator period immediately before the opening, so the entry or sentence ends there by the grammar's
/// own rule, and the missing period is reported once (<see cref="Violations"/>), where the reference format says it is
/// missing. A token of the virtual period is told by its empty span (<see cref="IsVirtual"/>); the error listener hears no
/// syntax error AT it, because a position that wanted an operand and finds the virtual period is the one fault already
/// reported. An edition without areas has no area-A opening (<see cref="CobolParserCoreBase.AreaAOpenings"/> is empty).
/// <para>"In a sentence" is read from the tokens, since no parse rule is open yet: the procedure division's body begins at the separator period that ends the division header, a
/// sentence ends only at a separator period, so every token whose previous program-text token is no period is inside one.
/// The division is told by its header words (<c>PROCEDURE DIVISION</c> opens it; any other division header, or
/// <c>END PROGRAM</c>, closes it).</para>
/// </summary>
internal static class MissingPeriodStream
{
    /// <summary>Is <paramref name="token"/> a virtual separator period this pass inserted? Its span is empty: it stands at the
    /// start of the opening it precedes and covers no character.</summary>
    internal static bool IsVirtual(IToken token) => token.Type == CobolLexer.DOT && token is not VirtualTokens.PhraseToken && VirtualTokens.IsVirtual(token);

    private enum Division { Elsewhere, ProcedureHeader, ProcedureBody, Data }

    /// <summary>Inserts the virtual periods into <paramref name="stream"/> (a filled stream that no parse has consumed) and
    /// answers the area-A openings of the stream as it stands after, and the number of virtual periods the stream now holds.
    /// Idempotent: a token whose previous token is a period (a virtual one included) gets none.</summary>
    internal static (IReadOnlySet<int> Openings, int Periods) InsertInto(CommonTokenStream stream, IReadOnlySet<int> openings, CobolWordsMap words)
    {
        var tokens = stream.GetTokens();
        var before = new List<(int Before, IToken Token)>();
        var division = Division.Elsewhere;
        IToken? previous = null;
        var valueOperands = new ValueOperandRun(stream);
        (int Kind, bool Ends)? named = null;     // the definition that the words since the last period head or end
        // The program text as the parse reads it: the default channel, through the one reader of it (TokenSpan).
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF };
             token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (previous is { } p && p.Type != CobolLexer.DOT
                && ((openings.Contains(token.TokenIndex) && IsMissingBefore(stream, token, division))
                    || (division == Division.Data && valueOperands.EndsBefore(p, token))
                    || (named is { } definition && BeginsAHeaderOrAnEndMarker(stream, token, words) && !StandsNowhereAfter(definition, token))))
            {
                before.Add((token.TokenIndex, VirtualTokens.At(new CommonToken(token), CobolLexer.DOT, ".")));
                valueOperands.Leave();
                named = null;
            }
            if (token.Type == CobolLexer.DOT)
                named = previous is not null && DefinitionExtents.KindOpenedBy(previous.Type) is { } opened and not (CobolLexer.FACTORY or CobolLexer.OBJECT) ? (opened, false) : null;
            else if (named is null && previous is { Type: CobolLexer.END } && DefinitionExtents.KindEndedBy(token, words) is { } ended)
                named = (ended, true);
            division = Next(division, previous, token);
            if (division == Division.Data) valueOperands.Read(token);
            previous = token;
        }
        if (before.Count == 0) return (openings, CountVirtual(tokens));

        var opening = openings.Select(i => tokens[i]).ToList();
        VirtualTokens.Insert(stream, before);
        return (opening.Select(static t => t.TokenIndex).ToHashSet(), CountVirtual(tokens));
    }

    private static int CountVirtual(IList<IToken> tokens)
    {
        int count = 0;
        foreach (var token in tokens)
            if (IsVirtual(token)) count++;
        return count;
    }

    /// <summary>Is <paramref name="token"/> the first of a division header, of the header of a definition or of an end marker?</summary>
    private static bool BeginsAHeaderOrAnEndMarker(ITokenStream stream, IToken token, CobolWordsMap words)
        => TokenSpan.NextDefault(stream, token.TokenIndex) is { } next && (token.Type switch
        {
            CobolLexer.IDENTIFICATION or CobolLexer.ENVIRONMENT or CobolLexer.DATA or CobolLexer.PROCEDURE => next.Type == CobolLexer.DIVISION,
            CobolLexer.END => DefinitionExtents.KindEndedBy(next, words) is not null && !DefinitionExtents.NamesNoDefinition(stream, next),
            _ => DefinitionExtents.KindOpenedBy(token.Type) is not null && next.Type == CobolLexer.DOT,
        });

    /// <summary>Can the header that <paramref name="token"/> begins stand nowhere after that of <paramref name="definition"/>, or after its end marker? No program or method holds the FACTORY paragraph
    /// of <c>PROGRAM-ID. P FACTORY.</c>, and a class has one instance definition, so no OBJECT paragraph follows <c>END OBJECT</c> (ISO §2023:10.6.1): the word is a wrong or surplus one of its
    /// sentence, and no period is missing before it.</summary>
    private static bool StandsNowhereAfter((int Kind, bool Ends) definition, IToken token)
        => DefinitionExtents.KindOpenedBy(token.Type) is { } kind && !DefinitionExtents.IsAUnit(kind)
           && (definition.Ends ? !DefinitionExtents.Follows(definition.Kind, kind) : !DefinitionExtents.Holds(definition.Kind, kind));

    private static bool IsMissingBefore(ITokenStream stream, IToken token, Division division) => division switch
    {
        Division.Data => token.Type == CobolLexer.INTEGERLIT,
        // A header: the separator period or SECTION follows the name, as the parse reads the stream (TokenSpan).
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

    /// <summary>The one report of each missing period: at the opening that follows each virtual period
    /// of <paramref name="stream"/>, COBOL0307 "missing token before" the opening (the period is the missing token, so the
    /// report says so rather than "cannot parse construct"), built by the one message construction every syntax error uses
    /// (<see cref="ParseErrorReport.BuildMessage"/>).
    /// <para>A foreign run the virtual period ends is refused by name first, in a report of its own.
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
                yield return (run.Start, ParseErrorReport.BuildMessage(run.Start, ErrorKind.UnwantedToken,
                    [new DiagnosticHint(new DiagnosticDescriptor(diagnostic.Code, "{0}"), HintRank.Structural, [message + "."])]));
            }
            yield return (opening, ParseErrorReport.BuildMessage(opening, ErrorKind.MissingToken,
                [new DiagnosticHint(DiagnosticDescriptors.COBOL0307, HintRank.LastGuess)]));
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
