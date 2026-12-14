// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPOSITORY SCHEMA HAS ONE WRITER AND ONE READER, AND A READER THAT LOADS NOTHING CAN DECODE IT
/// (DESIGN-external-repository §6, §6.2, §7.4, §15.1, §17.2, §17.3). Three facts a change to the schema could
/// break silently:
/// <list type="bullet">
/// <item>every attribute of <c>WiseOwl.Cobol.Runtime.Repository</c> is applied <c>sealed</c> and not inherited, and every
/// property is a primitive, a <c>string</c>, an <c>int</c>-backed enum or a one-dimensional array of those — never a
/// <c>System.Type</c> (ECMA-335 §II.23.3; a reader decodes it from metadata without loading the assembly, §6);</item>
/// <item>every property of every attribute, settable or initialized by the constructor, is written by
/// <c>RepositoryAttributes</c> (the compiler's value layer; the C# back end only spells what it decides) and read by its reader (<c>RepositoryReader</c>, or <see cref="RepositoryIndex"/> for the
/// assembly record) — a property only one half names is a fact one side drops (DESIGN-external-repository §6.2 "the ONE place
/// an attribute is decided … and the reader (the ONE decoder) are their two halves"); each constructor parameter initializes
/// the get-only property of its name, by which both halves place it (<see cref="SchemaConstructor"/>), and the
/// index, which reads the assembly record by position, returns each of its constructor arguments through that property;</item>
/// <item>repository metadata is read only through the two halves of §7.4: no source file but <c>RepositoryIndex.cs</c> and
/// <c>RepositoryReader.cs</c> names <c>PEReader</c> or <c>MetadataReader</c> (read as Roslyn tokens, so a comment is not a
/// use; §17.3's read-through test, with the halves slice 4 has; slices 5 and 7 add their callers).</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RepositorySchemaDriftTests
{
    private static readonly Type[] Attributes = [.. typeof(CobolRepositoryAttribute).Assembly.GetTypes()
        .Where(t => t.Namespace == typeof(CobolRepositoryAttribute).Namespace && typeof(Attribute).IsAssignableFrom(t))
        .OrderBy(t => t.Name, StringComparer.Ordinal)];

    [Fact]
    public void EverySchemaAttribute_IsSealed_NotInherited_AndTypedForAReaderThatLoadsNothing()
    {
        Assert.True(Attributes.Length >= 10, $"only {Attributes.Length} schema attributes were found — the scan measured nothing");
        // The two abstract classes state the description fields and the formal fields once; neither is applied.
        Assert.Equal([typeof(CobolDescriptionFieldsAttribute), typeof(CobolFormalFieldsAttribute)], Attributes.Where(t => t.IsAbstract));
        foreach (var attribute in Attributes.Where(t => !t.IsAbstract))
        {
            Assert.True(attribute.IsSealed, $"{attribute.Name} is not sealed");
            var usage = attribute.GetCustomAttribute<AttributeUsageAttribute>(inherit: false);
            Assert.True(usage is { Inherited: false }, $"{attribute.Name} does not declare Inherited = false");
            Assert.Single(attribute.GetConstructors());
            foreach (var property in attribute.GetProperties(BindingFlags.Public | BindingFlags.Instance).Where(p => p.Name != nameof(Attribute.TypeId)))
                Assert.True(Encodable(property.PropertyType), $"{attribute.Name}.{property.Name} is a {property.PropertyType.Name}, which a custom-attribute argument cannot hold for a reader that loads nothing");
        }

        static bool Encodable(Type t) =>
            t.IsArray ? t.GetArrayRank() == 1 && Element(t.GetElementType()!) : Element(t);

        static bool Element(Type t) =>
            t.IsEnum ? Enum.GetUnderlyingType(t) == typeof(int)
                : t.IsPrimitive && t != typeof(IntPtr) && t != typeof(UIntPtr) || t == typeof(string);
    }

    [Fact]
    public void EveryConstructorParameter_InitializesTheGetOnlyPropertyOfItsName()
    {
        // The positional half of the schema is stated once, by the constructor: the writer and the reader name each
        // argument by the property it initializes (SchemaConstructor), so that property must exist, of the parameter's type, set by
        // the constructor alone.
        var wrong = new List<string>();
        int parameters = 0;
        foreach (var attribute in Attributes.Where(t => !t.IsAbstract))
            foreach (var parameter in attribute.GetConstructors().Single().GetParameters())
            {
                parameters++;
                string name = SchemaConstructor.PropertyName(parameter);
                var property = attribute.GetProperty(name, BindingFlags.Public | BindingFlags.Instance);
                if (property is null || property.CanWrite || property.PropertyType != parameter.ParameterType)
                    wrong.Add($"{attribute.Name}({parameter.ParameterType.Name} {parameter.Name}) initializes no get-only {parameter.ParameterType.Name} property {name}");
                else if (SchemaConstructor.Of(attribute).PositionOf(name) != parameter.Position)
                    wrong.Add($"{attribute.Name}.{name}: SchemaConstructor places it at {SchemaConstructor.Of(attribute).PositionOf(name)}, the constructor at {parameter.Position}");
            }
        Assert.True(parameters >= 25, $"only {parameters} constructor parameters were checked — the scan measured nothing");
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    [Fact]
    public void EveryProperty_IsWrittenByRepositoryAttributes_AndReadByItsReader()
    {
        var writer = NamesOf(TestRepo.Src("WiseOwl.Cobol.Compiler", "Backend", "RepositoryAttributes.cs"));
        var reader = NamesOf(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Repository", "RepositoryReader.cs"));
        var index = NamesOf(TestRepo.Src("WiseOwl.Cobol.Runtime", "Repository", "RepositoryIndex.cs"));
        var missing = new List<string>();
        int settable = 0, positional = 0;
        foreach (var attribute in Attributes.Where(t => !t.IsAbstract))
        {
            var initialized = attribute.GetConstructors().Single().GetParameters().Select(SchemaConstructor.PropertyName).ToHashSet(StringComparer.Ordinal);
            foreach (var property in attribute.GetProperties(BindingFlags.Public | BindingFlags.Instance)
                         .Where(p => p.CanWrite || initialized.Contains(p.Name)))
            {
                bool isPositional = !property.CanWrite;
                if (isPositional) positional++; else settable++;
                // The property is named through the attribute or the class that declares it (the description and formal fields' bases).
                string[] spellings = [$"{attribute.Name}.{property.Name}", $"{property.DeclaringType!.Name}.{property.Name}"];
                if (!spellings.Any(writer.Contains))
                    missing.Add($"{attribute.Name}.{property.Name}: RepositoryAttributes never writes it");
                // The runtime's index reads the assembly record's constructor arguments without reflection, by position:
                // TheAssemblyRecord_IsReadByTheIndex_AtEveryConstructorParameter holds that half by a round trip.
                if (attribute == typeof(CobolRepositoryAttribute) && isPositional) continue;
                var decoder = attribute == typeof(CobolRepositoryAttribute) ? index : reader;
                if (!spellings.Any(decoder.Contains))
                    missing.Add($"{attribute.Name}.{property.Name}: {(attribute == typeof(CobolRepositoryAttribute) ? "RepositoryIndex" : "RepositoryReader")} never reads it");
            }
        }
        Assert.True(settable >= 80, $"only {settable} settable properties were checked — the scan measured nothing");
        Assert.True(positional >= 25, $"only {positional} constructor-initialized properties were checked — the scan measured nothing");
        Assert.True(missing.Count == 0, string.Join("\n", missing));

        // Every nameof(X.P) of the file, as "X.P": what the file names, never what its comments say.
        static HashSet<string> NamesOf(string path) =>
            [.. Regex.Matches(File.ReadAllText(path), @"nameof\((\w+)\.(\w+)\)").Select(m => $"{m.Groups[1].Value}.{m.Groups[2].Value}")];
    }

    [Fact]
    public void TheAssemblyRecord_IsReadByTheIndex_AtEveryConstructorParameter()
    {
        // A distinct value per constructor parameter, in the constructor's order: the index must return each through the property
        // of that parameter's name, so a constructor whose arguments move is red here, not a module whose schema version reads
        // as its call ABI.
        var parameters = typeof(CobolRepositoryAttribute).GetConstructors().Single().GetParameters();
        object[] sentinels = [.. parameters.Select(p =>
            p.ParameterType == typeof(int) ? (object)(7001 + p.Position)
                : p.ParameterType == typeof(string) ? $"sentinel-{p.Position}"
                : throw new InvalidOperationException($"CobolRepositoryAttribute({p.ParameterType.Name} {p.Name}): give the round trip a sentinel of that type"))];
        string arguments = string.Join(", ", sentinels.Select(s => s is string text ? $"\"{text}\"" : s.ToString()));
        byte[] image = RepositoryIndexTests.Compile($"[assembly: global::{typeof(CobolRepositoryAttribute).FullName}({arguments})]");

        var outcome = RepositoryIndex.Open(new MemoryStream(image));
        Assert.Equal(RepositoryReadFailure.None, outcome.Failure);
        using RepositoryIndex index = outcome.Index!;
        foreach (var parameter in parameters)
        {
            string name = SchemaConstructor.PropertyName(parameter);
            var property = typeof(RepositoryIndex).GetProperty(name)
                ?? throw new InvalidOperationException($"RepositoryIndex exposes no {name}, the record's constructor argument {parameter.Name}");
            Assert.Equal(sentinels[parameter.Position], property.GetValue(index));
        }
    }

    [Fact]
    public void TheWriter_PlacesEachConstructorArgumentByItsProperty_AndRefusesOneTheConstructorDoesNotTake()
    {
        var constructor = SchemaConstructor.Of(typeof(CobolPrototypeDescriptionAttribute));
        // Written in any order, placed in the constructor's: (prototype, formal, ordinal, parent).
        Assert.Equal([3, 2, 1, 0], constructor.Arguments([
            (nameof(CobolDescriptionFieldsAttribute.Parent), 0), (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1),
            (nameof(CobolPrototypeDescriptionAttribute.Formal), 2), (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3)]));
        // One missing, one doubled, one of another type, one the constructor has no parameter for: each an internal error.
        Assert.Throws<InvalidOperationException>(() => constructor.Arguments([
            (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3), (nameof(CobolPrototypeDescriptionAttribute.Formal), 2),
            (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1)]));
        Assert.Throws<InvalidOperationException>(() => constructor.Arguments([
            (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3), (nameof(CobolPrototypeDescriptionAttribute.Prototype), 2),
            (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1), (nameof(CobolDescriptionFieldsAttribute.Parent), 0)]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolUnitAttribute)).Arguments([
            (nameof(CobolUnitAttribute.Kind), (int)RepositoryUnitKind.Program), (nameof(CobolUnitAttribute.Name), "P"),
            (nameof(CobolUnitAttribute.ExternalizedName), "P")]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolMethodAttribute)).Arguments([
            (nameof(CobolMethodAttribute.Name), "M"), (nameof(CobolMethodAttribute.Override), "M")]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolDescriptionFieldsAttribute)));
    }

    [Fact]
    public void RepositoryMetadata_IsReadOnlyThroughTheTwoHalves()
    {
        // The source listing's object-code map reads an assembly the compilation itself wrote, its method bodies and its PDB, and no
        // repository attribute (DESIGN-listing.md section 6.9): its three readers are no half of the repository. Nor is the check
        // that a file of the compiler's own deployment is a whole assembly (AssemblyPackager.WhyNotWhole, DESIGN-test-build-ci.md
        // section 3.16): it reads the PE headers and whether the metadata is an assembly's, and no repository attribute.
        string[] halves = ["AssemblyPackager.cs", "IlDisassembler.cs", "MetadataNames.cs", "ObjectCodeMapReader.cs", "RepositoryIndex.cs",
            "RepositoryReader.cs"];
        var readers = new List<string>();
        int files = 0;
        foreach (string path in Directory.EnumerateFiles(TestRepo.At("src"), "*.cs", SearchOption.AllDirectories)
                     .Where(p => !p.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                         && !p.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal)))
        {
            files++;
            var tokens = CSharpSyntaxTree.ParseText(File.ReadAllText(path)).GetRoot().DescendantTokens()
                .Where(t => t.IsKind(SyntaxKind.IdentifierToken) && t.ValueText is "PEReader" or "MetadataReader");
            if (tokens.Any()) readers.Add(Path.GetRelativePath(TestRepo.Root, path).Replace('\\', '/'));
        }
        Assert.True(files > 500, $"only {files} source files were scanned — the scan measured nothing");
        Assert.Equal(halves, readers.Select(Path.GetFileName).Order(StringComparer.Ordinal));
    }

    /// <summary>⛔ THE LOCATED BUILD IS THE READ BUILD (DESIGN-external-repository §7.4, §7.5). The provider opens
    /// a located entry a second time to decode its signatures (the locator keeps no handle), so that read compares the reopened
    /// module version id with the located one and locates the file again on a difference; the hit's origin is the build that was
    /// read (<c>Loaded.Entry</c>), never the entry the search first met.</summary>
    [Fact]
    public void TheProvider_ReadsTheBuildTheLocatorJudged()
    {
        string provider = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Repository", "RepositoryIndexCache.cs"));
        Assert.Contains("else if (index.Mvid != entry.Mvid)", provider, StringComparison.Ordinal);
        Assert.Contains("RepositoryLocator.FindInFile(entry.Path, entry.Unit.Kind, entry.Unit.ExternalizedName, replacedBuild: entry.Mvid)", provider, StringComparison.Ordinal);
        Assert.Contains("new RepositoryEntryOrigin(read.Path, read.Mvid,", provider, StringComparison.Ordinal);
        Assert.Equal(1, provider.Split("RepositoryIndex.Open(entry.Path)").Length - 1);
    }

    /// <summary>⛔ WHETHER AN ENTRY IS USABLE BY THIS BUILD IS JUDGED IN ONE PLACE (DESIGN-external-repository §6.6,
    /// §15.4): <c>RepositoryCompatibility</c>. The schema test is not written in the locator, the compiler's reader or the
    /// previous-build check, each with its own sentence, and the runtime and call-ABI test beside two of them; no other source
    /// file compares a schema version with <see cref="CobolRepositoryAttribute.CurrentSchemaVersion"/> or asks
    /// <c>RuntimeAbi.Skew</c> of an entry. The one other caller of <c>RuntimeAbi.Skew</c> judges a MODULE that registers itself
    /// in the run unit (<c>ProgramCatalog.RegisterModule</c>), which carries no repository schema.</summary>
    [Fact]
    public void EntryCompatibility_IsJudgedInOnePlace()
    {
        var comparison = new Regex(@"SchemaVersion\s*[!=]=|[!=]=\s*CobolRepositoryAttribute\.CurrentSchemaVersion|RuntimeAbi\.Skew\(");
        var sites = Directory.EnumerateFiles(TestRepo.At("src"), "*.cs", SearchOption.AllDirectories)
            .Where(p => !p.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                && !p.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .SelectMany(p => File.ReadAllLines(p)
                .Where(line => !line.TrimStart().StartsWith("///", StringComparison.Ordinal) && comparison.IsMatch(line))
                .Select(line => $"{Path.GetFileName(p)}: {line.Trim()}"))
            .ToList();
        Assert.Equal(3, sites.Count);   // the schema half, the whole judgment's runtime half, and the module registration
        Assert.Equal(2, sites.Count(s => s.StartsWith("RepositoryCompatibility.cs: ", StringComparison.Ordinal)));
        Assert.Single(sites, s => s.StartsWith("ProgramCatalog.cs: if (RuntimeAbi.Skew(runtimeVersion, callAbi)", StringComparison.Ordinal));
        Assert.Null(RepositoryCompatibility.Skew(CobolRepositoryAttribute.CurrentSchemaVersion,
            WiseOwl.Cobol.Runtime.RuntimeAbi.Version.ToString(), WiseOwl.Cobol.Runtime.RuntimeAbi.CallAbi));
        Assert.Contains("schema 1", RepositoryCompatibility.Skew(1, WiseOwl.Cobol.Runtime.RuntimeAbi.Version.ToString(),
            WiseOwl.Cobol.Runtime.RuntimeAbi.CallAbi), StringComparison.Ordinal);
    }
}
