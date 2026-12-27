// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Collation;

/// <summary>
/// The default ordering table FUNCTION STANDARD-COMPARE uses at one edition of the COBOL standard. Each edition names the
/// table of the ISO/IEC 14651 it cites: 'ISO14651_2002_TABLE1' (§2002:15.69.2 AR4), 'ISO14651_2010_TABLE1' (§2014:15.79.2 AR5)
/// and 'ISO 14651_2020_TABLE1' (§2023:15.85.3 AR5). UTS #10, "Synchronization with ISO/IEC 14651", gives the version of the
/// Unicode Collation Algorithm whose DUCET holds the same weights as each of them - 3.1.1, 6.0.0 and 13.0.0 - and
/// <see cref="Table"/> is derived from that DUCET (<c>scripts/collation/generate-collation-table.py</c>).
/// <para>The name selects the table, at every edition: the compiler gives a STANDARD-COMPARE that names no ordering table the
/// name of its edition's (<see cref="For"/>), and an ORDER TABLE clause may name any of them.</para>
/// <para>A table is decoded on first use, so a program pays for the one its edition names and no other. An edition that names
/// a later table is one more row of <see cref="All"/> and one more table of the generator.</para>
/// </summary>
public sealed class DefaultOrderingTable
{
    private readonly Lazy<CollationTable> _table;

    private DefaultOrderingTable(int edition, string name, string ucaVersion)
    {
        Edition = edition;
        Name = name;
        UcaVersion = ucaVersion;
        _table = new(() => CollationTable.Load(ResourceName, name), LazyThreadSafetyMode.ExecutionAndPublication);
    }

    /// <summary>The first edition of the COBOL standard whose default table this is.</summary>
    public int Edition { get; }

    /// <summary>The table's name as that edition's rule for ordering-name-1 spells it.</summary>
    public string Name { get; }

    /// <summary>The version of the UCA whose DUCET the table is derived from.</summary>
    public string UcaVersion { get; }

    /// <summary>The derived table.</summary>
    public CollationTable Table => _table.Value;

    /// <summary>The embedded resource holding the table (LogicalName in WiseOwl.Cobol.Runtime.csproj).</summary>
    internal string ResourceName => $"Collation/Data/ducet-{UcaVersion}.bin";

    /// <summary>The default table of each edition that has STANDARD-COMPARE, oldest edition first.</summary>
    public static IReadOnlyList<DefaultOrderingTable> All { get; } =
    [
        new(2002, "ISO14651_2002_TABLE1", "3.1.1"),
        new(2014, "ISO14651_2010_TABLE1", "6.0.0"),
        new(2023, "ISO 14651_2020_TABLE1", "13.0.0"),
    ];

    /// <summary>The default table at <paramref name="edition"/>: the latest one an edition up to it names (the oldest one below
    /// 2002, which has no STANDARD-COMPARE).</summary>
    /// <param name="edition">The edition of the COBOL standard as its year, 85 for COBOL-85.</param>
    public static DefaultOrderingTable For(int edition) => All.LastOrDefault(t => DialectBehaviors.HasBegun(t.Edition, edition)) ?? All[0];

    /// <summary>The default table <paramref name="name"/> names - case-insensitive, with every space and underscore ignored: the
    /// standard writes 'ISO 14651_2020_TABLE1' (§2023:15.85.3 AR5) and 'ISO_14651_2020_TABLE1' (§2023:12.3.7.4 NOTE 5) for one
    /// table, and 'ISO14651_2010_TABLE1' and 'ISO_14651_2010_TABLE1' in 2014.</summary>
    /// <param name="name">The name as the program writes it.</param>
    /// <param name="table">The table, when the name is one of the editions' names.</param>
    public static bool TryGet(string name, [NotNullWhen(true)] out DefaultOrderingTable? table)
    {
        ArgumentNullException.ThrowIfNull(name);
        string canonical = Canonical(name);
        table = All.FirstOrDefault(t => Canonical(t.Name) == canonical);
        return table is not null;
    }

    private static string Canonical(string name) =>
        string.Concat(name.Split([' ', '_'], StringSplitOptions.RemoveEmptyEntries)).ToUpperInvariant();
}
