// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The access mode of a file (ISO/IEC 1989:2023 §2023:12.4.5.5, ACCESS MODE clause): what the file control entry of the
/// compiler's file model says, and the mode a keyed connector is registered with.</summary>
[GeneratedCodeCallable]
public enum FileAccessMode
{
    /// <summary>ACCESS SEQUENTIAL — records in ascending RRN / key-of-reference order (§2023:12.4.5.5.3 GR2); the mode of an
    /// entry with no ACCESS MODE clause (§2023:12.4.5.5.3 GR1).</summary>
    Sequential,
    /// <summary>ACCESS RANDOM — records selected by key value (§2023:9.1.8.3).</summary>
    Random,
    /// <summary>ACCESS DYNAMIC — both, chosen per statement form (§2023:9.1.8.4).</summary>
    Dynamic,
}
