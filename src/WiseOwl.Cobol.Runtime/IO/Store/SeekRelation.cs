// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The relation of a <see cref="BTree.Seek"/>: START's relational operators (items c) to e) of §2023:14.9.41.4 GR17) and READ's
/// key match.</summary>
internal enum SeekRelation
{
    /// <summary>The first entry whose key (or key prefix) equals the probe.</summary>
    Equal,

    /// <summary>The first entry whose key is above the probe.</summary>
    GreaterThan,

    /// <summary>The first entry whose key is at or above the probe (NOT LESS, GREATER OR EQUAL).</summary>
    GreaterOrEqual,

    /// <summary>The last entry whose key is below the probe (the file "searched in reverse order", GR17 d)).</summary>
    LessThan,

    /// <summary>The last entry whose key is at or below the probe (NOT GREATER, LESS OR EQUAL).</summary>
    LessOrEqual,
}
