// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The residue of a closed general format (<see cref="ClosedFormats"/>, the ONE table): what stands where such a format's
/// clause list would continue and is no clause of it, and the refusal that names it. The diagnosis arm 0g, the recovery of
/// <see cref="CobolErrorStrategy"/> and its reserved-word decision ask here.</summary>
internal static class ClosedFormatResidues
{
    /// <summary>The closed general format whose error production stands where <paramref name="token"/> — a RESERVED
    /// word, or a literal the production does not open with (in the data division's form, one that begins with an
    /// unsigned integer: <c>01 X PIC X 1,5.</c>) — failed the parse, with the form of the
    /// production that stands there, or null.
    /// <para><b>A WORD the production does open with, where the prediction failed AT it.</b>
    /// <paramref name="predictionFailedAt"/> says an adaptive prediction found no viable alternative at
    /// <paramref name="token"/>, the decision's FIRST token (<c>OffendingPosition.PredictionFailedAt</c>). An IDENTIFIER the
    /// production could open with fails there only when a TEXT-PREDICATED clause of the same list was the decision's
    /// sole syntactic survivor and its predicate refused the word: ANTLR evaluates the predicates of an SLL accept
    /// state and throws NoViableAlt at the decision's start token when none holds. <c>OBJECT-COMPUTER. XYZ FOO IS
    /// 12.</c> is the shape: the run <c>FOO</c> cannot continue at the reserved IS, so only
    /// <c>{segmentLimitAhead()}? IDENTIFIER IS? integerLiteral</c> survives, and FOO is not SEGMENT-LIMIT. The word is
    /// then exactly what the production would have refused by name: no clause of the list opens with it. The
    /// after-period exclusion below does not apply to it: the decision's own lookahead already tried every path out of
    /// the list, its period included, and none took the tokens written.</para>
    /// <para><b>The position, from the ATN.</b> ANTLR's own full-context simulation (<see cref="ResimulationWalk"/>) re-runs
    /// the parser from its current ATN state and its real invocation stack over the tokens between the parser's current
    /// token and <paramref name="token"/> — the ones a failed adaptive prediction looked past (a decision that read k
    /// tokens before it failed reports the k-th, with the decision's first token still current). If a configuration
    /// at <paramref name="token"/> holds a call of the error production (either form) on its stack, the rule making
    /// that call is the closed format's alternative list
    /// (<see cref="ClosedFormats.OfRule"/>): an IDENTIFIER there would have been taken by the error production and
    /// refused by name, and a reserved word or a literal it cannot hold is the same residue. The integer that may be
    /// the next entry's level-number is the after-period exclusion below, met in the data division's lists (<c>01 X
    /// PIC X 05 Y …</c>), where the missing period stands; the integer that heads a comma decimal (<c>1,5</c>) is no
    /// level-number and is refused here, quoted whole.
    /// So is the list whose call of the production the PARSER is still inside, a frame of the parser's own stack
    /// (<c>SOURCE-COMPUTER. XYZ WIBBLE GLOBAL.</c>: the run WIBBLE ended at GLOBAL) — the innermost
    /// list of all, since the word continues that run.
    /// Where two lists are open at once (<c>SPECIAL-NAMES. GLOBAL.</c> could continue the paragraph's entries or start
    /// a configuration-section paragraph) the INNERMOST wins: the word is written inside it. Nothing is keyed on a
    /// word or a rule name, so a closed format added to the grammar inherits this. Semantic predicates are not
    /// evaluated (it names the format of a source that has already failed; it never decides a parse).</para>
    /// <para><b>A missing separator period is NOT this.</b> A clause list such a format writes ends at a separator
    /// period, and a word that could begin what FOLLOWS that period (<c>PROCEDURE DIVISION</c>, the next <c>SD</c>,
    /// <c>WORKING-STORAGE SECTION</c> after <c>01 X PIC X</c> with its period forgotten) is far likelier the start of
    /// the next construct than a stray clause — so the walk also collects, at each period edge it reaches in the
    /// parser's own context, the tokens that may come after the period, and a word among them is left to the
    /// missing-period guess (hint 14).</para></summary>
    internal static Residue? ClosedFormatResidue(Parser recognizer, OffendingPosition at, bool predictionFailedAt)
    {
        var atn = recognizer.Atn;
        var token = at.Token;
        bool refusedWord = predictionFailedAt && token.Type == CobolLexer.IDENTIFIER;
        if (!(refusedWord || CobolKeywordTokens.IsReservedWord(token) || FaultTokenFacts.IsLiteral(token)))
            return null;
        // ⛔ A RESERVED WORD WHERE THE ENTRY'S NAME IS DUE IS THE NAME THE SOURCE WROTE, NOT A CLAUSE IT DOES NOT PRINT:
        // `01 MOVE PIC X.` writes MOVE where §2023:13.16.3 SR4 puts the entry-name, so the fault is §2023:8.3.2.1
        // 1)'s (the reserved-word report, or the extension word's own hint) and "not a clause of the data description
        // entry" would send the reader to the wrong rule.
        if (!refusedWord && at.EntryNameIsDue && recognizer is CobolParserCoreBase parser && parser.EditionWords.ReservedAsAName(token)) return null;
        var stream = (ITokenStream)recognizer.InputStream;
        // The residue is named only where the parse gave up near the parser: a closed construct carried forward, or a
        // prediction that failed past the bound, is not the place a clause list stands (ResimulationWalk.MaxResimulatedTokens).
        if (at.CarriedForward || at.Lookahead > ResimulationWalk.MaxResimulatedTokens || at.Walk is not { } walk) return null;
        // ⛔ A WORD THE CLAUSE JUST WRITTEN COULD HAVE TAKEN IS THAT CLAUSE'S, NOT A FOREIGN ONE: in
        // `OCCURS 0 TO TIMES` the clause is complete at the 0 and the TO is a word OF it, so naming the TO "not a clause"
        // blames the wrong word; the missing integer-2 (ISO §2023:13.18.38.2) is the fault, and the carried report names it.
        if (at.ClosedConstructTakes()) return null;
        // ⛔ A FOREIGN RUN IS REFUSED WHATEVER ENDED IT: `01 B PIC 9 VALEU 5.` may be a missing period
        // before a level-number, but VALEU is no clause in that reading either, and ClosedFormatPass (which a unit with a
        // parse error never reaches) would name it. The missing period is then the report's second reading, the recovery's.
        if (at.LocaleClauseRun is not null) return null;   // a clause the paragraph prints, whose locale-name is the fault
        if (at.ResidueRun is { } run && ClosedFormats.Of(run.Parent?.GetType()) is { } runFormat && !at.RunIsTheHeadersName(run))
            return new Residue(runFormat, run.RuleIndex);
        // ⛔ AN ENTRY UNDER A FOREIGN PARAGRAPH HEADER IS THE HEADER'S FAULT: `SPECIAL-NAME.` then `DECIMAL-POINT IS COMMA.` — the
        // closed paragraph list (§2023:12.3.2) does not print SPECIAL-NAME, and DECIMAL-POINT is an entry of that paragraph, so the
        // header is named (OffendingPosition.ForeignParagraphRun), as ClosedFormatPass names it when no entry follows.
        if (at.ForeignParagraphRun is { } header && ClosedFormats.Of(header.Parent?.GetType()) is { } headerFormat)
            return new Residue(headerFormat, header.RuleIndex);
        // ⛔ A SECTION OR DIVISION HEADER WRITTEN WHERE A CLAUSE LIST STANDS IS A STRUCTURE FAULT, WHATEVER ITS FIRST WORD:
        // "'SECTION' is not a clause ... for 'MAIN'" reads the header's two words as a name and a clause.
        // A foreign run that BEGINS BEFORE the header's opening word is named above all the same: the header
        // merely ended it, refuses a run whatever ended it.
        if (at.WritesAHeader) return null;
        // ⛔ A HEADER'S OPENING WORD IS NO CLAUSE EITHER, BUT IT ENDS A RUN THE SAME WAY: in `01 W-A PIC X VALEU`
        // then `LINKAGE SECTION.` the run VALEU is named above whatever ended it; a header word that ends no run is the
        // generic diagnosis's (HeaderWords).
        if (ParserGrammarFacts.HeaderWords.Contains(token.Type)) return null;
        int k = at.Lookahead;
        var probe = walk.Probe();
        // A token that may begin what follows the period is the missing period's, unless it HEADS a longer literal: the
        // comma decimal `1,5` begins with INTEGERLIT, but it is one character-string (a comma that no space follows is
        // no separator, ISO §2023:8.3.5 SR2), never a level-number — the data division's run cannot hold it.
        // A word refused where its prediction failed is exempt (above).
        // A token that begins its fixed-form line in area A begins what follows the period whatever the walk collects: the
        // reference format says so (OffendingPosition.OpensAreaA).
        bool beginsWhatFollows = at.OpensAreaA
                                 || probe.AfterPeriod.Contains(token.Type)
                                    && TokenSpan.NumericLiteralWidth(stream, k) <= 1;
        return probe.Format is { } format && (refusedWord || !beginsWhatFollows)
            ? new Residue(format, probe.Production)
            : null;
    }

    /// <summary>The refusal of <paramref name="at"/> as a closed format's residue (the 0g hint, and a run's own report): the
    /// row's code and sentence, naming the foreign run's OPENING word where the token ends a run
    /// (<see cref="OffendingPosition.ResidueRunOpening"/>) and the token itself otherwise. A run's tail
    /// belongs to the refusal (<see cref="DiagnosticHint.LeavesNoTail"/> false), a lone residue has none.</summary>
    internal static DiagnosticHint ResidueRefusal(Parser recognizer, OffendingPosition at, ClosedFormat closedFormat)
    {
        var run = at.ResidueRunOpening ?? (at.ResidueRun is null ? at.ForeignParagraphRun?.GetChild(0) as ParserRuleContext : null);
        // ⛔ A RESERVED WORD WHERE COMPUTER-NAME-1 STANDS IS THE NAME WRITTEN AS SOMETHING THAT IS NONE:
        // `OBJECT-COMPUTER. GLOBAL.` and `SOURCE-COMPUTER. MERGE.` are refused here, before any error production can take the
        // word, so the parse layer asks the one reading of the slot and says what ClosedFormatPass says of a literal there
        // (COBOL7654), not that the word is a stray clause or paragraph.
        // A user word there is not asked: the paragraph's own computerName would have taken it, so the parse refused it for what
        // follows it (`OBJECT-COMPUTER. FOO IS 12.`, a clause shape with no clause word), which is the clause list's refusal.
        if (run is null && at.Token.Type != CobolLexer.IDENTIFIER
            && ClosedFormats.ComputerNameSlotAt(recognizer.Context, at.Token) is { } paragraph)
            return new(new Diagnostics.DiagnosticDescriptor(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.ComputerNameNotASystemName.Code, "{0}"), HintRank.Structural,
                [ClosedFormats.ComputerNameRefusal(WrittenResidueItem(recognizer, at.Token), paragraph, FaultTokenFacts.EditionOf(recognizer),
                    reserved: true) + "."], null, LeavesNoTail: true);
        return new(new Diagnostics.DiagnosticDescriptor(closedFormat.Diagnostic.Code, "{0}"), HintRank.Structural,   // the catalogue code, single-sourced as every twin's is
            [closedFormat.Refusal(run is not null ? WrittenSource.Of(run) : WrittenResidueItem(recognizer, at.Token), at.OwnerName(),
                FaultTokenFacts.EditionOf(recognizer)) + "."], run?.Start, LeavesNoTail: run is null);
    }

    /// <summary>A closed format's residue: the format whose list stands there, and the error production's form
    /// (<c>unrecognizedClause</c> or <c>unrecognizedDataClause</c>) that list calls.</summary>
    internal readonly record struct Residue(ClosedFormat Format, int Production);

    /// <summary>The residue item as written from <paramref name="token"/>: the token's own text, or the whole literal it
    /// heads when the literal spans more tokens (the comma decimals <c>1,5</c> and <c>,5</c>), so the parse layer's
    /// refusal quotes a literal whole, as <c>ClosedFormatPass</c> quotes a run's opening.</summary>
    private static string WrittenResidueItem(Parser recognizer, IToken token)
    {
        var stream = (ITokenStream)recognizer.InputStream;
        for (int k = 1; k <= ResimulationWalk.MaxResimulatedTokens; k++)
        {
            var at = stream.LT(k);
            if (at.TokenIndex > token.TokenIndex || at.Type == TokenConstants.EOF) break;
            if (at.TokenIndex != token.TokenIndex) continue;
            int width = TokenSpan.NumericLiteralWidth(stream, k);
            return width > 1 ? stream.GetText(at, stream.LT(k + width - 1)) : WrittenSource.Of(token);
        }
        return WrittenSource.Of(token);
    }
}
