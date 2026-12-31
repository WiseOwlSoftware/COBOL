// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// What a connector says about the end of a sequential file to every other connector on that file, by whatever name it was opened: that it has unsent records, or that its run
/// unit's transaction has the end of the file (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.3). The entry mutex and the files of a transaction are in a directory that belongs
/// to the file's NAME. A connector that came through a hard link has another one, and one that may not make files there has none. A lock on the file itself is met by all of them.
/// <para>A claim is one byte of a range, chosen at random and held exclusively, as a Windows column is (<see cref="HostRegionLocks.ColumnRegionBase"/>): many connectors make the same
/// claim, and a shared lock would need a handle open for reading, which a connector that only writes has not. It goes with the handle, so a killed run unit claims nothing.</para>
/// <para>Both claims are asked about and made under <see cref="HostRegionLocks.AppendByte"/> (<see cref="SharedAppendStream.TryHoldTheEnd"/>), so the answer still stands when the
/// asker makes its own claim or writes its record. A host without byte locks has no claims (<see cref="HostRegionLocks.HasClaims"/>), and there a file is known by its name
/// alone (docs/conformance DOC-A.1-75).</para>
/// </summary>
internal sealed class EndClaim
{
    /// <summary>What is claimed. A WIRE VALUE: the number of the range.</summary>
    internal enum Kind
    {
        /// <summary>The connector has records in its input-output areas whose WRITE was successful. No transaction may take the end of the file before them.</summary>
        UnsentRecords,

        /// <summary>A transaction of the connector's run unit has the end of the file: its ROLLBACK cuts off what lies behind. Nobody else may add a record.</summary>
        Transaction,
    }

    private readonly SafeFileHandle _file;
    private readonly long _at;

    private EndClaim(SafeFileHandle file, long at) => (_file, _at) = (file, at);

    private static long RangeOf(Kind kind) => HostRegionLocks.EndClaimsStart + (long)kind * HostRegionLocks.ColumnRangeWidth;

    /// <summary>Whether another connector claims <paramref name="kind"/>, asked through <paramref name="file"/>, whose connector does not. False also where the host does not say.</summary>
    internal static bool StandsElsewhere(SafeFileHandle file, Kind kind)
    {
        long start = RangeOf(kind);
        if (!OperatingSystem.IsWindows()) return OfdRegionLocks.HeldByAnother(file, start, HostRegionLocks.ColumnRangeWidth) == RegionLockResult.Held;
        var asked = WindowsByteRangeLocks.Lock(file, start, HostRegionLocks.ColumnRangeWidth, exclusive: true, wait: false);
        if (asked == RegionLockResult.Ok) WindowsByteRangeLocks.Unlock(file, start, HostRegionLocks.ColumnRangeWidth);
        return asked == RegionLockResult.Held;
    }

    /// <summary>Claim <paramref name="kind"/> through <paramref name="file"/>; null when the host does not give the lock. A byte that is held is met again after a pause: an OPEN claims without
    /// the end of the file in hand (<c>SequentialConnector.ClaimWhatTheTransactionHas</c>), and on Windows the question of another connector holds the range for a moment. A lock of another program
    /// covers every byte, and stays: <paramref name="answer"/> is then <see cref="RegionLockResult.Held"/>, and <see cref="RegionLockResult.Unavailable"/> where the host has no such lock.</summary>
    internal static EndClaim? Make(SafeFileHandle file, Kind kind, out RegionLockResult answer)
    {
        answer = RegionLockResult.Held;
        for (int attempt = 0; attempt < SidecarLockFiles.PublishAttempts; attempt++)
        {
            SidecarLockFiles.PauseBeforeRetry(attempt);
            long at = RangeOf(kind) + Random.Shared.NextInt64(HostRegionLocks.ColumnRangeWidth);
            answer = OperatingSystem.IsWindows() ? WindowsByteRangeLocks.Lock(file, at, 1, exclusive: true, wait: false) : OfdRegionLocks.Hold(file, at, exclusive: true, wait: false);
            if (answer != RegionLockResult.Held) return answer == RegionLockResult.Ok ? new EndClaim(file, at) : null;
        }
        return null;
    }

    /// <summary>Give the claim up. A handle that is closed has done so already.</summary>
    internal void GiveUp()
    {
        if (_file.IsClosed) return;
        if (OperatingSystem.IsWindows()) WindowsByteRangeLocks.Unlock(_file, _at, 1);
        else OfdRegionLocks.Release(_file, _at, 1);
    }
}
