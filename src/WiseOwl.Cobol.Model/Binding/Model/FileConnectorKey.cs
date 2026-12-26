// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The key a declared file's connector is registered under in the run unit (<see cref="FileModel.ConnectorKey"/>), as the facts it is made
/// of. ⛔ THE ONE RULE THAT QUALIFIES A FILE-NAME INTO THE RUN-UNIT REGISTRY NAMESPACE (<see cref="Of"/>), for every owner
/// (<see cref="FileKeyOwner"/>), with the bands the runtime declares (<see cref="FileRegistryKey"/>).
/// <list type="bullet">
/// <item>An EXTERNAL file keys by its externalized name under <see cref="FileRegistryKey.ExternalFileBand"/> whatever its owner: ONE external
/// file connector per run unit, shared by every describer (§2023:13.18.22.4 GR4a; GR5 makes the FD name its externalized name).</item>
/// <item>A program's file is qualified by the program's registry key: a file connector is internal to its program (§2023:8.6.3),
/// so two programs that declare one file-name get two connectors.</item>
/// <item>A class's host file has a class-qualified BASE key under <see cref="FileRegistryKey.InstanceFileBand"/> or
/// <see cref="FileRegistryKey.FactoryFileBand"/> and is keyed per object (<see cref="IsPerObject"/>): a subclass's
/// object, and its factory object, has its own copy of the inherited file definitions (§2023:9.3.9).</item>
/// <item>A class's sort-merge file has no host connector (§2023:13.4.6), so it keeps a STATIC class-qualified key and none per object,
/// or a SORT, MERGE, RELEASE or RETURN in a method would name an undeclared field: the OBJECT half's under
/// <see cref="FileRegistryKey.SortFileBand"/>, the FACTORY half's under <see cref="FileRegistryKey.FactoryFileBand"/>.</item>
/// </list>
/// </summary>
public sealed class FileConnectorKey
{
    private FileConnectorKey(string scope, string name, bool isPerObject) => (Scope, Name, IsPerObject) = (scope, name, isPerObject);

    /// <summary>What qualifies the name: the band of an EXTERNAL file, else the owner's run-unit key and the owner's band.</summary>
    public string Scope { get; }

    /// <summary>The name in that scope: the externalized name of an EXTERNAL file, else the file-name.</summary>
    public string Name { get; }

    /// <summary>True for a host file of an object or a factory: <see cref="Text"/> is the base from which each object mints the key
    /// of its own connector (ISO §2023:9.3.1; its implicit CLOSE when the object is deleted is §2023:9.1.4), which it keeps in a
    /// field (<see cref="NamingConvention.InstanceFileKeyName"/>). False for every program, EXTERNAL and sort-merge file,
    /// whose key is <see cref="Text"/> itself.</summary>
    public bool IsPerObject { get; }

    /// <summary>The key as the run-unit registry spells it.</summary>
    public string Text => Scope + Name;

    /// <summary>The key of <paramref name="file"/>'s connector; <paramref name="ownerKey"/> is the owner's run-unit key (a
    /// program's <c>BoundUnit.RegistryKey</c>, a class's <c>OoClassSymbol.RunUnitKey</c>).</summary>
    public static FileConnectorKey Of(FileModel file, string ownerKey, FileKeyOwner owner) =>
        file is { IsExternal: true, ExternalName: { } external } ? new(FileRegistryKey.ExternalFileBand, external, isPerObject: false)
        : file.IsSortMerge ? new(ownerKey + owner.SortBand, file.CobolName, isPerObject: false)
        : new(ownerKey + owner.HostBand, file.CobolName, owner.MintsObjectKey);
}
