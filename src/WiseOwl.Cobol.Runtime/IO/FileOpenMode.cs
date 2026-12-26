// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The mode a file connector is opened in (ISO/IEC 1989:2023 §2023:14.9.27 OPEN), and the open mode a USE statement or a
/// WHEN EXCEPTION phrase names (§2023:14.9.49.2, §2023:14.9.28.2).</summary>
[GeneratedCodeCallable]
public enum FileOpenMode
{
    /// <summary>OPEN INPUT — read-only sequential access from the start.</summary>
    Input,
    /// <summary>OPEN OUTPUT — write a new file from the start (existing content discarded).</summary>
    Output,
    /// <summary>OPEN EXTEND — append after the existing records.</summary>
    Extend,
    /// <summary>OPEN I-O — read and rewrite an existing file.</summary>
    IO,
}

/// <summary>⛔ THE PER-FILE-NAME TAPE PHRASE of one OPEN group — the alternation ISO §2023:14.9.27.2 prints beside
/// each file-name, <c>[ WITH NO REWIND ]</c> in 2023 and <c>[ REVERSED | WITH NO REWIND ]</c> at COBOL-85
/// (VERSION_CHANGE_REFERENCE row 7.12 records REVERSED's deletion by ISO 2002).
/// <para>ONE enum, never one bool per phrase: the grammar makes the alternatives mutually exclusive, and the
/// run-time effect of each is then an ARM of one switch in <c>OpenStatement.Execute</c> rather than an
/// independent parameter each entry point has to remember to thread. That is not a style preference — the
/// second phrase is DROPPED whenever the first one has a parameter of its own.</para></summary>
[GeneratedCodeCallable]
public enum OpenTapePhrase
{
    /// <summary>No tape phrase was written for this file-name.</summary>
    None,
    /// <summary>WITH NO REWIND — §2023:14.9.27.4 GR11/GR12; on this compiler's only medium category (a) Non-unit it
    /// is ignored and the successful OPEN reports '07' (§2023:9.1.13.2 GR6).</summary>
    NoRewind,
    /// <summary>REVERSED — the COBOL-85 phrase: the file is positioned at its END and every subsequent READ
    /// retrieves the PRECEDING record, the at end condition arising at the file's first record. Legal source
    /// only at <c>--std 85</c>; the edition gate is <c>open-reversed-removed-2002</c> (COBOL0902).</summary>
    Reversed,
}
