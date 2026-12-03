// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE CLAUSES OF THE CONFORMANCE-FOR-PARAMETERS CHAPTER AS THE EDITION IN FORCE NUMBERS THEM (kb/Work PB6717): the one table
/// the reasons of <see cref="ArgumentConformance"/> and <see cref="ReturningConformance"/> cite from, so a COBOL-2002 or COBOL-2014 compile reports the rule of its own
/// edition and not the 2023 number. The chapter's rules are written alike in the three editions (§2002:14.7.1, §2014:14.8.1,
/// §2023:14.8.2), its rule numbers and "Additionally" letters agree, and only the clause designators and the list of clauses
/// the elementary rule compares differ. The compiler picks its edition's instance (<c>ConformanceChapter.Of</c> in the compiler's binding model); the
/// run time, which has no edition, asks <see cref="Iso2023"/>, as <see cref="ObjectReferenceSet.Rules2023"/> does for SET; the
/// COBOL-2002 name-bound relation (<see cref="ArgumentConformance.NameBoundParameterViolation"/>) is §2002's by definition and
/// asks <see cref="Iso2002"/>.
/// </summary>
public sealed class ConformanceClauses
{
    private ConformanceClauses(string field, string groupItems, string byReference, string byContent, string byReferenceClauses,
        string returningGroups, string returningElementary) =>
        (Field, GroupItems, ByReference, ByContent, ByReferenceClauses, ReturningGroups, ReturningElementary) =
            (field, groupItems, byReference, byContent, byReferenceClauses, returningGroups, returningElementary);

    /// <summary>The name of the static field that holds this table (<see cref="Iso2002"/>, <see cref="Iso2014"/> or
    /// <see cref="Iso2023"/>): the code generator names the table its compile chose in the emitted text, so the run time asks
    /// the same edition's clauses without comparing an edition year.</summary>
    public string Field { get; }

    /// <summary>The group-items clause: rule 1 (BY REFERENCE), rule 2 (BY CONTENT) and the strongly-typed sentence.</summary>
    public string GroupItems { get; }

    /// <summary>The elementary-items-passed-by-reference clause.</summary>
    public string ByReference { get; }

    /// <summary>The elementary-items-passed-by-content-or-by-value clause.</summary>
    public string ByContent { get; }

    /// <summary>The clauses rule 2 of <see cref="ByReference"/> says the two definitions "shall have the same", as that edition
    /// lists them.</summary>
    public string ByReferenceClauses { get; }

    /// <summary>The returning-items group-items clause (§2023:14.8.3.2): the alphanumeric group's length rule and the strongly-typed sentence.</summary>
    public string ReturningGroups { get; }

    /// <summary>The returning-items elementary-items clause (§2023:14.8.3.3): the object-reference rules and the clause identity.</summary>
    public string ReturningElementary { get; }

    /// <summary>COBOL-2002, §2002:14.7.1: "the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN clauses" (§2002:14.7.1.2.1).</summary>
    public static readonly ConformanceClauses Iso2002 = new(
        nameof(Iso2002), "§2002:14.7.1.1", "§2002:14.7.1.2.1", "§2002:14.7.1.2.2",
        "BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN and USAGE", "§2002:14.7.2.1", "§2002:14.7.2.2");

    /// <summary>COBOL-2014, §2014:14.8.1: "the same BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" (§2014:14.8.1.2.1).</summary>
    public static readonly ConformanceClauses Iso2014 = new(
        nameof(Iso2014), "§2014:14.8.1.1", "§2014:14.8.1.2.1", "§2014:14.8.1.2.2",
        "BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE", "§2014:14.8.2.1", "§2014:14.8.2.2");

    /// <summary>COBOL-2023, §2023:14.8.2: "the same ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" (§2023:14.8.2.3.2).</summary>
    public static readonly ConformanceClauses Iso2023 = new(
        nameof(Iso2023), "§2023:14.8.2.2", "§2023:14.8.2.3.2", "§2023:14.8.2.3.3",
        "ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE", "§2023:14.8.3.2", "§2023:14.8.3.3");
}
