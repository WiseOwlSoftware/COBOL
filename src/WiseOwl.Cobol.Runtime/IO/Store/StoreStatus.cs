// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>What a page-layer operation answered: success, or §2023:9.1.13.6 GR1's '30' (<i>"A permanent error exists and
/// no further information is available concerning the input-output operation"</i>).</summary>
internal enum StoreStatus
{
    /// <summary>The operation completed.</summary>
    Ok,

    /// <summary>The medium refused a write, a read or a sync, a page read through a stamped pointer was torn, or the
    /// store is damaged beyond repair (both meta slots): '30'.</summary>
    PermanentError,

    /// <summary>A changing statement would take the store past its boundary: the file would have to grow past the format's 2^32 pages, or the host refused to make it longer
    /// because it cannot grow further (<see cref="MediumSizeLimitException"/>). Nothing of the statement was done.
    /// The page layer does not know the statement; the connector answers by it: a WRITE or REWRITE as §2023:9.1.13.5 GR4's
    /// '24' with the invalid key condition (§2023:9.1.14), a DELETE as §2023:9.1.13.6 GR1's '30' with no invalid key condition
    /// (item 4 is an attempt to write; §2023:14.9.10.4 GR3/GR4 give a DELETE that condition only for a record the file does
    /// not contain). Only
    /// <see cref="PagedFile.Execute"/> answers it: an OPEN and a CLOSE have no
    /// '24' and answer <see cref="PermanentError"/>.</summary>
    Boundary,

    /// <summary>The file is of an older format and a transaction is open in it, whose before-images only the version that wrote them reads: a permanent error ('30') the
    /// report explains.</summary>
    UnfinishedTransaction,
}
