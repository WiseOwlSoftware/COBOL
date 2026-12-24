// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The number of occurrences a function's or method's result has, when its RETURNING item is an occurs-depending group whose DEPENDING ON item is
/// not part of the group. The result "is the content of the data item referenced by that RETURNING phrase" (ISO §2023:14.6.5), and of such a group
/// "only that part of the table area that is specified by the value of the data item referenced by data-name-1" is used (§2023:13.18.38.4 GR8 a);
/// data-name-1 belongs to the activated element, so its value crosses beside the content. The activated element delivers it as it ends and the
/// activating statement receives it before anything else runs, so one value is enough for a run unit.
/// </summary>
[GeneratedCodeCallable]
public static class ReturnedCount
{
    /// <summary>The activated element ends with <paramref name="count"/> in its data-name-1.</summary>
    [GeneratedCodeCallable]
    public static void Deliver(Occurrence count) => RunUnit.Current.ReturnedCount = count.Value;

    /// <summary>The count the element just activated delivered.</summary>
    [GeneratedCodeCallable]
    public static long Receive() => RunUnit.Current.ReturnedCount;
}
