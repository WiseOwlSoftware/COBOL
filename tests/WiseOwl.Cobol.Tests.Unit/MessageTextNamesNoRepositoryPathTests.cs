// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A user has the compiler, the runtime and their documentation, and not this repository. No text the product can show names a file of it: a determination is cited
/// by its key in Wise Owl COBOL's conformance statement. The texts are the string literals of the product's assemblies.</summary>
public sealed partial class MessageTextNamesNoRepositoryPathTests
{
    [GeneratedRegex(@"\b(docs/(conformance|rearchitecture|manual)|kb/Work|specs/|scripts/|src/WiseOwl)|\bPB\d{4}\b")]
    private static partial Regex RepositoryPath { get; }

    [Fact]
    public void NoStringOfTheProductNamesARepositoryPath()
    {
        string[] assemblies = [.. Directory.EnumerateFiles(AppContext.BaseDirectory, "WiseOwl.Cobol.*.dll").Append(Path.Combine(AppContext.BaseDirectory, "cobol.dll"))
            .Where(f => File.Exists(f) && !Path.GetFileName(f).Contains(".Tests.", StringComparison.Ordinal))];
        Assert.Contains(assemblies, f => Path.GetFileName(f) == "WiseOwl.Cobol.Runtime.dll");
        Assert.Contains(assemblies, f => Path.GetFileName(f) == "WiseOwl.Cobol.Editions.dll");
        Assert.Empty(assemblies.SelectMany(f => Strings(f).Where(s => RepositoryPath.IsMatch(s)).Select(s => $"{Path.GetFileName(f)}: {s}")));
    }

    private static List<string> Strings(string assembly)
    {
        using var stream = File.OpenRead(assembly);
        using var image = new PEReader(stream);
        var metadata = image.GetMetadataReader();
        var strings = new List<string>();
        for (var at = MetadataTokens.UserStringHandle(1); !at.IsNil; at = metadata.GetNextHandle(at)) strings.Add(metadata.GetUserString(at));
        return strings;
    }
}
