// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Frontend.Cst;

/// <summary>
/// One paragraph whose general format prints a SINGLE separator period after its entries, while the grammar
/// superset-parses an optional period after every entry so the misplaced one can be refused by name.
/// </summary>
/// <param name="Format">The paragraph's general format, as every table that screens it names and cites it
/// (<see cref="GeneralFormat"/>).</param>
/// <param name="Printed">What the format prints, completing "the general format prints …" in the diagnostic.</param>
/// <param name="OwnSentence">The one clause the format prints as a SENTENCE OF ITS OWN, closed by its own period
/// (§2023:12.4.6.2's APPLY COMMIT clause), or null where the paragraph is a single sentence.</param>
/// <param name="Printed2002">What the 2002 format prints where it differs from <paramref name="Printed"/>, or null. Every row
/// writes it (kb/Work PB6488).</param>
/// <param name="Printed2014">What the 2014 format prints where it differs from <paramref name="Printed"/>, or null to take
/// <paramref name="Printed2002"/>'s words.</param>
/// <param name="Printed1985">What the 1985 format prints where it differs from <paramref name="Printed"/>, or null.</param>
public sealed record ParagraphPeriod(GeneralFormat Format, string Printed, Type? OwnSentence, string? Printed2002,
    string? Printed2014, string? Printed1985 = null)
{
    /// <summary>What the format prints, completing "the general format prints …", in the edition in force.</summary>
    public string PrintedIn(EditionInfo edition) =>
        edition.Cite(Printed1985 ?? Printed, Printed, y2002: Printed2002, y2014: Printed2014);

    /// <summary>How many sentences the format prints, each closed by a period of its own: one, and a second from COBOL-2023, whose
    /// I-O-CONTROL format prints the <see cref="OwnSentence"/> clause as one (§2023:12.4.6.2). In a format whose clauses have a bracket
    /// of their own inside the bracket that holds the period, a sentence may be written as its period alone.</summary>
    [EditionDerived]
    public int SentencesIn(EditionInfo edition) => OwnSentence is not null && edition.IoControlPrintsTwoSentences ? 2 : 1;

    /// <summary>The rule that binds the punctuation a format prints, in the edition in force: §2023:5.2.1, and at COBOL-85
    /// §1985:IV.4.2.1 SR3 (the separator period "must be used only to indicate the end of a sentence, or as shown in formats").</summary>
    public static string PunctuationRule(EditionInfo edition) => edition.Cite("§1985:IV.4.2.1 SR3", "§2023:5.2.1", y2002: "§2002:5.1", y2014: "§2014:5.2");
}

/// <summary>One sentence of a paragraph: its entries and the separator period that closes it (null when the
/// paragraph ends without one).</summary>
public sealed record ParagraphSentence(IReadOnlyList<ParserRuleContext> Entries, ITerminalNode? Period);

/// <summary>
/// ⛔ THE ONE TABLE OF PARAGRAPHS WHOSE SEPARATOR PERIODS ARE SUPERSET-PARSED, keyed by the
/// paragraph's parse-tree context.
///
/// <para>WHY. ISO §2023:12.4.6.2 (I-O-CONTROL), §2023:12.3.7.2 (SPECIAL-NAMES) and §2023:12.3.8.2 (REPOSITORY) each print ONE
/// closing separator period after the paragraph's entries (I-O-CONTROL a second one around its APPLY COMMIT
/// clause), and §2023:5.2.1 binds the punctuation a format prints. The three grammar rules wrote <c>(entry DOT?)*</c>
/// and nothing read the periods, so a period after EVERY entry, or none after the last, compiled clean at every
/// edition — one shape in three rules. The grammar keeps the punctuation superset so the refusal can NAME the rule
/// (the design's §3.10 posture), and <c>ClosedFormatPass</c> reads every row through <see cref="Sentences"/>.
/// The SOURCE-COMPUTER and OBJECT-COMPUTER paragraphs (§2023:12.3.5.2, §2023:12.3.6.2) carry the superset for a parse-time
/// reason: their second period is optional in the grammar so the optional computer-name's
/// prediction can commit to the paragraph, and a reserved word after the name is named in the paragraph's format.
/// The period the syntax rules require (§2023:12.3.5.3 SR1, §2023:12.3.6.3 SR4: it goes only with nothing written) is the
/// same COBOL3408 here.
/// <c>ParagraphPeriodDriftTests</c> holds every grammar rule that writes <c>DOT?</c> or <c>DOT*</c> to a row here, so a paragraph
/// that gains the shape cannot parse into silence.</para>
/// </summary>
public static class ParagraphPeriods
{
    /// <summary>Every paragraph rule that writes an optional separator period, by the context type ANTLR generates
    /// for it; enumerable so the drift test can compare it with the grammar in both directions.</summary>
    public static readonly FrozenDictionary<Type, ParagraphPeriod> ByContext =
        new Dictionary<Type, ParagraphPeriod>
        {
            // §2023:12.4.6.2, rendered (PDF p363 / folio 333): `I-O-CONTROL. [[apply-commit-clause].] [[{same-clause}…].]`.
            [typeof(Core.IoControlParagraphContext)] = new(GeneralFormat.IoControlParagraph,
                "one separator period after the run of SAME clauses, and one after the APPLY COMMIT clause, which is "
                + "a sentence of its own", typeof(Core.ApplyCommitClauseContext),
                // §2002:12.3.5.1 and §2014:12.4.5.1: `I-O-CONTROL. [ [ { same-clause } … ] . ]`, no APPLY COMMIT clause; §1985:VII.2.10.2:
                // `I-O-CONTROL. [ [ RERUN … ] … [ SAME … ] … [ MULTIPLE FILE … ] … . ]`.
                Printed2002: "one separator period, closing the paragraph after its last clause", Printed2014: null,
                Printed1985: "one separator period, closing the paragraph after its last clause"),
            // §2023:12.3.7.2: `SPECIAL-NAMES. [clauses] … .` — §2023:12.3.7.3 SR31 lets one period go only when no clause is written.
            [typeof(Core.SpecialNamesParagraphContext)] = new(GeneralFormat.SpecialNamesParagraph,
                "one separator period, after the last clause", null, Printed2002: null, Printed2014: null),
            // §2023:12.3.8.2: `REPOSITORY. [ { specifier } … . ]` — the period printed inside the bracket, once.
            [typeof(Core.RepositoryParagraphContext)] = new(GeneralFormat.RepositoryParagraph,
                "one separator period, after the last specifier", null, Printed2002: null, Printed2014: null),
            // §2023:12.3.5.2: `SOURCE-COMPUTER. [ computer-name-1 ] .` — §2023:12.3.5.3 SR1 lets the second period go only when
            // the name is not written (§2014:12.3.4.2 SR1 the same); at 2002 the WITH DEBUGGING MODE clause holds the period
            // too (§2002:12.2.4.2 SR1). Superset-parsed so the name's prediction commits.
            [typeof(Core.SourceComputerParagraphContext)] = new(GeneralFormat.SourceComputerParagraph,
                "a second separator period after computer-name-1, which only a paragraph without it may omit "
                + "(§2023:12.3.5.3 SR1)", null,
                Printed2002: "a second separator period after computer-name-1 and the WITH DEBUGGING MODE clause, which only a "
                    + "paragraph with neither may omit (§2002:12.2.4.2 SR1)",
                Printed2014: "a second separator period after computer-name-1, which only a paragraph without it may omit "
                    + "(§2014:12.3.4.2 SR1)",
                Printed1985: "its entries and the one separator period that closes them inside a single bracket, so the period comes "
                    + "only with an entry"),
            // §2023:12.3.6.2: `OBJECT-COMPUTER. [ computer-name-1 ] [ clauses ] .` — §2023:12.3.6.3 SR4 lets the second period go
            // only when neither the name nor a clause is written (SOURCE-COMPUTER's twin).
            [typeof(Core.ObjectComputerParagraphContext)] = new(GeneralFormat.ObjectComputerParagraph,
                "a second separator period after computer-name-1 and the clauses, which only a paragraph with neither "
                + "may omit (§2023:12.3.6.3 SR4)", null,
                Printed2002: "a second separator period after computer-name-1 and the clauses, which only a paragraph with "
                    + "neither may omit (§2002:12.2.5.2 SR4)",
                Printed2014: "a second separator period after computer-name-1 and the clauses, which only a paragraph with "
                    + "neither may omit (§2014:12.3.5.2 SR4)",
                Printed1985: "its entries and the one separator period that closes them inside a single bracket, so the period comes "
                    + "only with an entry"),
        }.ToFrozenDictionary();

    /// <summary>The paragraph's sentences in source order: the entries between its header's period and each later
    /// separator period. The header is the paragraph's first two children (the paragraph name and its period). A
    /// sentence with no entries is a lone period, which <see cref="LonePeriods"/> reads.</summary>
    public static IReadOnlyList<ParagraphSentence> Sentences(ParserRuleContext paragraph)
    {
        var sentences = new List<ParagraphSentence>();
        var entries = new List<ParserRuleContext>();
        for (int i = 2; i < paragraph.ChildCount; i++)
        {
            switch (paragraph.GetChild(i))
            {
                case ParserRuleContext entry:
                    entries.Add(entry);
                    break;
                case ITerminalNode period when period.Symbol.Type == CobolLexer.DOT:
                    if (entries.Count > 0) sentences.Add(new ParagraphSentence(entries, period));
                    entries = [];
                    break;
            }
        }
        if (entries.Count > 0) sentences.Add(new ParagraphSentence(entries, null));
        return sentences;
    }

    /// <summary>The separator periods after the header's that close NO entry, in source order: each follows the header's period or
    /// another period (<c>SOURCE-COMPUTER. .</c>, <c>I-O-CONTROL. SAME AREA FOR F1 F2. .</c>). A format admits one for each sentence it
    /// prints and the paragraph leaves empty (<see cref="ParagraphPeriod.SentencesIn"/>): in I-O-CONTROL (§2023:12.4.6.2, §2002:12.3.5.1,
    /// §2014:12.4.5.1, §1985:VII.2.10.2) and the 1985 SPECIAL-NAMES paragraph (§1985:VI.4.5.2) because every clause has a bracket of its
    /// own inside the bracket that holds the period, and in SOURCE-COMPUTER, OBJECT-COMPUTER and SPECIAL-NAMES from 2002 because the
    /// period stands outside the brackets (§2023:12.3.5.3 SR1, §2023:12.3.6.3 SR4 and §2023:12.3.7.3 SR31 let one go; the 2002 text's
    /// 12.2.4.2 SR1, 12.2.5.2 SR4 and 12.2.6.2 SR27 the same). The 1985 SOURCE-COMPUTER and OBJECT-COMPUTER formats (§1985:VI.4.3.2,
    /// §1985:VI.4.4.2) print an UNBRACKETED computer-name inside that bracket, so there the period comes only with the name, which
    /// <c>VersionConformancePass</c>'s edition gate reads here. The one reader of a lone period.</summary>
    public static IReadOnlyList<ITerminalNode> LonePeriods(ParserRuleContext paragraph)
    {
        List<ITerminalNode>? lone = null;
        for (int i = 2; i < paragraph.ChildCount; i++)
            if (paragraph.GetChild(i) is ITerminalNode { Symbol.Type: CobolLexer.DOT } period && paragraph.GetChild(i - 1) is ITerminalNode)
                (lone ??= []).Add(period);
        return lone ?? [];
    }

    /// <summary>Whether <paramref name="entry"/> is the clause <paramref name="row"/> prints as a sentence of its own.</summary>
    public static bool IsOwnClause(ParagraphPeriod row, ParserRuleContext entry)
        => row.OwnSentence is { } own && entry.ChildCount == 1 && entry.GetChild(0).GetType() == own;

    /// <summary>Whether <paramref name="sentence"/> is the clause <paramref name="row"/> prints as a sentence of its
    /// own: exactly one entry, whose single child is that clause.</summary>
    public static bool IsOwnSentence(ParagraphPeriod row, ParagraphSentence sentence)
        => sentence.Entries is [var entry] && IsOwnClause(row, entry);
}
