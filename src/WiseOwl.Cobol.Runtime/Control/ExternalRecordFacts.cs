// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>The facts two descriptions of one external data record are compared in (<see cref="ExternalRecordDescriptor.Disagreement"/>;
/// kb/Work PB6605). Every edition compares the <see cref="Size"/> (§1985:X.4.5.4 GR2); from COBOL-2002 the record name's
/// <see cref="ValueClause"/> too (§2002:13.16.20.3 GR4); the run time's check, which is COBOL-2023's (§2023:14.8.4.3), also the
/// <see cref="StrongType"/> and the <see cref="ConstantRecord"/> presence. A caller names the set its rule compares.</summary>
[Flags]
public enum ExternalRecordFacts
{
    /// <summary>No fact: the descriptions agree.</summary>
    None = 0,
    /// <summary>The number of bytes (character positions at COBOL-85) the record defines.</summary>
    Size = 1,
    /// <summary>The VALUE clause specification of the record name.</summary>
    ValueClause = 2,
    /// <summary>The external strong type the record is declared with.</summary>
    StrongType = 4,
    /// <summary>The presence or absence of the CONSTANT RECORD clause.</summary>
    ConstantRecord = 8,
    /// <summary>Every fact: the run time's §2023:14.8.4.3 comparison.</summary>
    All = Size | ValueClause | StrongType | ConstantRecord,
}
