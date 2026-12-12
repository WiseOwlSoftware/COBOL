// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE ONE RULE THAT QUALIFIES A DECLARED FILE'S CONNECTOR KEY INTO THE RUN-UNIT REGISTRY NAMESPACE, for every owner
/// (<see cref="FileKeyOwner"/>), with the bands the runtime declares (<see cref="FileRegistryKey"/>). Name resolution is done when
/// the binder calls it (bound nodes hold <see cref="FileModel"/> references), so it is a rename of <see cref="FileModel.CobolName"/>.
/// <list type="bullet">
/// <item>An EXTERNAL file keys by its externalized name under <see cref="FileRegistryKey.ExternalFileBand"/> whatever its owner: ONE external
/// file connector per run unit, shared by every describer (§2023:13.18.22.4 GR4a; GR5 makes the FD name its externalized name).</item>
/// <item>A program's file is qualified by the program's registry key: a file connector is internal to its program (§2023:8.6.3),
/// so two programs that declare one file-name get two connectors.</item>
/// <item>A class's host file has a class-qualified BASE key under <see cref="FileRegistryKey.InstanceFileBand"/> or
/// <see cref="FileRegistryKey.FactoryFileBand"/> and a minted per-object key FIELD (<see cref="FileModel.InstanceKeyField"/>): a subclass's
/// object, and its factory object, has its own copy of the inherited file definitions (§2023:9.3.9).</item>
/// <item>A class's sort-merge file has no host connector (§2023:13.4.6), so it keeps a STATIC class-qualified key and no key field,
/// or a SORT, MERGE, RELEASE or RETURN in a method would name an undeclared field: the OBJECT half's under
/// <see cref="FileRegistryKey.SortFileBand"/>, the FACTORY half's under <see cref="FileRegistryKey.FactoryFileBand"/>.</item>
/// </list>
/// </summary>
public static class FileConnectorKey
{
    /// <summary>Qualify <paramref name="file"/>'s connector key; <paramref name="ownerKey"/> is the owner's run-unit key (a
    /// program's <c>BoundUnit.RegistryKey</c>, a class's <c>OoClassSymbol.RunUnitKey</c>). Each <see cref="FileModel"/> is
    /// declared by exactly one owner, so it is qualified once.</summary>
    public static void Qualify(FileModel file, string ownerKey, FileKeyOwner owner)
    {
        if (file is { IsExternal: true, ExternalName: { } external })
        {
            file.CobolName = FileRegistryKey.ExternalFileBand + external;
            return;
        }
        if (owner.MintsObjectKey && !file.IsSortMerge)
            file.InstanceKeyField = NamingConvention.InstanceFileKeyName(file.CobolName);
        file.CobolName = ownerKey + (file.IsSortMerge ? owner.SortBand : owner.HostBand) + file.CobolName;
    }
}
