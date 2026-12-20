// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Runtime.CompilerServices;   // RuntimeHelpers.GetUninitializedObject — a context type's rule index
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;     // DiagnosticCatalog — the band's three codes

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Frontend.Cst;

/// <summary>
/// One CLOSED general format that ends in the error production (<c>unrecognizedClause</c>, or its data division form
/// <c>unrecognizedDataClause</c>:): the format the offending word violates, and the code that refuses it.
/// </summary>
/// <param name="Format">The general format, as every table that screens it names and cites it (<see cref="GeneralFormat"/>).</param>
/// <param name="Diagnostic">The catalogue descriptor the refusal reports. §2023:13.16.2 keeps COBOL1941, allocated when
/// it was closed alone; the clause-list formats share COBOL1970 and the paragraph-list formats
/// COBOL1971. Carried on the row, so neither refusal site re-derives the code from the noun.</param>
public sealed record ClosedFormat(GeneralFormat Format, DiagnosticDescriptor Diagnostic)
{
    /// <summary>⛔ THE ONE WORDING OF THE REFUSAL, for both of its sites: <c>ClosedFormatPass</c>, which
    /// refuses a word run the error production RECOGNIZED, and <c>CobolErrorStrategy</c>, which refuses a RESERVED word
    /// or a literal the data division's form cannot hold (<c>1,5</c>) written at the same position — a token the
    /// production never begins with.
    /// <paramref name="owner"/> is the entry's own name (<see cref="ClosedFormats.OwnerName"/>) or null.</summary>
    public string Refusal(string word, string? owner, EditionInfo edition)
        => $"'{word}' is not a {Format.Noun} of the {Format.Subject}{(owner is { Length: > 0 } n ? $" for '{n}'" : "")} — the "
           + $"{Format.CitationIn(edition)} {Format.FormatLabel}general format lists the {Format.Noun}s that may be specified, "
           + "and it is a closed list";
}

/// <summary>
/// ⛔ THE ONE TABLE OF CLOSED GENERAL FORMATS whose residue is refused by name, keyed by the
/// parse-tree context of the alternative list that ends in the error production (either form).
///
/// <para>WHY A TABLE AND NOT EIGHT DIAGNOSTIC SITES. The catch-all this closes (<c>genericClause :
/// IDENTIFIER (IDENTIFIER|literal)*</c>) was ONE grammar rule wired into SIX sites spanning EIGHT closed general
/// formats, and closing it one site at a time is how it survived: closed §2023:13.16.2 and its sibling
/// sweep, reading the grammar by rule NAME, counted four of the remaining five and missed the I-O-CONTROL
/// paragraph's INLINE alternative entirely. One production, one pass and one table make the NEXT closed format
/// automatic — add the error production to its alternative list and <c>ClosedFormatDriftTests</c> fails
/// until a row lands here, rather than the format parsing into silence.</para>
///
/// <para>⚠ EVERY ROW'S CLAUSE LIST WAS RENDERED FROM THE PRINTED PAGE before its site was closed
/// (<c>scripts/render-spec-page.py</c>; the OCR'd diagrams are systematically lossy toward falsely-restrictive
/// syntax, and closing a list against a lossy diagram REJECTS LEGAL SOURCE — strictly worse than the silence it
/// replaces). The rendered list is recorded in a comment above each site's alternative list in the .g4 files,
/// with the PDF page and printed folio.</para>
/// </summary>
public static class ClosedFormats
{
    /// <summary>Every alternative list that ends in the error production (either form), by the context type ANTLR
    /// generates for it. A <see cref="FrozenDictionary{TKey,TValue}"/> rather than a type-pattern <c>switch</c>
    /// because it must be ENUMERABLE — <c>ClosedFormatDriftTests</c> reflects over the generated parser for every
    /// context type carrying an accessor of either form and compares the two sets in BOTH
    /// directions, so neither a new closed format nor a stale row can hide.</summary>
    public static readonly FrozenDictionary<Type, ClosedFormat> ByContext =
        new Dictionary<Type, ClosedFormat>
        {
            // §2023:13.16.2 Format 1 — the data description entry. Closed first, alone; PDF p393 /
            // folio 363. Keeps COBOL1941 and its message verbatim: the code was allocated for this format and
            // is pinned by conformance:cases/13.16-Data-description/pb487-unrecognized-data-clause.
            [typeof(Core.DataDescriptionClauseContext)] =
                new(GeneralFormat.DataDescriptionEntry, DiagnosticCatalog.DataClauseUnrecognized),

            // §2023:13.4.5.2 — the file description entry (FD). PDF p372-373 / folios 342-343.
            [typeof(Core.FileDescriptionClauseContext)] =
                new(GeneralFormat.FileDescriptionEntry, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:13.4.6.2 — the sort-merge file description entry (SD). PDF p376 / folio 346. The SAME grammar
            // rule must not serve both this format and the FD's: one catch-all would leave TWO formats open.
            [typeof(Core.SortMergeDescriptionClauseContext)] =
                new(GeneralFormat.SortMergeFileDescriptionEntry, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.4.5.1 — the file control entry (SELECT). PDF p342-344 / folios 312-314.
            [typeof(Core.FileControlClausesContext)] =
                new(GeneralFormat.FileControlEntry, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.4.6.2 — the I-O-CONTROL paragraph. PDF p363 / folio 333. ⚠ The alternative's
            // sweep missed: it is INLINE, not a named `xxxClause : genericClause` wrapper.
            [typeof(Core.IoControlClauseContext)] =
                new(GeneralFormat.IoControlParagraph, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.3.7.2 — the SPECIAL-NAMES paragraph. PDF p320 / folio 290.
            [typeof(Core.SpecialNameEntryContext)] =
                new(GeneralFormat.SpecialNamesParagraph, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.3.5.2 — the SOURCE-COMPUTER paragraph. PDF p314 / folio 284: `SOURCE-COMPUTER. [computer-name-1] .`
            // and nothing else (the WITH DEBUGGING MODE clause, §2002:12.2.4.1, obsolete 2002 and removed 2014, is modelled so
            // its edition gate can name it). Closed because the residue is a `~DOT` token sink, not `genericClause`.
            [typeof(Core.SourceComputerParagraphContext)] =
                new(GeneralFormat.SourceComputerParagraph, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.3.6.2 — the OBJECT-COMPUTER paragraph. PDF p315 / folio 285: the CHARACTER CLASSIFICATION and
            // PROGRAM COLLATING SEQUENCE clauses (plus the modelled '85 MEMORY SIZE and SEGMENT-LIMIT, deleted
            // 2002). Closed by the SOURCE-COMPUTER row's twin.
            [typeof(Core.ObjectComputerClauseContext)] =
                new(GeneralFormat.ObjectComputerParagraph, DiagnosticCatalog.ClosedFormatUnrecognizedClause),

            // §2023:12.3.2 — the configuration section. PDF p313 / folio 283. A PARAGRAPH list, not a clause list:
            // four bracketed paragraph names and nothing else.
            [typeof(Core.ConfigurationParagraphContext)] =
                new(GeneralFormat.ConfigurationSection, DiagnosticCatalog.ClosedFormatUnrecognizedParagraph),

            // §2023:11.2.1 — the identification division structure. PDF p293 / folio 263. Also a PARAGRAPH list.
            [typeof(Core.IdentificationParagraphContext)] =
                new(GeneralFormat.IdentificationDivision, DiagnosticCatalog.ClosedFormatUnrecognizedParagraph),
        }.ToFrozenDictionary();

    /// <summary>The closed general format an error production node (either form) violates, or null if its parent
    /// carries no row — which <c>ClosedFormatDriftTests</c> makes impossible, so the null arm is a belt-and-braces
    /// guard against a diagnostic-less refusal rather than a reachable state.</summary>
    public static ClosedFormat? Of(Type? parentContextType)
        => parentContextType is not null && ByContext.TryGetValue(parentContextType, out var f) ? f : null;

    /// <summary>The same rows keyed by the generated parser's RULE INDEX of the alternative list — the key the parse
    /// layer holds when it walks the ATN rather than a finished tree (<c>CobolErrorStrategy</c>). Read
    /// off each context type's own <see cref="RuleContext.RuleIndex"/> override, which returns its rule's constant and
    /// touches no field, so the two keys cannot disagree and no rule name is spelled here.</summary>
    public static readonly FrozenDictionary<int, ClosedFormat> ByRuleIndex =
        ByContext.ToFrozenDictionary(e => ((RuleContext)RuntimeHelpers.GetUninitializedObject(e.Key)).RuleIndex, e => e.Value);

    /// <summary>The closed general format whose alternative list is the parser rule <paramref name="ruleIndex"/>, or null.</summary>
    public static ClosedFormat? OfRule(int ruleIndex) => ByRuleIndex.GetValueOrDefault(ruleIndex);

    /// <summary>⛔ THE ERROR PRODUCTION'S TWO FORMS, by rule index — the ONE place the parse layer
    /// learns which rules they are. <c>unrecognizedClause</c> is written by every list that no level-number follows;
    /// <c>unrecognizedDataClause</c>, whose run holds no unsigned integer, by the data division's three entries, after
    /// whose period the next entry's level-number (ISO §2023:8.3.2.2.13) may come. <c>ClosedFormatDriftTests</c> holds each
    /// list to the form its follow set calls for.</summary>
    public static readonly FrozenSet<int> ErrorProductionRules =
        FrozenSet.ToFrozenSet([Core.RULE_unrecognizedClause, Core.RULE_unrecognizedDataClause]);

    /// <summary>Whether <paramref name="ruleIndex"/> is one of the error production's two forms.</summary>
    public static bool IsErrorProduction(int ruleIndex) => ErrorProductionRules.Contains(ruleIndex);

    /// <summary>⛔ THE REFUSAL OF ONE ERROR PRODUCTION NODE (either form) of a finished tree, for its two readers:
    /// <c>ClosedFormatPass</c>, which walks a tree that parsed, and the missing-period report
    /// (<see cref="Parsing.MissingPeriodStream.Violations"/>), which names the run a virtual period ends,
    /// because a unit whose period is missing never reaches the pass. The code and the sentence: the run's
    /// OPENING item as written, the computer-name refusal where the run fills that slot,
    /// and the row's own refusal otherwise; a node whose list has no row is refused all the same, naming the gap
    /// (<c>ClosedFormatDriftTests</c> makes it unreachable).</summary>
    public static (DiagnosticDescriptor Diagnostic, string Message) RefusalOf(ParserRuleContext production, EditionInfo edition)
    {
        string word = production.GetChild(0) is ParserRuleContext opening ? Parsing.WrittenSource.Of(opening) : Parsing.WrittenSource.Of(production);
        if (Of(production.Parent?.GetType()) is not { } format)
            return (DiagnosticCatalog.ClosedFormatUnrecognizedClause,
                $"'{word}' is not a clause of the general format it is written in — and that format has no row "
                + "in ClosedFormats.ByContext, which ClosedFormatDriftTests exists to prevent");
        if (production is Core.UnrecognizedClauseContext run && ComputerNameSlotOf(run) is { } paragraph)
            return (DiagnosticCatalog.ComputerNameNotASystemName, ComputerNameRefusal(word, paragraph, edition));
        return (format.Diagnostic, format.Refusal(word, OwnerName(production), edition));
    }

    /// <summary>Is <paramref name="format"/> a list of PARAGRAPHS (the configuration section, the identification division), whose
    /// error production is a whole paragraph — a header the list does not print, its period, and the entries under it?</summary>
    public static bool IsParagraphList(ClosedFormat format) => format.Diagnostic == DiagnosticCatalog.ClosedFormatUnrecognizedParagraph;

    /// <summary>The run of a paragraph a paragraph list does not print (<c>unrecognizedClause DOT</c>) when <paramref name="paragraph"/>
    /// is one — its header as written — or null. ⛔ THE ENTRIES UNDER SUCH A HEADER ARE THAT PARAGRAPH'S: the list is closed
    /// (§2023:12.3.2, §2023:11.2.1; §1985:VI.4.2), so a word run that follows a foreign header, up to the next header the list
    /// prints, is no paragraph of its own. The closed-format pass refuses the header and not its entries
    /// (<see cref="IsEntryOfForeignParagraph"/>), and the parse layer names the header where an entry opens with a reserved word
    /// the error production cannot take (<c>SPECIAL-NAME.</c> then <c>DECIMAL-POINT IS COMMA.</c>).</summary>
    public static Core.UnrecognizedClauseContext? ForeignParagraphHeader(RuleContext? paragraph)
        => paragraph is ParserRuleContext p && Of(p.GetType()) is { } format && IsParagraphList(format)
           && p.GetChild(0) is Core.UnrecognizedClauseContext run
            ? run
            : null;

    /// <summary>Is <paramref name="production"/> the run of a foreign paragraph that directly follows another foreign paragraph of the same
    /// list — an entry of that paragraph (<see cref="ForeignParagraphHeader"/>), not a header of its own?</summary>
    public static bool IsEntryOfForeignParagraph(ParserRuleContext production)
    {
        if (ForeignParagraphHeader(production.Parent) is null || production.Parent.Parent is not ParserRuleContext list) return false;
        int at = Enumerable.Range(0, list.ChildCount).First(i => list.GetChild(i) == production.Parent);
        return at > 0 && ForeignParagraphHeader(list.GetChild(at - 1) as RuleContext) is not null;
    }

    /// <summary>The name of the entry <paramref name="ctx"/> sits in, for a message that points at the user's own
    /// declaration rather than at a line number alone. Four of the formats have such a name (the data description
    /// entry's data-name, the FD's and SD's file-name, the file control entry's SELECT file-name; a report group
    /// description entry's data-name as well); the rest — I-O-CONTROL, SPECIAL-NAMES, SOURCE-/OBJECT-COMPUTER, the
    /// configuration section and the identification division — are unnamed paragraphs and correctly yield null,
    /// because no ancestor of theirs matches an arm below. Read from a finished tree (<c>ClosedFormatPass</c>) and
    /// from the parser's half-built context stack alike (<c>CobolErrorStrategy</c>), where the entry's name has
    /// already been matched when a clause position is reached.
    /// <para>⚠ NEAREST ancestor wins, which is the point: a <c>dataDescriptionEntry</c> nested under an
    /// <c>fileDescriptionEntry</c> must report ITS data-name, not the file's.</para></summary>
    public static string? OwnerName(RuleContext? ctx)
    {
        for (RuleContext? p = ctx; p is not null; p = p.Parent)   // the nearest ancestor-or-self: a clause container asks for its own entry
            switch (p)
            {
                case Core.ReportGroupEntryContext r: return r.dataName()?.GetText();
                case Core.DataDescriptionEntryContext d: return d.dataName()?.GetText();
                case Core.FileDescriptionEntryContext f: return f.fileName()?.GetText();
                case Core.SortMergeDescriptionEntryContext s: return s.fileName()?.GetText();
                case Core.FileControlClauseGroupContext g: return g.fileName()?.GetText();
                case Core.EnvironmentDivisionContext: return null;   // bound: no named ancestor above
                case Core.IdentificationDivisionContext: return null;
                case Core.DataDivisionContext: return null;
            }
        return null;
    }

    /// <summary>⛔ THE ONE READING OF THE COMPUTER-NAME SLOT: the header of the SOURCE-COMPUTER or
    /// OBJECT-COMPUTER paragraph whose <c>computer-name-1</c> position <paramref name="production"/> fills, or null where
    /// it fills none. A computer-name is a system-name, a COBOL word (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), so a run that
    /// opens right after the header of a paragraph with no name and nothing else written is the name written as something
    /// that is none, whether the grammar met it as the next CONFIGURATION SECTION paragraph (after SOURCE-COMPUTER, whose
    /// rule ends the paragraph at the period when no name follows) or as the first clause of the OBJECT-COMPUTER
    /// paragraph (whose rule takes clauses after the name slot). The two shapes are one question asked of two
    /// contexts: a name word would have been taken by the paragraph's own <c>computerName</c>.</summary>
    public static string? ComputerNameSlotOf(Core.UnrecognizedClauseContext production)
    {
        switch (production.Parent)
        {
            case Core.ObjectComputerClauseContext clause
                when clause.Parent is Core.ObjectComputerParagraphContext { nnComputerName1: null } paragraph
                     && paragraph.objectComputerClause(0) == clause:
                return "OBJECT-COMPUTER";
            case Core.ConfigurationParagraphContext header when header.Parent is { } section:
                int at = Enumerable.Range(0, section.ChildCount).First(i => section.GetChild(i) == header);
                return at > 0 && section.GetChild(at - 1) is Core.ConfigurationParagraphContext previous
                       && previous.sourceComputerParagraph() is { nnComputerName1: null } source
                       && source.debuggingModeClause() is null && source.unrecognizedClause() is null
                    ? "SOURCE-COMPUTER"
                    : null;
            default:
                return null;
        }
    }

    /// <summary>The same reading of the computer-name slot asked of the parse in progress: the parse
    /// layer refuses a RESERVED word (<c>OBJECT-COMPUTER. GLOBAL.</c>, <c>SOURCE-COMPUTER. MERGE.</c>) before any error
    /// production can take it, so it asks here, of its half-built context, whether the word stands where computer-name-1
    /// does: inside an OBJECT-COMPUTER paragraph that holds no name and no clause yet, or right after a SOURCE-COMPUTER paragraph
    /// that its period closed with nothing written (the shape <see cref="ComputerNameSlotOf"/> reads from the finished tree).</summary>
    public static string? ComputerNameSlotAt(ParserRuleContext? context, IToken word)
    {
        for (var c = context; c is not null; c = c.Parent as ParserRuleContext)
            if (c is Core.ObjectComputerParagraphContext objectComputer)
                return objectComputer.nnComputerName1 is null && objectComputer.objectComputerClause().All(k => k.ChildCount == 0)
                    ? "OBJECT-COMPUTER" : null;
        // The CONFIGURATION SECTION the parse stands in or has just closed: an ancestor, or the last-written descendant.
        Core.ConfigurationSectionContext? section = null;
        for (var c = context; c is not null && section is null; c = c.Parent as ParserRuleContext)
            section = c as Core.ConfigurationSectionContext;
        for (var last = context; section is null && last is { ChildCount: > 0 } && last.GetChild(last.ChildCount - 1) is ParserRuleContext child; last = child)
            section = child as Core.ConfigurationSectionContext;
        if (section is null) return null;
        // Its last paragraph written (a paragraph the parse opened for the word and holds nothing yet is not one).
        for (int i = section.ChildCount - 1; i >= 0; i--)
        {
            if (section.GetChild(i) is not Core.ConfigurationParagraphContext { ChildCount: > 0 } written) continue;
            // On the header's own line (the paragraph holds nothing else): a word on a later line begins what follows it (a
            // misplaced FILE-CONTROL. is no name).
            return written.sourceComputerParagraph() is { nnComputerName1: null } source
                   && source.debuggingModeClause() is null && source.unrecognizedClause() is null && source.Start.Line == word.Line
                ? "SOURCE-COMPUTER" : null;
        }
        return null;
    }

    /// <summary>What §2023:8.3.2.3.1 (and its 2002 and 2014 twins) say of a system-name's formation.</summary>
    private const string SystemNameFormation =
        "\"The implementor may define rules for the formation of a system-name that add restrictions to the rules for formation of a COBOL word\"";

    /// <summary>The COBOL7654 sentence, the one wording of both its reporters, the closed-format pass and the
    /// parse layer: the paragraph whose computer-name-1 <paramref name="word"/> stands in, the rule that makes the computer-name
    /// a system-name in the edition in force, and what the standard says a system-name is. The 1985 text prints the rule once
    /// per paragraph (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1); the later texts define the system-name types in one subclause.</summary>
    /// <param name="reserved">The word is a reserved word, which no edition lets stand as a system-name (§1985:III.2 "Reserved
    /// Word", §2023:8.3.2.1 SR1), so that rule is cited beside the computer-name's.</param>
    public static string ComputerNameRefusal(string word, string paragraph, EditionInfo edition, bool reserved = false)
    {
        string rule = edition.Cite(
            $"§1985:{(paragraph == "SOURCE-COMPUTER" ? "VI.4.3.3" : "VI.4.4.3")} SR1 \"Computer-name is a system-name.\"",
            "§2023:8.3.2.3.1: " + SystemNameFormation,
            y2002: "§2002:8.3.1.1.2: " + SystemNameFormation,
            y2014: "§2014:8.3.1.1.2: " + SystemNameFormation);
        string head = $"'{word}' is written where the {paragraph} paragraph's computer-name-1 stands, and it is no system-name — ";
        if (!reserved)
            return head + $"a computer-name is a system-name, which is a COBOL word, never a literal or a number ({EditionInfo.Designated(rule)})";
        const string Later = ": \"Reserved words shall not be used as user-defined words or system-names\"";
        // LENGTH, RANDOM and SUM are the one family COBOL-85 closes by name, with a rule of its own for them.
        string reservedRule = edition.Cite(
            (CobolKeywords.Same(word, "LENGTH") || CobolKeywords.Same(word, "RANDOM") || CobolKeywords.Same(word, "SUM"))
                ? "§1985:IV.4.2.2.1 SR2b: \"The COBOL words LENGTH, RANDOM, and SUM may not be used as a system-name or as a user-defined word regardless of context\""
                : "§1985:III.2: a reserved word \"must not appear in the program as user-defined words or system-names\"",
            "§2023:8.3.2.1 1)" + Later, y2002: "§2002:8.3.1.1 1)" + Later, y2014: "§2014:8.3.1.1 1)" + Later);
        return head + $"a computer-name is a system-name, and a reserved word is never one ({EditionInfo.Designated(rule)}; {reservedRule})";
    }

    /// <summary>⛔ THE ENTRY WHOSE OWN NAME IS STILL DUE, or null where no entry waits for one.
    /// ISO §2023:13.16.3 SR4: "the entry-name clause shall immediately follow the level-number" and, when it is not specified,
    /// the entry is a filler; so a data description entry whose context holds no data-name has two readings of the first
    /// word after its level-number, the entry-name and the first clause, and only a word that is neither is "not a
    /// clause". The other closed formats write a mandatory name before their clause list (FD, SD, SELECT). The entries
    /// that share the optional name slot are the data description entry and the three that print the same
    /// <c>level-number [data-name] …</c> head: the screen description entry (§2023:13.17.2, screen-name), the report group
    /// description entry (§2023:13.15.2) and the constant entry (§2023:13.10.2), so a dangling level-number before a header
    /// (<c>SCREEN SECTION.</c> then <c>01 LINKAGE SECTION.</c>) is the missing period in all four. The caller compares
    /// the entry's level-number with the token before the offending word: a name or a clause written already closes
    /// the slot.</summary>
    public static NamelessEntry? EntryAwaitingItsName(RuleContext? ctx)
    {
        for (RuleContext? p = ctx; p is not null; p = p.Parent)
            switch (p)
            {
                case Core.DataDescriptionEntryContext d: return d.dataName() is null ? new(d, d.levelNumber()?.Stop) : null;
                case Core.ScreenDescriptionEntryContext s: return s.dataName() is null ? new(s, s.levelNumber()?.Stop) : null;
                case Core.ReportGroupEntryContext r: return r.dataName() is null ? new(r, r.levelNumber()?.Stop) : null;
                case Core.ConstantEntryContext c: return c.dataName() is null ? new(c, c.levelNumber()?.Stop) : null;
            }
        return null;
    }

    /// <summary>⛔ THE RULES OF THE ENTRIES THAT PRINT <c>level-number [name] …</c>: the rules
    /// <see cref="EntryAwaitingItsName"/> reads off the parser's context, as names, for the walk that reads the open rules
    /// where the context holds none (<c>SCREEN SECTION.</c> then <c>01 LINKAGE SECTION.</c>: the section's entry loop fails
    /// its prediction at LINKAGE with the parser before the level-number, so no entry context exists yet). One list for both
    /// readings; <c>ClosedFormatDriftTests</c> holds it to the grammar: every rule that begins with the level-number.</summary>
    public static readonly FrozenSet<string> LevelNumberEntryRules = FrozenSet.ToFrozenSet(
        new[] { Core.RULE_dataDescriptionEntry, Core.RULE_screenDescriptionEntry, Core.RULE_reportGroupEntry, Core.RULE_constantEntry }
            .Select(r => Core.ruleNames[r]));

    /// <summary>An entry that has written no name, and the last token of its level-number
    /// (<see cref="EntryAwaitingItsName"/>).</summary>
    public readonly record struct NamelessEntry(ParserRuleContext Entry, IToken? LevelNumber);

}
