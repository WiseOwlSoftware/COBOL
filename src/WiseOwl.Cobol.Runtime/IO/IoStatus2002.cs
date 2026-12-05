// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>⛔ THE I-O STATUS A COBOL-2002 OR COBOL-2014 PROGRAM IS TOLD (kb/Work PB5900; docs/FILES_DESIGN.md D33; the
/// conformance statement's section 3.13). The connectors keep their CONDITION in the runtime's one vocabulary,
/// <see cref="FileStatusCode"/>, which is COBOL-2023's; at <c>--std 2002</c> and <c>--std 2014</c>
/// <see cref="FileConnector.ProgramStatus"/> reports it through <see cref="Report"/>, so the FILE STATUS item never receives
/// a value the edition's I-O status clause does not list. §2002:9.1.12 (and §2014:9.1.12, the same values) lists every
/// condition of the runtime but the four COBOL-2023 adds, and gives a condition the implementor adds the form 9x: "This
/// condition shall not duplicate any condition specified by the I-O status values 00 through 61" (§2002:9.1.12.9 item 1).
/// <para>Each of the four is reported by the value COBOL-85 reports it by (<see cref="IoStatus1985.OwnValues"/>, the one
/// table of this implementation's 9x and of the conditions an older edition names under another value), so a condition has
/// one documented value at every edition before 2023: '71' (§2023:9.1.13.10 GR1, a WRITE or REWRITE of a line-framed record
/// holding a character outside the line set) is '99' and '62' (§2023:9.1.13.9 GR2, a DELETE FILE's sharing conflict) is
/// '98', each its own 9x; '06' (§2023:9.1.13.2 GR5) is the record length conflict '04' and '09' (§2023:9.1.13.2 GR7) a
/// successful '00'. A projection keeps the value's class and its criticality (<c>IoStatus2002Tests</c> pins both), so the
/// returned status that steers a phrase inside the runtime and the program's status that steers a hook agree.</para></summary>
internal static class IoStatus2002
{
    /// <summary>The runtime's conditions whose value COBOL-2023 adds to the I-O status clause: none is listed by §2002:9.1.12
    /// or §2014:9.1.12 (<c>IoStatus2002Tests</c> re-reads both lists from the transcriptions).</summary>
    internal static readonly FrozenSet<string> AddedIn2023 = FrozenSet.Create(StringComparer.Ordinal,
        FileStatusCode.LineRecordTooLong,            // '06' §2023:9.1.13.2 GR5
        FileStatusCode.LineRecordInvalidCharRead,    // '09' §2023:9.1.13.2 GR7
        FileStatusCode.DeleteFileSharing,            // '62' §2023:9.1.13.9 GR2
        FileStatusCode.LineRecordInvalidChar);       // '71' §2023:9.1.13.10 GR1

    /// <summary>The I-O status a COBOL-2002 or COBOL-2014 program is told for the runtime's <paramref name="condition"/>:
    /// the condition itself, or for one of <see cref="AddedIn2023"/> the value COBOL-85 reports it by.</summary>
    internal static string Report(string condition) =>
        AddedIn2023.Contains(condition) ? IoStatus1985.OwnValues[condition] : condition;
}
