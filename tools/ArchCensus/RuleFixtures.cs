// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;

namespace WiseOwl.Cobol.Tools.ArchCensus;

/// <summary>
/// ⛔ THE HOST'S RULE FIXTURES (kb/Work PB2744): <c>ArchCensus --self-test</c> compiles planted source in memory and
/// drives every arm of the declaration-judged exclusion rules on it, so a rule that silently stopped matching (or began
/// matching too much) fails the census before it measures anything: <c>scripts/arch/census.py</c> runs it right after it
/// builds the host and refuses to record when it fails. Exit 0 when every arm passes, 1 otherwise.
/// <c>ArchCensusDriftTests.CensusHost_DeclaresEveryRuleFixtureArm</c> holds the arms by name.
/// </summary>
internal static class RuleFixtures
{
    private const string Planted = """
        using System;
        using System.Collections.Generic;
        public static class Catalog
        {
            public static readonly string[] Rows = { "a" };
            public static IReadOnlyList<int> All { get; } = new[] { 1 };
            public static IReadOnlyDictionary<string, int> Owners => s_map;
            private static readonly Dictionary<string, int> s_map = new();
            internal static int TableCount => Rows.Length;
            public static int OwnerCount { get { return s_map.Count; } }
            public static string Name = "x";
            public static readonly string Letters = "dMyg";
            public static List<int> Mutable = new();
            public static int SeedCount => 3;
            public static IReadOnlyList<int> Of(int n) => All;
        }
        public sealed class Table
        {
            private readonly Dictionary<int, int> _singles = new();
            private int _windowCount;
            public int MappingCount => this._singles.Count;
            public int WindowCount => _windowCount;
            public IReadOnlyList<int> Frames { get; } = new List<int>();
            public int LevelCount { get { int n = 0; return n; } }
            public int ForeignCount => Catalog.Rows.Length;
        }
        public static class Breaker
        {
            private static readonly Lazy<Inner> s_table = new(() => new Inner());
            public static int RangeCount => s_table.Value.RangeCount;
        }
        public sealed class Inner
        {
            public int RangeCount => 0;
        }
        public closed record Node;
        public sealed record Leaf(int N) : Node, IComparable<Leaf>
        {
            public int CompareTo(Leaf? other) => 0;
        }
        public interface IShape : IDisposable;
        public enum Kind { A }
        public record struct Point(int X);
        public class Generic<T>;
        public sealed class Derived : Generic<int>;
        file sealed class Helper { public sealed class Inside; }
        public sealed class Host { public sealed class Member; }
        """;

    public static int Run(TextWriter output)
    {
        var references = ((string)AppContext.GetData("TRUSTED_PLATFORM_ASSEMBLIES")!)
            .Split(Path.PathSeparator)
            .Select(p => MetadataReference.CreateFromFile(p));
        CSharpCompilation compilation = CSharpCompilation.Create("RuleFixtures",
            [CSharpSyntaxTree.ParseText(Planted, new CSharpParseOptions(LanguageVersion.Preview))], references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        var errors = compilation.GetDiagnostics().Where(d => d.Severity == DiagnosticSeverity.Error).ToList();

        var results = new List<(string Name, bool Passed, string Detail)>();
        void Arm(string name, bool passed, string detail = "") => results.Add((name, passed, detail));

        ISymbol Member(string type, string name) =>
            compilation.GetTypeByMetadataName(type)?.GetMembers(name).Single()
            ?? throw new CensusRefusal($"rule fixture: planted {type}.{name} is missing");
        string Judge(params (string Type, string Name)[] members) =>
            string.Join(", ", members.Select(m => $"{m.Type}.{m.Name}={TableEnumeration.Is(Member(m.Type, m.Name))}"));
        bool All(bool expected, params (string Type, string Name)[] members) =>
            members.All(m => TableEnumeration.Is(Member(m.Type, m.Name)) == expected);

        Arm("the planted source compiles", errors.Count == 0, string.Join("; ", errors));
        (string, string)[] rows = [("Catalog", "Rows"), ("Catalog", "All"), ("Catalog", "Owners")];
        Arm("a static read-only array, list or map is a table-enumeration", All(true, rows), Judge(rows));
        (string, string)[] sizes = [("Catalog", "TableCount"), ("Catalog", "OwnerCount"), ("Table", "MappingCount"),
            ("Breaker", "RangeCount")];
        Arm("a *Count that is the Length, Count or *Count of its own type's member is a table-enumeration",
            All(true, sizes), Judge(sizes));
        (string, string)[] notRows = [("Catalog", "Name"), ("Catalog", "Letters"), ("Catalog", "Mutable"),
            ("Catalog", "Of"), ("Table", "Frames")];
        Arm("a string, a writable field, a method with arguments and an instance collection are not",
            All(false, notRows), Judge(notRows));
        (string, string)[] notSizes = [("Catalog", "SeedCount"), ("Table", "WindowCount"), ("Table", "LevelCount"),
            ("Table", "ForeignCount"), ("Inner", "RangeCount")];
        Arm("a constant, a counter field, a computed count and another type's table size are not a table's size",
            All(false, notSizes), Judge(notSizes));

        INamedTypeSymbol Type(string name) => compilation.GetTypeByMetadataName(name)
            ?? throw new CensusRefusal($"rule fixture: planted type {name} is missing");
        INamedTypeSymbol FileTypeNamed(string name)
        {
            string[] path = name.Split('+');
            INamedTypeSymbol t = compilation.GlobalNamespace.GetTypeMembers(path[0]).Single();
            return path.Skip(1).Aggregate(t, (outer, inner) => outer.GetTypeMembers(inner).Single());
        }
        string Bases(string name) => string.Join(",", TypeInventory.DirectBases(Type(name)));
        string[] planted = ["Node", "Leaf", "IShape", "Kind", "Point", "Derived"];
        string facts = string.Join("; ", planted.Select(n => $"{n}: closed={TypeInventory.IsClosed(Type(n))} bases=[{Bases(n)}]"));
        Arm("the closed modifier is read from the declaration, and only a closed root carries it",
            TypeInventory.IsClosed(Type("Node")) && planted.Skip(1).All(n => !TypeInventory.IsClosed(Type(n))), facts);
        Arm("a type's direct bases are its base class and the interfaces it names, never object, ValueType, Enum or a record's own IEquatable",
            Bases("Leaf") == "Node,System.IComparable`1" && Bases("IShape") == "System.IDisposable"
            && Bases("Kind") == "" && Bases("Point") == "" && Bases("Node") == ""
            && Bases("Derived") == "Generic`1", facts);

        string files = string.Join(", ", new[] { "Helper", "Helper+Inside", "Host", "Host+Member" }
            .Select(n => $"{n}={CompiledPopulation.IsFileLocalChain(FileTypeNamed(n))}"));
        Arm("a file-local type, and a type nested in one, is left out of the census, as the built assembly leaves out its `<File>F<hash>__Name`",
            CompiledPopulation.IsFileLocalChain(FileTypeNamed("Helper")) && CompiledPopulation.IsFileLocalChain(FileTypeNamed("Helper+Inside"))
            && !CompiledPopulation.IsFileLocalChain(FileTypeNamed("Host")) && !CompiledPopulation.IsFileLocalChain(FileTypeNamed("Host+Member")),
            files);

        foreach ((string name, bool passed, string detail) in results)
        {
            output.WriteLine($"  {(passed ? "PASS" : "FAIL")}  {name}" + (passed || detail.Length == 0 ? "" : $"\n        {detail}"));
        }

        int failed = results.Count(r => !r.Passed);
        output.WriteLine($"=== ArchCensus RULE FIXTURES: {(failed == 0 ? "PASS" : $"FAIL ({failed})")} ({results.Count} arms) ===");
        return failed == 0 ? 0 : 1;
    }
}
