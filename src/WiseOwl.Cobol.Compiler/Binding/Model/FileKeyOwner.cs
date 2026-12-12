// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The source element a declared file's description belongs to, as the bands its connector key takes
/// (<see cref="FileConnectorKey.Qualify"/>): one closed set of three owners, each its data.</summary>
public sealed class FileKeyOwner
{
    /// <summary>A program or function's DATA DIVISION: the key is the program's own, a file connector being internal to its
    /// program (§2023:8.6.3).</summary>
    public static readonly FileKeyOwner Program = new(FileRegistryKey.Separator, FileRegistryKey.Separator, mintsObjectKey: false);

    /// <summary>A class's OBJECT half: one connector per object (§2023:9.3.1).</summary>
    public static readonly FileKeyOwner ObjectHalf = new(FileRegistryKey.InstanceFileBand, FileRegistryKey.SortFileBand, mintsObjectKey: true);

    /// <summary>A class's FACTORY half: the factory object is an object too (§2023:9.3.14.2).</summary>
    public static readonly FileKeyOwner FactoryHalf = new(FileRegistryKey.FactoryFileBand, FileRegistryKey.FactoryFileBand, mintsObjectKey: true);

    private FileKeyOwner(string hostBand, string sortBand, bool mintsObjectKey) =>
        (HostBand, SortBand, MintsObjectKey) = (hostBand, sortBand, mintsObjectKey);

    /// <summary>The band between the owner's key and a host file's name.</summary>
    public string HostBand { get; }

    /// <summary>The band between the owner's key and a sort-merge file's name.</summary>
    public string SortBand { get; }

    /// <summary>True when the owner is an object, whose host file's key is completed per object by a minted key field.</summary>
    public bool MintsObjectKey { get; }
}
