// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Cst;

/// <summary>
/// ⛔ ONE GENERAL FORMAT OF THE STANDARD AS A DIAGNOSTIC NAMES IT: its ISO/IEC 1989:2023 subclause, the
/// subclauses of ANSI X3.23-1985 that print the same format, the construct it describes and what its list is a list of.
/// The three tables that screen a closed format each read one part of what the format prints:
/// <see cref="ClauseCardinalities.ByClauseContext"/> how often and in what order its elements are written,
/// <see cref="ClosedFormats.ByContext"/> which words are none of its elements, and <see cref="ParagraphPeriods.ByContext"/>
/// where its separator periods go. Each row references the format here, so a format is named, and cited at every edition,
/// one way by all three. Until each table carried its own copy, and the copies disagreed: at <c>--std 85</c> a repeated
/// file description clause cited "ANSI X3.23-1985" while the unrecognized clause of the same entry cited
/// <c>§1985:VII.3.2.2</c>, and the identification division was "identification division" in one table and
/// "IDENTIFICATION DIVISION" in the other.
///
/// <para>A sealed class with a private constructor, so the formats below are the only ones there are: no table can
/// construct its own copy of a format another table already names (<c>GeneralFormatDriftTests</c> holds every row to a
/// member of <see cref="All"/> and each figure to one member).</para>
/// </summary>
public sealed class GeneralFormat
{
    private GeneralFormat(string clause2023, (string Y2002, string Y2014) later, string subject, string noun, string formatLabel,
        params string[] clauses1985)
    {
        Clause2023 = clause2023;
        Clause2002 = later.Y2002;
        Clause2014 = later.Y2014;
        Subject = subject;
        Noun = noun;
        FormatLabel = formatLabel;
        Clauses1985 = clauses1985;
        Joined1985 = clauses1985.Length switch
        {
            0 => null,
            1 => clauses1985[0],
            _ => $"{string.Join(", ", clauses1985[..^1])} and {clauses1985[^1]}",
        };
    }

    /// <summary>The general format's own subclause in ISO/IEC 1989:2023, in the edition form (<c>§2023:13.16.2</c>).</summary>
    public string Clause2023 { get; }

    /// <summary>The general format's subclause in ISO/IEC 1989:2002 (<c>§2002:13.14.1</c>), which a diagnostic at COBOL-2002
    /// cites (kb/Work PB7377: it cited the 2023 subclause).</summary>
    public string Clause2002 { get; }

    /// <summary>The general format's subclause in ISO/IEC 1989:2014 (<c>§2014:13.16.1</c>).</summary>
    public string Clause2014 { get; }

    /// <summary>The construct as the standard names it ("data description entry", "SPECIAL-NAMES paragraph"), for
    /// "… is not a clause of the {Subject}" and for the subject a screen's message opens with.</summary>
    public string Subject { get; }

    /// <summary>"clause" or "paragraph": what the format's list is a list OF. The §2023:12.3.2 and §2023:11.2.1 formats list
    /// PARAGRAPHS, and a diagnostic that called a paragraph a "clause" would send the reader to the wrong subclause.</summary>
    public string Noun { get; }

    /// <summary>"Format 1 " where the subclause prints several formats and only one carries the list; the empty string
    /// where it prints one. Written WITH its trailing space so a message reads "§2023:13.16.2 Format 1 general format" or
    /// "§2023:13.4.5.2 general format" with no second template.</summary>
    public string FormatLabel { get; }

    /// <summary>The subclauses of ANSI X3.23-1985 that print this format, in the edition form (<c>§1985:VI.5.3.2</c>):
    /// several where each I-O module of the 1985 standard prints its own (the file description entry's
    /// <c>§1985:VII.3.2.2</c>, <c>§1985:VIII.3.2.2</c> and <c>§1985:IX.3.2.2</c>), none where COBOL-85 has no such format (the
    /// REPOSITORY and OPTIONS paragraphs, COBOL-2002 introductions), and a diagnostic at COBOL-85 then cites
    /// <see cref="Clause2023"/>.</summary>
    public IReadOnlyList<string> Clauses1985 { get; }

    /// <summary><see cref="Clauses1985"/> as one citation (<c>§1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2</c>), or null.</summary>
    private string? Joined1985 { get; }

    /// <summary>⛔ THE ONE CITATION OF THE FORMAT, in the edition in force (kb/Work PB4950): <c>§1985:VI.5.3.2</c> at
    /// COBOL-85 (several joined as <c>§1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2</c>), <c>ISO §2002:13.14.1</c> at
    /// COBOL-2002, <c>ISO §2014:13.16.1</c> at COBOL-2014, <c>ISO §2023:13.16.2</c> at COBOL-2023, designated as a message prints it (<see cref="EditionInfo.Designated"/>).</summary>
    public string CitationIn(EditionInfo edition) => edition.CiteRule(Joined1985 ?? Clause2023, Clause2023, Clause2002, Clause2014);

    /// <summary>§2023:13.16.2 Format 1: the data description entry.</summary>
    public static readonly GeneralFormat DataDescriptionEntry =
        new("§2023:13.16.2", ("§2002:13.14.1", "§2014:13.16.1"), "data description entry", "clause", "Format 1 ", "§1985:VI.5.3.2");

    /// <summary>§2023:13.15.2: the report group description entry.</summary>
    public static readonly GeneralFormat ReportGroupDescriptionEntry =
        new("§2023:13.15.2", ("§2002:13.13.1", "§2014:13.15.1"), "report group description entry", "clause", "", "§1985:XIII.3.9.2");

    /// <summary>§2023:13.4.5.2: the file description entry, which each 1985 I-O module prints for its own organization.</summary>
    public static readonly GeneralFormat FileDescriptionEntry =
        new("§2023:13.4.5.2", ("§2002:13.3.4.1", "§2014:13.4.4.1"), "file description entry", "clause", "", "§1985:VII.3.2.2", "§1985:VIII.3.2.2", "§1985:IX.3.2.2");

    /// <summary>§2023:13.4.6.2: the sort-merge file description entry.</summary>
    public static readonly GeneralFormat SortMergeFileDescriptionEntry =
        new("§2023:13.4.6.2", ("§2002:13.3.5.1", "§2014:13.4.5.1"), "sort-merge file description entry", "clause", "", "§1985:XI.3.2.2");

    /// <summary>§2023:12.4.5.1: the file control entry, which each 1985 module that declares a file prints.</summary>
    public static readonly GeneralFormat FileControlEntry =
        new("§2023:12.4.5.1", ("§2002:12.3.4.1", "§2014:12.4.4.1"), "file control entry", "clause", "", "§1985:VII.2.3.2", "§1985:VIII.2.3.2", "§1985:IX.2.3.2", "§1985:XI.2.3.2");

    /// <summary>§2023:12.4.6.2: the I-O-CONTROL paragraph, which each 1985 module that declares a file prints.</summary>
    public static readonly GeneralFormat IoControlParagraph =
        new("§2023:12.4.6.2", ("§2002:12.3.5.1", "§2014:12.4.5.1"), "I-O-CONTROL paragraph", "clause", "", "§1985:VII.2.10.2", "§1985:VIII.2.6.2", "§1985:IX.2.8.2", "§1985:XI.2.4.2");

    /// <summary>§2023:12.3.7.2: the SPECIAL-NAMES paragraph.</summary>
    public static readonly GeneralFormat SpecialNamesParagraph =
        new("§2023:12.3.7.2", ("§2002:12.2.6.1", "§2014:12.3.6.1"), "SPECIAL-NAMES paragraph", "clause", "", "§1985:VI.4.5.2");

    /// <summary>§2023:12.3.5.2: the SOURCE-COMPUTER paragraph.</summary>
    public static readonly GeneralFormat SourceComputerParagraph =
        new("§2023:12.3.5.2", ("§2002:12.2.4.1", "§2014:12.3.4.1"), "SOURCE-COMPUTER paragraph", "clause", "", "§1985:VI.4.3.2");

    /// <summary>§2023:12.3.6.2: the OBJECT-COMPUTER paragraph.</summary>
    public static readonly GeneralFormat ObjectComputerParagraph =
        new("§2023:12.3.6.2", ("§2002:12.2.5.1", "§2014:12.3.5.1"), "OBJECT-COMPUTER paragraph", "clause", "", "§1985:VI.4.4.2");

    /// <summary>§2023:12.3.8.2: the REPOSITORY paragraph, a COBOL-2002 introduction.</summary>
    public static readonly GeneralFormat RepositoryParagraph =
        new("§2023:12.3.8.2", ("§2002:12.2.7.1", "§2014:12.3.7.1"), "REPOSITORY paragraph", "clause", "");

    /// <summary>§2023:12.3.2: the CONFIGURATION SECTION, a list of paragraphs.</summary>
    public static readonly GeneralFormat ConfigurationSection =
        new("§2023:12.3.2", ("§2002:12.2.1", "§2014:12.3.1"), "CONFIGURATION SECTION", "paragraph", "", "§1985:VI.4.2");

    /// <summary>§2023:11.2.1: the identification division, a list of paragraphs.</summary>
    public static readonly GeneralFormat IdentificationDivision =
        new("§2023:11.2.1", ("§2002:11.1.1", "§2014:11.2.1"), "IDENTIFICATION DIVISION", "paragraph", "", "§1985:VI.3.2.1");

    /// <summary>§2023:11.9.2: the OPTIONS paragraph, a COBOL-2002 introduction.</summary>
    public static readonly GeneralFormat OptionsParagraph =
        new("§2023:11.9.2", ("§2002:11.8.1", "§2014:11.9.1"), "OPTIONS paragraph", "clause", "");

    /// <summary>Every general format a table names, one per printed figure.</summary>
    public static IReadOnlyList<GeneralFormat> All { get; } =
    [
        DataDescriptionEntry, ReportGroupDescriptionEntry, FileDescriptionEntry, SortMergeFileDescriptionEntry,
        FileControlEntry, IoControlParagraph, SpecialNamesParagraph, SourceComputerParagraph, ObjectComputerParagraph,
        RepositoryParagraph, ConfigurationSection, IdentificationDivision, OptionsParagraph,
    ];

    /// <inheritdoc/>
    public override string ToString() => $"{Clause2023} ({Subject})";
}
