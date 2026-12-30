// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>What a region operation reported (<see cref="RegionLocks"/>).</summary>
internal enum RegionLockResult
{
    /// <summary>The operation took effect / the region is free of any other holder.</summary>
    Ok,
    /// <summary>Another holder holds the region (or, where the host cannot tell whether one does, might).</summary>
    Held,
    /// <summary>This host (kernel, filesystem or process shape) cannot carry the lock here.</summary>
    Unavailable,
}
