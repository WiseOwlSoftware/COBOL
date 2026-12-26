// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>The host's way to make a connector's <see cref="RegionLocks"/>. One per process family
/// (<see cref="HostRegionLocks.HostOfThisProcess"/>); every host is held to the same contract by
/// <c>RegionLocksDriftTests</c>, whichever machine it runs on.</summary>
internal interface IRegionLockHost
{
    /// <summary>The endpoint for a connector whose handle <paramref name="handle"/> is open on the physical file
    /// <paramref name="hostPath"/>, <paramref name="writable"/> when it is open for writing. Never throws: a host that
    /// cannot carry the lock answers <see cref="RegionLockResult.Unavailable"/> from the endpoint's operations.</summary>
    RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable);
}
