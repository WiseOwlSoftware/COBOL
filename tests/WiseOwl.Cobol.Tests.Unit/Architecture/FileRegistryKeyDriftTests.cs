// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE FILE-CONNECTOR KEY BANDS ARE DECLARED ONCE, IN THE RUNTIME, AND ONE RULE QUALIFIES A DECLARED FILE'S KEY.
/// The compiler writes a band into a registry key and the runtime's <see cref="FileRegistry"/> reads it back, so a
/// compiler copy and a runtime copy of one spelling compiled and passed apart while every EXTERNAL file became a per-program
/// connector the day they differed. Every reader names <see cref="FileRegistryKey"/>; this test pins the one former
/// (<see cref="FileConnectorKey.Of"/>) for every owner.
/// </summary>
public sealed class FileRegistryKeyDriftTests
{
    [Theory]
    [InlineData(nameof(FileKeyOwner.Program), false, "P::F", null)]
    [InlineData(nameof(FileKeyOwner.Program), true, "P::F", null)]
    [InlineData(nameof(FileKeyOwner.ObjectHalf), false, "C::INST::F", "__fkey_F")]
    [InlineData(nameof(FileKeyOwner.ObjectHalf), true, "C::SORT::F", null)]
    [InlineData(nameof(FileKeyOwner.FactoryHalf), false, "C::FACT::F", "__fkey_F")]
    [InlineData(nameof(FileKeyOwner.FactoryHalf), true, "C::FACT::F", null)]
    public void Of_KeysAnInternalFileByItsOwnerAndHalf(string ownerName, bool sortMerge, string key, string? keyField)
    {
        var owner = Owner(ownerName);
        var file = new FileModel { CobolName = "F", IsSortMerge = sortMerge };
        file.ConnectorKey = FileConnectorKey.Of(file, owner == FileKeyOwner.Program ? "P" : "C", owner);
        Assert.Equal(key, file.ConnectorKey.Text);
        Assert.Equal(keyField, NamingConvention.InstanceFileKeyName(file));
        Assert.Equal("F", file.CobolName);   // the file-name stays the file-name
    }

    [Theory]
    [InlineData(nameof(FileKeyOwner.Program))]
    [InlineData(nameof(FileKeyOwner.ObjectHalf))]
    [InlineData(nameof(FileKeyOwner.FactoryHalf))]
    public void Of_KeysAnExternalFileByItsExternalizedNameWhateverItsOwner(string ownerName)
    {
        var owner = Owner(ownerName);
        // §2023:13.18.22.4 GR4a: one external file connector per run unit, whichever source element describes it.
        var file = new FileModel { CobolName = "F", IsExternal = true, ExternalName = "EF" };
        file.ConnectorKey = FileConnectorKey.Of(file, "OWNER", owner);
        Assert.Equal("::EXT::EF", file.ConnectorKey.Text);
        Assert.True(FileRegistryKey.IsExternal(file.ConnectorKey.Text));
        Assert.Null(NamingConvention.InstanceFileKeyName(file));
    }

    private static FileKeyOwner Owner(string name) => name switch
    {
        nameof(FileKeyOwner.Program) => FileKeyOwner.Program,
        nameof(FileKeyOwner.ObjectHalf) => FileKeyOwner.ObjectHalf,
        _ => FileKeyOwner.FactoryHalf,
    };
}
