// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHAT A MODULE PUBLISHES IS WHAT THE CODEC WROTE (ISO §2023:8.13; DESIGN-external-repository §6.2, §7.4, §9.1, §17.2, §17.3,
/// §17.7). §2023:8.13 stores each source unit's signature — "the description of the parameters of the source unit,
/// if any, and the manner of receiving parameters (by reference or by value) and whether they are optional or not", the
/// returning item, the entry convention, DECIMAL-POINT IS COMMA, the currency symbols — and "The implementor shall provide a
/// mechanism that allows the user to specify whether to update the external repository when a compilation unit is compiled".
/// A module built with <c>--repository-update on</c> (the default) therefore carries, through
/// <c>RepositoryAttributes</c> (spelled by <see cref="RepositoryAttributeText"/>), a record that <see cref="RepositoryReader"/> reads back EQUAL to
/// <see cref="RepositoryCodec.Of(BoundUnit, DataBinder)"/> of every unit it publishes (a record is a value, so equality is every field); with
/// <c>off</c> it carries none and the reader says so. §2023:6.2's encoding rules are pinned by fixtures that hold each structured
/// value and lack it, and every refusal of §2023:15.3 is a typed outcome.
/// </summary>
public sealed class RepositoryReaderTests : WiseOwlCobolTestBase
{
    [Fact]
    public void ACompiledModule_ReadsBack_EveryPublishedUnitsRecord_EqualToTheCodecsOf()
    {
        var (dll, comp, generated) = CompileFixture(repositoryUpdate: true);
        var expected = comp.EntryUnits.Select(u => RepositoryCodecTests.RecordOf(comp, u)).ToList();
        Assert.Equal(3, expected.Count);   // PRTA (a prototype the group does not define), RTONE, RTTWO

        using RepositoryIndex index = RepositoryIndex.Open(dll).Index!;
        Assert.True(index.HasSignatures);
        var outcome = RepositoryReader.Read(index);
        Assert.True(outcome.Failure == RepositoryReadFailure.None, outcome.Detail);
        Assert.Equal(expected, outcome.Records);

        // Each decoded record still answers as the unit does (§2023:6.3's invariant), so the published record is the unit's.
        foreach (var record in outcome.Records)
        {
            var decoded = RepositoryCodec.Decode(record);
            var unit = comp.Units.Single(u => u.Parent is null && u.Name == record.Name);
            Assert.True(PrototypeSignatures.Same(new CalleeSignature(unit.Data.Linkage.Formals, unit.Data.Linkage.Returning), decoded.Signature),
                $"{record.Name}: the record read from the module is not the unit's signature");
        }

        // §17.3: each host entry's parameter and return types are HostSurface.TypeOf of the DECODED descriptions.
        var tree = CSharpSyntaxTree.ParseText(File.ReadAllText(generated));
        foreach (var record in outcome.Records)
        {
            var decoded = RepositoryCodec.Decode(record);
            var entry = tree.GetRoot().DescendantNodes().OfType<ClassDeclarationSyntax>()
                .Single(c => c.AttributeLists.SelectMany(l => l.Attributes).Any(a => a.Name.ToString().EndsWith("CobolUnitAttribute", StringComparison.Ordinal)
                    && a.ArgumentList!.Arguments[2].Expression.ToString() == SymbolDisplay.FormatLiteral(record.ExternalizedName, quote: true)));
            var call = entry.Members.OfType<MethodDeclarationSyntax>().Single(m => m.Identifier.Text == "Call");
            Assert.Equal(decoded.Formals.Count, call.ParameterList.Parameters.Count);
            for (int i = 0; i < decoded.Formals.Count; i++)
                AssertHostType(HostSurface.TypeOf(decoded.Formals[i].Item), call.ParameterList.Parameters[i].Type!.ToString().TrimEnd('?'), $"{record.Name} formal {i}");
            if (decoded.Returning is { } returning) AssertHostType(HostSurface.TypeOf(returning), call.ReturnType.ToString(), $"{record.Name} RETURNING");
            else Assert.Equal("void", call.ReturnType.ToString());
        }
    }

    /// <summary>A class's and an interface's records (ISO §2023:8.13 "the object properties of the source unit" and "the methods
    /// contained in the source unit"; §2023:6.2 "Anchoring"): what the module carries — the facts on the class's type, the
    /// methods on the CLR methods that implement them, the factory's on its own type — reads back equal to the codec's, in the
    /// index's order (interfaces, classes, host entries).</summary>
    [Fact]
    public void ACompiledClassAndInterface_ReadBack_EqualToTheCodecsOf()
    {
        var (dll, comp, _) = CompileFixture(repositoryUpdate: true, source: RepositoryCodecTests.OoSource);
        var expected = RepositoryCodecTests.OoRecordsOf(comp).Select(r => r.Record)
            .Concat(comp.EntryUnits.Select(u => RepositoryCodecTests.RecordOf(comp, u))).ToList();
        Assert.Equal([RepositoryUnitKind.Interface, RepositoryUnitKind.Class, RepositoryUnitKind.Program], expected.Select(r => r.Kind));

        using RepositoryIndex index = RepositoryIndex.Open(dll).Index!;
        var outcome = RepositoryReader.Read(index);
        Assert.True(outcome.Failure == RepositoryReadFailure.None, outcome.Detail);
        Assert.Equal(expected, outcome.Records);

        // Each decoded method still answers as the bound method does (§2023:6.3's invariant).
        foreach (var (record, methods) in RepositoryCodecTests.OoRecordsOf(comp))
        {
            var decoded = RepositoryCodec.Decode(outcome.Records.Single(r => r.Kind == record.Kind && r.Name == record.Name));
            for (int i = 0; i < methods.Count; i++)
                Assert.True(PrototypeSignatures.Same(new CalleeSignature([.. methods[i].Binding!.Formals.Select(f =>
                        new LinkageFormal(f.Item, f.Position, f.ParamName, CarrierResident: true, ByValue: f.ByValue, Optional: f.Optional))],
                    methods[i].Binding!.Returning), decoded.Methods[i].Signature), $"{record.Name} {methods[i].SourceName}: the method read from the module is not the method's signature");
        }

        var (offDll, _, _) = CompileFixture(repositoryUpdate: false, source: RepositoryCodecTests.OoSource, subdirectory: "off");
        using RepositoryIndex off = RepositoryIndex.Open(offDll).Index!;
        Assert.Equal(expected.Select(r => new RepositoryUnitRow(r.Kind, r.ExternalizedName, r.Name)), off.Units);
        Assert.Equal(RepositoryReadFailure.NoSignatures, RepositoryReader.Read(off).Failure);
        var md = off.Metadata;
        var schema = md.CustomAttributes.Select(h => RepositoryIndex.SchemaAttributeName(md, md.GetCustomAttribute(h))).OfType<string>().ToHashSet();
        Assert.Equal(new HashSet<string> { nameof(CobolRepositoryAttribute), nameof(CobolUnitAttribute) }, schema);
    }

    [Fact]
    public void WithRepositoryUpdateOff_TheModuleCarriesNoSignature_AndTheReaderSaysSo()
    {
        var (dll, _, _) = CompileFixture(repositoryUpdate: false);
        using RepositoryIndex index = RepositoryIndex.Open(dll).Index!;
        Assert.False(index.HasSignatures);
        Assert.Equal(3, index.Units.Count);   // the index and the unit identities stay (§2023:7.1): the group is locatable by name
        Assert.Equal(RepositoryReadFailure.NoSignatures, RepositoryReader.Read(index).Failure);
        var md = index.Metadata;
        var schema = md.CustomAttributes.Select(h => RepositoryIndex.SchemaAttributeName(md, md.GetCustomAttribute(h))).OfType<string>().ToHashSet();
        Assert.Equal(new HashSet<string> { nameof(CobolRepositoryAttribute), nameof(CobolUnitAttribute) }, schema);
    }

    /// <summary>§17.7: two compiles of one group are byte-identical, signature attributes included.</summary>
    [Fact]
    public void TwoCompilesOfOneGroup_WriteByteIdenticalModules()
    {
        var (first, _, _) = CompileFixture(repositoryUpdate: true, subdirectory: "one");
        var (second, _, _) = CompileFixture(repositoryUpdate: true, subdirectory: "two");
        Assert.True(File.ReadAllBytes(first).AsSpan().SequenceEqual(File.ReadAllBytes(second)), "two compiles of one group differ");
    }

    // ── §2023:6.2 rules 2 and 3: each structured value with it and without it ───────────────────────────────────────────────

    public static TheoryData<string> EncodingFixtures => [.. Fixtures.Keys];

    [Theory]
    [MemberData(nameof(EncodingFixtures))]
    public void AStructuredValue_WithItAndWithoutIt_RoundTripsThroughMetadata(string fixture)
    {
        var record = Fixtures[fixture];
        Assert.Equal([record], ReadLibrary([record]));
    }

    private static DescriptionRecord Elementary(PicRecord pic) => new(1, "E", null, null, null, false, false, RepositorySynchronized.None,
        false, false, false, false, false, 0, null, null, false, false, false, false, false, false, null, RepositoryGroupUsage.None, pic,
        RecordList<DescriptionRecord>.Empty);

    private static readonly PicRecord Numeric = new(RepositoryCategory.Numeric, RepositoryUsage.Display, 5, 5, 2, true, NumericSign.TrailingOverpunch,
        false, null, null, null, null, false, false, false, null, null, null, false, null, null, null, null, ObjectReferenceKind.None, null,
        null, false, false, false);

    private static RepositoryRecord Unit(string name, DescriptionRecord description) => new(RepositoryUnitKind.Program, name, name, "COBOL",
        false, RecordList<CurrencyRecord>.Empty, RecordList<RaisingRecord>.Empty,
        new([new FormalRecord(0, "E", PassingMode.Reference, false, description)]), null,
        RecordList<DescriptionRecord>.Empty, RecordList<StructureRecord>.Empty, RecordList<PrototypeRecord>.Empty);

    internal static readonly Dictionary<string, RepositoryRecord> Fixtures = new()
    {
        ["plain"] = Unit("PLAIN", Elementary(Numeric)),
        // A PICTURE clause identity whose DECIMAL-POINT IS COMMA state is null, and one whose state is false (presence, not value).
        ["clause, null comma"] = Unit("CLN", Elementary(Numeric with { Clause = new PictureClauseRecord("S999V99", null, null, null) })),
        ["clause, false comma"] = Unit("CLF", Elementary(Numeric with { Clause = new PictureClauseRecord("S999V99", "EUR", false, "x") })),
        // A format-2 picture for the current locale (no external identification) and for a named one.
        ["locale, current"] = Unit("LCC", Elementary(Numeric with { LocaleEdit = new LocaleEditRecord(null, null, false, 7, "9(5)V99") })),
        ["locale, named"] = Unit("LCN", Elementary(Numeric with { LocaleEdit = new LocaleEditRecord("L1", "en_US", true, 0, "9(5)") })),
        // EditingRules empty (a present empty list) and non-empty; DigitPositions 0 (present) and null.
        ["rules, empty"] = Unit("RLE", Elementary(Numeric with { EditingRules = RecordList<EditRuleRecord>.Empty, DigitPositions = 0 })),
        ["rules, two"] = Unit("RLT", Elementary(Numeric with { EditingRules = new([new EditRuleRecord('+', "-", "+", true, false),
            new EditRuleRecord('\'', "", "\"", false, true)]) })),
        // OCCURS with every phrase, and a zero count; a currency class of value 0 (present).
        ["table"] = Unit("TBL", Elementary(Numeric) with { Occurs = 0, Table = new OccursRecord(0, 4, "<outside>", null, true, "CAP", 0, 9, true, RecordList<int>.Empty) }),
        // A COBOL-2002 DEPENDING ON object written with subscripts: the occurrence is part of its identity.
        ["table, subscripted object"] = Unit("TBS", Elementary(Numeric) with { Occurs = 0, Table = new OccursRecord(1, 5, "CNT", 0, false, null, null, null, false, new([2, 1])) }),
        ["currency class 0"] = Unit("CUR", Elementary(Numeric with { CurrencyString = "", CurrencyClass = RepositoryLiteralClass.Alphanumeric })),
        // The unit facts: currencies, RAISING, DECIMAL-POINT IS COMMA, and an OPTIONAL BY VALUE formal with a RETURNING item.
        ["unit facts"] = Unit("UNF", Elementary(Numeric)) with
        {
            DecimalPointIsComma = true,
            Currencies = new([new CurrencyRecord('$', "$", RepositoryLiteralClass.Alphanumeric), new CurrencyRecord('U', "EUR", RepositoryLiteralClass.National)]),
            Raising = new([new RaisingRecord(RepositoryRaisingKind.ExceptionName, "EC-SIZE", false), new RaisingRecord(RepositoryRaisingKind.ObjectClass, "K", true)]),
            Formals = new([new FormalRecord(0, "E", PassingMode.Value, true, Elementary(Numeric))]),
            Returning = Elementary(Numeric),
        },
    };

    // ── §2023:15.3: what the reader refuses ─────────────────────────────────────────────────────────────────────────────

    [Theory]
    [InlineData("EditRuleChar1 = new char[] { 'a' }, EditRuleNeg = new string[] { }, EditRulePos = new string[] { \"\" }, EditRuleSimpleInsertion = new bool[] { true }, EditRuleFloating = new bool[] { false }", "EditRule")]
    [InlineData("EditRuleChar1 = new char[] { 'a' }", "EditRule")]
    [InlineData("Usage = (global::WiseOwl.Cobol.Runtime.Repository.RepositoryUsage)999", "no member of RepositoryUsage")]
    public void AnEntryTheRendererCannotHaveWritten_IsMalformed(string extraArguments, string detail)
    {
        string source = Header("BAD") + "[" + A("CobolUnit") + "(" + Kind + ", \"BAD\", \"BAD\", EntryConvention = \"COBOL\")] public static class Bad { "
            + "public static void Call([" + A("CobolFormal") + "(0, \"E\")][" + A("CobolDescription")
            + "(0, -1, Level = 1, Category = global::WiseOwl.Cobol.Runtime.Repository.RepositoryCategory.Numeric, SignKind = \"TrailingOverpunch\", "
            + extraArguments + ")] object e) { } }";
        var outcome = Read(source);
        Assert.Equal(RepositoryReadFailure.Malformed, outcome.Failure);
        Assert.Contains(detail, outcome.Detail, StringComparison.Ordinal);
    }

    /// <summary>An elementary entry's sign is the name of a <c>NumericSign</c> member: an entry that states none, one that names no
    /// member, and one that writes a member's number or another case of its name are each malformed, never an entry whose sign
    /// matches no screen.</summary>
    [Theory]
    [InlineData("", "states no SignKind")]
    [InlineData(", SignKind = \"Bogus\"", "SignKind 'Bogus' is no member of NumericSign")]
    [InlineData(", SignKind = \"trailingoverpunch\"", "SignKind 'trailingoverpunch' is no member of NumericSign")]
    [InlineData(", SignKind = \"1\"", "SignKind '1' is no member of NumericSign")]
    public void AnElementaryEntryWithoutASignTheReaderKnows_IsMalformed(string signKind, string detail)
    {
        string source = Header("BAD") + "[" + A("CobolUnit") + "(" + Kind + ", \"BAD\", \"BAD\", EntryConvention = \"COBOL\")] public static class Bad { "
            + "public static void Call([" + A("CobolFormal") + "(0, \"E\")][" + A("CobolDescription")
            + "(0, -1, Level = 1, Category = global::WiseOwl.Cobol.Runtime.Repository.RepositoryCategory.Numeric" + signKind + ")] object e) { } }";
        var outcome = Read(source);
        Assert.Equal(RepositoryReadFailure.Malformed, outcome.Failure);
        Assert.Contains(detail, outcome.Detail, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData("(0, -1, Level = 1)][" + "@D" + "(0, 0, Level = 5)", "do not form one tree")]   // two roots at ordinal 0
    [InlineData("(1, -1, Level = 1)", "do not form one tree")]                                  // no ordinal 0
    [InlineData("(0, -1, Level = 1)][" + "@D" + "(1, 1, Level = 5)", "do not form one tree")]   // a parent that does not precede it
    public void ADescriptionWhoseOrdinalsAreNoTree_IsMalformed(string entries, string detail)
    {
        string source = Header("BAD") + "[" + A("CobolUnit") + "(" + Kind + ", \"BAD\", \"BAD\", EntryConvention = \"COBOL\")] public static class Bad { "
            + "public static void Call([" + A("CobolFormal") + "(0, \"E\")][" + A("CobolDescription") + entries.Replace("@D", A("CobolDescription"), StringComparison.Ordinal)
            + "] object e) { } }";
        var outcome = Read(source);
        Assert.Equal(RepositoryReadFailure.Malformed, outcome.Failure);
        Assert.Contains(detail, outcome.Detail, StringComparison.Ordinal);
    }

    [Fact]
    public void AUnitTheIndexDoesNotList_ATwiceUsedPosition_AndAnotherSchema_AreTypedOutcomes()
    {
        string unit(string name, string parameters) => "[" + A("CobolUnit") + "(" + Kind + $", \"{name}\", \"{name}\", EntryConvention = \"COBOL\")] public static class C{name} {{ public static void Call({parameters}) {{ }} }}";
        string formal(int position) => "[" + A("CobolFormal") + $"({position}, \"E\")][" + A("CobolDescription") + "(0, -1, Level = 1)] object e" + position;

        var unlisted = Read(Header("A") + unit("A", "") + unit("B", ""));
        Assert.Equal(RepositoryReadFailure.Malformed, unlisted.Failure);
        Assert.Contains("not listed by the index", unlisted.Detail, StringComparison.Ordinal);

        var missing = Read(Header("A", "B") + unit("A", ""));
        Assert.Equal(RepositoryReadFailure.Malformed, missing.Failure);
        Assert.Contains("has no unit record", missing.Detail, StringComparison.Ordinal);

        var twice = Read(Header("A") + unit("A", formal(0) + ", " + formal(0).Replace("e0", "f0", StringComparison.Ordinal)));
        Assert.Equal(RepositoryReadFailure.Malformed, twice.Failure);
        Assert.Contains("two formals at position 0", twice.Detail, StringComparison.Ordinal);

        var undescribed = Read(Header("A") + unit("A", "[" + A("CobolFormal") + "(0, \"E\")] object e"));
        Assert.Equal(RepositoryReadFailure.Malformed, undescribed.Failure);

        string otherSchema = Header("A").Replace($"({CobolRepositoryAttribute.CurrentSchemaVersion},", "(1,", StringComparison.Ordinal);
        Assert.Equal(RepositoryReadFailure.OtherSchemaVersion, Read(otherSchema + unit("A", "")).Failure);
    }

    /// <summary>§2023:15.3 for the OO records: a class whose unit names no factory type, a factory type the module does not hold, a
    /// method on the factory type that does not say it is a factory method, a formal on a CLR method that carries no
    /// <see cref="CobolMethodAttribute"/>, and a class of fewer than two superclasses that names an emitted base (schema 4: only a class of several superclasses derives from a class other than its first, and the importer would look for a
    /// copied method's body in a type the class does not derive from) are each malformed. An emitted base that is no class of the
    /// lineage is the importer's to refuse, once the lineage is complete.</summary>
    [Theory]
    [InlineData("", "public static class C { }", "names no factory type")]
    [InlineData(", FactoryType = \"F\"", "public static class C { }", "not in the module")]
    [InlineData(", FactoryType = \"F\"", "public static class C { } public static class F { [@M(\"N\", \"N\")] public static void N() { } }", "a factory method")]
    [InlineData(", FactoryType = \"F\"", "public static class C { public static void N([@F(0, \"E\")][@D(0, -1, Level = 1)] object e) { } } public static class F { }", "no [CobolMethod]")]
    [InlineData(", FactoryType = \"F\", Superclasses = new[] { \"P\" }, EmittedBase = \"Z\"", "public static class C { } public static class F { }", "derives from 'Z', but it inherits one class")]
    [InlineData(", FactoryType = \"F\", EmittedBase = \"Z\"", "public static class C { } public static class F { }", "derives from 'Z', but it inherits no class")]
    public void AClassRecordTheRendererCannotHaveWritten_IsMalformed(string unitArguments, string types, string detail)
    {
        string source = RepositoryAttributeText.ModuleRecord("R", [new RepositoryUnitRow(RepositoryUnitKind.Class, "C", "C")], 2023, hasSignatures: true) + "\n"
            + "[" + A("CobolUnit") + "(global::WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Class, \"C\", \"C\", EntryConvention = \"COBOL\"" + unitArguments + ")] "
            + types.Replace("@M", A("CobolMethod"), StringComparison.Ordinal).Replace("@F", A("CobolFormal"), StringComparison.Ordinal)
                .Replace("@D", A("CobolDescription"), StringComparison.Ordinal);
        var outcome = Read(source);
        Assert.Equal(RepositoryReadFailure.Malformed, outcome.Failure);
        Assert.Contains(detail, outcome.Detail, StringComparison.Ordinal);
    }

    /// <summary>The converse of the emitted-base refusal above: a class record of several superclasses whose emitted base is one of
    /// them (here the second, the class carrying the first as a copy) or an ancestor the record does not name (BASE, reached through
    /// a superclass) reads, and the record carries that base.</summary>
    [Theory]
    [InlineData("Q")]
    [InlineData("BASE")]
    public void AClassRecordOfSeveralSuperclassesWithAnEmittedBase_Reads(string emittedBase)
    {
        string source = RepositoryAttributeText.ModuleRecord("R", [new RepositoryUnitRow(RepositoryUnitKind.Class, "C", "C")], 2023, hasSignatures: true) + "\n"
            + "[" + A("CobolUnit") + "(global::WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Class, \"C\", \"C\", EntryConvention = \"COBOL\", "
            + "FactoryType = \"F\", Superclasses = new[] { \"P\", \"Q\" }, EmittedBase = \"" + emittedBase + "\")] public static class C { } public static class F { }";
        var outcome = Read(source);
        Assert.True(outcome.Failure == RepositoryReadFailure.None, outcome.Detail);
        var record = Assert.Single(outcome.Records).Class!;
        Assert.Equal(["P", "Q"], record.Superclasses);
        Assert.Equal(emittedBase, record.EmittedBase);
    }

    // ── helpers ───────────────────────────────────────────────────────────────────────────────────────────────────

    private const string Kind = "global::WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Program";

    private static string A(string attribute) => $"global::WiseOwl.Cobol.Runtime.Repository.{attribute}Attribute";

    private static string Header(params string[] programs) =>
        RepositoryAttributeText.ModuleRecord("R", [.. programs.Select(p => new RepositoryUnitRow(RepositoryUnitKind.Program, p, p))], 2023, hasSignatures: true) + "\n";

    private static RepositoryReadOutcome Read(string source)
    {
        using RepositoryIndex index = RepositoryIndex.Open(new MemoryStream(RepositoryIndexTests.Compile(source))).Index!;
        return RepositoryReader.Read(index);
    }

    /// <summary>A class that is not FINAL carries its definition when its module is compiled with <c>--repository-definitions on</c>, and
    /// only then (docs/OO_DESIGN.md, "A copy of an imported class", R1): <c>[CobolDefinition]</c> on the class's
    /// type reads back as <see cref="ClassRecord.Definition"/>, its text from its IDENTIFICATION DIVISION header to the end marker, a resolution for each
    /// specifier of its REPOSITORY paragraph (ISO §2023:12.3.8.4 GR2: the externalized name it stands for) and the compile state at its
    /// first line. The interface carries none: only a class is copied.</summary>
    [Fact]
    public void AClassThatIsNotFinal_CarriesItsDefinition_OnlyUnderRepositoryDefinitionsOn()
    {
        var (dll, result) = CompileDefinitions(RepositoryCodecTests.OoSource, definitions: true, "on");
        Assert.DoesNotContain(result.Diagnostics.Warnings(), w => w.ToString().Contains(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.RepositoryDefinitionWithheld.Code, StringComparison.Ordinal));
        using (RepositoryIndex index = RepositoryIndex.Open(dll).Index!)
        {
            var outcome = RepositoryReader.Read(index);
            Assert.True(outcome.Failure == RepositoryReadFailure.None, outcome.Detail);
            Assert.Null(outcome.Records.Single(r => r.Kind == RepositoryUnitKind.Interface).Class!.Definition);
            var definition = outcome.Records.Single(r => r.Kind == RepositoryUnitKind.Class).Class!.Definition;
            Assert.NotNull(definition);
            Assert.StartsWith("IDENTIFICATION DIVISION. CLASS-ID. ROC AS \"RO-CLASS\" INHERITS FROM BASE.", definition.Source, StringComparison.Ordinal);
            Assert.EndsWith("END CLASS ROC.", definition.Source, StringComparison.Ordinal);
            Assert.Contains("COMPUTE LK-R = LK-N * 2.", definition.Source, StringComparison.Ordinal);
            Assert.Equal([("BASE", false, "WiseOwl.Cobol.Runtime.BASE"), ("ROI", true, "ROI")], definition.Resolutions.Select(r => (r.Word, r.IsInterface, r.Identity)));
            Assert.Equal(2023, definition.State.Edition);
        }

        var (offDll, _) = CompileDefinitions(RepositoryCodecTests.OoSource, definitions: false, "off");
        using RepositoryIndex off = RepositoryIndex.Open(offDll).Index!;
        var offOutcome = RepositoryReader.Read(off);
        Assert.True(offOutcome.Failure == RepositoryReadFailure.None, offOutcome.Detail);
        Assert.Null(offOutcome.Records.Single(r => r.Kind == RepositoryUnitKind.Class).Class!.Definition);
    }

    /// <summary>A carried definition states ONE compile state, at its first line, and its text holds no directive line: a directive written
    /// inside the class that changes the state (here <c>&gt;&gt;DEFINE</c> and <c>&gt;&gt;TURN</c>) withholds the definition with warning
    /// COBOL9437, and the class is published as without the option. A FINAL class carries none (§2023:11.3.4 GR3: no class inherits it).
    /// <c>&gt;&gt;LEAP-SECOND</c> never reaches this rule: §2023:7.3.17.3 SR1 "The LEAP-SECOND directive shall not be specified within a
    /// compilation unit", so inside a class it is refused (<see cref="ALeapSecondDirectiveInsideAClass_IsRefused_NotWithheld"/>).</summary>
    [Theory]
    [InlineData(">>DEFINE PB6969X AS 7")]
    [InlineData(">>TURN EC-ARGUMENT-FUNCTION CHECKING ON")]
    public void ADirectiveInsideTheDefinition_WithholdsIt_WithCOBOL9437(string directive)
    {
        string source = $"""
               IDENTIFICATION DIVISION.
               CLASS-ID. RWD INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE.
               IDENTIFICATION DIVISION.
               OBJECT.
               PROCEDURE DIVISION.
               METHOD-ID. M1.
               PROCEDURE DIVISION.
                   DISPLAY "M1".
               END METHOD M1.
               {directive}
               METHOD-ID. M2.
               PROCEDURE DIVISION.
                   DISPLAY "M2".
               END METHOD M2.
               END OBJECT.
               END CLASS RWD.

               IDENTIFICATION DIVISION.
               CLASS-ID. RWF IS FINAL INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE.
               END CLASS RWF.
               """;
        var (dll, result) = CompileDefinitions(source, definitions: true, "withheld");
        var warning = Assert.Single(result.Diagnostics.Warnings(), w => w.ToString().Contains(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.RepositoryDefinitionWithheld.Code, StringComparison.Ordinal));
        Assert.Contains("class 'RWD'", warning.Message, StringComparison.Ordinal);
        using RepositoryIndex index = RepositoryIndex.Open(dll).Index!;
        var outcome = RepositoryReader.Read(index);
        Assert.True(outcome.Failure == RepositoryReadFailure.None, outcome.Detail);
        Assert.All(outcome.Records.Where(r => r.Kind == RepositoryUnitKind.Class), r => Assert.Null(r.Class!.Definition));
        Assert.True(outcome.Records.Single(r => r.Name == "RWD").Class!.Carried);
        Assert.False(outcome.Records.Single(r => r.Name == "RWF").Class!.Carried);
    }

    /// <summary>§2023:7.3.17.3 SR1 "The LEAP-SECOND directive shall not be specified within a compilation unit": a class is one, so the
    /// directive inside it is refused (COBOL2652) whether or not the class's definition is carried; no carried definition need record it.</summary>
    [Fact]
    public void ALeapSecondDirectiveInsideAClass_IsRefused_NotWithheld()
    {
        string dir = Path.Combine(TempDir, "leap");
        Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, "rlgroup.cob");
        File.WriteAllText(path, """
               IDENTIFICATION DIVISION.
               CLASS-ID. RWL INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE.
               >>LEAP-SECOND ON
               END CLASS RWL.
               """);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Latest, Path.Combine(dir, "rlgroup.dll"),
            SourceFormat: TestSourceFormat.Inline, RepositoryUpdate: true, RepositoryDefinitions: true), new RoslynBackend());
        Assert.False(result.Success);
        Assert.Contains(result.Diagnostics.Errors(), e => e.Code == "COBOL2652");
        Assert.DoesNotContain(result.Diagnostics.Warnings(), w => w.ToString().Contains(WiseOwl.Cobol.Editions.Diagnostics.DiagnosticCatalog.RepositoryDefinitionWithheld.Code, StringComparison.Ordinal));
    }

    private (string Dll, CompilerDriver.Result Result) CompileDefinitions(string source, bool definitions, string subdirectory)
    {
        string dir = Path.Combine(TempDir, subdirectory);
        Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, "rdgroup.cob"), dll = Path.Combine(dir, "rdgroup.dll");
        File.WriteAllText(path, source);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Latest, dll, SourceFormat: TestSourceFormat.Inline,
            RepositoryUpdate: true, RepositoryDefinitions: definitions), new RoslynBackend());
        Assert.True(result.Success, $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        return (dll, result);
    }

    /// <summary>Compile one of the codec's fixture groups (<see cref="RepositoryCodecTests.Source"/> unless
    /// <paramref name="source"/> names another) to a module; returns the module, the group bound as the compile bound it, and
    /// the generated C#.</summary>
    private (string Dll, BoundCompilation Comp, string Generated) CompileFixture(bool repositoryUpdate, string subdirectory = "",
        string source = RepositoryCodecTests.Source)
    {
        string dir = Path.Combine(TempDir, subdirectory);
        Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, "rtgroup.cob"), dll = Path.Combine(dir, "rtgroup.dll");
        File.WriteAllText(path, source);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Latest, dll, SourceFormat: TestSourceFormat.Inline,
            RepositoryUpdate: repositoryUpdate), new RoslynBackend());
        Assert.True(result.Success, $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        return (dll, RepositoryCodecTests.BindFile(path, 2023, TestSourceFormat.Inline), result.GeneratedSourcePath!);
    }

    private static void AssertHostType(HostType type, string emitted, string at)
    {
        // an OPTIONAL value formal prints as its Nullable<T> (the entry is a node, kb/Work PB6912), the description's host type as T
        if (emitted.StartsWith("global::System.Nullable<", StringComparison.Ordinal)) emitted = emitted["global::System.Nullable<".Length..^1];
        if (type.Carrier is { } carrier) Assert.True(CSharpTypeText.Of(CarrierTypes.Of(carrier)) == emitted, $"{at}: the entry types it {emitted}, HostSurface.TypeOf of the decoded description {carrier}");
        else if (type.Kind is HostTypeKind.Dec) Assert.Equal(nameof(CobolDec), emitted);
        else Assert.True(type.Kind is HostTypeKind.Group && emitted.EndsWith("_Record", StringComparison.Ordinal),
            $"{at}: a group's entry type is its published record, not {emitted}");
    }

    /// <summary>The records of <paramref name="records"/> rendered by <see cref="RepositoryAttributeText"/> into ONE library
    /// — a program's on a class of its own, its formals on a <c>Call</c>'s parameters and its returning item on the return
    /// value, as a host entry carries them; a class's on a class with each object method a method of it and each factory
    /// method one of the factory type the record names; an interface's on an interface (§2023:6.2 "Anchoring") — compiled by Roslyn
    /// and read back by <see cref="RepositoryReader"/>. Two records may not share a kind and externalized name (one module, one
    /// unit per name).</summary>
    internal static IReadOnlyList<RepositoryRecord> ReadLibrary(IReadOnlyList<RepositoryRecord> records)
    {
        var source = new StringBuilder();
        source.AppendLine("using WiseOwl.Cobol.Runtime;");   // as every emitted module imports it, so the printer names its types simply (CSharpTypeText)
        source.AppendLine(RepositoryAttributeText.ModuleRecord("R",
            [.. records.Select(r => new RepositoryUnitRow(r.Kind, r.ExternalizedName, r.Name))], 2023, hasSignatures: true));
        for (int n = 0; n < records.Count; n++)
        {
            var r = records[n];
            source.AppendLine(RepositoryAttributeText.UnitRecord(r.Kind, r.Name, r.ExternalizedName, r));
            foreach (string attribute in RepositoryAttributeText.TableRecords(r)) source.AppendLine(attribute);
            if (r.Class is { } c)
            {
                AppendType(source, c, r.Kind is RepositoryUnitKind.Interface ? $"public interface {c.ClrName}" : $"public class {c.ClrName}", factory: false);
                if (c.FactoryType is { } factoryType) AppendType(source, c, $"public class {factoryType}", factory: true);
                continue;
            }
            source.Append("public static class U").Append(n).AppendLine(" {");
            if (r.Returning is { } returning) source.AppendLine(RepositoryAttributeText.ReturningRecord(returning));
            source.Append(r.Returning is null ? "public static void Call(" : "public static object Call(")
                .Append(string.Join(", ", r.Formals.Select((f, i) => RepositoryAttributeText.FormalRecord(f) + " object p" + i)))
                .AppendLine(r.Returning is null ? ") { } }" : ") => null!; }");
        }
        using RepositoryIndex index = RepositoryIndex.Open(new MemoryStream(RepositoryIndexTests.Compile(source.ToString()))).Index!;
        var outcome = RepositoryReader.Read(index);
        Assert.True(outcome.Failure == RepositoryReadFailure.None, $"{outcome.Failure}: {outcome.Detail}");
        return outcome.Records;

        // One half of a class (or an interface): its properties on the type, each of its methods a CLR method of the record's
        // CLR name whose parameters carry the formals and whose return value carries the RETURNING item.
        static void AppendType(StringBuilder source, ClassRecord c, string declaration, bool factory)
        {
            foreach (string attribute in RepositoryAttributeText.PropertyRecords(c, factory)) source.AppendLine(attribute);
            source.Append(declaration).AppendLine(" {");
            foreach (var m in c.Methods.Where(m => m.IsFactory == factory))
            {
                source.AppendLine(RepositoryAttributeText.MethodRecord(m));
                if (m.Returning is { } returning) source.AppendLine(RepositoryAttributeText.ReturningRecord(returning));
                source.Append(declaration.Contains("interface", StringComparison.Ordinal) ? "" : "public ")
                    .Append(m.Returning is null ? "void " : "object ").Append(m.ClrName).Append('(')
                    .Append(string.Join(", ", m.Formals.Select((f, i) => RepositoryAttributeText.FormalRecord(f) + " object p" + i)))
                    .AppendLine(declaration.Contains("interface", StringComparison.Ordinal) ? ");" : m.Returning is null ? ") { }" : ") => null!;");
            }
            source.AppendLine("}");
        }
    }
}
