// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY NAME CLASS A DATA DESCRIPTION ENTRY DECLARES REACHES A CONTAINED PROGRAM (kb/Work PB1674, PB1243).
/// <para>ISO §2023:8.4.6.2.2 — "All data-names and screen-names subordinate to a global name are global names … All
/// condition-names associated with a global name are global names" — and §2023:8.4.6.2.3 for index-names: a GLOBAL record
/// hands every name it declares to the programs it contains. <c>DataBinder.InheritGlobalSubtree</c> is the ONE place
/// that inheritance is written, and it once carried data-names, condition-names, RENAMES and index-names but not the
/// OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.3 SR30 defines it at the OCCURS entry's level, so it is subordinate to
/// the record): <c>DISPLAY D-CAP</c> in a contained program was COBOL1639 "is not defined" — legal source rejected.
/// The register lives in its own name index because it is a view, not storage, and nothing tied that index to the
/// inheritance list.</para>
/// <para>This test ties them. Every name index of <see cref="DataBinder"/> — a field mapping a name to a data-division
/// declaration (a <see cref="DataItem"/>, a <see cref="Condition88"/>, an <see cref="IndexDeclaration"/>) — is found
/// by REFLECTION, so a name index added tomorrow is discovered without anyone remembering this list, and it must
/// either be reached from <c>InheritGlobalSubtree</c> or be excluded below with the reason it is not a per-entry name
/// a GLOBAL record hands down. The behavioural half is
/// <c>conformance-suite/cases/_unassigned/pb1674_global_capacity_register.cob</c>.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class GlobalNameClassDriftTests
{
    /// <summary>A member of <c>Declarations</c>, a top-level class of the store since the decomposition's step 13 (kb/Work PB6485), ends
    /// at this indent.</summary>
    private const string Nested = "    ";

    /// <summary>Name index → the text <c>SymbolTable.InheritGlobalItem</c> (which <c>DataBinder.InheritGlobalSubtree</c> calls for
    /// every item of a GLOBAL subtree) reaches it by.</summary>
    private static readonly Dictionary<string, string> Inherited = new()
    {
        ["DataNames._dataNames"] = "DataNames.DeclareDataName(item, name, null)",          // data-names and RENAMES (§2023:8.4.6.2.2)
        ["ConditionNames._conditionNames"] = "ConditionNames.DeclareConditionName(cond, null)",      // condition-names (§2023:8.4.6.2.2)
        ["IndexNames._indexNames"] = "Indexes.Inherit(index, depth)",       // index-names (§2023:8.4.6.2.3)
        ["CapacityRegisterNames._capacityRegisters"] = "CapacityRegisters.DeclareCapacityRegister(",   // CAPACITY registers (§2023:13.18.38.3 SR30, PB1674)
    };

    /// <summary>Name indexes that are NOT names a GLOBAL data description entry hands to a contained program.</summary>
    private static readonly Dictionary<string, string> NotPerEntryGlobalNames = new()
    {
        ["TypeNames._ownTypeNames"] = "a type-name is inherited BEFORE Bind by InheritStep.Seed (§2023:13.18.58.4 GR3; kb/Work PB1303), "
            + "and a template's subordinate names are kept off the name index",
        ["TypeNames._inheritedTypeNames"] = "the inherited half of the type-name index itself (InheritStep.Seed; kb/Work PB2296)",
        ["TypeNames._lapsedTypeMembers"] = "the members of THIS element's referenced type declarations, which COUNT for §2023:8.4.2.2.1 "
            + "rule 4 and never resolve (kb/Work PB1476) — a derived view of the type declarations, declaring no name of its own",
        ["DebugRegisterNames._debugRegisters"] = "the X3.23-1985 DEBUG-ITEM special register of the element's own debugging declaratives, "
            + "never declared by a data description entry",
        ["ConstantNames._ownConstants"] = "a constant entry occupies no storage, so a GLOBAL constant is inherited BEFORE Bind by "
            + "InheritStep.Seed (ConstantNames.InheritConstants; §2023:13.18.27.4 GR1-GR2; kb/Work PB1009), not bridged by InheritGlobalSubtree",
    };

    /// <summary>The types whose instances hold a source element's name indexes: the binder, the one store of names it owns
    /// (<see cref="SymbolTable"/>, docs/rearchitecture/DESIGN-listing.md section 6.7.1, which listing step 6b fills class by
    /// class), and every slice of its <see cref="DataBindState"/> (kb/Work PB2296), found by reflection so a slice added
    /// tomorrow is walked too. A field of a slice is named <c>Slice.field</c>.</summary>
    private static IEnumerable<(Type Owner, string Prefix)> StateOwners()
    {
        yield return (typeof(DataBinder), "");
        yield return (typeof(DataBindState), $"{nameof(DataBindState)}.");
        yield return (typeof(SymbolTable), $"{nameof(SymbolTable)}.");   // the one store of names: the constant entries since step 6b slice 3
        // The class tables the store composes, each its own type since the decomposition's steps 8 to 12 (kb/Work PB6480 to
        // PB6484).
        foreach (var table in new[] { typeof(ConfigurationNames), typeof(CommunicationNames), typeof(PropertyNames), typeof(DebugRegisterNames),
                     typeof(ProcedureNames), typeof(PrototypeNames), typeof(FileNames), typeof(ReportNames), typeof(ConstantNames),
                     typeof(TypeNames), typeof(IndexNames), typeof(CapacityRegisterNames), typeof(DataNames), typeof(ConditionNames) })
            yield return (table, $"{table.Name}.");
        foreach (var p in typeof(DataBindState).GetProperties())
            if (p.PropertyType.IsClass && p.PropertyType.Assembly == typeof(DataBinder).Assembly)
                yield return (p.PropertyType, $"{p.PropertyType.Name}.");
    }

    /// <summary>The store's registry of one source element's constant entries (listing step 6b slice 3 moved it there from
    /// <c>ConstantEntryBinder</c>, kb/Work PB5932; a type of its own since step 4 of the decomposition, kb/Work PB6275).</summary>
    private static readonly Type ConstantScope = typeof(ConstantTier);

    /// <summary>The store's index-name namespace of one scope (listing step 6b, kb/Work PB5932; a type of its own since the
    /// decomposition's step 11, kb/Work PB6483): a registry type that is itself a name index.</summary>
    private static readonly Type IndexNameTable = typeof(IndexNameTable);

    private static IEnumerable<string> NameIndexFields(Type owner)
    {
        foreach (var f in owner.GetFields(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic))
        {
            // A registry type that is itself a name index: the index-names, and an element's constant entries (a
            // constant-name is a user-defined word its element declares, so it hides a same-spelled word of a
            // containing element; kb/Work PB3164, PB3153 review round 3).
            if (f.FieldType == IndexNameTable || f.FieldType == ConstantScope)
            {
                yield return MemberName(f);
                continue;
            }
            if (!f.FieldType.IsGenericType) continue;
            var args = f.FieldType.GetGenericArguments();
            // A slice hands out a name index as a read-only view, so the view's own type counts as one too.
            if (new[] { f.FieldType }.Concat(f.FieldType.GetInterfaces()).Any(i => i.IsGenericType
                    && (i.GetGenericTypeDefinition() == typeof(IDictionary<,>) || i.GetGenericTypeDefinition() == typeof(IReadOnlyDictionary<,>)))
                && (args[0] == typeof(string) || args[0] == typeof(CobolName)) && Mentions(args[1]))
                yield return MemberName(f);
        }
    }

    /// <summary>The source name of a field — an auto-property's backing field reports the property.</summary>
    private static string MemberName(FieldInfo f) =>
        Regex.Match(f.Name, @"^<(?<p>\w+)>k__BackingField$") is { Success: true } m ? m.Groups["p"].Value : f.Name;

    private static bool Mentions(Type t) =>
        t == typeof(DataItem) || t == typeof(Condition88) || t == typeof(IndexDeclaration)
        || (t.IsGenericType && t.GetGenericArguments().Any(Mentions));

    [Fact]
    public void EveryNameIndex_IsInheritedOrExcludedWithItsReason()
    {
        var found = StateOwners().SelectMany(o => NameIndexFields(o.Owner).Select(n => o.Prefix + n))
            .ToHashSet(StringComparer.Ordinal);
        var unclassified = found.Where(n => !Inherited.ContainsKey(n) && !NotPerEntryGlobalNames.ContainsKey(n)).ToList();
        Assert.True(unclassified.Count == 0,
            "DataBinder gained a name index that neither InheritGlobalSubtree reaches nor this test excludes — decide "
            + "whether a GLOBAL record hands that name class to a contained program (ISO §2023:8.4.6.2.2):\n  "
            + string.Join("\n  ", unclassified));
        var stale = Inherited.Keys.Concat(NotPerEntryGlobalNames.Keys).Where(n => !found.Contains(n)).ToList();
        Assert.True(stale.Count == 0, "Rows name a name index DataBinder no longer has:\n  " + string.Join("\n  ", stale));
    }

    [Fact]
    public void InheritGlobalSubtree_ReachesEveryInheritedNameIndex()
    {
        string binder = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "DataBinder.cs"));
        var walk = Regex.Match(binder, @"private void InheritGlobalSubtree\(DataItem item, int depth\)\s*\{(?<body>.*?)\n    \}",
            RegexOptions.Singleline);
        Assert.True(walk.Success, "InheritGlobalSubtree not found in DataBinder.cs");
        Assert.True(walk.Groups["body"].Value.Contains("Symbols.InheritGlobalItem(item, depth)", StringComparison.Ordinal),
            "InheritGlobalSubtree no longer hands each item of the subtree to SymbolTable.InheritGlobalItem.");
        string table = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "SymbolTable.cs"));
        var item = Regex.Match(table, @"internal void InheritGlobalItem\(DataItem item, int depth\)\s*\{(?<body>.*?)\n    \}",
            RegexOptions.Singleline);
        Assert.True(item.Success, "InheritGlobalItem not found in SymbolTable.cs");
        Assert.True(item.Groups["body"].Value.Contains("_data.State.Forest.Inherit(item, depth)", StringComparison.Ordinal),
            "SymbolTable.InheritGlobalItem no longer records the item's declaring depth (ForestSlice.Inherit).");
        foreach (var (index, reach) in Inherited)
            Assert.True(item.Groups["body"].Value.Contains(reach, StringComparison.Ordinal),
                $"SymbolTable.InheritGlobalItem no longer reaches the name index '{index}' (expected '{reach}').");
    }

    /// <summary>Inherited name index → the text the ONE resolver of §1985:X.1.3.8.2 GR1's set, <c>NameSet.NearestInNameSet</c>,
    /// reads it by (kb/Work PB5975).</summary>
    private static readonly Dictionary<string, string> AskedByShadowing = new()
    {
        ["DataNames._dataNames"] = "DataNames.ElementItems(key)",
        ["ConditionNames._conditionNames"] = "ConditionNames.ElementConditions(key)",
        ["IndexNames._indexNames"] = "Indexes.ElementCandidates(",
        ["CapacityRegisterNames._capacityRegisters"] = "CapacityRegisters.NearestCapacityRegisterTable(",   // the register tables are read only in CapacityRegisterNames.cs
    };

    /// <summary>The rows of <c>NameSet</c>, the one enumeration of the classes the one resolver every cross-class question asks
    /// (<c>NameSet.NearestInNameSet</c>) walks in their order (kb/Work PB6485).</summary>
    private static string NameSetResolver()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "NameSet.cs"));
        var m = Regex.Match(text, @"private static readonly Row\[\] Rows =.*?\n    \];", RegexOptions.Singleline);
        Assert.True(m.Success, "NameSet.Rows not found in NameSet.cs");
        Assert.Contains("foreach (var row in Rows)", text, StringComparison.Ordinal);
        return m.Value;
    }

    /// <summary>⛔ THE SAME LIST DECIDES SHADOWING (kb/Work PB3154 review R2-1, PB5975). An inherited constant-name,
    /// symbolic-character, file-name, report-name or sum counter is hidden by a NEARER declaration of its spelling in ANY name class
    /// (§1985:X.1.3.8: a reference "even when it is a different type of user-defined word, is to the object which that program
    /// describes"), and <c>DeclaredNearerThan</c> asks the one resolver over every class. The shadowing once asked <c>ByName</c>,
    /// <c>Conditions</c> and <c>IndexNames</c> but not the CAPACITY register index, so a contained program's register spelled like
    /// its container's symbolic-character read the figurative. Every name index a contained program inherits is a name class a
    /// nearer element can declare, so the resolver must read each one.</summary>
    [Fact]
    public void DeclaredNearerThan_AsksEveryInheritedNameIndex()
    {
        Assert.Equal(Inherited.Keys.Order(StringComparer.Ordinal), AskedByShadowing.Keys.Order(StringComparer.Ordinal));
        string resolver = NameSetResolver();
        foreach (var (index, ask) in AskedByShadowing)
            Assert.True(resolver.Contains(ask, StringComparison.Ordinal),
                $"NameSet.NearestInNameSet no longer reads the name index '{index}' (expected '{ask}').");
        // The REPORT SECTION sum counters are a name index too, kept off ByName, and they hold a container's GLOBAL
        // report's counters beside this element's own: asked by spelling alone, a FARTHER container's counter hid a
        // NEARER container's constant (kb/Work PB3154 review R3-1). The resolver places each counter by its report.
        Assert.True(resolver.Contains("Reports.SumCountersOf(key)", StringComparison.Ordinal)
                    && resolver.Contains("Reports.Depth(counterReport)", StringComparison.Ordinal),
            "NameSet.NearestInNameSet no longer places a sum counter by its report's depth (ReportScope.Depth).");
        // The file-names and the report-names are classes of §1985:X.1.3.8.2's set too, held off the name indexes in the table's
        // own file and report tables (kb/Work PB5973): the file through the one file lookup (FileNamed), own or inherited, and the
        // report-name through the one report lookup (ReportNamed), hidden or not as the view asks (kb/Work PB6482).
        foreach (var ask in new[] { "FileNamed(", "Reports.ReportNamed(key, referencedIn is null ? NameReach.Qualifier : NameReach.Visible)", "NearestEntryDeclaration(" })
            Assert.True(resolver.Contains(ask, StringComparison.Ordinal),
                $"NameSet.NearestInNameSet no longer reads the file-name, report-name or report entry tier (expected '{ask}').");
        string declarations = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "Declarations.cs"));
        var m = Regex.Match(declarations, @"public bool DeclaredNearerThan\(string name, int depth\) =>(?<body>.*?);", RegexOptions.Singleline);
        Assert.True(m.Success && m.Groups["body"].Value.Contains("DeclaredNearerInNameSet(name, [], depth, NameSetClass.All)", StringComparison.Ordinal),
            "DeclaredNearerThan no longer asks the one resolver over every class (DeclaredNearerInNameSet ... NameSetClass.All).");
        string inherit = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "InheritStep.cs"));
        foreach (var hide in new[] { "HideShadowedFiles(data.Symbols.Declared.DeclaredNearerThan)", "HideShadowedReports(data.Symbols.Declared.DeclaredNearerThan)" })
            Assert.True(inherit.Contains(hide, StringComparison.Ordinal),
                $"InheritStep.DropShadowed no longer hides the inherited names by DeclaredNearerThan (expected '{hide}').");
    }

    /// <summary>The <see cref="DeclarationKind"/>s that are no class of §1985:X.1.3.8.2's set of a contained program: a screen entry
    /// (the section is refused), an alphabet-name of SPECIAL-NAMES, and the type declarations, whose names are inherited before Bind
    /// and resolved by their own lookups.</summary>
    private static readonly string[] NotInNameSet =
        ["ScreenEntry", "AlphabetName", "TypeName", "TypeDeclarationMember", "TypeDeclarationCondition"];

    /// <summary>⛔ ONE RESOLVER, AND EVERY CLASS IN IT (kb/Work PB5975). §1985:X.1.3.8.2 GR1-GR3 are one algorithm over one set of
    /// names; PB5973 implemented them as per-class paths that each asked some other classes' "declared nearer" predicates, so every
    /// class pair had to be remembered by hand (an own index-name did not hide a container's GLOBAL data item in an OCCURS
    /// DEPENDING ON operand: the program ran on the container's item). The classes are <c>NameSetClass</c>, each named after the
    /// <see cref="DeclarationKind"/> it answers as; this holds the two lists to each other and the resolver to an arm per class, so a
    /// class added to either is ranked against every other class at once.</summary>
    [Fact]
    public void TheNameSetResolver_HasAnArmForEveryClass()
    {
        var classes = Enum.GetNames<NameSetClass>().Where(n => n is not ("None" or "All")).ToList();
        var kinds = Enum.GetNames<DeclarationKind>().Except(NotInNameSet).ToList();
        Assert.Equal(kinds.Order(StringComparer.Ordinal), classes.Order(StringComparer.Ordinal));
        string resolver = NameSetResolver();
        Assert.Equal(classes.Order(StringComparer.Ordinal), NameSet.RowClasses.Select(static r => r.ToString()).Order(StringComparer.Ordinal));
        foreach (string c in classes)
        {
            Assert.True(Regex.Matches(resolver, $@"new\(NameSetClass\.{c},").Count == 1,
                $"NameSet has not exactly one row for NameSetClass.{c}");
            Assert.True(resolver.Contains($"DeclarationKind.{c}", StringComparison.Ordinal),
                $"NameSet's rows never answer DeclarationKind.{c}");
        }
    }

    /// <summary>A METHOD's name table the store holds (<c>MethodTier</c>, listing step 6b, kb/Work PB5932, PB6275) → the text
    /// <c>MethodTier.Declares</c> asks it by.</summary>
    private static readonly Dictionary<string, string> AskedByMethodNames = new()
    {
        ["DataNames"] = "DataNames.ContainsKey(",              // a method's data-names are its own (§2023:11.7.4 GR5; step 6b's closing slice)
        ["ConditionNames"] = "ConditionNames.ContainsKey(",    // and its condition-names
        ["TypeNames"] = "TypeNames.ContainsKey(",              // a method's type-names are its own (kb/Work PB3192)
        ["CapacityRegisters"] = "CapacityRegisters.ContainsKey(",   // a method's CAPACITY registers are its own (kb/Work PB3165)
        ["IndexNames"] = "IndexNames.Declares(",                     // a method's index-names are its own (§2023:11.7.4 GR5)
        ["Constants"] = "Constants.Declared.ContainsKey(",           // its constant entries (kb/Work PB3164), the method's constant tier
    };

    /// <summary>The method's words the BINDER keeps (kb/Work PB2402: binder working state, never on the model scope) → the
    /// text <c>MethodTier.Declares</c> asks them by: besides the tables, the words its data division defines before any entry
    /// binds (kb/Work PB3192), which its constant tier holds.</summary>
    private static readonly string[] AskedByMethodConstants = ["Constants.OtherWords.Contains("];

    /// <summary>⛔ THE METHOD TIER ASKS EVERY NAME INDEX OF THE METHOD (the kb/Work PB3165 merge-queue bounce). A method
    /// is a source element of its own (§2023:10.5), its names the NEAREST tier a reference in it can reach, so a method's
    /// declaration of a spelling in ANY name class hides the class's constant-name or symbolic-character of it
    /// (§2023:8.4.6.1, §2023:8.4.6.2.1 GR3a). When PB3165 moved a method's CAPACITY registers out of the binder's index into
    /// the method's own register index (since listing step 6b <c>SymbolTable.MethodNames</c>), the binder's hand-written method predicate kept asking the
    /// old index, and <c>conformance-suite/cases/_unassigned/pb3154_half_capacity_register_hides_symbolic.cob</c> displayed the
    /// figurative <c>CCC</c> for the method's own register. Every table of a method is the symbol table's
    /// (<c>MethodTier</c>, found by REFLECTION, so a table added there must be asked by <c>MethodTier.Declares</c> too), the
    /// model scope holds none (listing step 6b's closing slice moved its data-names and condition-names), and THE question,
    /// <c>MethodTiers.Declares</c>, asks the method's tier, its constants and early words among them (kb/Work PB6275).</summary>
    [Fact]
    public void MethodDeclares_AsksEveryMethodNameIndex()
    {
        Assert.Empty(NameIndexFields(typeof(OoMethodDataScope)));

        Assert.Equal(AskedByMethodNames.Keys.Order(StringComparer.Ordinal), NameIndexFields(typeof(MethodTier)).Order(StringComparer.Ordinal));
        string tables = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "MethodTier.cs"));
        var t = Regex.Match(tables, @"public bool Declares\(CobolName word\)\s*\{(?<body>.*?)\n    \}", RegexOptions.Singleline);
        Assert.True(t.Success, "MethodTier.Declares not found in MethodTier.cs");
        foreach (var (index, ask) in AskedByMethodNames)
            Assert.True(t.Groups["body"].Value.Contains(ask, StringComparison.Ordinal),
                $"MethodTier.Declares no longer asks the method's name table '{index}' (expected '{ask}').");
        foreach (string ask in AskedByMethodConstants)
            Assert.True(t.Groups["body"].Value.Contains(ask, StringComparison.Ordinal), $"MethodTier.Declares no longer asks '{ask}'.");

        string tiers = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "MethodTiers.cs"));
        Assert.Contains("internal bool Declares(OoMethodDataScope method, CobolName word) => _tiers.TryGetValue(method, out var tier) && tier.Declares(word);",
            tiers, StringComparison.Ordinal);
    }

    /// <summary>⛔ EVERY SYMBOL-TABLE LOOKUP WITH A METHOD TIER ASKS THE METHOD'S WHOLE DECLARATION (kb/Work PB3165 branch
    /// review R2-1). ISO §2023:11.7.4 GR5 is about the WORD: a method's declaration of a spelling in any name class makes
    /// the object's declaration of it, of any class, "inaccessible to this method" (§2023:8.4.6.1 "even when it is a
    /// different type of user-defined word"). <c>CapacityCandidates</c> asked the method's whole declaration,
    /// but <c>IndexCandidates</c>, <c>TryResolve</c> and <c>TryResolveCondition</c> each asked only their own class's
    /// method index and then fell through to the object's: a method CAPACITY register spelled like an object
    /// index-name was refused as an index in COMPUTE, and a method condition-name let <c>MOVE X</c> read the object's
    /// data-name <c>X</c>. Since kb/Work PB6275 the precedence is ONE lookup, <c>TieredNames&lt;T&gt;.Find</c> (the method's table,
    /// then <c>MethodTiers.Declares</c>, then the element's): it asks the hide, every <see cref="SymbolTable"/> member, in every file
    /// of the table, that opens a method tier (<c>if (scope.Method is { } m)</c>) goes through it, no member of those files asks
    /// <c>MethodTiers.Declares</c> itself, and the six tiered lookups each build one. The
    /// behavioural half is <c>conformance-suite/cases/_unassigned/pb3165_method_capacity_register_scope.cob</c> (SHOWF) and the
    /// three <c>negative/pb3165-method-*-hides-object-*</c> cases.</summary>
    [Fact]
    public void EverySymbolTableMethodTier_AsksTheMethodsWholeDeclaration()
    {
        // Every file of the one store (the lookups moved into its partial files class by class, listing step 6b, kb/Work PB5932, and
        // into its class tables, the decomposition's steps 10 and 11, kb/Work PB6482, PB6483).
        var tiered = Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables"), "*.cs")
            .SelectMany(f => Regex.Matches(File.ReadAllText(f),
                @"^    (?:public|internal|private) [^\r\n]*?\b(?<name>\w+)(?:<\w+>)?\((?<rest>.*?)(?=^    (?:public|internal|private) |\z)",
                RegexOptions.Multiline | RegexOptions.Singleline))
            .Where(m => m.Groups["rest"].Value.Contains("if (scope.Method is { } m)", StringComparison.Ordinal))
            .ToList();
        foreach (var m in tiered)
            Assert.True(m.Groups["rest"].Value.Contains("TieredNames<", StringComparison.Ordinal),
                $"SymbolTable.{m.Groups["name"].Value} opens a method tier but never asks TieredNames<T>.Find: a "
                + "method-local name of the spelling in another name class would not hide the object's (ISO §2023:11.7.4 GR5).");
        string[] files = [.. Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables"), "*.cs")
            .Where(static f => Path.GetFileName(f) is not ("TieredNames.cs" or "MethodTiers.cs")).Select(File.ReadAllText)];
        Assert.DoesNotContain(files, f => f.Split('\n').Any(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)
            && l.Contains("MethodTiers.Declares(", StringComparison.Ordinal)));
        // The six tiered lookups: data-names and condition-names (through Nearest), type-names, index-names, CAPACITY registers and
        // constant-names, each a TieredNames over the one MethodTiers.
        int built = files.Sum(f => Regex.Matches(f, @"new TieredNames<|new\((MethodTiers|tiers), ").Count);
        Assert.True(built >= 6, $"expected the six tiered lookups of SymbolTable to build a TieredNames, found {built}");
        string tiered1 = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "TieredNames.cs"));
        Assert.Contains("return tiers.Declares(method, key) ? (NameTier.Hidden, null) : (NameTier.Element, null);", tiered1, StringComparison.Ordinal);
    }

    /// <summary>⛔ A REPORT SECTION ENTRY TAKES PART IN §2023:8.4.6.2.1 GR3) IN THE ONE NARROWING, NEVER IN A CALLER (kb/Work
    /// PB4196). A report entry is a data-name of the source element that declares its report (§2023:8.4.2.2.3 SR1), so "if the
    /// name is declared in source element B, the item in source element B is the referenced item" ranks it with the data
    /// items: a contained program's report entry <c>PV</c> hides its container's GLOBAL <c>PV</c>. The lookup took a lone
    /// GLOBAL data item without asking, so <c>MOVE PV TO W</c> and <c>FILE STATUS IS PV</c> used another program's data.
    /// <c>SymbolTable.NearestDeclaringData</c> and <c>NearestDeclaringConditions</c> are the narrowings every data-name and
    /// condition-name set goes through (each asks the one resolver of every OTHER class's nearer declaration,
    /// <c>NameSet.NearestInNameSet</c>, kb/Work PB4219, PB5975), so no lookup outside <c>SymbolTable</c> may call the bare
    /// <c>NearestDeclaring</c> (it would skip the entries), and the other-class predicates (<c>NearerNameOfAnotherClassHides</c>
    /// for index-names and capacity registers, <c>DeclaredNearerThan</c> for constants) ask the same resolver. The behavioural
    /// half is the <c>pb4196-*</c> cases of <c>conformance-suite/cases/13.8.6.2.3-Report-Items</c>.</summary>
    [Fact]
    public void ADataNameNarrowing_RanksTheReportEntriesToo()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string symbolTable = Path.GetFullPath(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "SymbolTable.cs"));
        var bare = new[] { root, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}", StringComparison.Ordinal)
                        && !string.Equals(Path.GetFullPath(f), symbolTable, StringComparison.OrdinalIgnoreCase))
            .Where(f => Regex.IsMatch(File.ReadAllText(f), @"(?<![\w])\.NearestDeclaring\("))
            .ToList();
        Assert.True(bare.Count == 0,
            "a lookup outside SymbolTable calls NearestDeclaring directly, skipping the report entries a nearer source element "
            + $"declares (use NearestDeclaringData / NearestDeclaringConditions, ISO §2023:8.4.6.2.1 3) a)): "
            + string.Join(", ", bare.Select(Path.GetFileName)));

        // Every narrowing asks the ONE resolver (kb/Work PB5975), whose ReportEntry arm reads the report entries
        // (TheNameSetResolver_HasAnArmForEveryClass): the data-name and condition-name tiers, the classes resolved before them
        // (index-names, CAPACITY registers) and the inherited names a nearer declaration hides.
        string table = File.ReadAllText(symbolTable);
        AssertBodyAsks(table, @"private List<DataItem> NearestDeclaringData\(", "DeclaredNearerInNameSet(");
        AssertBodyAsks(table, @"private List<DataItem> NearestDeclaringData\(", "NameSetClass.All & ~NameSetClass.DataItem");
        AssertBodyAsks(table, @"private List<Condition88> NearestDeclaringConditions\(", "DeclaredNearerInNameSet(");
        var either = Regex.Match(table, @"internal bool NearerNameOfAnotherClassHides\(.*?;", RegexOptions.Singleline);
        Assert.True(either.Success && either.Value.Contains("DeclaredNearerInNameSet(name, qualifiers, depth, NameSetClass.All & ~own)", StringComparison.Ordinal),
            "NearerNameOfAnotherClassHides no longer asks the one resolver over every class but the asking one.");
        string indexNames = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "IndexNames.cs"));
        AssertBodyAsks(indexNames, @"internal NameCandidates<IndexDeclaration>\? IndexCandidates\(", "nearerHides(");
        Assert.Contains("new IndexNames(Entries, MethodTiers, data.State.Forest, Types, QualifierChains.IndexQualifierChainMatches, NearerNameOfAnotherClassHides)", table, StringComparison.Ordinal);
        string resolver = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "ReferenceResolver.cs"));
        AssertBodyAsks(resolver, @"internal CapacityRef\? CapacityRegisterFor\(", "NearerNameOfAnotherClassHides(");
        // ... and the non-data declarations of one spelling are RANKED by depth (Declarations.OtherThanData), never returned from
        // the first class asked: a farther constant-name, index-name or file-name would beat a nearer condition-name. They are ranked
        // by the SAME resolver in its referenceable view (kb/Work PB6278): one enumeration of the classes and one tie rule, so
        // Declarations keeps no ranking of its own and no second list of the classes to hold in the resolver's arm order.
        string declarations = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "NameTables", "Declarations.cs"));
        var ranked = Regex.Match(declarations, @"public DeclarationFact\? OtherThanData\(.*?\n    \}", RegexOptions.Singleline).Value;
        Assert.Contains("NearestInNameSet(name, qualifiers, dataName ? NameSetClass.IndexName : NameSet.ReferenceableOtherThanData, scope)", ranked);
        Assert.DoesNotMatch(@"return new\(DeclarationKind\.(ConstantName|IndexName|FileName|ConditionName|ReportName|CdName)", ranked);
        Assert.DoesNotContain("Offer(", declarations);
        // The referenceable view reads each class through the lookup a reference takes in its scope (the method tier, §2023:11.7.4 GR5).
        string nameSet = NameSetResolver();
        foreach (var ask in new[] { "IndexCandidates(key, qualifiers, scope)", "ConditionNames.TryResolveCondition(key, scope,", "NameReach.Visible", "referencedIn is null ? NameReach.Qualifier : NameReach.Visible" })
            Assert.True(nameSet.Contains(ask, StringComparison.Ordinal),
                $"NameSet.NearestInNameSet's referenceable view no longer reads '{ask}' (Declarations.OtherThanData's question).");
        // ... and the REVERSE arm (kb/Work PB4432 review R1-1) names the hider from the same resolver. The CAPACITY register has its
        // own one lookup (CapacityRegisterReferenceDriftTests), so the condition lookup asks CapacityRegisterFor of it.
        AssertBodyAsks(declarations, @"public DeclarationFact\? ConditionNameHiddenByNearerNonDataName\(", "NearestInNameSet(", Nested);
        string conditionBinder = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Procedure", "Verbs", "ConditionBinder.cs"));
        AssertBodyAsks(conditionBinder, @"public Condition88\? ConditionOf\(", "CapacityRegisterHides(");

        static void AssertBodyAsks(string text, string signature, string ask, string indent = "    ")
        {
            var m = Regex.Match(text, signature + @".*?\n" + indent + @"\}", RegexOptions.Singleline);
            Assert.True(m.Success, $"{signature} not found");
            Assert.True(m.Value.Contains(ask, StringComparison.Ordinal),
                $"{signature} no longer asks {ask}: a nearer declaration of another name class would stop hiding the farther name.");
        }
    }
}
