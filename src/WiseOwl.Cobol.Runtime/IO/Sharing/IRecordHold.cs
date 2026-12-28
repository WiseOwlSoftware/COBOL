// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The hold a statement takes on the record it is about to change (§2023:9.1.16, <i>"While locked by a given file connector, a record is not
/// accessible to another file connector in the same or a different run unit"</i>). The registry decides what the hold is, a lock the
/// statement sets or a hold for the length of the change (<c>GovernedStatement.RecordHold</c>); the organization knows which record it
/// changes and when, and takes it at that point. Disposing it gives the record back: a lock the statement did not keep, or the hold of its change.
/// </summary>
internal interface IRecordHold : IDisposable
{
    /// <summary>One attempt to hold the record <paramref name="recId"/> names. Refused with '51', and by whom, when another file connector
    /// has it locked; the statement then changes nothing.</summary>
    RetryAttempt Attempt(string recId);

    /// <summary>The change is in the file, or will not be made: a hold that is no lock ends here, inside the organization's own step.</summary>
    void ChangeMade();
}
