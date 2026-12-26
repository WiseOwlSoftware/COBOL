// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>
/// One bit per clause slot of the ISO §2023:13.16.2 Format-1 data description entry — the vocabulary the §2023:13.16.3
/// "…shall not be specified in the same data description entry with…" rules are written in.
///
/// <para>⛔ <b>The general format is a CLOSED list</b> (rendered from the printed page, PDF p393 / printed folio
/// 363): level-number, entry-name, REDEFINES, IS TYPEDEF [STRONG], ALIGNED, ANY LENGTH, BASED, BLANK WHEN ZERO,
/// CONSTANT RECORD, DYNAMIC LENGTH, IS EXTERNAL [AS], IS GLOBAL, GROUP-USAGE, JUSTIFIED, occurs-clause,
/// picture-clause, PROPERTY, SAME AS, select-when-clause, SIGN, SYNCHRONIZED, TYPE, usage-clause,
/// validation-clauses, value-clause. Level-number and entry-name are not <c>dataDescriptionClause</c>
/// alternatives (they are separate elements of <c>dataDescriptionEntry</c>) and so have no bit here; every other
/// slot does, plus <see cref="Unrecognized"/> for the error production that replaced the vendor catch-all
///.</para>
///
/// <para>⛔ <b>Do not add a member without adding its row to <c>DataClauseKinds.ByContextType</c></b> —
/// and do not add a <c>dataDescriptionClause</c> alternative without adding both. <c>DataClauseKindDriftTests</c>
/// reflects over the generated parser context and fails when the grammar and this enum disagree in EITHER
/// direction, which is what keeps the permitted-set rules complete as the grammar grows.</para>
/// </summary>
[Flags]
public enum DataClauseKind : uint
{
    None = 0,

    /// <summary>PICTURE (§2023:13.18.40).</summary>
    Picture = 1u << 0,
    /// <summary>USAGE (§2023:13.18.60).</summary>
    Usage = 1u << 1,
    /// <summary>OCCURS (§2023:13.18.38).</summary>
    Occurs = 1u << 2,
    /// <summary>REDEFINES (§2023:13.18.44).</summary>
    Redefines = 1u << 3,
    /// <summary>VALUE (§2023:13.18.63).</summary>
    Value = 1u << 4,
    /// <summary>SIGN (§2023:13.18.52).</summary>
    Sign = 1u << 5,
    /// <summary>SYNCHRONIZED / SYNC (§2023:13.18.55).</summary>
    Synchronized = 1u << 6,
    /// <summary>JUSTIFIED / JUST (§2023:13.18.32).</summary>
    Justified = 1u << 7,
    /// <summary>BLANK WHEN ZERO (§2023:13.18.8). ⛔ This cited §2023:13.18.9, which is the BLINK clause — the same
    /// off-by-one-clause inheritance measured in StrongTypeModel, found by its sweep.</summary>
    BlankWhenZero = 1u << 8,
    /// <summary>ALIGNED (§2023:13.18.1).</summary>
    Aligned = 1u << 9,
    /// <summary>CONSTANT RECORD (§2023:13.18.15).</summary>
    ConstantRecord = 1u << 10,
    /// <summary>PROPERTY (§2023:13.18.42).</summary>
    Property = 1u << 11,
    /// <summary>IS EXTERNAL [AS literal-1] (§2023:13.18.22).</summary>
    External = 1u << 12,
    /// <summary>IS GLOBAL (§2023:13.18.27).</summary>
    Global = 1u << 13,
    /// <summary>TYPE type-name-1 (§2023:13.18.57).</summary>
    Type = 1u << 14,
    /// <summary>IS TYPEDEF [STRONG] (§2023:13.18.58).</summary>
    Typedef = 1u << 15,
    /// <summary>SAME AS data-name-2 (§2023:13.18.49).</summary>
    SameAs = 1u << 16,
    /// <summary>BASED (§2023:13.18.5).</summary>
    Based = 1u << 17,
    /// <summary>ANY LENGTH (§2023:13.18.2).</summary>
    AnyLength = 1u << 18,
    /// <summary>DYNAMIC LENGTH (§2023:13.18.19).</summary>
    DynamicLength = 1u << 19,
    /// <summary>GROUP-USAGE (§2023:13.18.29).</summary>
    GroupUsage = 1u << 20,
    /// <summary>select-when-clause (§2023:13.18.51).</summary>
    SelectWhen = 1u << 21,
    /// <summary>validation-clauses — CLASS, DEFAULT, DESTINATION, INVALID WHEN, PRESENT WHEN, VARYING and
    /// validate-status, which §2023:13.16.2 names as ONE meta-language term and §2023:13.16.3 SR13/SR14 treat as one
    /// group.</summary>
    Validation = 1u << 22,
    /// <summary>⛔ NOT A CLAUSE — the shared error production, in its data division form <c>unrecognizedDataClause</c> (one of eight closed general formats). It carries a
    /// bit so the permitted-set rules SEE it: an entry whose only defect is an unrecognized word draws
    /// COBOL1941 alone, and one that ALSO violates SR17 draws both, rather than the unknown word masking the
    /// composition rule or the reverse.</summary>
    Unrecognized = 1u << 23,
}
