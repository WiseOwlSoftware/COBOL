// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using Antlr4.Runtime;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Frontend.Cst;

/// <summary>
/// One clause list whose general format prints every element in its OWN bracket with no ellipsis — and so permits
/// each element at most once (ISO §2023:5.2.6.2: a bracket allows the element "or that portion of the general format may
/// be omitted"; §2023:5.2.7: only an ellipsis licenses repetition) — keyed in <see cref="ClauseCardinalities.ByClauseContext"/>
/// by the parse-tree context of the alternative list the clauses are written into.
/// </summary>
/// <param name="Format">The general format, as every table that screens it names and cites it, at every edition
/// (<see cref="GeneralFormat"/>): an <see cref="Earlier"/> figure is the same format as an earlier
/// edition printed it, so it is cited by that edition's subclause of the same format.</param>
/// <param name="Figure">What the figure prints from the edition it was introduced in (or COBOL-2002) on.</param>
/// <param name="Earlier">⛔ THE EDITION DECISION: the figure an EARLIER edition printed for the same
/// list, where it differs from <paramref name="Figure"/> — below <see cref="EarlierFigure.Until"/> the screen reads that
/// figure instead (<see cref="At"/>). Null when every edition the compiler targets prints this figure, or prints a subset
/// of it whose missing elements its own edition gates refuse (the OPTIONS clauses a later edition introduced). A row needs
/// one only when an earlier figure counts an element this figure does not — the COBOL-85 identification division's five
/// comment-entry paragraphs, which the 2023 figure does not print at all.
/// <c>ClauseCardinalityDriftTests</c> holds every figure of the chain to the same obligations as the row's own.</param>
public sealed record ClauseList(GeneralFormat Format, ClauseFigure Figure, EarlierFigure? Earlier = null)
{
    /// <summary>The figure the edition <paramref name="year"/> prints for this list: <see cref="Figure"/>, or the
    /// <see cref="Earlier"/> chain's figure in force at that edition.</summary>
    public ClauseFigure At(int year)
    {
        var figure = Figure;
        for (var earlier = Earlier; earlier is not null && !new Editions.EditionWindow(earlier.Until).IsInForceAt(year); earlier = earlier.Earlier)
            figure = earlier.Figure;
        return figure;
    }

    /// <summary>This list's figure and every earlier edition's, newest first.</summary>
    public IEnumerable<ClauseFigure> Figures()
    {
        yield return Figure;
        for (var earlier = Earlier; earlier is not null; earlier = earlier.Earlier)
            yield return earlier.Figure;
    }
}

/// <summary>What one edition's figure of a <see cref="ClauseList"/> prints: which elements repeat, which alternatives of
/// the grammar's list are none of its elements, and the order it fixes.</summary>
/// <param name="Repeatable">The figure's elements that ARE allowed to repeat: an ellipsis follows them in the figure
/// (the file control entry's ALTERNATE RECORD KEY and collating-sequence clauses, §2023:12.4.5.1; the 1985 SPECIAL-NAMES
/// paragraph's switch entries, ALPHABET, SYMBOLIC CHARACTERS and CLASS clauses), or the alternative is a meta-language
/// term such as §2023:13.16.2's validation-clauses that stands for several clauses some of which carry an ellipsis. They
/// are never counted, and where the figure fixes the order they are RANKED like any other element
/// (<see cref="Sequence"/>: a 1985 CLASS clause written before an ALPHABET clause is out of order however
/// many of each are written).</param>
/// <param name="NotInFigure">The alternatives of the grammar's list that are NOT elements of this figure at all: an
/// error production (refused by name elsewhere), or a clause or paragraph of another edition's figure, which that
/// edition's gate refuses here (the identification division's AUTHOR … SECURITY at 2002+, its OPTIONS paragraph at 85;
/// the 2002 SPECIAL-NAMES clauses at 85). Neither counted nor ranked. Every alternative in neither set is
/// once-only.</param>
/// <param name="Sequence">⛔ THE ORDER DECISION, which every figure makes explicitly. ISO §2023:5.2.1: "The
/// words, phrases, clauses, punctuation, and operands in each general format shall be written in the compilation
/// group in the sequence given in the general format, unless otherwise specified by the rules of that format." Null
/// when a rule of the format DOES specify otherwise — the row's comment names that syntax rule (§2023:13.16.3 SR4 for the
/// data description entry, §2023:13.4.5.3 SR2 for the FD, …). Otherwise every element of the figure, once-only and
/// repeatable alike, in the sequence the figure prints them, and <c>ClosedFormatPass</c> refuses an element written
/// after one the figure prints later (COBOL2987): the OPTIONS paragraph (§2023:11.9.2), the CONFIGURATION SECTION
/// (§2023:12.3.2), the identification division (§2023:11.2.1) and the SPECIAL-NAMES paragraph (§2023:12.3.7.2, and
/// each earlier edition's own figure) print a fixed sequence of brackets, and none has a rule that frees it.
/// <c>ClauseCardinalityDriftTests</c> requires a sequence to hold exactly the list's alternatives outside
/// <see cref="NotInFigure"/>, so a clause added to such a list cannot go unranked.</param>
/// <param name="ChoiceIndicators">⛔ WHICH RULE A REPEAT BREAKS: true when the figure encloses its clauses in CHOICE
/// INDICATORS (ISO §2023:5.2.6.4 — each alternative at most once, in any order; the OBJECT-COMPUTER paragraph's
/// §2023:12.3.6.2), so <c>ClosedFormatPass</c> reports a repeat through the one choice-indicator reader
/// (<c>ChoiceIndicators.AtMostOnce</c>, COBOL2104) and not as a bracket without an ellipsis (§2023:5.2.6.2, §2023:5.2.7;
/// COBOL2423). A choice-indicator group is order-free by the same clause, so it carries no
/// <see cref="Sequence"/>.</param>
/// <param name="MetaTerms">The alternatives that stand for a meta-language term whose format prints its own sub-figure, so the
/// elements are that term's alternatives (§2023:13.16.2 and §2002:13.14.1 "where validation-clauses is:"): each
/// counted and ranked by its own type, in <see cref="Repeatable"/> when the sub-figure prints its ellipsis.</param>
public sealed record ClauseFigure(IReadOnlySet<Type> Repeatable, IReadOnlySet<Type> NotInFigure,
    IReadOnlyList<Type>? Sequence, bool ChoiceIndicators = false, IReadOnlySet<Type>? MetaTerms = null)
{
    /// <summary>The meta-term alternatives (<see cref="MetaTerms"/>), none when the figure has no sub-figure.</summary>
    public IReadOnlySet<Type> MetaTerms { get; } = MetaTerms ?? new HashSet<Type>();

    /// <summary>Whether <paramref name="element"/> may be written more than once (<see cref="Repeatable"/>).</summary>
    public bool Repeats(Type element) => Repeatable.Contains(element);

    /// <summary>The position of <paramref name="element"/> in <see cref="Sequence"/>, or null when the list's
    /// order is free or the element is not ranked.</summary>
    public int? RankOf(Type element)
    {
        if (Sequence is null) return null;
        for (int i = 0; i < Sequence.Count; i++)
            if (Sequence[i] == element) return i;
        return null;
    }
}

/// <summary>An earlier edition's figure for a <see cref="ClauseList"/>: in force for every edition year below
/// <paramref name="Until"/> (the year of the first edition that printed the newer figure), and, below an
/// <paramref name="Earlier"/> figure's own <see cref="Until"/>, that one instead.</summary>
public sealed record EarlierFigure(int Until, ClauseFigure Figure, EarlierFigure? Earlier = null);

/// <summary>
/// ⛔ THE ONE TABLE OF "EACH ELEMENT AT MOST ONCE" CLAUSE LISTS — the <see cref="ClosedFormats"/> twin
/// for the other half of what a closed general format says. <see cref="ClosedFormats"/> refuses a WORD the format
/// does not print; this refuses a clause the format prints ONCE but the source writes twice
/// (<c>01 N USAGE DISPLAY USAGE BINARY PIC 9(3).</c> compiled at every edition and the last USAGE silently won).
///
/// <para><b>Why a table and not a count in each binder.</b> The grammar can say "any order" with one <c>*</c> and
/// "each once" only by enumerating every ordering, so the grammar writes the <c>*</c> and the "each once" half is
/// read in ONE place (<c>ClosedFormatPass</c>) from this table. A count written in <c>BindEntry</c> as
/// <c>extraUsages.Count &gt; 0</c> covers USAGE and nothing else; the table covers every alternative of the list
/// and the NEXT alternative automatically, because <c>ClauseCardinalityDriftTests</c> requires every alternative
/// of every listed context to be classified once-only or repeatable — the decision cannot be skipped.</para>
///
/// <para>Rows are the lists whose printed formats were read for ellipses: the §2023:13.16.2 data description entry,
/// the §2023:13.15.2 report group description entry, the §2023:13.4.5.2 file description entry, the §2023:13.4.6.2 sort-merge
/// file description entry and the §2023:12.4.5.1 file control entry — each free in ORDER by a syntax rule, or (the SD)
/// printing one element — and the
/// §2023:11.9.2 OPTIONS paragraph, the §2023:12.3.2 CONFIGURATION SECTION and the §2023:11.2.1 identification division, whose figures
/// fix the order too (<see cref="ClauseFigure.Sequence"/>). (The RD entry and its PAGE clause count
/// their own elements through <c>UnrepeatedElements</c>.) The §2023:12.3.6.2 OBJECT-COMPUTER paragraph is a row too (its
/// clauses sit in choice indicators, §2023:5.2.6.4, below 2002 in the 1985 figure's fixed sequence).
/// The SPECIAL-NAMES paragraph is a row (§2023:12.3.7.2: four once-only clauses among repeatable ones, in a fixed
/// sequence; the 2002 and 1985 figures fix their own sequences). The I-O-CONTROL list is not: its format repeats most elements. A row whose list an earlier edition printed differently carries that
/// figure too (<see cref="ClauseList.Earlier"/>), and <c>ClosedFormatPass</c> screens the figure of
/// the edition it compiles for (<see cref="ClauseList.At"/>).</para>
/// </summary>
public static class ClauseCardinalities
{
    private static readonly IReadOnlySet<Type> None = new HashSet<Type>();

    public static readonly FrozenDictionary<Type, ClauseList> ByClauseContext =
        new Dictionary<Type, ClauseList>
        {
            // §2023:13.16.2 Format 1 prints twenty-one separate brackets, none with an ellipsis. The validation-clauses
            // meta-term prints its own sub-figure (§2023:13.16.2, §2002:13.14.1): its clauses are elements of the entry, each in
            // its own bracket, and only INVALID WHEN and the validate-status clause carry an ellipsis (VARYING's is inside its
            // braces). DEFAULT and DESTINATION are built; a second one is a bracket written twice. ORDER: free,
            // §2023:13.16.3 SR4 ("The remaining clauses may be written in any order").
            [typeof(Core.DataDescriptionClauseContext)] =
                new(GeneralFormat.DataDescriptionEntry, new(
                    new HashSet<Type> { typeof(Core.ValidateInvalidClauseContext), typeof(Core.ValidateStatusClauseContext) },
                    new HashSet<Type> { typeof(Core.UnrecognizedDataClauseContext) },
                    Sequence: null,
                    MetaTerms: new HashSet<Type> { typeof(Core.ValidationClauseContext) })),

            // §2023:13.15.2: sixteen brackets and one braced choice {source | sum | value}, no ellipsis. ORDER: free,
            // §2023:13.15.3 SR2 ("All other clauses may be written in any order").
            [typeof(Core.ReportGroupClauseContext)] =
                new(GeneralFormat.ReportGroupDescriptionEntry, new(None, None, Sequence: null)),

            // §2023:13.4.5.2 Formats 1-3: every element in its own bracket (`IS EXTERNAL` and `IS GLOBAL` are two). ORDER:
            // free, §2023:13.4.5.3 SR2 ("The clauses that follow file-name-1 may appear in any order").
            [typeof(Core.FileDescriptionClauseContext)] =
                new(GeneralFormat.FileDescriptionEntry, new(None,
                    new HashSet<Type> { typeof(Core.UnrecognizedDataClauseContext) }, Sequence: null)),

            // §2023:13.4.6.2: `SD file-name-1 [ record-clause ] .` (and the '85 DATA RECORDS clause, removal-gated at
            // 2002). ORDER: nothing to order — the figure prints one element.
            [typeof(Core.SortMergeDescriptionClauseContext)] =
                new(GeneralFormat.SortMergeFileDescriptionEntry, new(None,
                    new HashSet<Type> { typeof(Core.UnrecognizedDataClauseContext) }, Sequence: null)),

            // §2023:12.4.5.1: only `ALTERNATE RECORD KEY … …` and `[ collating-sequence-clause ] …` carry an ellipsis.
            // ORDER: free after SELECT, §2023:12.4.5.2 SR1 ("The clauses that follow the SELECT clause may appear in any
            // order"; the grammar puts SELECT first).
            [typeof(Core.FileControlClausesContext)] =
                new(GeneralFormat.FileControlEntry, new(
                    new HashSet<Type> { typeof(Core.AlternateKeyClauseContext), typeof(Core.FileCollatingSequenceClauseContext) },
                    new HashSet<Type> { typeof(Core.UnrecognizedClauseContext) },
                    Sequence: null)),

            // §2023:11.9.2 (RENDERED, PDF p302 / folio 272): `OPTIONS.` then seven separate brackets and an independent
            // `[.]` — no ellipsis and no choice indicators — and §2023:11.9.3 has one syntax rule (the period), so no rule
            // frees the ORDER: §2023:5.2.1 binds the printed sequence. The grammar's order-free
            // `optionsClause+` is the superset this row narrows to the figure.
            [typeof(Core.OptionsClauseContext)] =
                new(GeneralFormat.OptionsParagraph, new(None, None,
                    Sequence:
                    [
                        typeof(Core.ArithmeticClauseContext), typeof(Core.DefaultRoundedClauseContext),
                        typeof(Core.EntryConventionClauseContext), typeof(Core.FloatBinaryClauseContext),
                        typeof(Core.FloatDecimalClauseContext), typeof(Core.OptionsInitializeClauseContext),
                        typeof(Core.IntermediateRoundingClauseContext),
                    ])),

            // §2023:12.3.2 (RENDERED, PDF p313 / folio 283): four bracketed paragraphs in a fixed sequence, and §2023:12.3.3's
            // three syntax rules place the section, never reorder it — so §2023:5.2.1 binds the sequence and each
            // paragraph is written at most once (`SPECIAL-NAMES.` before
            // `SOURCE-COMPUTER.`, or two SPECIAL-NAMES paragraphs, compiled clean).
            [typeof(Core.ConfigurationParagraphContext)] =
                new(GeneralFormat.ConfigurationSection, new(None,
                    new HashSet<Type> { typeof(Core.UnrecognizedClauseContext) },
                    Sequence:
                    [
                        typeof(Core.SourceComputerParagraphContext), typeof(Core.ObjectComputerParagraphContext),
                        typeof(Core.SpecialNamesParagraphContext), typeof(Core.RepositoryParagraphContext),
                    ])),

            // §2023:11.2.1: the identification division prints `[ options-paragraph ]` ONCE after the PROGRAM-ID (or other
            // identifying) paragraph, which the grammar already places first — so a second OPTIONS paragraph, which
            // OptionsBinder never read (the first one won in silence), is a repeat.
            // The figure fixes its sequence and ranks one element here. The AUTHOR … SECURITY and REMARKS
            // comment-entry paragraphs are not elements of this figure at all: the five are COBOL-85's, removed at
            // 2002, and REMARKS is in no held edition; the removal gates refuse them (COBOL0902; under --permissive a warning, and
            // they are still not counted against a figure that does not print them).
            //
            // ⛔ EARLIER: THE COBOL-85 FIGURE, in force below 2002: §1985:VI.3.2.1.1 (VCR row 7.10).
            // ANSI X3.23-1985 prints the PROGRAM-ID paragraph, then `[ AUTHOR. [ comment-entry ] … ]`, `[ INSTALLATION. … ]`,
            // `[ DATE-WRITTEN. … ]`, `[ DATE-COMPILED. … ]` and `[ SECURITY. … ]`: each paragraph in its own bracket,
            // the ellipsis on the comment-entry and never on the paragraph, so each is written at most once and in
            // that sequence (the same bracket, ellipsis and sequence conventions ISO §2023:5.2.6.2, §2023:5.2.7 and §2023:5.2.1 state).
            // Measured against the in-repository corpora (5,958 sources): none repeats or reorders them, and the 38
            // NIST CCVS-85 programs that write them all keep this sequence. Its OPTIONS paragraph is a 2002
            // introduction, refused at 85 (COBOL0804), and REMARKS, which the 1985 figure does not print, is refused at
            // every edition: neither is counted.
            [typeof(Core.IdentificationParagraphContext)] =
                new(GeneralFormat.IdentificationDivision, new(None,
                    new HashSet<Type>
                    {
                        typeof(Core.AuthorParagraphContext), typeof(Core.InstallationParagraphContext),
                        typeof(Core.DateWrittenParagraphContext), typeof(Core.DateCompiledParagraphContext),
                        typeof(Core.SecurityParagraphContext), typeof(Core.RemarksParagraphContext),
                        typeof(Core.UnrecognizedClauseContext),
                    },
                    Sequence: [typeof(Core.OptionsParagraphContext)]),
                    Earlier: new(2002,
                        new(None,
                            new HashSet<Type>
                            {
                                typeof(Core.OptionsParagraphContext), typeof(Core.RemarksParagraphContext),
                                typeof(Core.UnrecognizedClauseContext),
                            },
                            Sequence:
                            [
                                typeof(Core.AuthorParagraphContext), typeof(Core.InstallationParagraphContext),
                                typeof(Core.DateWrittenParagraphContext), typeof(Core.DateCompiledParagraphContext),
                                typeof(Core.SecurityParagraphContext),
                            ]))),

            // §2023:12.3.6.2 (RENDERED, PDF p315 / folio 285): the OBJECT-COMPUTER paragraph encloses its two clauses, CHARACTER
            // CLASSIFICATION and PROGRAM COLLATING SEQUENCE, in CHOICE INDICATORS within brackets, which §2023:5.2.6.4 defines as
            // zero or more of the alternatives, each at most once, in any order: the elements are once-only and the ORDER is
            // free (this list's counts live in this table; the table counts it, the ONE choice-indicator reader ChoiceIndicators.AtMostOnce reports it as COBOL2104 — ChoiceIndicators: true). The '85 clauses MEMORY SIZE and SEGMENT-LIMIT are not elements of this
            // figure — the removal gate (COBOL0902) refuses them at 2002+ — so they are not counted against it.
            //
            // ⛔ EARLIER: THE COBOL-85 FIGURE, in force below 2002, QUOTED from the 1985 text
            // (VERSION_CHANGE_REFERENCE row 7.7): §1985:VI.4.4.2 prints `OBJECT-COMPUTER. [ computer-name
            // [ MEMORY SIZE integer-1 { WORDS | CHARACTERS | MODULES } ] [ PROGRAM COLLATING SEQUENCE IS alphabet-name-1 ] . ]`
            // and the composite language skeleton of Section V adds `[ SEGMENT-LIMIT IS segment-number ]` after them —
            // three clauses, each in its own bracket with no ellipsis and no choice indicators, so each is written at most
            // once and in that sequence (§2023:5.2.6.2, §2023:5.2.7, §2023:5.2.1 state the conventions). CHARACTER
            // CLASSIFICATION is a 2002 introduction, refused at 85 by its own gate, so it is not counted.
            [typeof(Core.ObjectComputerClauseContext)] =
                new(GeneralFormat.ObjectComputerParagraph, new(None,
                    new HashSet<Type>
                    {
                        typeof(Core.MemorySizeClauseContext), typeof(Core.SegmentLimitClauseContext),
                        typeof(Core.UnrecognizedClauseContext),
                    },
                    Sequence: null, ChoiceIndicators: true),
                    Earlier: new(2002,
                        new(None,
                            new HashSet<Type>
                            {
                                typeof(Core.CharacterClassificationClauseContext), typeof(Core.UnrecognizedClauseContext),
                            },
                            Sequence:
                            [
                                typeof(Core.MemorySizeClauseContext), typeof(Core.ProgramCollatingSequenceClauseContext),
                                typeof(Core.SegmentLimitClauseContext),
                            ]))),

            // §2023:12.3.7.2 (RENDERED, PDF p320 / folio 290): each element in its own bracket; the alphabet-name-clause,
            // CLASS, CURRENCY SIGN, dynamic-length-structure-clause, LOCALE, the switch-name/feature-name/device-name
            // entry and the symbolic-characters-clause carry an ellipsis, and CRT STATUS, CURSOR, DECIMAL-POINT and ORDER
            // TABLE do not, so each of those four is written at most once (§2023:5.2.6.2, §2023:5.2.7). §2014:12.3.6.1
            // (RENDERED, PDF p255 / folio 231) prints the same figure, so it serves 2014 too.
            // ORDER: §2023:5.2.1 (§2014:5.2) binds the printed sequence — "The words, phrases, clauses, punctuation, and
            // operands in each general format shall be written in the compilation group in the sequence given in the
            // general format, unless otherwise specified by the rules of that format" — and no syntax rule of
            // §2023:12.3.7.3 (§2014:12.3.6.2) frees it; the standard says "may appear in any order" where it means it, as
            // for the clauses after SELECT. The owner's decision (kb/Work PB7482): a strict refusal at every edition,
            // COBOL2987 at each misplaced clause. In this figure the switch-name entry stands AFTER LOCALE.
            //
            // ⛔ EARLIER: THE COBOL-2002 FIGURE, in force below 2014: §2002:12.2.6.1 (RENDERED, PDF p216 / folio 194)
            // prints the switch-name/feature-name/device-name entry FIRST, then the alphabet-name-clause, the
            // symbolic-characters-clause, LOCALE, ORDER TABLE, CLASS, CURRENCY SIGN, DECIMAL-POINT, CURSOR and CRT STATUS,
            // with the same ellipses, and §2002:5.1 binds that sequence in the same words. The dynamic-length-structure
            // clause is a 2014 introduction its own gate refuses at 2002; it is not an element of this figure.
            //
            // ⛔ EARLIER: THE COBOL-85 FIGURE, in force below 2002: §1985:VI.4.5.2 prints the
            // implementor-name entries, then the ALPHABET, SYMBOLIC CHARACTERS and CLASS clauses, each with an
            // ellipsis, then `[CURRENCY SIGN IS literal-6]` and `[DECIMAL-POINT IS COMMA]` with none: CURRENCY SIGN and
            // DECIMAL-POINT once each (§1985:IV.2.1.5 gives repetition only where an ellipsis stands), and every clause
            // in that sequence (§1985:IV.2.1: "Clauses must be written in the sequence given in the general formats").
            // The 2002 clauses (CRT STATUS, CURSOR, LOCALE, ORDER TABLE, dynamic-length-structure) are not elements of
            // the 1985 figure; their own gates refuse them at 85.
            [typeof(Core.SpecialNameEntryContext)] =
                new(GeneralFormat.SpecialNamesParagraph, new(
                    new HashSet<Type>
                    {
                        typeof(Core.AlphabetClauseContext), typeof(Core.ClassDefinitionClauseContext),
                        typeof(Core.CurrencySignClauseContext), typeof(Core.DynamicLengthStructureClauseContext),
                        typeof(Core.LocaleClauseContext), typeof(Core.ImplementorSwitchEntryContext),
                        typeof(Core.SymbolicCharactersClauseContext),
                    },
                    new HashSet<Type> { typeof(Core.UnrecognizedClauseContext) },
                    Sequence:
                    [
                        typeof(Core.AlphabetClauseContext), typeof(Core.ClassDefinitionClauseContext),
                        typeof(Core.CrtStatusClauseContext), typeof(Core.CurrencySignClauseContext),
                        typeof(Core.CursorClauseContext), typeof(Core.DecimalPointClauseContext),
                        typeof(Core.DynamicLengthStructureClauseContext), typeof(Core.LocaleClauseContext),
                        typeof(Core.ImplementorSwitchEntryContext), typeof(Core.SymbolicCharactersClauseContext),
                        typeof(Core.OrderTableClauseContext),
                    ]),
                    Earlier: new(2014,
                        new(
                            new HashSet<Type>
                            {
                                typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
                                typeof(Core.SymbolicCharactersClauseContext), typeof(Core.LocaleClauseContext),
                                typeof(Core.ClassDefinitionClauseContext), typeof(Core.CurrencySignClauseContext),
                            },
                            new HashSet<Type>
                            {
                                typeof(Core.DynamicLengthStructureClauseContext), typeof(Core.UnrecognizedClauseContext),
                            },
                            Sequence:
                            [
                                typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
                                typeof(Core.SymbolicCharactersClauseContext), typeof(Core.LocaleClauseContext),
                                typeof(Core.OrderTableClauseContext), typeof(Core.ClassDefinitionClauseContext),
                                typeof(Core.CurrencySignClauseContext), typeof(Core.DecimalPointClauseContext),
                                typeof(Core.CursorClauseContext), typeof(Core.CrtStatusClauseContext),
                            ]),
                        Earlier: new(2002,
                            new(
                                new HashSet<Type>
                                {
                                    typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
                                    typeof(Core.SymbolicCharactersClauseContext), typeof(Core.ClassDefinitionClauseContext),
                                },
                                new HashSet<Type>
                                {
                                    typeof(Core.CrtStatusClauseContext), typeof(Core.CursorClauseContext),
                                    typeof(Core.LocaleClauseContext), typeof(Core.OrderTableClauseContext),
                                    typeof(Core.DynamicLengthStructureClauseContext), typeof(Core.UnrecognizedClauseContext),
                                },
                                Sequence:
                                [
                                    typeof(Core.ImplementorSwitchEntryContext), typeof(Core.AlphabetClauseContext),
                                    typeof(Core.SymbolicCharactersClauseContext), typeof(Core.ClassDefinitionClauseContext),
                                    typeof(Core.CurrencySignClauseContext), typeof(Core.DecimalPointClauseContext),
                                ])))),
        }.ToFrozenDictionary();

    /// <summary>The figure element a written clause fills: its alternative's context type (every grammar alternative is ONE
    /// figure element — the FD's <c>IS EXTERNAL</c> and <c>IS GLOBAL</c> brackets are the two rules <c>externalClause</c> and <c>globalClause</c>);
    /// null when the alternative is not an element of the figure (<see cref="ClauseFigure.NotInFigure"/>).</summary>
    public static Type? ElementOf(ClauseFigure figure, ParserRuleContext clause)
    {
        if (clause.ChildCount != 1 || clause.GetChild(0) is not ParserRuleContext alternative) return null;
        // A meta-language term whose format prints its own sub-figure ("where validation-clauses is:"): the element is the term's alternative.
        if (figure.MetaTerms.Contains(alternative.GetType())) return ElementOf(figure, alternative);
        Type type = alternative.GetType();
        return figure.NotInFigure.Contains(type) ? null : type;
    }
}
