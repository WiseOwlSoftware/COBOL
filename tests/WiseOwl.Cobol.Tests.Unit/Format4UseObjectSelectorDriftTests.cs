// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The invariants that keep ISO/IEC 1989:2023 §2023:14.9.49.4 GR14 true as the OO emitter
/// grows: <b>each of the Format-4 USE selector's two passes covers EVERY C# type the backend emits for the name
/// that pass's operand alternative wrote, and the class pass precedes the interface pass.</b>
///
/// <para><b>Why the census facts exist.</b> GR14 a) names both object kinds in ONE clause — the exception object
/// "is a factory object or instance object of object-class-name-1 or of a subclass of object-class-name-1" — but
/// a COBOL class is emitted as TWO DISJOINT C# hierarchies: the instance class (rooted at its base's instance
/// class) and the sibling <c>__FACTORY_…</c> singleton (rooted at its base's factory class). The generated
/// <c>__EcObjDispatch</c> tested only the INSTANCE name, so every factory exception object selected NO
/// declarative — silently: nothing ran and nothing said so. One COBOL class-name is a SET of emitted C# types,
/// and <see cref="OoClassSymbol.ReferenceClrNames"/> is the ONE place that says which a reference to it, this selector among them, tests. The
/// interface alternative has the SAME shape and its own census,
/// <see cref="OoInterfaceSymbol.ImplementedClrNames"/>, which measures ONE today — a COBOL
/// INTERFACE-ID emits exactly one C# interface, carried by BOTH emitted halves of an implementing class — and
/// is measured here rather than assumed, so an interface that ever grows a second emitted half fails at the
/// census instead of silently narrowing a user's declarative selection.</para>
///
/// <para><b>Why the ORDER fact exists.</b> GR14 is a TWO-PASS rule: every object-class-name-1 entry in source
/// order, and only "otherwise, all of the USE statements in the source element are analyzed again" for the
/// interface-name-1 entries. The fixture writes the INTERFACE declarative FIRST on purpose, so an interleaved
/// single pass puts the interface test first and fails here.</para>
///
/// <para>Every fact is asserted against the GENERATED C# rather than by reading the emitter's source.</para>
/// </summary>
public sealed class Format4UseObjectSelectorDriftTests
{
    private const string Src = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. F4DRIFT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS F4CBASE
            CLASS F4CSUB
            INTERFACE F4IDRIFT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 U USAGE OBJECT REFERENCE.
        PROCEDURE DIVISION.
        DECLARATIVES.
        IFACE-SEC SECTION.
            USE AFTER EXCEPTION OBJECT F4IDRIFT.
        IFACE-P.
            DISPLAY "IFACE-HANDLER".
        BASE-SEC SECTION.
            USE AFTER EXCEPTION OBJECT F4CBASE.
        BASE-P.
            DISPLAY "BASE-HANDLER".
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            SET U TO F4CBASE.
            RAISE U.
            STOP RUN.
        END PROGRAM F4DRIFT.

        IDENTIFICATION DIVISION.
        INTERFACE-ID. F4IDRIFT.
        END INTERFACE F4IDRIFT.

        IDENTIFICATION DIVISION.
        CLASS-ID. F4CBASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            INTERFACE F4IDRIFT.
        IDENTIFICATION DIVISION.
        OBJECT.
        IMPLEMENTS F4IDRIFT.
        END OBJECT.
        END CLASS F4CBASE.

        IDENTIFICATION DIVISION.
        CLASS-ID. F4CSUB INHERITS FROM F4CBASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS F4CBASE.
        END CLASS F4CSUB.
        """;

    /// <summary>Compile the fixture to C#, paired with the bound compilation the same bind produced.</summary>
    private static (string CSharp, BoundCompilation Classes) EmitFixture()
    {
        string path = Path.Combine(Path.GetTempPath(), $"f4drift_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2002) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var comp = new CompilationGroupBinder().Bind(tree!, new EditionContext(EditionInfo.Of(2002)));
            return (RoslynBackend.Render(comp, "DRIFTPROBE"), comp);
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>The generated <c>__EcObjDispatch</c> body — the two GR14 passes, up to the -3 tail's comment (each test's statement is a braced block, so the body
    /// ends at the tail and not at the first closing brace).</summary>
    private static string Selector(string csharp)
    {
        var body = Regex.Match(csharp, @"__EcObjDispatch\(object\?\s+__obj\)\s*\{(?<b>.*?)no qualifying declarative",
            RegexOptions.Singleline);
        Assert.True(body.Success, $"no generated __EcObjDispatch in:\n{csharp}");
        return body.Groups["b"].Value;
    }

    /// <summary>Every C# type the backend emits FOR a COBOL class is one this class symbol's census names.
    /// No COBOL-derived name begins with `__`, so `F4CBASE` and a `NamingConvention` prefix family
    /// over it (`__FACTORY_F4CBASE`) are exactly that class's emitted halves — the census must equal them, in both
    /// directions.</summary>
    [Fact]
    public void EveryEmittedHalfOfAClass_IsInTheClassSymbolsCensus()
    {
        var (csharp, classes) = EmitFixture();
        var cls = classes.ClassUnits.Single(c => c.Symbol.Name == "F4CBASE").Symbol;
        Assert.NotNull(cls);

        var emitted = Regex.Matches(csharp, @"\bclass\s+((?:__[A-Z]+_)?" + cls!.ClrName + @")\b\s*:")
            .Select(m => m.Groups[1].Value)
            .ToHashSet(StringComparer.Ordinal);

        Assert.Equal(cls.FactoryOrInstanceClrNames.Select(n => n.FullName).ToHashSet(StringComparer.Ordinal), emitted);
    }

    /// <summary>The interface twin of the census fact (GR14 b). A COBOL
    /// INTERFACE-ID emits exactly ONE C# interface, which both emitted halves of an implementing class carry —
    /// so GR14 b) needs one type test where GR14 a) needs two. That "one" is MEASURED here, not assumed: a
    /// second emitted half would fail at the census, where it is one line to fix.</summary>
    [Fact]
    public void EveryEmittedHalfOfAnInterface_IsInTheInterfaceSymbolsCensus()
    {
        var (csharp, classes) = EmitFixture();
        var ifc = classes.Interfaces.Single(i => i.Name == "F4IDRIFT");
        Assert.NotNull(ifc);

        var emitted = Regex.Matches(csharp, @"\binterface\s+(" + ifc!.ClrName + @"(?:__[A-Z0-9_]+)?)\b")
            .Select(m => m.Groups[1].Value)
            .ToHashSet(StringComparer.Ordinal);

        Assert.Equal(ifc.ImplementedClrNames.Select(n => n.FullName).ToHashSet(StringComparer.Ordinal), emitted);
    }

    /// <summary>The generated §2023:14.9.49.4 GR14 selector tests each operand's WHOLE census — for a class, what an
    /// instance object AND the factory object of it or of any subclass carry, so "a factory object or instance object of object-class-name-1"
    /// selects the declarative for either kind (testing one half is wrong); for an interface,
    /// the emitted interface every implementing half carries (GR14 b).</summary>
    [Fact]
    public void ObjDispatchSelector_TestsEveryHalfOfTheNamedClass()
    {
        var (csharp, classes) = EmitFixture();
        var cls = classes.ClassUnits.Single(c => c.Symbol.Name == "F4CBASE").Symbol;
        var ifc = classes.Interfaces.Single(i => i.Name == "F4IDRIFT");
        Assert.NotNull(cls);
        Assert.NotNull(ifc);
        string predicate = Selector(csharp);

        foreach (string half in cls!.ReferenceClrNames.Concat(ifc!.ImplementedClrNames).Select(n => n.FullName))
            Assert.Matches(@"\bis\b[^;]*\b" + Regex.Escape(half) + @"\b", predicate);
    }

    /// <summary>⛔ GR14 IS TWO PASSES, and the generated code shows it: every object-class-name-1 entry is
    /// tested before ANY interface-name-1 entry, because pass b) runs only when "all of the USE statements in
    /// the source element are analyzed again". The fixture writes the INTERFACE declarative FIRST, so a single
    /// interleaved source-order scan emits the
    /// interface test first and fails here (and at runtime would let an earlier interface entry beat a later
    /// class entry, which GR14 orders the other way round).</summary>
    [Fact]
    public void ObjDispatchSelector_RunsTheClassPassBeforeTheInterfacePass()
    {
        var (csharp, classes) = EmitFixture();
        var cls = classes.ClassUnits.Single(c => c.Symbol.Name == "F4CBASE").Symbol;
        var ifc = classes.Interfaces.Single(i => i.Name == "F4IDRIFT");
        Assert.NotNull(cls);
        Assert.NotNull(ifc);
        string predicate = Selector(csharp);

        int classAt = predicate.IndexOf($"is {cls!.ClrName} or", StringComparison.Ordinal);
        int ifaceAt = predicate.IndexOf($"is {ifc!.ClrName})", StringComparison.Ordinal);
        Assert.True(classAt >= 0, $"no class-pass test for {cls.ClrName} in:\n{predicate}");
        Assert.True(ifaceAt >= 0, $"no interface-pass test for {ifc.ClrName} in:\n{predicate}");
        Assert.True(classAt < ifaceAt,
            "the interface-name-1 test precedes the object-class-name-1 test — GR14 a) runs to exhaustion "
            + $"BEFORE the USE statements are analyzed again for b):\n{predicate}");
    }
}
