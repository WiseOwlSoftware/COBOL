// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;           // ITerminalNode: a paragraph's separator period
using WiseOwl.Cobol.Compiler.Binding;             // EditionContext
using WiseOwl.Cobol.Editions.Diagnostics; // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Cst;         // ClosedFormats: the one table of closed general formats
using WiseOwl.Cobol.Frontend.Parsing;   // CobolParserCore; WrittenSource: the opening item quoted as written
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The one place a closed general format's residue is refused by name: a post-bind parse-tree rule set run from
/// <see cref="ValidationSchedule"/>'s fused walk, beside <see cref="ExpressionFormationPass"/>.
///
/// <para>What it closes. A catch-all word run that matches any run of words is,
/// wherever it sits in an alternative list, a total sink for everything the named alternatives miss. It is
/// no vendor hook: a vendor extension is accepted by its own rule, which the register of nonstandard
/// extensions names (<c>NonstandardExtensionRegister</c>), never by a catch-all. A sink swallows: at every edition and
/// every strictness, with no diagnostic anywhere, so §2023:4.2.2's warning obligation ("An implementation shall
/// provide a warning mechanism … to indicate violations of the general formats and the explicit syntax rules of
/// standard COBOL") could not be met for a construct the compiler never represented.</para>
///
/// <para>Why one pass and one table, not a diagnostic site per format: closing a sink one site at a time leaves siblings
/// open, and a search of the grammar by rule name does not find an inline alternative such as the I-O-CONTROL
/// paragraph's, which is not a named <c>xxxClause : genericClause</c> wrapper. The grammar has one error production, in two forms
/// (<c>unrecognizedClause</c>, and <c>unrecognizedDataClause</c> where a level-number may follow the list, whose run
/// holds no literal that begins with an unsigned integer), this pass is its one consumer, and
/// <see cref="ClosedFormats.ByContext"/> is its one table, which the parse layer reads too, for the residue the
/// production cannot hold: a reserved word, or a literal the data form cannot hold (<c>1,5</c>), at its position is
/// refused by <c>CobolErrorStrategy</c> with the row's own code and sentence;
/// <c>ClosedFormatDriftTests</c> derives the obligation from the generated parser, in both directions, so a new closed
/// format cannot parse into silence and a stale row cannot linger. Adding a closed format is the error production (the
/// form its follow set calls for, which the drift test checks) plus a table row, no code here changes. (The pass owns one
/// more error production of the same posture, <c>misplacedSpecialNamesForPhrase</c>, a known phrase written in a
/// position no format prints; see <see cref="OnMisplacedSpecialNamesForPhrase"/>, and the punctuation half of
/// five paragraph formats, their separator periods, read through <see cref="ParagraphPeriods"/>; see
/// <see cref="ScreenParagraphPeriods"/>.)</para>
///
/// <para>Why a parse-tree walk and not a binder hook: a binder hook cannot reach everything. The §2023:13.16.2 refusal cannot live in
/// <c>DataEntryBinder.BindEntry</c>, which is not reached for every written entry: the level-66 and level-88 paths return before it, so
/// a refusal placed there would drop an unrecognized word on <c>88 CN WIBBLE VALUE 1.</c> in silence. Some of the
/// other formats have no binder entry point at all: an unrecognized
/// CONFIGURATION SECTION or IDENTIFICATION DIVISION paragraph binds nothing by construction. A walk over the
/// parse tree sees the written syntax whether or not anything binds it.</para>
///
/// <para>Severity. Error at every edition and every strictness, through <see cref="EditionContext.Error(DiagnosticMessage)"/> and
/// not the declined/removed seam: this is not an optional element this implementation declines (§2023:4.2.7) nor a
/// construct of another edition (§2023:8.9), it is source no edition of the standard admits, and there is no
/// permissive reading of it that is not "compile something the programmer did not write".</para>
/// </summary>
/// <param name="edition">The compilation's diagnostics and edition.</param>
/// <param name="judges">Which nodes the parse read as written, in a source with a syntax error (<see cref="FaultedSourceScreens"/>);
/// null for a tree that parsed.</param>
internal sealed class ClosedFormatPass(EditionContext edition, Func<ParserRuleContext, bool>? judges = null) : IRuleWalkParticipant
{
    private readonly EditionContext _edition = edition;

    /// <summary>The screen for the fused post-bind walk of every text of the group (an expansion's text read from the repository too).
    /// It registers one every-rule handler, which refuses the error productions and runs the clause-repetition and
    /// paragraph-period screens on every other node it descends into.</summary>
    public static ClosedFormatPass For(EditionContext edition) => new(edition);

    public void Register(FusedRuleWalk.RuleSetBuilder rules) => rules.OnEveryRule(OnRule);

    /// <summary>The every-rule handler. It does not descend into a PROCEDURE DIVISION: the error production (either form) is reachable only from the
    /// identification division, the environment division and the data division (every row of
    /// <see cref="ClosedFormats.ByContext"/> is in one of those three), so the largest part of a real compilation
    /// unit carries none. The skip cannot hide one of those divisions: a nested program's divisions are siblings of
    /// <c>procedureDivision</c> in <c>programUnit</c>, a method's <c>dataDivision?</c> is a sibling of its
    /// <c>procedureDivision?</c> inside <c>methodDefinition</c>, and the FACTORY / OBJECT paragraphs spell their
    /// method list with literal tokens rather than the <c>procedureDivision</c> rule.
    /// <para>The other half of a closed format: an element the figure prints once, written twice.
    /// Every rule node's clause children are screened against <see cref="ClauseCardinalities"/>: the
    /// parse-tree walk reaches every written entry (level-88 and level-66 entries, which return from
    /// <c>BindEntry</c> early, included), and a new clause list is one table row.</para></summary>
    private bool OnRule(ParserRuleContext node)
    {
        if (node is CobolParserCore.ProcedureDivisionContext) return false;
        if (judges?.Invoke(node) == false) return true;
        switch (node)
        {
            case CobolParserCore.UnrecognizedClauseContext c: return Refuse(c);
            case CobolParserCore.UnrecognizedDataClauseContext d: return Refuse(d);
            case CobolParserCore.MisplacedSpecialNamesForPhraseContext m: return OnMisplacedSpecialNamesForPhrase(m);
        }
        ScreenClauseRepetition(node);
        if (ParagraphPeriods.ByContext.TryGetValue(node.GetType(), out var periods))
            ScreenParagraphPeriods(node, periods);
        return true;
    }

    /// <summary>The punctuation half of a closed format. ISO §2023:12.4.6.2, §2023:12.3.7.2 and §2023:12.3.8.2
    /// print one separator period after the paragraph's entries (§2023:12.4.6.2 a second only around the APPLY COMMIT
    /// clause, a sentence of its own) and §2023:5.2.1 binds "the words, phrases, clauses, punctuation, and operands in
    /// each general format". The grammar superset-parses a period after every entry so the refusal can name the
    /// rule: a period that splits the paragraph is COBOL3407, at the period; a paragraph that ends without its
    /// closing period is COBOL3408, at its last entry, and so is an APPLY COMMIT clause written in one sentence with SAME
    /// clauses at 2023, where the format closes it with a period of its own. A period that closes no entry stands for a sentence
    /// of the format left empty (<see cref="ParagraphPeriods.LonePeriods"/>), so one more than the edition's format prints is COBOL3407.
    /// Error at every edition: the 1985, 2002, 2014 and 2023 formats all print the single period. The SOURCE-COMPUTER and OBJECT-COMPUTER rows (§2023:12.3.5.2, §2023:12.3.6.2)
    /// read the same way: a paragraph with nothing after its header has no sentence, which is the
    /// one spelling §2023:12.3.5.3 SR1 and §2023:12.3.6.3 SR4 let omit the second period.</summary>
    private void ScreenParagraphPeriods(ParserRuleContext paragraph, ParagraphPeriod row)
    {
        var sentences = ParagraphPeriods.Sentences(paragraph);
        ScreenLonePeriods(paragraph, row, sentences);
        if (sentences.Count == 0) return;
        if (row.SentencesIn(_edition.Edition) > 1) ScreenOwnSentence(row, sentences);
        // The one period the format lets stand between two sentences: the boundary of the first sentence that is the
        // clause it prints as a sentence of its own (the APPLY COMMIT clause), the period closing it, or, when it is
        // the last sentence, the period closing the sentence before it. Every other inner period splits a sentence.
        ITerminalNode? licensed = null;
        int own = -1;
        for (int i = 0; sentences.Count > 1 && i < sentences.Count && own < 0; i++)
            if (ParagraphPeriods.IsOwnSentence(row, sentences[i])) own = i;
        if (own >= 0) licensed = sentences[own < sentences.Count - 1 ? own : own - 1].Period;
        for (int i = 0; i < sentences.Count - 1; i++)
        {
            var period = sentences[i].Period!;   // every sentence but the last is closed by the period that ends it
            if (period == licensed) continue;
            using var at = _edition.At(period.Symbol);
            _edition.Error(DiagnosticArms.ParagraphInteriorPeriod.SeparatorPeriodFollowsParagraphGoesGeneral, row.Format.Subject,
                WrittenOpening(sentences[i].Entries[^1]), WrittenOpening(sentences[i + 1].Entries[0]),
                row.Format.CitationIn(_edition.Edition), row.PrintedIn(_edition.Edition),
                ParagraphPeriod.PunctuationRule(_edition.Edition));
        }
        if (sentences[^1].Period is null)
        {
            var last = sentences[^1].Entries[^1];
            using var at = _edition.At(last.Stop);
            _edition.Error(DiagnosticArms.ParagraphPeriodMissing.EndsAfterWithoutSeparatorPeriodGeneral, row.Format.Subject,
                WrittenOpening(last), row.Format.CitationIn(_edition.Edition), row.PrintedIn(_edition.Edition),
                ParagraphPeriod.PunctuationRule(_edition.Edition));
        }
    }

    /// <summary>The lone periods beyond those the edition's format admits, one for each sentence it prints that no entry fills
    /// (COBOL3407 at each).</summary>
    private void ScreenLonePeriods(ParserRuleContext paragraph, ParagraphPeriod row, IReadOnlyList<ParagraphSentence> sentences)
    {
        var lone = ParagraphPeriods.LonePeriods(paragraph);
        if (lone.Count == 0) return;
        bool own = sentences.Any(s => s.Entries.Any(e => ParagraphPeriods.IsOwnClause(row, e)));
        bool others = sentences.Any(s => s.Entries.Any(e => !ParagraphPeriods.IsOwnClause(row, e)));
        int admitted = row.SentencesIn(_edition.Edition) - (own ? 1 : 0) - (others ? 1 : 0);
        foreach (var period in lone.Skip(Math.Max(admitted, 0)))
        {
            using var at = _edition.At(period.Symbol);
            _edition.Relaxed(RelaxedRules.RedundantPeriod, DiagnosticArms.ParagraphInteriorPeriod.SeparatorPeriodClosesNoClauseParagraph.With(row.Format.Subject,
                row.Format.CitationIn(_edition.Edition), row.PrintedIn(_edition.Edition),
                ParagraphPeriod.PunctuationRule(_edition.Edition)));
        }
    }

    /// <summary>The clause the format prints as a sentence of its own, written in one sentence with another clause: the period
    /// between the two is missing (COBOL3408, at the end of the first of them).</summary>
    private void ScreenOwnSentence(ParagraphPeriod row, IReadOnlyList<ParagraphSentence> sentences)
    {
        foreach (var sentence in sentences)
            for (int i = 1; i < sentence.Entries.Count; i++)
            {
                var (before, after) = (sentence.Entries[i - 1], sentence.Entries[i]);
                if (ParagraphPeriods.IsOwnClause(row, before) == ParagraphPeriods.IsOwnClause(row, after)) continue;
                using var at = _edition.At(before.Stop);
                _edition.Error(DiagnosticArms.ParagraphPeriodMissing.NoSeparatorPeriodStandsBetweenGeneral, row.Format.Subject,
                    WrittenOpening(before), WrittenOpening(after), row.Format.CitationIn(_edition.Edition),
                    row.PrintedIn(_edition.Edition), ParagraphPeriod.PunctuationRule(_edition.Edition));
            }
    }

    /// <summary>Count the once-only elements <paramref name="container"/>'s clause children fill and diagnose each that is
    /// written more than once (ISO §2023:5.2.6.2, §2023:5.2.7), through the one <see cref="UnrepeatedElements"/> reader the
    /// RD entry already uses, or, for a figure whose clauses sit in choice indicators (§2023:5.2.6.4,
    /// <see cref="ClauseFigure.ChoiceIndicators"/>), through <see cref="ChoiceIndicators"/>. Reported at the second occurrence: the one that makes the entry non-conforming. Where
    /// the list's figure fixes the order (<see cref="ClauseFigure.Sequence"/>), an element written after one the figure
    /// prints later is refused too (§2023:5.2.1), at the element written out of place, a repeatable
    /// element ranked like a once-only one. The figure is the
    /// one the targeted edition prints (<see cref="ClauseList.At"/>: the COBOL-85 identification
    /// division's comment-entry paragraphs are counted and ranked at 85 only).</summary>
    private void ScreenClauseRepetition(ParserRuleContext container)
    {
        Dictionary<(GeneralFormat Format, Type Element), (ClauseList List, ClauseFigure Figure, List<ParserRuleContext> Written)>? seen = null;
        (int Rank, ParserRuleContext Clause)? latest = null;   // the element the figure prints last among those written so far
        for (int i = 0; i < container.ChildCount; i++)
        {
            if (container.GetChild(i) is not ParserRuleContext clause
                || !ClauseCardinalities.ByClauseContext.TryGetValue(clause.GetType(), out var row)) continue;
            var figure = row.At(_edition.DialectLevel);
            if (ClauseCardinalities.ElementOf(figure, clause) is not { } element) continue;
            if (!figure.Repeats(element))
            {
                seen ??= [];
                var key = (row.Format, element);
                if (seen.TryGetValue(key, out var prior)) prior.Written.Add(clause);
                else seen[key] = (row, figure, [clause]);
            }
            // A repeatable element is ranked too: the 1985 SPECIAL-NAMES figure orders its repeatable clauses.
            if (figure.RankOf(element) is not { } rank) continue;
            // An equal rank is a repeat: the count above reports a once-only one, the figure's ellipsis licenses a
            // repeatable one; only a strictly lower rank is out of order.
            if (latest is { } last && rank < last.Rank) ReportOutOfOrder(container, row.Format, clause, last.Clause);
            else latest = (rank, clause);
        }
        if (seen is null) return;
        foreach (var (list, figure, occurrences) in seen.Values)
        {
            int count = occurrences.Count;
            if (count < 2) continue;
            using var at = _edition.At(occurrences[1]);
            // A paragraph list (the identification division, the CONFIGURATION SECTION) names its elements
            // "paragraph"s, as the closed-format refusal does: both read the one format's noun. One element may be
            // spelled more than one way (USAGE MESSAGE-TAG and USAGE INDEX are both the usage clause): then
            // every spelling is named, so the message never says a clause written once was written twice.
            var openings = occurrences.Select(WrittenOpening).Distinct(StringComparer.OrdinalIgnoreCase).ToList();
            string subject = $"{list.Format.Subject}{OwnerSuffix(container)}", written = openings.Count == 1
                ? $"the {list.Format.Noun} '{openings[0]}'"
                : $"the same {list.Format.Noun} ({string.Join(", ", openings.Select(o => $"'{o}'"))})";
            string format = list.Format.CitationIn(_edition.Edition);
            // A figure whose clauses sit in choice indicators is §2023:5.2.6.4's, read by the one choice-indicator reader
            // (COBOL2104); any other repeated bracket is §2023:5.2.6.2 / §2023:5.2.7's (COBOL2423).
            if (figure.ChoiceIndicators) ChoiceIndicators.AtMostOnce(_edition, count, subject, written, format, construct: null);
            else UnrepeatedElements.AtMostOnce(_edition, count, subject, written, format, orderFree: figure.Sequence is null);
        }
    }

    /// <summary>ISO §2023:5.2.1: "The words, phrases, clauses, punctuation, and operands in each general format shall be
    /// written in the compilation group in the sequence given in the general format, unless otherwise specified by
    /// the rules of that format." Reported at <paramref name="clause"/>, the element written after
    /// <paramref name="printedLater"/> although the figure prints it first (COBOL2987).</summary>
    private void ReportOutOfOrder(ParserRuleContext container, GeneralFormat format, ParserRuleContext clause,
        ParserRuleContext printedLater)
    {
        using var at = _edition.At(clause);
        var refusal = DiagnosticArms.FormatElementOutOfOrder.WrittenAfterGeneralFormatPrintsBefore.With(format.Subject,
            OwnerSuffix(container), WrittenOpening(clause), WrittenOpening(printedLater), format.CitationIn(_edition.Edition),
            _edition.Edition.FormatSequenceRule);
        // The paragraphs of the section and the clauses of the paragraph are each found by its own words, so their order carries no meaning.
        if (container is CobolParserCore.SpecialNamesParagraphContext or CobolParserCore.ConfigurationSectionContext)
            _edition.Relaxed(RelaxedRules.ConfigurationOrder, refusal);
        else _edition.Error(refusal);
    }

    private static string OwnerSuffix(ParserRuleContext container)
        => ClosedFormats.OwnerName(container) is { Length: > 0 } n ? $" '{n}'" : "";

    /// <summary>The first words of a clause as the programmer wrote them (at most 32 characters), to name it in the message.</summary>
    private static string WrittenOpening(ParserRuleContext clause)
    {
        string text = WrittenSource.Of(clause);
        text = string.Join(' ', text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        return text.Length <= 32 ? text : text[..32] + "…";
    }

    /// <summary>The refusal. The format is identified by the parent context (the alternative list the error
    /// production was written into) so one visitor serves every closed format and a new one needs no arm. Its
    /// wording and code are the row's (<see cref="ClosedFormat.Refusal"/>, <see cref="ClosedFormat.Diagnostic"/>),
    /// shared with the parse layer's refusal of a reserved word or a literal the data form cannot hold at the same
    /// position (<c>CobolErrorStrategy</c>), which the production cannot take. The word quoted is the
    /// run's opening item as written, a word or a whole literal (<c>OBJECT-COMPUTER. XYZ "LIT".</c>
    /// quotes "LIT", <c>01 A PIC X -1.</c> quotes -1 rather than its sign). The production has two forms, the data
    /// division's holding no unsigned integer; both are refused here, the same way.</summary>
    private bool Refuse(ParserRuleContext ctx)
    {
        // The one refusal of the node, shared with the missing-period report (ClosedFormats.RefusalOf): a
        // row-less list, the computer-name slot (COBOL7654) and the row's own sentence.
        // An entry under a paragraph header the list does not print is that paragraph's, refused with its header
        // (ClosedFormats.IsEntryOfForeignParagraph): `SOURCE-COMPUTERS. WISEOWL.` is one fault, not two.
        if (ClosedFormats.IsEntryOfForeignParagraph(ctx)) return false;
        var (diagnostic, message) = ClosedFormats.RefusalOf(ctx, _edition.Edition);
        _edition.Error(DiagnosticArms.ClosedFormatUnrecognizedClause.ErrorProduction.With(message).For(diagnostic));
        return false;   // nothing below an error production is diagnosed: one diagnostic per word run
    }

    /// <summary>A SPECIAL-NAMES FOR phrase written after its clause's definition, the second error
    /// production this pass owns, and the same posture: source no edition admits, refused at every edition and
    /// every strictness. ISO §2023:12.3.7.2 prints <c>FOR {ALPHANUMERIC | NATIONAL}</c> only immediately after the name
    /// the ALPHABET / CLASS clause declares, and before the first symbolic-character-1 of SYMBOLIC CHARACTERS; the
    /// trailing spelling belongs to no dialect (GnuCOBOL too takes the phrase only before IS). One method serves all three
    /// clauses, so one spelling gets one answer in each.</summary>
    private bool OnMisplacedSpecialNamesForPhrase(CobolParserCore.MisplacedSpecialNamesForPhraseContext ctx)
    {
        string clause = ctx.Parent switch
        {
            CobolParserCore.AlphabetClauseContext a => $"ALPHABET {WrittenSource.Of(a.cobolWord())}",
            CobolParserCore.ClassDefinitionClauseContext c => $"CLASS {WrittenSource.Of(c.cobolWord(0))}",
            _ => "SYMBOLIC CHARACTERS",
        };
        string where = ctx.Parent is CobolParserCore.SymbolicCharactersClauseContext
            ? "before the first symbolic-character-1" : "between the name and IS";
        var phrase = ctx.specialNamesForPhrase();
        string words = WrittenSource.Of(phrase);
        _edition.Error(DiagnosticArms.SpecialNamesForPhraseMisplaced.PhraseFollowsClauseDefinitionPhraseBelongs, clause, words, where);
        return false;
    }
}
