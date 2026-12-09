// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The role a key operand plays in a file control entry — the axis the ORGANIZATION formats of
/// ISO/IEC 1989:2023 §2023:12.4.5.1 are cut on: a prime RECORD KEY and an ALTERNATE RECORD KEY belong to Format 1
/// (indexed), a RELATIVE KEY to Format 2 (relative).</summary>
internal enum FileKeyRole
{
    /// <summary>RECORD KEY IS data-name-1, or record-key-name-1 SOURCE IS data-name-2 … (ISO §2023:12.4.5.12) — Format 1,
    /// exactly one clause per entry.</summary>
    PrimeRecordKey,

    /// <summary>ALTERNATE RECORD KEY IS data-name-1, or record-key-name-1 SOURCE IS data-name-2 … (ISO §2023:12.4.5.6) —
    /// Format 1, zero or more clauses per entry.</summary>
    AlternateRecordKey,

    /// <summary>RELATIVE KEY IS data-name-1 (ISO §2023:12.4.5.13) — Format 2, at most one per entry.</summary>
    RelativeKey,

    /// <summary>NOT A KEY CLAUSE: the file control ENTRY itself, for a rule whose subject is the entry rather
    /// than one operand of it — §2023:12.4.5.2 SR8, SR9 and SR11's SECOND sentence, <i>"The associated file description
    /// entry shall not be a sort-merge file description entry"</i>, which is broken by an entry that specifies
    /// §2023:12.4.5.1's Format 1, 2 or 3 in ANY of its ways, including by writing only
    /// <c>ORGANIZATION IS INDEXED</c> with no key clause at all; SR13, the SD's own rule that its entry is Format 4;
    /// and SR11's FIRST sentence, Format 3 for a file that is not sequential. It contributes exactly ONE operand,
    /// with a null name, so a rule about the entry is the same kind of row as a rule about an operand.</summary>
    Entry,

    /// <summary>NOT A KEY CLAUSE: one clause the entry writes besides SELECT and ASSIGN (<see cref="Model.FileModel.BeyondAssign"/>),
    /// for a rule whose subject is each such clause — §1985:XI.2.3.3 SR2, <i>"only the ASSIGN clause is permitted to follow
    /// file-name-1"</i> in the entry of a sort or merge file (kb/Work PB5071). One operand per clause, named by its written text, so
    /// the rule reports once per clause at the clause.</summary>
    ClauseBeyondAssign,
}
