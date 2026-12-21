// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE READER OF A GENERAL FORMAT'S CHOICE INDICATORS — ISO §2023:5.2.6.4 — for the half a grammar cannot
/// express.
///
/// <para><b>What the figure says.</b> A brace or bracket carrying choice indicators (the `|` bars just inside
/// it) means: "When enclosed by brackets, zero or more of the alternatives contained within the choice
/// indicators shall be specified, but any single alternative may be specified only once" (braces: one or more),
/// and "The alternatives may be specified in any order." A parser rule can say ZERO-OR-MORE and ANY ORDER with
/// one <c>*</c>; it can say ONLY ONCE only by enumerating every ordering, which is factorial in the number of
/// alternatives and unreadable at three. So the grammar writes <c>(a | b | c)*</c> and the ONLY-ONCE half is
/// read here, once, by every format that has such a group.</para>
///
/// <para><b>Why it is a type and not an <c>if</c> at the verb</b> (CLAUDE.md rule 5). The GOBACK
/// tail was written <c>(raisingPhrase | statusPhrase)?</c> — an ordered at-most-ONE stack — so four legal
/// spellings were refused as syntax errors. Relaxing that one rule to <c>*</c> and writing "if both, error" at
/// the GOBACK binder would make the NEXT figure with choice indicators need its own second copy. §2023:14.9.18.2 is
/// not the only such figure; §2023:14.9.20.2's category-name brace, §2023:13.18.13.2's FOR ALPHANUMERIC / FOR NATIONAL
/// pair and §2023:12.3.6.2's SOURCE-COMPUTER clauses each read the same rule, and each wrote it out again. A ClauseCardinalities row whose figure sits in choice indicators (the OBJECT-COMPUTER paragraph, ClauseList.ChoiceIndicators) counts for itself and reports through the count overload below, so the rule keeps one message and one code.</para>
/// </summary>
internal static class ChoiceIndicators
{
    /// <summary>Take the ONE occurrence of a choice-indicator alternative that a general format admits, and
    /// diagnose a repeat (§2023:5.2.6.4, "any single alternative may be specified only once"). Returns the FIRST
    /// occurrence so binding continues on a shape the rest of the binder can read; null when the alternative
    /// was not specified at all — which the enclosing BRACKET makes legal, and which is why this returns a
    /// nullable rather than demanding one.</summary>
    /// <param name="edition">The one diagnostic sink.</param>
    /// <param name="occurrences">Every parse of this alternative, in written order (ANTLR's array for a
    /// <c>*</c>/<c>+</c> sub-rule).</param>
    /// <param name="statement">The statement as the user wrote it, for the message ("GOBACK").</param>
    /// <param name="alternative">The alternative as the figure names it ("the RAISING phrase").</param>
    /// <param name="clause">The 2023 clause whose general format this is ("14.9.18.2"), so the message cites the
    /// FIGURE as well as §2023:5.2.6.4.</param>
    /// <param name="clause2014">REQUIRED, never defaulted: the 2014 locator of the same general format ("14.9.17.1"), or
    /// <c>null</c>, written at the call, where the alternative begins at 2023.</param>
    /// <param name="clause2002">REQUIRED, never defaulted: the 2002 locator of the same general format ("14.8.17.1"), or
    /// <c>null</c>, written at the call, where the alternative begins later. An edition without the format names the
    /// clause of the first edition that has it (docs/VERSION_TEST_MATRIX_DESIGN.md P2.3a, "An edition with no such rule" (a)).</param>
    /// <param name="construct">REQUIRED, never defaulted: the construct-catalogue row the edition gate reports the
    /// alternative under; <c>null</c>, written at the call, where the alternative is in force at every edition. See the count overload
    /// for why a repeat of a construct the edition refuses is not also reported here.</param>
    /// <param name="clause1985">REQUIRED, never defaulted: the 1985 locator of the same general format
    /// ("X.3.1.2") where COBOL-85 has one; <c>null</c>, written at the call, where the alternative begins later. COBOL-85 then
    /// has no clause to cite and the message names §2023's, printed with its own standard (<see cref="EditionInfo.Designated"/>),
    /// never a 1985 locator composed from the later clause number, which no 1985 text holds.</param>
    public static T? AtMostOnce<T>(EditionContext edition, T[] occurrences, string statement, string alternative,
                                   string clause, string? clause2014, string? clause2002, string? clause1985,
                                   ConstructDialectStatus? construct)
        where T : ParserRuleContext
    {
        // Each edition names its own figure, or the figure of the first later edition that prints the alternative.
        string later = $"§2023:{clause}";
        string? at2014 = clause2014 is null ? null : $"§2014:{clause2014}";
        string? at2002 = clause2002 is null ? at2014 : $"§2002:{clause2002}";
        string at1985 = clause1985 is null ? at2002 ?? later : $"§1985:{clause1985}";
        AtMostOnce(edition, occurrences.Length, statement, alternative,
            edition.Edition.CiteRule(at1985, later, y2002: at2002, y2014: at2014), construct);
        return occurrences.Length > 0 ? occurrences[0] : null;
    }

    /// <summary>The sentence the "only once" message ends with at COBOL-2002 and later, the choice-indicator rule cited at the
    /// edition in force.</summary>
    private static string ChoiceOnceSentence(EditionInfo edition) =>
        $"format encloses it in choice indicators, and {edition.ChoiceIndicatorRule} admits any single alternative only once (in any order, but once)";

    /// <summary>⛔ THE ONE DIAGNOSTIC OF §2023:5.2.6.4's "only once" half (COBOL2104), for a reader that has already
    /// COUNTED the alternative: <see cref="AtMostOnce{T}"/> counts a parsed array and calls this, and
    /// <c>ClosedFormatPass</c> calls it for a <c>ClauseCardinalities</c> row whose figure encloses its clauses in
    /// choice indicators (<c>ClauseList.ChoiceIndicators</c>: the OBJECT-COMPUTER paragraph, §2023:12.3.6.2) — two ways to count, one rule and one code. A repeated bracket WITHOUT choice
    /// indicators (§2023:5.2.6.2, §2023:5.2.7) is <c>UnrepeatedElements</c>' COBOL2423.</summary>
    /// <param name="edition">The one diagnostic sink.</param>
    /// <param name="count">How many times the alternative was written; nothing is reported at 1 or fewer.</param>
    /// <param name="statement">The construct as the user wrote it, for the message.</param>
    /// <param name="alternative">The alternative as the figure names it.</param>
    /// <param name="format">The general format as the message names it ("ISO §2023:14.9.18.2").</param>
    /// <param name="construct">⛔ The construct-catalogue row the edition gate reports the alternative under, or
    /// <c>null</c> where the alternative is in force at every edition. A construct the gate REFUSES with an error at the edition in
    /// force (<see cref="ConstructRegistry.GateErrorCodeAt"/>, the gate's own reading) is the gate's one report: a repetition rule is
    /// not also applied to a phrase the edition lacks, so the program draws one error per construct, not the gate's and a COBOL2104
    /// citing a later standard.</param>
    public static void AtMostOnce(EditionContext edition, int count, string statement, string alternative, string format,
                                  ConstructDialectStatus? construct)
    {
        if (count > 1 && !(construct is not null && edition.GateRefuses(construct.Id)))
            edition.Error(DiagnosticCatalog.ChoiceAlternativeRepeated,
                $"{statement}: {alternative} is specified {count} times; {format}'s general "
                + edition.Edition.Choose(
                    "format admits one option of its braces, and §1985:IV.2.1.4 admits a single option only once",
                    ChoiceOnceSentence(edition.Edition)));
    }

    /// <summary>⛔ THE ONE READER of the FOR ALPHANUMERIC / FOR NATIONAL choice pair. Five general
    /// formats print <c>{ | FOR ALPHANUMERIC IS x-1 | FOR NATIONAL IS x-2 | }</c> — a brace with choice indicators —
    /// as the alternative to a positional <c>IS x-1 [x-2]</c> form: the PROGRAM COLLATING SEQUENCE and CHARACTER
    /// CLASSIFICATION clauses (§2023:12.3.6.2), the file control entry's file-level COLLATING SEQUENCE clause
    /// (§2023:12.4.5.7.2 Format 1), the SORT/MERGE COLLATING SEQUENCE phrase (§2023:14.9.40.2 / §2023:14.9.24.2) and the CODE-SET
    /// clause (§2023:13.18.13.2). Each walking its FOR phrases itself would report a repeat under its own
    /// message (some a bare string) and let the LAST repeat win in silence.
    /// A repeat is §2023:5.2.6.4's violation, read by <see cref="AtMostOnce{T}"/>; the FIRST phrase of each class is
    /// returned, so binding continues on the first as written.</summary>
    /// <param name="edition">The one diagnostic sink.</param>
    /// <param name="forPhrases">The FOR phrases as parsed (the grammar's <c>+</c> superset), in written order.</param>
    /// <param name="isNational">Whether a FOR phrase is the FOR NATIONAL alternative.</param>
    /// <param name="statement">The clause as the user wrote it, for the message.</param>
    /// <param name="clause">The subclause whose general format prints the pair, with its 2014 and 2002 locators (the pair is
    /// a COBOL-2002 form, so COBOL-85 has none).</param>
    /// <param name="construct">The construct row the edition gate reports the FOR phrases under (see the count overload of <c>AtMostOnce</c>).</param>
    public static (T? Alphanumeric, T? National) ForPhrasePair<T>(EditionContext edition, T[] forPhrases,
        Func<T, bool> isNational, string statement, PairClause clause, ConstructDialectStatus construct) where T : ParserRuleContext
    {
        var alnum = AtMostOnce(edition, forPhrases.Where(f => !isNational(f)).ToArray(), statement,
            "the FOR ALPHANUMERIC phrase", clause.Y2023, clause.Y2014, clause.Y2002, clause1985: null, construct);
        var nat = AtMostOnce(edition, forPhrases.Where(isNational).ToArray(), statement, "the FOR NATIONAL phrase",
            clause.Y2023, clause.Y2014, clause.Y2002, clause1985: null, construct);
        return (alnum, nat);
    }

    /// <summary>The locator of the general format that prints a FOR ALPHANUMERIC / FOR NATIONAL pair, in each edition that
    /// prints one ("14.9.40.2", "14.9.36.1", "14.8.36.1").</summary>
    public readonly record struct PairClause(string Y2023, string Y2014, string Y2002);

    /// <summary>The alphabet-name pair of the four formats among <see cref="ForPhrasePair{T}"/>'s five whose operands
    /// are alphabet-names (every one but CHARACTER CLASSIFICATION): the FOR phrases when any is written, else the IS
    /// form's alphabet-name-1 [alphabet-name-2].</summary>
    /// <param name="edition">The one diagnostic sink.</param>
    /// <param name="forPhrases">The FOR phrases as parsed, in written order.</param>
    /// <param name="isNational">Whether a FOR phrase is the FOR NATIONAL alternative.</param>
    /// <param name="alphabetOf">The alphabet-name word a FOR phrase writes.</param>
    /// <param name="isForm">The IS form's alphabet-name words (alphabet-name-1, then alphabet-name-2), read when no FOR
    /// phrase is written.</param>
    /// <param name="statement">The clause as the user wrote it, for the message.</param>
    /// <param name="clause">The subclause whose general format prints the pair.</param>
    /// <param name="construct">The construct row the edition gate reports the FOR phrases under.</param>
    /// <returns>The alphabet-name WORDS as written, so each is identified through the symbol table where it stands.</returns>
    public static (ParserRuleContext? Alphanumeric, ParserRuleContext? National) AlphabetPair<T>(EditionContext edition, T[] forPhrases,
        Func<T, bool> isNational, Func<T, ParserRuleContext> alphabetOf, IReadOnlyList<ParserRuleContext> isForm,
        string statement, PairClause clause, ConstructDialectStatus construct) where T : ParserRuleContext
    {
        if (forPhrases.Length == 0)
            return (isForm.Count > 0 ? isForm[0] : null, isForm.Count > 1 ? isForm[1] : null);
        var (alnum, nat) = ForPhrasePair(edition, forPhrases, isNational, statement, clause, construct);
        return (alnum is null ? null : alphabetOf(alnum), nat is null ? null : alphabetOf(nat));
    }
}
