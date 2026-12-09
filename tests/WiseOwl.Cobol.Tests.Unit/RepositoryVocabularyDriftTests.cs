// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Compiler.Binding.Repository.RepositoryVocabulary;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPOSITORY'S PERSISTED VOCABULARY IS TOTAL AND FIXED (DESIGN-external-repository §6.2 "Encoding" rule 1, §6.6, §17.2;
/// kb/Work PB2100, PB6299). Every enum a repository attribute persists (the type of a constructor parameter or property of an
/// attribute of <c>WiseOwl.Cobol.Runtime.Repository</c>: the schema's own enums, and <c>SignEncoding</c> and
/// <c>ObjectReferenceKind</c>) is <c>int</c>-backed (a reader decodes an enum argument without the defining assembly), and its
/// every <c>Member = value</c> is the table <c>src/WiseOwl.Cobol.Runtime/Repository/RepositorySchema.pin</c> records under the
/// build's <see cref="CobolRepositoryAttribute.CurrentSchemaVersion"/>: a value that moves, or a member renamed, added or
/// removed, reads an old module as another fact, so it is red here until the schema version is raised with it (§6.6) and the
/// test re-measures the pin, which it writes only at a schema version the pin does not record. Every schema enum of the
/// namespace also states each value in its source. Every member of every compiler enum the codec persists round-trips through
/// its <see cref="RepositoryVocabulary"/> pair, so a member added to a compiler enum without a persisted value is red here
/// before it can reach a pair's discard arm.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RepositoryVocabularyDriftTests
{
    /// <summary>The environment variable that makes <see cref="ThePersistedVocabulary_IsPinnedAtTheSchemaVersion"/> WRITE the
    /// measurement into the pin, which it does only at a schema version the pin does not record.</summary>
    private const string WriteVariable = "WISEOWL_COBOL_WRITE_SCHEMA_PIN";

    private const string SchemaKey = "schema ";

    private static string PinPath => TestRepo.Src("WiseOwl.Cobol.Runtime", "Repository", "RepositorySchema.pin");

    /// <summary>Every enum a repository attribute persists: the type, or array element type, of a public constructor parameter
    /// or property of an attribute declared in <c>WiseOwl.Cobol.Runtime.Repository</c>.</summary>
    private static List<Type> PersistedEnums() =>
        [.. typeof(CobolRepositoryAttribute).Assembly.GetTypes()
            .Where(t => t.Namespace == typeof(CobolRepositoryAttribute).Namespace && typeof(Attribute).IsAssignableFrom(t))
            .SelectMany(t => t.GetProperties().Select(p => p.PropertyType)
                .Concat(t.GetConstructors().SelectMany(c => c.GetParameters()).Select(p => p.ParameterType)))
            .Select(t => t.IsArray ? t.GetElementType()! : t)
            .Where(t => t.IsEnum).Distinct().OrderBy(t => t.Name, StringComparer.Ordinal)];

    /// <summary>The persisted vocabulary as the pin writes it: <c>Enum.Member = value</c>, enums by name, members by value.</summary>
    private static List<string> Vocabulary() =>
        [.. PersistedEnums().SelectMany(e => Enum.GetNames(e).Zip(Enum.GetValuesAsUnderlyingType(e).Cast<int>(),
            (name, value) => string.Create(CultureInfo.InvariantCulture, $"{e.Name}.{name} = {value}")))];

    /// <summary>The persisted values are the pin's under the build's schema version (DESIGN-external-repository §6.6:
    /// <c>SchemaVersion</c> increments on any named-property meaning change; kb/Work PB6299).</summary>
    [Fact]
    public void ThePersistedVocabulary_IsPinnedAtTheSchemaVersion()
    {
        var persisted = PersistedEnums();
        Assert.True(persisted.Count >= 12 && persisted.Contains(typeof(SignEncoding)) && persisted.Contains(typeof(ObjectReferenceKind)),
            $"the persisted enums are [{string.Join(", ", persisted.Select(e => e.Name))}]: the scan missed the schema's attributes");
        int schema = CobolRepositoryAttribute.CurrentSchemaVersion;
        var measured = Vocabulary();
        string[] lines = File.ReadAllLines(PinPath);
        int pinnedSchema = int.Parse(lines.Single(l => l.StartsWith(SchemaKey, StringComparison.Ordinal))[SchemaKey.Length..],
            CultureInfo.InvariantCulture);
        List<string> pinned = [.. lines.Where(l => l.Length > 0 && l[0] != '#' && !l.StartsWith(SchemaKey, StringComparison.Ordinal))];
        if (Environment.GetEnvironmentVariable(WriteVariable) == "1" && pinnedSchema != schema)
        {
            File.WriteAllText(PinPath, string.Join("\n",
                [.. lines.Where(l => l.StartsWith('#')), string.Create(CultureInfo.InvariantCulture, $"{SchemaKey}{schema}"), .. measured]) + "\n");
            return;
        }
        string how = $"raise CobolRepositoryAttribute.CurrentSchemaVersion with the change and run this test with {WriteVariable}=1, "
            + "which writes the pin only at a schema version it does not record (RepositorySchema.pin's header; DESIGN-external-repository §6.6)";
        Assert.True(pinnedSchema == schema, $"the build declares repository schema {schema} and RepositorySchema.pin records schema {pinnedSchema}: {how}");
        var gone = pinned.Except(measured, StringComparer.Ordinal).ToList();
        var come = measured.Except(pinned, StringComparer.Ordinal).ToList();
        Assert.True(gone.Count == 0 && come.Count == 0 && pinned.SequenceEqual(measured, StringComparer.Ordinal),
            $"the persisted vocabulary changed under repository schema {schema}: pinned and no longer declared [{string.Join("; ", gone)}], "
            + $"declared and not pinned [{string.Join("; ", come)}]; a module persisted with the pinned values would be read as "
            + $"another fact: {how}");
    }

    [Fact]
    public void EverySchemaEnum_IsIntBacked_AndEveryMemberHasAnExplicitValue()
    {
        var enums = typeof(CobolRepositoryAttribute).Assembly.GetTypes()
            .Where(t => t.IsEnum && t.Namespace == typeof(CobolRepositoryAttribute).Namespace).ToList();
        Assert.True(enums.Count >= 10, $"only {enums.Count} schema enums were found — the scan measured nothing");
        Assert.All(enums.Union(PersistedEnums()), e => Assert.True(Enum.GetUnderlyingType(e) == typeof(int), $"{e.Name} is not int-backed"));
        // An explicit value is a property of the source: every member line of every enum the namespace declares carries `= n`.
        string source = string.Concat(Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Runtime", "Repository"), "*.cs")
            .Order(StringComparer.Ordinal).Select(File.ReadAllText));
        foreach (var e in enums)
        {
            var body = Regex.Match(source, @"public enum " + e.Name + @"\s*\{(?<body>[^}]*)\}").Groups["body"].Value;
            Assert.False(string.IsNullOrEmpty(body), $"{e.Name} is not declared under src/WiseOwl.Cobol.Runtime/Repository");
            foreach (string member in Enum.GetNames(e))
                Assert.Matches(new Regex(@"^\s*" + member + @"\s*=\s*\d+\s*,", RegexOptions.Multiline), body);
        }
    }

    [Fact]
    public void EveryCompilerEnumMember_RoundTripsThroughItsPair()
    {
        foreach (var v in Enum.GetValues<PicCategory>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<Usage>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<GroupUsage>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<DynamicLengthPrefix>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<LiteralClass>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<NumericDisplayForm>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        foreach (var v in Enum.GetValues<RaisingTargetKind>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        Assert.Null(FromPersisted(Persisted((SynchronizedPhrase?)null)));
        foreach (var v in Enum.GetValues<SynchronizedPhrase>()) Assert.Equal(v, FromPersisted(Persisted(v)));
        Assert.Null(FromPersisted(Persisted((ObjectRefDescriptor?)null)));
        foreach (var v in Enum.GetValues<ObjectRefKind>())
            Assert.Equal(v, FromPersisted(Persisted(new ObjectRefDescriptor(v, "C", false, false))));
        // OoMethodSymbol.Accessor is a mark, not an enum: its three values (an ordinary method, GET, SET; ISO 11.7.2).
        foreach (char mark in (char[])[default, 'G', 'S']) Assert.Equal(mark, AccessorMark(PersistedAccessor(mark)));
    }

    /// <summary>The converse: every persisted member names a compiler value, so no value a record may carry is undecodable.</summary>
    [Fact]
    public void EveryPersistedMember_DecodesToACompilerValue()
    {
        foreach (var v in Enum.GetValues<RepositoryCategory>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryUsage>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryGroupUsage>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryPrefix>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryLiteralClass>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryNumericDisplay>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositoryRaisingKind>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<RepositorySynchronized>()) Assert.Equal(v, Persisted(FromPersisted(v)));
        foreach (var v in Enum.GetValues<ObjectReferenceKind>())
            Assert.Equal(v, Persisted(FromPersisted(v) is { } kind ? new ObjectRefDescriptor(kind, "C", false, false) : null));
        foreach (var v in Enum.GetValues<RepositoryAccessor>()) Assert.Equal(v, PersistedAccessor(AccessorMark(v)));
    }

    /// <summary>The persisted vocabulary enums whose translation is <see cref="RepositoryVocabulary"/>'s alone.
    /// <see cref="ObjectReferenceKind"/> is not listed: it is also the runtime's activation vocabulary, which the compiler's
    /// signature texts and the emitter read as such, and its forward half is <see cref="ObjectRefDescriptor.RuntimeKind"/>.</summary>
    private static readonly string[] TranslatedEnums =
    [
        nameof(RepositoryCategory), nameof(RepositoryUsage), nameof(RepositoryGroupUsage), nameof(RepositoryPrefix),
        nameof(RepositoryLiteralClass), nameof(RepositoryNumericDisplay), nameof(RepositorySynchronized),
        nameof(RepositoryRaisingKind), nameof(RepositoryAccessor),
    ];

    /// <summary>The compiler's committed C#, the vocabulary itself excepted: where a second copy of a pair could be written.</summary>
    private static readonly TreeScope CompilerSources = new(Under: ["src/WiseOwl.Cobol.Compiler/"],
        Except: ["src/WiseOwl.Cobol.Compiler/Binding/Repository/RepositoryVocabulary.cs"], Kinds: [".cs"]);

    /// <summary>A switch arm on a persisted member: <c>case RepositoryX.Member</c> or <c>RepositoryX.Member =&gt;</c>.</summary>
    private static readonly Regex TranslationArm = new(
        @"(\bcase\s+(?<e>" + string.Join("|", TranslatedEnums) + @")\.\w+)|((?<e>" + string.Join("|", TranslatedEnums) + @")\.\w+\s*=>)",
        RegexOptions.Compiled);

    /// <summary>⛔ No compiler source but <see cref="RepositoryVocabulary"/> switches on a persisted member (kb/Work PB6675): an
    /// importer that writes its own copy of a pair, with a lenient discard arm, maps a member the pair round-trips to another
    /// fact, and the round-trip tests above guard code that import does not run. The importer asks the pair.</summary>
    [Fact]
    public void NoCompilerSourceButTheVocabulary_TranslatesAPersistedMember()
    {
        Assert.True(TranslationArm.Matches(File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Repository", "RepositoryVocabulary.cs"))).Select(m => m.Groups["e"].Value).Distinct().Count()
            == TranslatedEnums.Length,
            "the translation-arm pattern no longer finds every listed enum's arms in RepositoryVocabulary.cs: the scan measures nothing");
        // The failure branch: the two inline copies kb/Work PB6675 deleted from the importer are each caught.
        Assert.Matches(TranslationArm, "char accessor = r.Accessor switch { RepositoryAccessor.Get => 'G', RepositoryAccessor.Set => 'S', _ => '\\0' };");
        Assert.Matches(TranslationArm, "                case RepositoryRaisingKind.ObjectClass:");
        Assert.DoesNotMatch(TranslationArm, ".Where(m => m.Accessor is not RepositoryAccessor.None)");
        var copies = TrackedTree.Files(CompilerSources)
            .SelectMany(f => File.ReadAllLines(TestRepo.Within("src/WiseOwl.Cobol.Compiler/", f)).Select((line, i) => (f, line, i)))
            .Where(x => TranslationArm.IsMatch(x.line))
            .Select(x => $"{x.f}:{x.i + 1}: {x.line.Trim()}").ToList();
        Assert.True(copies.Count == 0,
            "a persisted vocabulary member is translated outside RepositoryVocabulary, the ONE translation "
            + $"(DESIGN-external-repository §6.2 \"Encoding\" rule 1): call its pair instead:\n{string.Join("\n", copies)}");
    }
}
