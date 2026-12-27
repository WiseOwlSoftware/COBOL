// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>What a governed READ's format contributes to <see cref="GovernedStatement.Read"/>: Format 1's direction
/// phrase (§2023:14.9.30.2), or Format 2's key of reference (<paramref name="KeyIndex"/>, sliced from
/// <paramref name="KeyedRecordImage"/>, §2023:14.9.30.4 GR30-GR32; a relative file's staged key, GR29).</summary>
internal readonly record struct ReadRetrieval(bool Random, bool Previous, int KeyIndex, string KeyedRecordImage,
    RecordExtents? AreaExtents)
{
    public static ReadRetrieval Sequential(bool previous) => new(false, previous, 0, "", null);

    public static ReadRetrieval ByKey(int keyIndex, string keyedRecordImage, RecordExtents? areaExtents) =>
        new(true, false, keyIndex, keyedRecordImage, areaExtents);

    /// <summary>The lock identity (§2023:9.1.16) of the record this READ would make available, named before the read
    /// commits anything (<see cref="FileConnector.PeekSequentialRecordId"/>, <see cref="FileConnector.PeekRandomReadRecordId"/>).</summary>
    public string PeekRecordId(FileConnector c) => Random
        ? c.PeekRandomReadRecordId(KeyIndex, KeyedRecordImage, AreaExtents)
        : c.PeekSequentialRecordId(Previous);

    /// <summary>Retrieve the record: Format 2's random read, or Format 1's step. Returns the I-O status.</summary>
    public string Retrieve(FileConnector c, out string image) => Random
        ? c.ReadRandomOperation(KeyIndex, KeyedRecordImage, out image, AreaExtents)
        : c.ReadStep(Previous, out image);
}
