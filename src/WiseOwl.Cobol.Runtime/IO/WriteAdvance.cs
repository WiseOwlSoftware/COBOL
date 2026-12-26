// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>Which ADVANCING phrases one WRITE statement carries: the print-control bracket of ISO §2023:14.9.51.2
/// Format 1. It is the WRITE's <i>presentation</i> shape, and nothing else: it does not decide whether the
/// statement is lock-governed.
/// <para>A WRITE with an ADVANCING phrase is still a WRITE statement. §2023:14.9.51.4 GR10 and GR11 are ALL FILES
/// rules, <i>"If the locking mode of the write file connector is single record locking, any record lock
/// associated with that file connector is released by the execution of the WRITE statement"</i> and <i>"If
/// record locks have an effect for the write file connector and the WITH LOCK phrase is specified or implied,
/// the record lock associated with the record written is set …"</i>, and Format 1's printed general format
/// carries the <c>retry-phrase</c> and the <c>WITH LOCK / WITH NO LOCK</c> bracket alongside the ADVANCING
/// phrase, so `WRITE R AFTER ADVANCING 1 LINE WITH LOCK RETRY 5 TIMES` is one legal statement. This descriptor
/// therefore rides with the record into the one governed entry (<see cref="CobolFile.WriteShared"/>); it never
/// selects a separate ungoverned one. A separate entry would let the advancing arms drop
/// the lock and RETRY phrases on the floor.</para></summary>
public enum WriteAdvanceKind : byte
{
    /// <summary>No ADVANCING phrase: the plain record write.</summary>
    None,
    /// <summary>BEFORE ADVANCING: the record is presented, then the medium advances.</summary>
    Before,
    /// <summary>AFTER ADVANCING: the medium advances, then the record is presented.</summary>
    After,
    // A `BeforeAndAfter` member lived here and is gone. It carried a second advance amount for
    // `WRITE … BEFORE ADVANCING n AFTER ADVANCING m`: a spelling §2023:14.9.51.2 Format 1 never prints. The printed
    // phrase has one `ADVANCING` operand and §2023:14.9.51.4 GR25a advances the page "the number of lines equal to
    // that value", once; the two WORDS only place that one advance (GR25 e)/f)), and the combined form places it
    // exactly where BEFORE does. There are two presentation shapes, which is what this enum now spells.
}

/// <summary>The ADVANCING phrase of one WRITE statement, as data, see <see cref="WriteAdvanceKind"/> for why
/// this travels as an argument of the governed WRITE rather than as a choice of runtime entry.</summary>
/// <param name="Kind">The §2023:14.9.51.4 GR25e/GR25f placement of the advance, decided in the binder from the
/// statement's BEFORE/AFTER words.</param>
/// <param name="Lines">The phrase's single line count (§2023:14.9.51.4 GR25a-GR25d); <c>-1</c> is ADVANCING PAGE,
/// which §2023:14.9.51.3 SR17 forbids when both words are written.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct WriteAdvance(WriteAdvanceKind Kind, int Lines)
{
    /// <summary>A WRITE with no ADVANCING phrase.</summary>
    [GeneratedCodeCallable]
    public static WriteAdvance None => default;
}
