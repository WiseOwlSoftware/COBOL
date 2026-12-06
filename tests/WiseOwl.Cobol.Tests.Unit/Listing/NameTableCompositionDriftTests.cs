// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ <c>SymbolTable</c> ONLY SHRINKS TOWARD THE COMPOSITION OF ITS ELEMENT'S TABLES (docs/rearchitecture/DESIGN-architecture-review.md
/// section 8.3 (10), "What <c>SymbolTable</c> keeps": one file, no nested type, no name-keyed field, no static member; kb/Work
/// PB6291, PB6476). The decomposition lifts the type's concerns into types of its namespace one step at a time (steps 2 to 13), and
/// a step that moves a table out while another change adds one back would leave the god class as it was with every test green.
/// So this is a RATCHET over the three things the target has none of, measured by reflection on the built type: its nested types,
/// its fields keyed by a name (a dictionary, lookup or set whose key is <c>CobolName</c> or <c>string</c>), and its static members.
/// Each count is recorded below at the tree of the step that last lowered it; a step that lowers one lowers its constant in the
/// same change (the test is red until it does, so the record is never stale), and no change may raise one. Step 13 (kb/Work
/// PB6485) brings all three to zero.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class NameTableCompositionDriftTests
{
    /// <summary>The counts as the last step that lowered one left them. Step 2 (kb/Work PB6291: <c>ClassNames</c> and
    /// <c>RepositoryScope</c> left as top-level types, <c>Key</c>, <c>WordOf</c> and the two <c>PositionOf</c> as <c>NameKeys</c>):
    /// 20, 36, 30. Step 3 (kb/Work PB6274: the class switches <c>IsConfigurationClass</c> and <c>IsReportClass</c> left with the
    /// tokens of <c>NameClasses</c>): static members 30 to 28. Step 4 (kb/Work PB6275: <c>MethodNames</c> and
    /// <c>ConstantNames</c> left as <c>MethodTier</c> and <c>ConstantTier</c>): nested types 20 to 18. Step 5 (kb/Work PB6477:
    /// <c>EntryStore</c>, <c>Entry</c> as <c>NameEntry</c>, <c>NameDeclaration&lt;T&gt;</c>, <c>UnitNames</c> as <c>FunctionUnitNames</c>,
    /// <c>ExpansionNames</c>, <c>FormalSubstitution</c>, <c>UserWordCensus</c> and <c>DeclarationRefusal</c> left, the two
    /// report-once sets with them as <c>DeclarationRefusals</c>): nested types 18 to 10, name-keyed fields 36 to 34. Step 6 (kb/Work
    /// PB6478: <c>CorrespondingMembers&lt;T&gt;</c>, <c>NamesakeCounts</c> and <c>AddressedNames</c> left, and the static comparisons
    /// as <c>LinkageNames</c>, <c>EndMarkerNames</c> and <c>PreBindConstants</c>): nested types 10 to 7, static members 28 to 16. Step 7
    /// (kb/Work PB6479: <c>IsRefusedFunctionReference</c>'s cascade report left with its binder): static members 16 to 15. Step 8 (kb/Work PB6480: the entry
    /// and occurrence plumbing left as <c>ElementEntries</c>, the configuration-section, cd-name, PROPERTY and DEBUG-ITEM tables as
    /// <c>ConfigurationNames</c> with <c>ConfigurationClassNames&lt;T&gt;</c>, <c>CommunicationNames</c>, <c>PropertyNames</c> and
    /// <c>DebugRegisterNames</c>): nested types 7 to 6, name-keyed fields 34 to 28, static members 15 to 11. Step 9 (kb/Work PB6481: the
    /// procedure-names, the REPOSITORY specifiers and prototypes and the file-names as <c>ProcedureNames</c> with
    /// <c>ProcedureDefinitions&lt;T&gt;</c>, <c>PrototypeNames</c> and <c>FileNames</c>): nested types 6 to 4, name-keyed fields 28 to 14,
    /// static members 11 to 6. Step 10 (kb/Work PB6482: the report-names and the constant-names as <c>ReportNames</c> with
    /// <c>VaryingCounterNames</c>, and <c>ConstantNames</c>): nested types 4 to 2, name-keyed fields 14 to 8, static members 6 to 5.
    /// Step 11 (kb/Work PB6483: the type-names, index-names and CAPACITY registers as <c>TypeNames</c>, <c>IndexNames</c> with
    /// <c>IndexNameTable</c>, and <c>CapacityRegisterNames</c>): nested types 2 to 1, name-keyed fields 8 to 4, static members 5 to 2.
    /// Step 12 (kb/Work PB6484: the data-names, condition-names and the qualification walk as <c>DataNames</c>, <c>ConditionNames</c>
    /// and <c>QualifierChains</c>): name-keyed fields 4 to 0, static members 2 to 1. Step 13 (kb/Work PB6485: <c>Declarations</c> and the
    /// name set's rows as top-level <c>Declarations</c> and <c>NameSet</c>): nested types 1 to 0, static members 1 to 0. At zero the
    /// ratchet is the FINAL PIN the design names: the three stay zero, and <see cref="SymbolTable_IsOneFile_TheComposition"/> holds the
    /// type to one file.</summary>
    private const int NestedTypes = 0;
    private const int NameKeyedFields = 0;
    private const int StaticMembers = 0;

    private const BindingFlags Declared = BindingFlags.DeclaredOnly | BindingFlags.Public | BindingFlags.NonPublic
        | BindingFlags.Instance | BindingFlags.Static;

    private static bool Generated(MemberInfo m) => m.Name.Contains('<') || m.IsDefined(typeof(CompilerGeneratedAttribute), false);

    private static IReadOnlyList<string> Nested() =>
        [.. typeof(SymbolTable).GetNestedTypes(Declared).Where(t => !Generated(t)).Select(t => t.Name).Order(StringComparer.Ordinal)];

    /// <summary>A field (a property's backing field included: a table behind an auto-property is a table) whose type is, or
    /// implements, a dictionary, lookup or set keyed by <c>CobolName</c> or <c>string</c>.</summary>
    private static IReadOnlyList<string> NameKeyed() =>
        [.. typeof(SymbolTable).GetFields(Declared).Where(f => IsNameKeyed(f.FieldType)).Select(f => f.Name).Order(StringComparer.Ordinal)];

    private static bool IsNameKeyed(Type type) =>
        (type.IsInterface ? [type, .. type.GetInterfaces()] : type.GetInterfaces()).Any(i => i.IsGenericType
            && i.GetGenericTypeDefinition() is var d
            && (d == typeof(IReadOnlyDictionary<,>) || d == typeof(IDictionary<,>) || d == typeof(ILookup<,>)
                || d == typeof(ISet<>) || d == typeof(IReadOnlySet<>))
            && (i.GetGenericArguments()[0] == typeof(CobolName) || i.GetGenericArguments()[0] == typeof(string)));

    /// <summary>A static method, field or property declared on the type (an accessor counts with its property, not alone).</summary>
    private static IReadOnlyList<string> Statics() =>
        [.. typeof(SymbolTable).GetMembers(Declared)
            .Where(m => !Generated(m) && m switch
            {
                MethodInfo method => method.IsStatic && !method.IsSpecialName,
                FieldInfo field => field.IsStatic,
                PropertyInfo property => property.GetMethod?.IsStatic ?? property.SetMethod?.IsStatic ?? false,
                _ => false,
            })
            .Select(m => $"{m.MemberType} {m.Name}").Order(StringComparer.Ordinal)];

    /// <summary>A member that answers whether a METHOD declares a word: a method of two parameters, the method's name scope and a
    /// word (a <c>string</c> or a <c>CobolName</c>), answering <c>bool</c>.</summary>
    private static bool AnswersMethodDeclares(MethodInfo m) =>
        m.ReturnType == typeof(bool) && m.GetParameters() is [var scope, var word]
        && scope.ParameterType == typeof(OoMethodDataScope)
        && (word.ParameterType == typeof(string) || word.ParameterType == typeof(CobolName));

    private static IEnumerable<Type> StoreTypes() =>
        typeof(SymbolTable).Assembly.GetTypes().Where(t => t.Namespace == typeof(SymbolTable).Namespace && !Generated(t));

    /// <summary>⛔ THE GR5 HIDE HAS ONE OWNER (kb/Work PB6275; §2023:11.7.4 GR5, "the use of that word in this method refers to the
    /// declaration in this method"): <c>MethodTiers.Declares</c> is the only member of the store's namespace that answers whether a
    /// method declares a word (its two overloads: the key, and the word the binder holds as written), and no file of the store but
    /// <c>TieredNames&lt;T&gt;</c>'s asks it, so the one precedence (the method's table, the hide, the element's) is written once.
    /// The member predicate is shown able to fire on a planted declarer.</summary>
    [Fact]
    public void OnlyMethodTiers_AnswersWhetherAMethodDeclaresAWord_AndOnlyTieredNamesAsksIt()
    {
        Assert.True(AnswersMethodDeclares(typeof(PlantedDeclarer).GetMethod(nameof(PlantedDeclarer.Declares))!), "the predicate misses a planted declarer");
        string[] answering = [.. StoreTypes().SelectMany(t => t.GetMethods(Declared)).Where(m => !Generated(m) && AnswersMethodDeclares(m))
            .Select(m => $"{m.DeclaringType!.Name}.{m.Name}").Distinct().Order(StringComparer.Ordinal)];
        Assert.Equal(["MethodTiers.Declares"], answering);

        string folder = TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables");
        string[] askers = [.. Directory.EnumerateFiles(folder, "*.cs")
            .Where(f => Path.GetFileName(f) is not ("TieredNames.cs" or "MethodTiers.cs")
                && File.ReadLines(f).Any(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)
                    && l.Contains("MethodTiers.Declares(", StringComparison.Ordinal)))
            .Select(Path.GetFileName).OfType<string>()];
        Assert.True(askers.Length == 0, "a file of the store asks MethodTiers.Declares itself, beside TieredNames<T>: " + string.Join(", ", askers));
        Assert.Contains("tiers.Declares(method, key)", File.ReadAllText(Path.Combine(folder, "TieredNames.cs")), StringComparison.Ordinal);
    }

    /// <summary>A read or a write of a METHOD's table: the tiers' <c>Of</c> or <c>Find</c>, or a <c>TieredNames&lt;T&gt;</c> built over
    /// them.</summary>
    private static readonly Regex ReachesAMethodTier =
        new(@"\b(?:MethodTiers|tiers)\s*\.\s*(?:Of|Find)\s*\(|new\s+TieredNames<|new\((?:MethodTiers|tiers),", RegexOptions.Compiled);

    /// <summary>The class tables that hold a class's method tier (DESIGN-architecture-review section 8.3 (10), "The method tier"), and
    /// the tier's own three files.</summary>
    private static readonly string[] MethodTierReaders =
    [
        "ConstantNames.cs", "TypeNames.cs", "IndexNames.cs", "CapacityRegisterNames.cs", "DataNames.cs", "ConditionNames.cs",
        "MethodTier.cs", "MethodTiers.cs", "TieredNames.cs",
    ];

    /// <summary>⛔ A METHOD'S TABLE OF A CLASS IS READ AND WRITTEN ONLY BY THAT CLASS'S TABLE (step 4's pin, kb/Work PB6275, widened as
    /// DESIGN-architecture-review section 8.3 (10) says once steps 10 to 12 moved the tier's tables into their class tables, kb/Work
    /// PB6484): no file of the compiler but the class tables and the tier's own reaches <c>MethodTiers.Of</c>, <c>MethodTiers.Find</c>
    /// or builds a <c>TieredNames&lt;T&gt;</c>, so a method's declaration of a class is written once, by its class, and every lookup of
    /// it takes the one precedence. The element's table (<c>SymbolTable</c>) only constructs the tiers it hands each table. The
    /// predicate is shown able to fire, and every class table is shown to reach its tier (a rename would empty the population).</summary>
    [Fact]
    public void OnlyTheClassTables_ReachAMethodsTables()
    {
        Assert.Matches(ReachesAMethodTier, "        var table = method is null ? _dataNames : MethodTiers.Of(method).DataNames;");
        Assert.Matches(ReachesAMethodTier, "        bool declared = Nearest(key, scope, new(MethodTiers, static (own, k) => own.DataNames.TryGetValue(k, out var l) ? l : null));");
        string src = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var reaching = new[] { src, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                && File.ReadLines(f).Any(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal) && ReachesAMethodTier.IsMatch(l)))
            .Select(f => Path.GetRelativePath(TestRepo.Src(), f).Replace('\\', '/')).ToList();
        string[] outside = [.. reaching.Where(f => !(f.StartsWith("WiseOwl.Cobol.Compiler/Binding/NameTables/", StringComparison.Ordinal)
            && MethodTierReaders.Contains(Path.GetFileName(f))))];
        Assert.True(outside.Length == 0, "a file other than the class tables reads or writes a method's table: " + string.Join(", ", outside));
        string[] silent = [.. MethodTierReaders.Where(r => r is not ("MethodTier.cs" or "MethodTiers.cs"))
            .Where(r => !reaching.Contains("WiseOwl.Cobol.Compiler/Binding/NameTables/" + r))];
        Assert.True(silent.Length == 0, "a class table no longer reaches its method tier (renamed? the pin reads nothing): " + string.Join(", ", silent));
    }

    /// <summary>⛔ <c>SymbolTable</c> IS ONE FILE (DESIGN-architecture-review section 8.3 (10), "What <c>SymbolTable</c> keeps"; kb/Work
    /// PB6485): the composition of one element's tables, the recording funnel and the sweeps over several tables, declared once and
    /// not <c>partial</c>, so a concern that would come back as a <c>SymbolTable.*.cs</c> partial is a new type of the namespace
    /// instead. The predicate is shown able to fire.</summary>
    [Fact]
    public void SymbolTable_IsOneFile_TheComposition()
    {
        var declares = new Regex(@"^\s*(?:public|internal)\s+(?:sealed\s+)?(?<partial>partial\s+)?class\s+SymbolTable\b", RegexOptions.Multiline);
        Assert.Matches(declares, "public sealed partial class SymbolTable");
        string src = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var files = new[] { src, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Select(f => (File: Path.GetRelativePath(TestRepo.Src(), f).Replace('\\', '/'), Match: declares.Match(File.ReadAllText(f))))
            .Where(x => x.Match.Success).ToList();
        Assert.True(files.Count == 1 && files[0].File == "WiseOwl.Cobol.Compiler/Binding/NameTables/SymbolTable.cs" && !files[0].Match.Groups["partial"].Success,
            "SymbolTable is declared in more than one file, or as partial: " + string.Join(", ", files.Select(f => f.File)));
    }

    private sealed class PlantedDeclarer
    {
        public static bool Declares(OoMethodDataScope method, string word) => method is not null && word.Length > 0;
    }

    [Fact]
    public void SymbolTable_HasNoMoreNestedTypesNameKeyedFieldsOrStaticMembersThanTheRatchetRecords()
    {
        (string What, IReadOnlyList<string> Measured, int Recorded)[] axes =
        [
            ("nested types", Nested(), NestedTypes),
            ("name-keyed fields", NameKeyed(), NameKeyedFields),
            ("static members", Statics(), StaticMembers),
        ];
        // Population: the reflection read sees the type (a rename must fail loudly, not by measuring nothing).
        Assert.True(typeof(SymbolTable).GetMembers(Declared).Length > 40,"SymbolTable declares almost nothing: the ratchet reads the wrong type");
        string[] wrong = [.. axes.Where(a => a.Measured.Count != a.Recorded).Select(a => (a.Measured.Count > a.Recorded
            ? $"{a.What}: {a.Measured.Count}, above the ratchet's {a.Recorded} — SymbolTable only shrinks (DESIGN-architecture-review section 8.3 (10)); put the new member in a type of Binding.NameTables"
            : $"{a.What}: {a.Measured.Count}, below the ratchet's {a.Recorded} — lower the constant to {a.Measured.Count} in this change")
            + "\n  " + string.Join("\n  ", a.Measured))];
        Assert.True(wrong.Length == 0, string.Join("\n", wrong));
    }
}
