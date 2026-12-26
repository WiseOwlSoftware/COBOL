// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

/// <summary>WHICH general format a literal-position operand belongs to — the operand's name and the format's
/// citation, which is all that differs between the positions sharing the one literal-position chokepoint
/// (<see cref="ValueOperandReader.RawValueOperandText"/>): the VALUE clause's literal-n, the PICTURE
/// EDITING phrase's literal-1/-2/-3, and the ALTERNATE RECORD KEY clause's SUPPRESS WHEN
/// literal-1. The screen, the substitutions and the diagnostic codes are one.</summary>
internal sealed record LiteralPosition(string Operand, string Words, string Cite1985, string Cite2023, string Cite2002,
    string Cite2014)
{
    public static readonly LiteralPosition Value = new("the VALUE operand",
        "every format of the VALUE clause writes literal-n", "§1985:VI.5.15.2", "§2023:13.18.63.2", "§2002:13.16.61.1",
        "§2014:13.18.63.1");
    /// <summary>The literal of a report group description entry's VALUE clause, whose format COBOL-85 prints in the Report Writer module.</summary>
    public static readonly LiteralPosition ReportValue = Value with { Cite1985 = "§1985:XIII.3.22.2" };
    // The EDITING phrase and SUPPRESS WHEN begin at 2023: their one citation is the edition where each begins.
    public static readonly LiteralPosition Editing = new("the PICTURE EDITING operand",
        "the EDITING phrase writes literal-1, literal-2 and literal-3", "§2023:13.18.40.2 Format 1", "§2023:13.18.40.2 Format 1",
        "§2023:13.18.40.2 Format 1", "§2023:13.18.40.2 Format 1");
    public static readonly LiteralPosition SuppressWhen = new("the SUPPRESS WHEN operand",
        "the ALTERNATE RECORD KEY clause writes SUPPRESS WHEN literal-1", "§2023:12.4.5.6.2", "§2023:12.4.5.6.2",
        "§2023:12.4.5.6.2", "§2023:12.4.5.6.2");

    /// <summary>The format's words and its citation in the edition in force (kb/Work PB4950, PB6488).</summary>
    public string Format(EditionInfo edition) => $"{Words} ({edition.CiteRule(Cite1985, Cite2023, y2002: Cite2002, y2014: Cite2014)})";
}
