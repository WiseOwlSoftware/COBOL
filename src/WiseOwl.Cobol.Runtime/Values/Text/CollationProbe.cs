// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>One operand of a run of comparisons under a <see cref="CobolCollation"/>, prepared once by
/// <see cref="CobolCollation.ProbeOf"/> (kb/Work PB6552). A search of an INDEXED file's keys compares each stored key with
/// the same probe, so the work a sequence does to an operand before it compares (a locale sequence's §2023:8.8.4.2.11
/// trimming and its collation key) is done for the probe once per search, not once per comparison.</summary>
internal abstract class CollationProbe
{
    /// <summary>The order of <paramref name="value"/> against the probe: negative, zero or positive, the sequence's
    /// <see cref="CobolCollation.CompareByKeys"/> of the two.</summary>
    public abstract int Against(ReadOnlySpan<char> value);
}
