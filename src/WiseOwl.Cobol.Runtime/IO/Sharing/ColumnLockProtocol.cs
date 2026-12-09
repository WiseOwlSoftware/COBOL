// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE ONE PROTOCOL OF ISO §2023:9.1.15's FILE LOCK BETWEEN RUN UNITS, written once over each host's primitives (kb/Work
/// PB6546; <see cref="RunUnitFileLock"/> is the policy that asks it). Every host keeps the contract of
/// <see cref="IColumnLockHost.Establish"/> because this is the only implementation of it; a host supplies the one thing that
/// differs, how a column is published and tested and given back (<see cref="Begin"/>'s <see cref="ColumnRequest"/>):
/// <list type="number">
/// <item>BEGIN over the resource the request publishes through: the superseded hold's own (a kept lock's re-OPEN, kb/Work
/// PB3483) or a new one. A host that cannot begin answers its outcome (<see cref="RunUnitFileLock.Outcome.Unavailable"/>, or
/// <see cref="RunUnitFileLock.Outcome.Refused"/> for a holder that excludes the resource itself).</item>
/// <item>PUBLISH FIRST, beside the superseded hold, which stays published: a <see cref="ColumnPublication.Conflict"/> is refused,
/// an <see cref="ColumnPublication.Unavailable"/> host is unavailable without a test, and an <see cref="ColumnPublication.Exhausted"/>
/// publication is still judged by the holders it can see (<see cref="Unpublished"/>).</item>
/// <item>TEST SECOND, the asker's own publications left out (its new one and the superseded one): two OPENs at the same
/// instant cannot both pass, because whichever publishes second finds the first.</item>
/// <item>KEEP the request when no other holder stands — only then is what the superseded hold published given back, so the
/// file is never unlocked between the two — and otherwise ABANDON it, giving back only what this request added.</item>
/// <item>A host failure to begin, publish, test or give back is <see cref="RunUnitFileLock.Outcome.Unavailable"/>, never an
/// escaping exception (an OPEN has only I-O statuses as outcomes: SharedExtendOpenDriftTests).</item>
/// </list>
/// The fixes the protocol has had (PB3483's supersede, PB3499's owed writes, PB3518's and PB3632's "a publication that lost
/// every race is refused when a refusing holder is visible, else unavailable") are therefore made once, here, for every host.
/// </summary>
internal abstract class ColumnLockProtocol : IColumnLockHost
{
    /// <inheritdoc/>
    public RunUnitFileLock.Outcome Establish(string hostPath, ExistingSharingColumn own, bool owesWrites,
        IReadOnlyList<ExistingSharingColumn> refused, IDisposable? supersedes, out IDisposable? hold)
    {
        hold = null;
        try
        {
            if (Begin(hostPath, own, supersedes, out var failure) is not { } request) return failure;
            bool kept = false;
            try
            {
                switch (request.Publish(own, owesWrites))
                {
                    case ColumnPublication.Conflict: return RunUnitFileLock.Outcome.Refused;
                    case ColumnPublication.Unavailable: return RunUnitFileLock.Outcome.Unavailable;
                    case ColumnPublication.Exhausted: return Unpublished(request, refused);
                }
                switch (request.OthersHold(refused))
                {
                    case RegionLockResult.Held: return RunUnitFileLock.Outcome.Refused;
                    case RegionLockResult.Unavailable: return RunUnitFileLock.Outcome.Unavailable;
                }
                hold = request.Keep();
                kept = true;
                return RunUnitFileLock.Outcome.Held;
            }
            finally
            {
                if (!kept) request.Abandon();
            }
        }
        catch (IOException) { return RunUnitFileLock.Outcome.Unavailable; }
        catch (UnauthorizedAccessException) { return RunUnitFileLock.Outcome.Unavailable; }
        catch (ArgumentException) { return RunUnitFileLock.Outcome.Unavailable; }
        catch (NotSupportedException) { return RunUnitFileLock.Outcome.Unavailable; }
    }

    /// <summary>⛔ A REQUEST THAT CANNOT PUBLISH CAN STILL BE REFUSED (kb/Work PB2917, PB3518, PB3632): a holder another run unit
    /// has published and Table 19 refuses this request is a conflict this host SEES, so the request is
    /// <see cref="RunUnitFileLock.Outcome.Refused"/> (§2023:9.1.13.9 GR1 '61', §2023:14.9.27.4 Table 19 <i>Unsuccessful open</i>), and
    /// with none the OPEN has the share mode alone, <see cref="RunUnitFileLock.Outcome.Unavailable"/>: no request is refused for
    /// failing to publish. The asker's own publications (the superseded hold, and what this request did publish) are no other
    /// holder.</summary>
    internal static RunUnitFileLock.Outcome Unpublished(ColumnRequest request, IReadOnlyList<ExistingSharingColumn> refused) =>
        request.OthersHold(refused) == RegionLockResult.Held ? RunUnitFileLock.Outcome.Refused : RunUnitFileLock.Outcome.Unavailable;

    /// <summary>Begin a request to publish <paramref name="own"/> on the physical file at <paramref name="hostPath"/>, through
    /// <paramref name="supersedes"/>'s resource when it is a live hold this host gave (null: a new one), or null with the
    /// outcome in <paramref name="failure"/> when the host cannot begin. May throw what <see cref="Establish"/> maps to
    /// <see cref="RunUnitFileLock.Outcome.Unavailable"/>.</summary>
    private protected abstract ColumnRequest? Begin(string hostPath, ExistingSharingColumn own, IDisposable? supersedes,
        out RunUnitFileLock.Outcome failure);
}
