// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE KEYED STORE'S PAGE SIZE IS A WIRE VALUE OF ITS OWN, AND THE PAGE LAYER LEANS ON THE CONNECTOR LAYER ONLY WHERE THIS
/// TEST SAYS IT STILL DOES. <see cref="PageHeader.PageSize"/> is not <c>IoAreaSizing.InputOutputAreaBytes</c>,
/// the §2023:12.4.5.14.3 GR1 input-output area an implementor may retune (docs/CONFORMANCE.md DOC-A.1-164): retuning it would move every
/// page of every store file, which would then fail its checksums or read as foreign, and every test that took the page size from the
/// same constant would miss it. And the page layer (<c>Runtime/IO/Store</c>, under every connector and the communication
/// facility) named connector-layer types: the weighted key order's character set, the host's auxiliary open.
/// </summary>
public sealed class StorePageSizeDriftTests
{
    /// <summary>The page size is 4 096 bytes, written as the literal it is on disk, and the input-output area is not its
    /// definition (each may equal the other today; neither is the other).</summary>
    [Fact]
    public void ThePageSize_IsTheLiteralWireValue_NotTheInputOutputArea()
    {
        Assert.Equal(4096, PageHeader.PageSize);
        string header = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "Store", "PageHeader.cs"));
        Assert.Contains("public const int PageSize = 4096;", header, StringComparison.Ordinal);
        Assert.DoesNotContain("InputOutputAreaBytes;", header, StringComparison.Ordinal);
    }

    /// <summary>The connector-layer types (top-level types of <c>WiseOwl.Cobol.Runtime.IO</c>) that the page layer's CODE still
    /// names, each with the note that takes it away. A new one fails here: the page layer sits below the connectors.</summary>
    private static readonly Dictionary<string, string> Tolerated = new(StringComparer.Ordinal)
    {
        ["HostFaultClassifier"] = "kb/Work PB6519: the host adapter moves to a layer below Store (HandlePageMedium's size-limit classification)",
        ["FixedFileAttributes"] = "the §2023:9.1.6 attributes a store records; their home is the store's (lead of PB6543)",
        ["KeySegment"] = "a key's byte window as a store records it (lead of PB6543)",
    };

    [Fact]
    public void ThePageLayer_NamesNoConnectorLayerType_ButTheToleratedOnes()
    {
        string io = TestRepo.Src("WiseOwl.Cobol.Runtime", "IO");
        var ioTypes = new HashSet<string>(StringComparer.Ordinal);
        foreach (string file in Directory.EnumerateFiles(io, "*.cs", SearchOption.AllDirectories))
        {
            var root = CSharpSyntaxTree.ParseText(File.ReadAllText(file)).GetCompilationUnitRoot();
            if (root.Members.OfType<FileScopedNamespaceDeclarationSyntax>().FirstOrDefault()?.Name.ToString() != "WiseOwl.Cobol.Runtime.IO")
                continue;
            foreach (var type in root.DescendantNodes().OfType<BaseTypeDeclarationSyntax>().Where(t => t.Parent is BaseNamespaceDeclarationSyntax))
                ioTypes.Add(type.Identifier.ValueText);
        }
        Assert.Contains(nameof(FileConnector), ioTypes);   // the scan found the connector layer

        var named = new SortedDictionary<string, SortedSet<string>>(StringComparer.Ordinal);
        foreach (string file in Directory.EnumerateFiles(Path.Combine(io, "Store"), "*.cs"))
        {
            var root = CSharpSyntaxTree.ParseText(File.ReadAllText(file)).GetCompilationUnitRoot();
            foreach (var id in root.DescendantNodes().OfType<IdentifierNameSyntax>())
                if (ioTypes.Contains(id.Identifier.ValueText))
                    (named.TryGetValue(id.Identifier.ValueText, out var files) ? files : named[id.Identifier.ValueText] = [])
                        .Add(Path.GetFileName(file));
        }
        var untolerated = named.Where(kv => !Tolerated.ContainsKey(kv.Key))
            .Select(kv => $"{kv.Key} ({string.Join(", ", kv.Value)})").ToList();
        Assert.True(untolerated.Count == 0,
            "The page layer (Runtime/IO/Store) names connector-layer types: " + string.Join("; ", untolerated)
            + ". Move the type down, or hand the page layer what it needs through its own contract (kb/Work PB6543).");
        var stale = Tolerated.Keys.Where(t => !named.ContainsKey(t)).ToList();
        Assert.True(stale.Count == 0, "Tolerated edges the page layer no longer has (delete their rows): " + string.Join(", ", stale));
    }
}
