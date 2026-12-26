// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A page read through a stamped pointer did not verify (its checksum, its own page number or its generation);
/// thrown by a walk of a tree's nodes and caught
/// at the tree's surface (<see cref="BTree"/>, <see cref="BTreeCursor"/>, <see cref="ResidentTree.Load"/>), which answers
/// '30' (§2023:9.1.13.6 GR1) through <see cref="StoreStatus.PermanentError"/>.</summary>
internal sealed class TornPage(PageCheck check) : Exception($"a page read through a stamped pointer was {check}")
{
    /// <summary>What the read found: a refusal (<see cref="PageCheck.Unreadable"/>) or the damage.</summary>
    public PageCheck Check { get; } = check;
}
