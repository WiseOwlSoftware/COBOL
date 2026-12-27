// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>Who holds the record lock a statement has run into (ISO §2023:9.1.16): the answer the RETRY discipline
/// needs as well as the conflict itself, because only a holder outside the run unit can give the lock back while a
/// statement waits (§2023:14.7.9.3; <c>RetryAttempt.HolderOutsideRunUnit</c>).</summary>
internal enum RecordLockHolder
{
    /// <summary>No other file connector holds it.</summary>
    None,
    /// <summary>Another file connector of this run unit holds it (this table says so).</summary>
    ThisRunUnit,
    /// <summary>A file connector of another run unit holds it (the host's byte-range lock says so).</summary>
    AnotherRunUnit,
}
