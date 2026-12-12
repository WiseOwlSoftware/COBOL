// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE FILE-CONNECTOR KEY BANDS ARE DECLARED ONCE, IN THE RUNTIME, AND ONE RULE QUALIFIES A DECLARED FILE'S KEY (kb/Work PB6445,
/// PB6660). The compiler writes a band into a registry key and the runtime's <see cref="FileRegistry"/> reads it back, so a
/// compiler copy and a runtime copy of one spelling compiled and passed apart while every EXTERNAL file became a per-program
/// connector the day they differed. Every reader names <see cref="FileRegistryKey"/>; this test refuses a string literal that spells
/// a band anywhere else in the product, and pins the one qualifier (<see cref="FileConnectorKey.Qualify"/>) for every owner.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class FileRegistryKeyDriftTests
{
    private static readonly Regex Spelled = new(@"""(::EXT::|::INST::|::FACT::|::SORT::|FD::)", RegexOptions.Compiled);

    [Fact]
    public void FileRegistryKeyBands_AreSpelledOnlyByTheRuntimeDeclaration()
    {
        string owner = Path.Combine("WiseOwl.Cobol.Runtime", "IO", "FileRegistryKey.cs");
        string obj = $"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}";
        var offenders = new List<string>();
        foreach (string file in Directory.EnumerateFiles(TestRepo.Src(), "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(TestRepo.Src(), file);
            if (rel.Contains(obj, StringComparison.Ordinal) || rel == owner) continue;
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
            {
                string code = lines[i].TrimStart();
                if (code.StartsWith("//", StringComparison.Ordinal)) continue;
                if (Spelled.IsMatch(code)) offenders.Add($"{rel}:{i + 1}: {code}");
            }
        }
        Assert.True(offenders.Count == 0,
            "a file-connector key band is spelled outside FileRegistryKey (kb/Work PB6660):\n  " + string.Join("\n  ", offenders));
    }

    [Theory]
    [InlineData(nameof(FileKeyOwner.Program), false, "P::F", null)]
    [InlineData(nameof(FileKeyOwner.Program), true, "P::F", null)]
    [InlineData(nameof(FileKeyOwner.ObjectHalf), false, "C::INST::F", "__fkey_F")]
    [InlineData(nameof(FileKeyOwner.ObjectHalf), true, "C::SORT::F", null)]
    [InlineData(nameof(FileKeyOwner.FactoryHalf), false, "C::FACT::F", "__fkey_F")]
    [InlineData(nameof(FileKeyOwner.FactoryHalf), true, "C::FACT::F", null)]
    public void Qualify_KeysAnInternalFileByItsOwnerAndHalf(string ownerName, bool sortMerge, string key, string? keyField)
    {
        var owner = Owner(ownerName);
        var file = new FileModel { CobolName = "F", IsSortMerge = sortMerge };
        FileConnectorKey.Qualify(file, owner == FileKeyOwner.Program ? "P" : "C", owner);
        Assert.Equal(key, file.CobolName);
        Assert.Equal(keyField, file.InstanceKeyField);
    }

    [Theory]
    [InlineData(nameof(FileKeyOwner.Program))]
    [InlineData(nameof(FileKeyOwner.ObjectHalf))]
    [InlineData(nameof(FileKeyOwner.FactoryHalf))]
    public void Qualify_KeysAnExternalFileByItsExternalizedNameWhateverItsOwner(string ownerName)
    {
        var owner = Owner(ownerName);
        // §2023:13.18.22.4 GR4a: one external file connector per run unit, whichever source element describes it.
        var file = new FileModel { CobolName = "F", IsExternal = true, ExternalName = "EF" };
        FileConnectorKey.Qualify(file, "OWNER", owner);
        Assert.Equal("::EXT::EF", file.CobolName);
        Assert.True(FileRegistryKey.IsExternal(file.CobolName));
        Assert.Null(file.InstanceKeyField);
    }

    private static FileKeyOwner Owner(string name) => name switch
    {
        nameof(FileKeyOwner.Program) => FileKeyOwner.Program,
        nameof(FileKeyOwner.ObjectHalf) => FileKeyOwner.ObjectHalf,
        _ => FileKeyOwner.FactoryHalf,
    };
}
