// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The explicit lock-RETENTION phrase on a READ/WRITE/REWRITE — the printed
/// <c>[ WITH LOCK | WITH NO LOCK ]</c> bracket of ISO §2023:14.9.30.2 / §2023:14.9.51.2 / §2023:14.9.35.2.
/// <para>⛔ IGNORING LOCK IS DELIBERATELY ABSENT. It is an alternative of READ's OTHER printed
/// bracket, which §2023:5.2.6.1 makes an independent selection, so <c>READ … IGNORING LOCK WITH NO LOCK</c> is one
/// legal statement that has to say BOTH things at once — a single enum member cannot. It travels beside this
/// one as the <c>ignoringLock</c> argument of <see cref="CobolFile.ReadShared"/> /
/// <see cref="CobolFile.ReadKeyedShared"/>.</para></summary>
[GeneratedCodeCallable]
public enum FileRecordLock
{
    /// <summary>No phrase — the connector's LOCK MODE governs (AUTOMATIC auto-locks; MANUAL/None do not).</summary>
    None,
    /// <summary>WITH LOCK — request a lock on the accessed record (MANUAL locking).</summary>
    WithLock,
    /// <summary>WITH NO LOCK — do not lock the accessed record.</summary>
    WithNoLock,
}
