// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A search's probe in the form its <see cref="IKeyOrder"/> compares it in, built once per search by
/// <see cref="IKeyOrder.Prepare"/> (kb/Work PB6552).</summary>
internal abstract class PreparedProbe
{
    /// <summary>A stored key against the probe: negative, zero or positive, exactly the order's
    /// <see cref="IKeyOrder.Compare"/> (or <see cref="IKeyOrder.ComparePrefix"/> for a partial key) of the stored key and the
    /// probe the order prepared.</summary>
    public abstract int Against(ReadOnlySpan<byte> stored);
}
