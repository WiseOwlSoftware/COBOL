// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The arms of the level-number syntax rules, ISO §2023:13.18.33.3's four, plus the 2002 communication-record arm
/// (ISO/IEC 1989:2002 13.16.31 SR2), the rules that state, per data division SECTION, which level-numbers
/// an entry may carry. The arm is a property of the entry's section, never of the entry itself, which is why the
/// screen classifies from the parse-tree ancestry instead of trusting any one binder's local knowledge.
/// </summary>
internal enum LevelNumberArm
{
    /// <summary>§2023:13.18.33.3 SR2: a data description entry subordinate to an FD or SD entry. Note 77 is not in
    /// this set: a noncontiguous item has no meaning in a record area (§2023:13.18.33.4 GR2a).</summary>
    FileRecord,

    /// <summary>ISO/IEC 1989:2002 13.16.31 SR2: a data description entry subordinate to a CD entry (the rule's
    /// subject list is "a CD, FD, or SD entry"; COBOL-2014 removed the communication facility, so §2023:13.18.33.3 SR2 names
    /// only FD and SD). Same permitted set as <see cref="FileRecord"/>, its own sentence and citation.</summary>
    CommunicationRecord,

    /// <summary>§2023:13.18.33.3 SR5: a data description entry in the WORKING-STORAGE, LOCAL-STORAGE or LINKAGE
    /// section. The only arm that admits 77.</summary>
    NoncontiguousCapable,

    /// <summary>§2023:13.18.33.3 SR4: a report group description entry subordinate to an RD entry.</summary>
    ReportGroup,

    /// <summary>§2023:13.18.33.3 SR6: a screen description entry.</summary>
    ScreenItem,
}

/// <summary>
/// Which of the four ISO §2023:13.16.2 general formats a data description entry's body is written in. Decided from the
/// body alone and never from the level-number, because the level-number is precisely what §2023:13.18.33.4 GR2 and
/// §2023:13.16.3 SR1 constrain: using it as the evidence would make every one of those rules vacuous.
/// </summary>
internal enum EntryBodyForm
{
    /// <summary>The §2023:13.10 constant entry (<c>01 name CONSTANT AS literal</c>), not a §2023:13.16 data description
    /// entry at all; its level rule is §2023:13.10.2 and lives with the constant bind.</summary>
    Constant,

    /// <summary>§2023:13.16.2 Format 2, the renames format: a <c>RENAMES</c> clause body.</summary>
    Renames,

    /// <summary>§2023:13.16.2 Formats 3 and 4, the condition-name and validation formats: <c>88 [condition-name]
    /// value-clause .</c>, a body whose clauses are all value clauses, and at least one.</summary>
    ValueOnly,

    /// <summary>§2023:13.16.2 Format 1, the data-description format: anything else.</summary>
    DataDescription,
}

/// <summary>
/// The level-number rule, written down once. Two axes constrain a level-number and they are independent:
/// <list type="bullet">
/// <item>the section the entry lives in (ISO §2023:13.18.33.3 SR2 / SR4 / SR5 / SR6, four different permitted sets);</item>
/// <item>the general format the entry is written in (§2023:13.18.33.4 GR2b/GR2c ("may be used only as described by …")
/// and §2023:13.16.3 SR1 ("Level-number may be 77 or 1 through 49" for a format-1 entry), plus §2023:13.16.3 SR2's
/// obligation that a 77 entry name itself).</item>
/// </list>
/// Four grammar rules spell a level-number (<c>dataDescriptionEntry</c>, <c>reportGroupEntry</c>,
/// <c>constantEntry</c>, <c>screenDescriptionEntry</c>) and the sets they must satisfy differ; testing them in each
/// binder would mean one copy of the rule per binder.
/// </summary>
internal static class LevelNumberRules
{
    /// <summary>One section arm: its requirement sentence, its rule number, and the special level-numbers it admits on
    /// top of the universal 1-49 range (§2023:13.18.33.1).</summary>
    /// <param name="Citation">The rule's printed citation, edition-qualified, as the diagnostic quotes it.</param>
    /// <param name="Requirement">The rule sentence, verbatim from §2023:13.18.33.3 but for its leading capital, the
    /// diagnostic quotes the standard rather than paraphrasing it. The communication-record arm, which 2023 does not
    /// print, narrows the 2002 sentence's "a CD, FD, or SD entry" to the CD entry.</param>
    /// <param name="Specials">The special level-numbers this arm admits (§2023:13.18.33.4 GR2). 1-49 is universal.</param>
    /// <param name="Citation1985">The 1985 rule's printed citation ("§1985:VI.5.7.3 SR2"), the one a program compiled at
    /// <c>--std 85</c> reads; <see langword="null"/> when 1985 has no such arm (the screen).</param>
    /// <param name="Requirement1985">The 1985 rule's sentence, verbatim but for its leading capital.</param>
    /// <param name="Citation2002">The same rule in §2002:13.16.31.2, which numbers the arms as 2023 does.</param>
    /// <param name="Citation2014">The same rule in §2014:13.18.33.2.</param>
    /// <param name="Requirement2002">The 2002 sentence where its words differ (its SR2 names the CD beside the FD and SD).</param>
    internal readonly record struct Arm(string Citation, string Requirement, int[] Specials, string Citation2002, string Citation2014,
        string? Citation1985 = null, string? Requirement1985 = null, string? Requirement2002 = null)
    {
        /// <summary>The citation of the edition in force: the 1985 rule at COBOL-85 (the 2002 rule for the screen, which
        /// COBOL-85 lacks), the edition's own numbering otherwise.</summary>
        internal string CitationIn(EditionInfo edition) =>
            edition.Cite(Citation1985 ?? Citation2002, Citation, y2002: Citation2002, y2014: Citation2014);

        /// <summary>The requirement sentence of the edition in force.</summary>
        internal string RequirementIn(EditionInfo edition) =>
            edition.Cite(Requirement1985 ?? Requirement2002 ?? Requirement, Requirement, y2002: Requirement2002, y2014: null);

        /// <summary>§2023:13.18.33.1: "Level numbers 1 through 49 indicate the position of a data item or screen item
        /// within the hierarchical structure … In addition, level numbers 66, 77, and 88 are used to identify
        /// special entries." The 1-49 range is common to every arm; <see cref="Specials"/> is the difference.</summary>
        internal bool Permits(int level) => level is >= 1 and <= 49 || Array.IndexOf(Specials, level) >= 0;
    }

    /// <summary>The §2023:13.18.33.3 table. §2023:13.18.33.3 SR3 ("A level-number in the range of 1 through 9 may be
    /// specified as 01 through 09") needs no row: it is a spelling permission, honoured because the screen tests the level-number's value, and the
    /// two-digit bound on the spelling (§2023:8.3.2.2.13) is <see cref="Validation.LevelNumberPass.OnLevelNumber"/>'s length test.</summary>
    private static readonly Dictionary<LevelNumberArm, Arm> Table = new()
    {
        [LevelNumberArm.FileRecord] = new("ISO §2023:13.18.33.3 SR2",
            "data description entries subordinate to a FD or SD entry shall have level-numbers with the values "
            + "66, 88, or 1 through 49", [66, 88], "ISO §2002:13.16.31.2 SR2", "ISO §2014:13.18.33.2 SR2",
            "§1985:VI.5.7.3 SR2", "data description entries subordinate to a CD, FD, or SD entry must have level-numbers with the "
            + "values 01 through 49, 66, or 88",
            Requirement2002: "data description entries subordinate to a CD, FD, or SD entry shall have level-numbers with the "
            + "values 66, 88, or 1 through 49"),
        // The communication section is gone from 2014 (§2014:E.2), so 2014 and 2023 name the 2002 rule.
        [LevelNumberArm.CommunicationRecord] = new("ISO §2002:13.16.31.2 SR2",
            "data description entries subordinate to a CD entry shall have level-numbers with the values "
            + "66, 88, or 1 through 49", [66, 88], "ISO §2002:13.16.31.2 SR2", "ISO §2002:13.16.31.2 SR2",
            "§1985:VI.5.7.3 SR2", "data description entries subordinate to a CD, FD, or SD entry must have level-numbers with the "
            + "values 01 through 49, 66, or 88",
            Requirement2002: "data description entries subordinate to a CD, FD, or SD entry shall have level-numbers with the "
            + "values 66, 88, or 1 through 49"),
        [LevelNumberArm.NoncontiguousCapable] = new("ISO §2023:13.18.33.3 SR5",
            "data description entries in the working-storage section, local-storage section, and linkage section "
            + "shall have level-numbers 66, 77, 88, or 1 through 49", [66, 77, 88], "ISO §2002:13.16.31.2 SR5", "ISO §2014:13.18.33.2 SR5",
            "§1985:VI.5.7.3 SR3", "data description entries in the Working-Storage Section and Linkage Section must have "
            + "level-numbers 01 through 49, 66, 77, or 88"),
        [LevelNumberArm.ReportGroup] = new("ISO §2023:13.18.33.3 SR4",
            "report group description entries that are subordinate to an RD entry shall have level-numbers with "
            + "the values 1 through 49", [], "ISO §2002:13.16.31.2 SR4", "ISO §2014:13.18.33.2 SR4",
            "§1985:XIII.3.14.3 SR2", "data description entries subordinate to an RD entry must have level-numbers 01 through 49 only"),
        [LevelNumberArm.ScreenItem] = new("ISO §2023:13.18.33.3 SR6",
            "screen description entries shall have level-numbers 1 through 49", [], "ISO §2002:13.16.31.2 SR6", "ISO §2014:13.18.33.2 SR6"),
    };

    /// <summary>The rule for <paramref name="arm"/>.</summary>
    internal static Arm For(LevelNumberArm arm) => Table[arm];

    /// <summary>Which §2023:13.18.33.3 arm governs this <c>levelNumber</c> node: decided by the entry rule that spells
    /// it and, for a data description entry, by the section that contains the entry. A <see langword="null"/>
    /// result means the screen stays silent (never over-rejects): a <c>constantEntry</c>, whose level rule is applied
    /// where the constant is bound, or an entry in a place this table does not know.</summary>
    internal static LevelNumberArm? Classify(CobolParserCore.LevelNumberContext ctx) => ctx.Parent switch
    {
        // `78 name VALUE value` is the extension's constant entry (ExtensionIds.Level78Constant), no data description entry.
        CobolParserCore.DataDescriptionEntryContext e when ConstantEntryBinder.StandsInsideARecord(e) => null,
        CobolParserCore.DataDescriptionEntryContext e => e.Parent switch
        {
            CobolParserCore.FileDescriptionEntryContext
                or CobolParserCore.SortMergeDescriptionEntryContext => LevelNumberArm.FileRecord,
            CobolParserCore.CommunicationDescriptionEntryContext => LevelNumberArm.CommunicationRecord,
            CobolParserCore.WorkingStorageSectionContext
                or CobolParserCore.LocalStorageSectionContext
                or CobolParserCore.LinkageSectionContext => LevelNumberArm.NoncontiguousCapable,
            _ => null,
        },
        CobolParserCore.ReportGroupEntryContext => LevelNumberArm.ReportGroup,
        // A constant entry standing in the REPORT SECTION (§2023:13.8.2) is a §2023:13.10 entry, not a
        // report group description entry, so §2023:13.18.33.3 SR4 does not speak about it; its level rule is §2023:13.10.2's
        // `{1 | 01}` and is reported where the constant is bound (ConstantEntryBinder.BindConstantEntry), exactly as for a
        // constant in any other section (CheckEntryFormat's Constant arm).
        CobolParserCore.ConstantEntryContext => null,
        CobolParserCore.ScreenDescriptionEntryContext => LevelNumberArm.ScreenItem,
        _ => null,
    };

    /// <summary>Which §2023:13.16.2 general format the entry's body is written in. Read from the body only, see
    /// <see cref="EntryBodyForm"/> for why the level-number may not participate.</summary>
    internal static EntryBodyForm BodyForm(CobolParserCore.DataDescriptionEntryContext entry)
    {
        var body = entry.dataDescriptionBody();
        if (body?.constantEntryBody() is not null) return EntryBodyForm.Constant;
        if (body?.renamesClause() is not null) return EntryBodyForm.Renames;
        var clauses = body?.dataDescriptionClauses()?.dataDescriptionClause();
        // §2023:13.16.2 Formats 3 and 4 are `88 [condition-name] value-clause .`: a value clause and nothing else.
        // The grammar folds the condition-name, table and content-validation VALUE spellings into one
        // `valueClause` rule, so "every clause is a value clause" is the whole test. An entry with NO clauses is
        // not format 3 or 4 either: both formats require the value-clause.
        return clauses is { Length: > 0 } && Array.TrueForAll(clauses, c => c.valueClause() is not null)
            ? EntryBodyForm.ValueOnly
            : EntryBodyForm.DataDescription;
    }

    /// <summary>Is <paramref name="entry"/> written in a format its level-number <paramref name="level"/> does not identify (COBOL1747): RENAMES at
    /// a level other than 66, or no RENAMES at 66 (§2023:13.18.33.4 GR2b), or something other than a value clause at 88 (GR2c)? Which of the two
    /// the program meant cannot be told, so the binder gives such an entry neither format's meaning.</summary>
    internal static bool IsOfAnotherFormat(CobolParserCore.DataDescriptionEntryContext entry, int level) => (BodyForm(entry), level) is
        (EntryBodyForm.Renames, not 66) or (EntryBodyForm.DataDescription or EntryBodyForm.ValueOnly, 66) or (EntryBodyForm.DataDescription or EntryBodyForm.Renames, 88);

    /// <summary>The name obligation of the §2023:13.16.2 format this entry is written in: the requirement text when
    /// the entry's name slot breaks it, <see langword="null"/> when it does not. The one place the rule lives:
    /// every format is read off its printed figure (§2023:13.16.2), so a new
    /// level-number format is one more arm here, not one more hand-written case in the pass.
    /// <list type="bullet">
    /// <item>Format 1 is <c>level-number [ entry-name-clause ]</c>: the entry-name clause, data-name or FILLER
    /// (§2023:13.18.20.3 SR3), and it may be omitted (§2023:13.16.3 SR4). Only level 77 narrows it: §2023:13.16.3 SR2, "The
    /// data-name format of the entry-name clause shall be specified if level-number is 77", and an omitted
    /// entry-name is the filler format by SR4.</item>
    /// <item>Format 2 is <c>66 data-name-1 RENAMES …</c> (also §2023:13.18.45.2), data-name-1 printed unbracketed and
    /// not as an entry-name clause, so neither omission nor FILLER (the entry-name clause's filler format,
    /// §2023:13.18.20.2 format 3, which only format 1 carries) is the format.</item>
    /// <item>Format 3 is <c>88 condition-name-1 value-clause .</c>, the name unbracketed; format 4 is
    /// <c>88 [ condition-name-2 ] value-clause .</c>, whose value-clause is §2023:13.18.63.2 format 5 with its
    /// required <c>{ INVALID | VALID }</c> choice. So a nameless 88 is legal only with that phrase (§2023:13.16.3
    /// SR24, "Format 3 or 4 is used for each condition-name"), and FILLER is never a condition-name in
    /// either.</item>
    /// </list></summary>
    internal static string? EntryNameObligation(CobolParserCore.DataDescriptionEntryContext entry, int level, EditionInfo edition)
    {
        var name = entry.dataName();
        bool isFiller = name is not null && name.FILLER() is not null;
        return level switch
        {
            // COBOL-85 states the 77 obligation in the sections that hold the noncontiguous items, not in the data description
            // entry's syntax rules: "The following data clauses are required in each data description entry: 1. level-number 77
            // 2. data-name ..." (§1985:VI.5.2.1 for working storage, §1985:X.4.1.1 for the linkage section).
            77 when name is null || isFiller => edition.Cite(
                "a data-name is one of the data clauses required in each level-77 data description entry — a noncontiguous "
                + "item cannot be FILLER, explicitly or by omission (§1985:VI.5.2.1; §1985:X.4.1.1 in the Linkage Section)",
                "the data-name format of the entry-name clause shall be specified if level-number is 77 — a "
                + "noncontiguous item cannot be FILLER, explicitly or by omission (ISO §2023:13.16.3 SR2, SR4)",
                y2002: "the data-name format of the entry-name clause shall be specified if level-number is 77 — a "
                + "noncontiguous item cannot be FILLER, explicitly or by omission (ISO §2002:13.14.2 SR2, SR4)",
                y2014: "the data-name format of the entry-name clause shall be specified if level-number is 77 — a "
                + "noncontiguous item cannot be FILLER, explicitly or by omission (ISO §2014:13.16.2 SR2, SR4)"),
            66 when name is null || isFiller =>
                "the renames format of the data description entry is written `66 data-name-1 RENAMES …` and "
                + "names data-name-1 unconditionally; it carries no entry-name clause, so the entry can be "
                + $"neither unnamed nor FILLER ({edition.CiteRule("§1985:VI.5.3.2", "§2023:13.16.2 format 2, §2023:13.18.45.2, §2023:13.18.33.4 GR2b",
                    "§2002:13.14.1 format 2, §2002:13.16.43.1, §2002:13.16.31.3 GR2b", "§2014:13.16.1 format 2, §2014:13.18.45.1, §2014:13.18.33.3 GR2b")})",
            88 when isFiller =>
                "a condition-name entry names a condition-name — `88 condition-name-1 value-clause .`" + edition.Choose(
                    " — so FILLER is not a name the format admits ",
                    " or `88 [condition-name-2] value-clause .` — and carries no entry-name clause, so FILLER, the "
                    + "entry-name clause's filler format, is not a name either format admits ")
                + $"({edition.CiteRule("§1985:VI.5.3.2", "§2023:13.16.2 formats 3 and 4, §2023:13.18.20.2 format 3, §2023:13.16.3 SR24",
                    "§2002:13.14.1 formats 3 and 4, §2002:13.16.18.1 format 3, §2002:13.14.2 SR22",
                    "§2014:13.16.1 formats 3 and 4, §2014:13.18.20.1 format 3, §2014:13.16.2 SR24")})",
            88 when name is null && ContentValidationEntry.PhraseOf(entry) is null =>   // format 4 brackets the name only with format 5's VALID or INVALID phrase
                "the condition-name format of the data description entry is written `88 condition-name-1 "
                + "value-clause .` and names condition-name-1 unconditionally" + edition.Choose(", and this entry names none ",
                    "; only the validation format, `88 [condition-name-2] value-clause .`, may omit it, and its value clause requires the "
                    + "INVALID or VALID phrase, which this entry has not got — so this entry is neither format ")
                + $"({edition.CiteRule("§1985:VI.5.3.2", "§2023:13.16.2 formats 3 and 4, §2023:13.18.63.2 format 5, §2023:13.16.3 SR24",
                    "§2002:13.14.1 formats 3 and 4, §2002:13.16.61.1 format 5, §2002:13.14.2 SR22",
                    "§2014:13.16.1 formats 3 and 4, §2014:13.18.63.1 format 5, §2014:13.16.2 SR24")})",
            _ => null,
        };
    }

    /// <summary>The entry's own name, for the diagnostic. Every arm's name is optional in the grammar (an
    /// unnamed entry is FILLER), so the caller gets a stable stand-in rather than a null.</summary>
    internal static string EntryName(RuleContext? entry) => entry switch
    {
        CobolParserCore.DataDescriptionEntryContext e => e.dataName()?.GetText() ?? "FILLER",
        CobolParserCore.ReportGroupEntryContext r => r.dataName()?.GetText() ?? "FILLER",
        CobolParserCore.ConstantEntryContext c => c.dataName()?.GetText() ?? "FILLER",
        CobolParserCore.ScreenDescriptionEntryContext s => s.dataName()?.GetText() ?? "FILLER",
        _ => "FILLER",
    };
}
