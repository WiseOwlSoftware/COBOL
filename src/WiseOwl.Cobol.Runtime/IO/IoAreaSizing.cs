// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE SIZE OF A CONNECTOR'S INPUT-OUTPUT AREAS (ISO §2023:12.4.5.14; Annex A.1 item 164, docs/CONFORMANCE.md DOC-A.1-164):
/// the one area size, the implementor's default count, the largest RESERVE integer-1 and the one buffer a
/// connector keeps between its record area and the medium. The connectors size their buffers here; the host layer
/// (<see cref="HostFile"/>) opens the handles they pass through.
/// </summary>
public static class IoAreaSizing
{
    // ── The input-output areas ───────────────────────────────────────────────────────────────

    /// <summary>The size of ONE input-output area: 4,096 bytes — on the sequential organization's medium channel one
    /// byte is one character (<see cref="FileCharacterSet.Medium"/>), so the reader's and the writer's areas, sized
    /// in characters, hold the same 4,096 bytes. ISO §2023:12.4.5.14.1: <i>"The RESERVE clause allows the user to specify
    /// the number of input-output areas allocated"</i>; the area's size is this implementation's
    /// (docs/CONFORMANCE.md DOC-A.1-164).</summary>
    public const int InputOutputAreaBytes = 4096;

    /// <summary>The number of input-output areas a connector allocates when its file control entry writes no
    /// RESERVE clause — ISO §2023:12.4.5.14.3 GR1, <i>"If the RESERVE clause is not specified, the number of
    /// input-output areas allocated is specified by the implementor"</i>: one (DOC-A.1-164).</summary>
    internal const int ImplementorInputOutputAreas = 1;

    /// <summary>The largest RESERVE integer-1 this implementation accepts — ISO §2023:4.2.15, <i>"A conforming
    /// implementation may place such limits"</i>. A connector's areas are ONE contiguous buffer whose length is an
    /// <see cref="int"/>, so the limit is the largest count whose areas that length can hold (524,287 areas,
    /// 2,147,479,552 bytes, inside <see cref="Array.MaxLength"/>). The compiler refuses a larger integer-1
    /// (COBOL2897), so every count that reaches the runtime fits.</summary>
    public const int MaxInputOutputAreas = int.MaxValue / InputOutputAreaBytes;

    /// <summary>⛔ THE ONE SIZE OF A CONNECTOR'S INPUT-OUTPUT AREAS — ISO §2023:12.4.5.14.3 GR1, <i>"If the RESERVE clause
    /// is specified, the number of input-output areas allocated is equal to the value of integer-1"</i>:
    /// <paramref name="areas"/> areas of <see cref="InputOutputAreaBytes"/>, as the one buffer the connector keeps
    /// between its record area and the medium (the sequential reader's and writer's; the buffer a relative or
    /// indexed store's load and persist pass through).</summary>
    internal static int InputOutputAreaBuffer(int areas)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(areas, 1);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(areas, MaxInputOutputAreas);
        return areas * InputOutputAreaBytes;
    }
}
