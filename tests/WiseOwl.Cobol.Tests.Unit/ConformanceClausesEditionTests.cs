// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A CONFORMANCE REASON CITES ITS OWN EDITION'S CHAPTER. The relation <see cref="ArgumentConformance"/> writes the
/// reason of a non-conforming argument, and a COBOL-2002 compile printed "(ISO §2023:14.8.2.3.2, rule 2)" for a rule §2002:14.7.1.2.1
/// states. The chapter is §2002:14.7.1, §2014:14.8.1 and §2023:14.8.2 — the same rules, numbered alike — and
/// <see cref="ConformanceClauses"/> is the one table the reasons read their designators from. These tests pin each arm of the
/// relation to the table (the group rule, the strongly-typed sentence, the object-reference rule, the BY CONTENT rule), the 2002
/// name-bound relation to the 2002 chapter, and the compiler's own callers to passing their edition's clauses.
/// </summary>
public sealed class ConformanceClausesEditionTests
{
    private static ActivationDescription Group(int positions) => new()
    {
        Shape = ActivationShape.AlphanumericGroup, Category = ActivationCategory.Alphanumeric, Positions = positions,
    };

    private static ActivationDescription Strong(string type) => new()
    {
        Shape = ActivationShape.StrongGroup, Category = ActivationCategory.Alphanumeric, StrongType = type, Positions = 4,
    };

    private static ActivationDescription Elementary(string category) => new()
    {
        Shape = ActivationShape.Elementary, Category = category, Positions = 4, Clauses = "PICTURE X(4)",
    };

    private static ActivationDescription ObjectRef() => new()
    {
        Shape = ActivationShape.ObjectReference, Category = ActivationCategory.Object, ObjectKind = ObjectReferenceKind.Universal,
    };

    /// <summary>One reason per arm of the relation that cites the chapter: each is a violation, so each is not null.</summary>
    private static (string Arm, string Reason, string Designator)[] Reasons(ConformanceClauses c) =>
    [
        ("group rule 1, BY REFERENCE (method lane)",
            ArgumentConformance.ParameterViolation(Group(4), Group(8), c)!, c.GroupItems),
        ("strongly-typed sentence",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Reference, Strong("T1"), Strong("T2"), true, c)!, c.GroupItems),
        ("object-reference rules 1-3",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Reference, Elementary(ActivationCategory.Alphanumeric), ObjectRef(), true, c)!,
            c.ByReference),
        ("BY CONTENT rule 2 a)",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content, Elementary(ActivationCategory.Alphanumeric),
                Elementary(ActivationCategory.Numeric), true, c)!, c.ByContent),
        ("returning items, group length",
            ReturningConformance.CallReturningViolation(Group(4), Group(8), c)!, c.ReturningGroups),
        ("returning items, elementary clauses",
            ReturningConformance.CallReturningViolation(Elementary(ActivationCategory.Alphanumeric),
                Elementary(ActivationCategory.Numeric), c)!, c.ReturningElementary),
    ];

    public static TheoryData<int> Years => new() { 2002, 2014, 2023 };

    [Theory]
    [MemberData(nameof(Years))]
    public void EveryArm_CitesItsEditionsChapter_AndNoOtherEditions(int year)
    {
        var clauses = ConformanceChapter.Of(EditionInfo.Of(year));
        string[] other = [.. new[] { ConformanceClauses.Iso2002, ConformanceClauses.Iso2014, ConformanceClauses.Iso2023 }
            .Where(o => !ReferenceEquals(o, clauses)).SelectMany(o => new[] { o.GroupItems, o.ByReference, o.ByContent, o.ReturningGroups, o.ReturningElementary })];
        foreach (var (arm, reason, designator) in Reasons(clauses))
        {
            Assert.NotNull(reason);
            Assert.Contains($"ISO {designator}", reason);
            foreach (string foreign in other)
                Assert.DoesNotContain(foreign + " ", reason + " ");
        }
    }

    /// <summary>One reason per rule of another chapter a conformance reason cross-references: the
    /// type equivalence, the predefined NULL, the group move, the SET rules, the arithmetic expression, the variable-length
    /// group and the universal INVOKE's ANY LENGTH ban. Each is a violation, and each names the rule as <paramref name="c"/>
    /// numbers it.</summary>
    private static (string Arm, string Reason, string Designator)[] CrossReferences(ConformanceClauses c) =>
    [
        ("strongly-typed sentence, type equivalence",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Reference, Strong("T1"), Strong("T2"), true, c)!, c.TypeEquivalence),
        ("BY CONTENT NULL into a numeric formal",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content, new ActivationDescription { Shape = ActivationShape.PredefinedNull },
                Elementary(ActivationCategory.Numeric), true, c)!, c.NullOperand),
        ("BY CONTENT expression into a group formal",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content,
                new ActivationDescription { Shape = ActivationShape.Expression, Category = ActivationCategory.Numeric }, Group(4), true, c)!,
            c.GroupMove),
        ("BY CONTENT rule 2 b), the SET into an index formal",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content, Elementary(ActivationCategory.Alphanumeric),
                Elementary(ActivationCategory.Index), true, c)!, c.SetRules + " SR2 / SR3"),
        ("BY CONTENT rule 2 a), the COMPUTE's sending operand",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content, Elementary(ActivationCategory.Alphanumeric),
                Elementary(ActivationCategory.Numeric), true, c)!, c.ArithmeticExpressions),
        ("BY REFERENCE variable-length group opposite an elementary item",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Reference, Elementary(ActivationCategory.Alphanumeric),
                new ActivationDescription { Shape = ActivationShape.VariableLengthGroup, Category = ActivationCategory.Alphanumeric },
                true, c)!, c.VariableLengthGeneral),
        ("BY CONTENT rule 2 d), the MOVE rule barring a pointer sender",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content,
                Elementary(ActivationCategory.DataPointer), Elementary(ActivationCategory.Alphanumeric), true, c)!, c.MoveClass),
        ("BY CONTENT rule 2 d), the MOVE table",
            ArgumentConformance.CallArgumentViolation(CobolPassMode.Content,
                Elementary(ActivationCategory.Alphanumeric) with { Table16 = Table16Category.NumericNoninteger },
                Elementary(ActivationCategory.Alphanumeric) with { Table16 = Table16Category.Alphanumeric }, true, c)!, c.Move.Table16[4..]),
        ("returning items, type equivalence",
            ReturningConformance.CallReturningViolation(Strong("T1"), Strong("T2"), c)!, c.TypeEquivalence),
        ("universal INVOKE, an ANY LENGTH returning item",
            ReturningConformance.ReturningViolation(Elementary(ActivationCategory.Alphanumeric),
                Elementary(ActivationCategory.Alphanumeric) with { AnyLength = true }, c)!, c.UniversalInvoke),
    ];

    /// <summary>⛔ BELOW COBOL-2023 NO CONFORMANCE REASON PRINTS A §2023 NUMBER: neither the chapter's clause nor a rule
    /// of another chapter it cross-references. A rule the edition lacks (a variable-length group at COBOL-2002) cites the edition
    /// that introduced it, never COBOL-2023's number; at COBOL-2023 no reason prints an older edition's number.</summary>
    [Theory]
    [MemberData(nameof(Years))]
    public void EveryCrossReference_CitesItsEditionsRule(int year)
    {
        var clauses = ConformanceChapter.Of(EditionInfo.Of(year));
        foreach (var (arm, reason, designator) in CrossReferences(clauses).Concat(Reasons(clauses)))
        {
            Assert.NotNull(reason);
            Assert.True(reason.Contains(designator, StringComparison.Ordinal), $"{arm} at {year}: '{reason}' does not cite {designator}");
            if (year < 2023)
                Assert.True(!reason.Contains("§2023:", StringComparison.Ordinal), $"{arm} at {year} cites a 2023 rule: '{reason}'");
            else
                Assert.True(!reason.Contains("§2002:", StringComparison.Ordinal) && !reason.Contains("§2014:", StringComparison.Ordinal),
                    $"{arm} at 2023 cites an older edition's rule: '{reason}'");
        }
    }

    /// <summary>The cross-referenced rules, as each edition prints them (each checked with <c>scripts/spec/cite.py --check</c>).</summary>
    [Fact]
    public void TheTable_NumbersTheCrossReferencedRulesAsEachEditionPrintsThem()
    {
        static string[] Row(ConformanceClauses c) =>
            [c.TypeEquivalence, c.VariableLengthGroups, c.VariableLengthGeneral, c.VariableLengthMatching, c.NullOperand, c.GroupMove,
             c.SetRules, c.ArithmeticExpressions, c.UniversalInvoke, c.Parameters, c.ArgumentCount, c.Returning, c.ReturningGeneral];
        Assert.Equal(["§2002:8.5.3", "§2014:8.5.1.9", "§2014:8.5.1.9", "§2014:8.5.1.9.2", "§2002:8.4.2.10.2", "§2002:14.8.24.3 GR2",
                "§2002:14.8.35.2", "§2002:8.8.1", "§2002:14.8.22.3 GR7c", "§2002:14.7.1", "§2002:14.7.1", "§2002:14.7.2", "§2002:14.7.2"],
            Row(ConformanceClauses.Iso2002));
        Assert.Equal(["§2014:8.5.3", "§2014:8.5.1.9", "§2014:8.5.1.9", "§2014:8.5.1.9.2", "§2014:8.4.2.10.2", "§2014:14.9.24.3 GR4",
                "§2014:14.9.35.2", "§2014:8.8.1", "§2014:14.9.22.3 GR7c", "§2014:14.8.1", "§2014:14.8.1", "§2014:14.8.2", "§2014:14.8.2"],
            Row(ConformanceClauses.Iso2014));
        Assert.Equal(["§2023:8.5.3.1", "§2023:8.5.1.12", "§2023:8.5.1.12.1", "§2023:8.5.1.12.3", "§2023:8.4.3.10.3", "§2023:14.9.25.4 GR4",
                "§2023:14.9.39.3", "§2023:8.8.1.1", "§2023:14.9.23.4 GR7c", "§2023:14.8.2", "§2023:14.8.2.1", "§2023:14.8.3", "§2023:14.8.3.1"],
            Row(ConformanceClauses.Iso2023));
        // The SET clause is ObjectReferenceSet's, the one home OoConformance.SetRules reads too.
        Assert.Equal(OoConformance.SetRules(EditionInfo.Of(2002)), ConformanceClauses.Iso2002.SetRules);
        Assert.Equal(OoConformance.SetRules(EditionInfo.Of(2014)), ConformanceClauses.Iso2014.SetRules);
        Assert.Equal(OoConformance.SetRules(EditionInfo.Of(2023)), ConformanceClauses.Iso2023.SetRules);
    }

    /// <summary>The MOVE rules rule 2 d) of the by-content clause sends a pair to, as each edition numbers them (each checked with
    /// <c>scripts/spec/cite.py --check</c>): §2002:14.8.24.2 states the table inside SR8, §2014:14.9.24.2 in SR10 and §2023:14.9.25.3 in SR10.
    /// COBOL-2002 has no variable-length group, so its SR9 is the edition that introduced the rule.</summary>
    [Fact]
    public void TheTable_NumbersTheMoveRulesAsEachEditionPrintsThem()
    {
        static string[] Row(ConformanceClauses c) =>
            [c.MoveClass, c.MoveStrongType, c.MoveVariableLength, c.Move.Space, c.Move.Zero, c.Move.Boolean, c.Move.BinaryWidth, c.Move.Table16];
        Assert.Equal(["§2002:14.8.24.2 SR1", "§2002:14.8.24.2 SR2 / §2002:8.5.3.2", "§2014:14.9.24.2 SR9", "ISO §2002:14.8.24.2 SR5",
                "ISO §2002:14.8.24.2 SR6", "ISO §2002:14.8.24.2 SR7", "ISO §2002:14.8.24.2 SR8", "ISO §2002:14.8.24.2 SR8, Table 17"],
            Row(ConformanceClauses.Iso2002));
        Assert.Equal(["§2014:14.9.24.2 SR1", "§2014:14.9.24.2 SR2 / §2014:8.5.3.2", "§2014:14.9.24.2 SR9", "ISO §2014:14.9.24.2 SR5",
                "ISO §2014:14.9.24.2 SR6", "ISO §2014:14.9.24.2 SR7", "ISO §2014:14.9.24.2 SR8", "ISO §2014:14.9.24.2 SR10, Table 17"],
            Row(ConformanceClauses.Iso2014));
        Assert.Equal(["§2023:14.9.25.3 SR1", "§2023:14.9.25.3 SR2 / §2023:8.5.3.3", "§2023:14.9.25.3 SR9", "ISO §2023:14.9.25.3 SR5",
                "ISO §2023:14.9.25.3 SR6", "ISO §2023:14.9.25.3 SR7", "ISO §2023:14.9.25.3 SR8", "ISO §2023:14.9.25.3 SR10, Table 16"],
            Row(ConformanceClauses.Iso2023));
    }

    [Fact]
    public void TheTable_NumbersTheChapterAsEachEditionPrintsIt()
    {
        Assert.Equal(("§2002:14.7.1.1", "§2002:14.7.1.2.1", "§2002:14.7.1.2.2"),
            (ConformanceClauses.Iso2002.GroupItems, ConformanceClauses.Iso2002.ByReference, ConformanceClauses.Iso2002.ByContent));
        Assert.Equal(("§2014:14.8.1.1", "§2014:14.8.1.2.1", "§2014:14.8.1.2.2"),
            (ConformanceClauses.Iso2014.GroupItems, ConformanceClauses.Iso2014.ByReference, ConformanceClauses.Iso2014.ByContent));
        Assert.Equal(("§2023:14.8.2.2", "§2023:14.8.2.3.2", "§2023:14.8.2.3.3"),
            (ConformanceClauses.Iso2023.GroupItems, ConformanceClauses.Iso2023.ByReference, ConformanceClauses.Iso2023.ByContent));
        Assert.Equal(("§2002:14.7.2.1", "§2002:14.7.2.2"), (ConformanceClauses.Iso2002.ReturningGroups, ConformanceClauses.Iso2002.ReturningElementary));
        Assert.Equal(("§2014:14.8.2.1", "§2014:14.8.2.2"), (ConformanceClauses.Iso2014.ReturningGroups, ConformanceClauses.Iso2014.ReturningElementary));
        Assert.Equal(("§2023:14.8.3.2", "§2023:14.8.3.3"), (ConformanceClauses.Iso2023.ReturningGroups, ConformanceClauses.Iso2023.ReturningElementary));
        Assert.Same(ConformanceClauses.Iso2002, ConformanceChapter.Of(EditionInfo.Of(85)));
        Assert.Same(ConformanceClauses.Iso2002, ConformanceChapter.Of(EditionInfo.Of(2002)));
        Assert.Same(ConformanceClauses.Iso2014, ConformanceChapter.Of(EditionInfo.Of(2014)));
        Assert.Same(ConformanceClauses.Iso2023, ConformanceChapter.Of(EditionInfo.Of(2023)));
        // The list rule 2 says the two definitions "shall have the same": §2002:14.7.1.2.1 has no DYNAMIC LENGTH or ALIGN clause.
        Assert.DoesNotContain("DYNAMIC LENGTH", ConformanceClauses.Iso2002.ByReferenceClauses);
        Assert.DoesNotContain("ALIGN", ConformanceClauses.Iso2014.ByReferenceClauses);
        Assert.StartsWith("ALIGN,", ConformanceClauses.Iso2023.ByReferenceClauses);
        // The emitted universal INVOKE names the table by its field, so the field name is the table's own.
        Assert.Equal(("Iso2002", "Iso2014", "Iso2023"),
            (ConformanceClauses.Iso2002.Field, ConformanceClauses.Iso2014.Field, ConformanceClauses.Iso2023.Field));
    }

    /// <summary>The COBOL-2002 name-bound relation is §2002:14.7.1's by definition (§2002:14.8.22.3 GR7c): its reason names the 2002
    /// chapter whatever the caller is, and the run time, which has no edition, asks it without a table.</summary>
    [Fact]
    public void TheNameBoundRelation_IsTheChapterOf2002()
    {
        string? reason = ArgumentConformance.NameBoundParameterViolation(Group(4), Group(8));
        Assert.NotNull(reason);
        Assert.Contains("ISO §2002:14.7.1.1", reason);
        Assert.DoesNotContain("§2023:14.8.2", reason);
    }

    /// <summary>The run time has no edition and cites the 2023 chapter, as <see cref="ObjectReferenceSet.Rules2023"/> does for SET.</summary>
    [Fact]
    public void TheRunTimeEntry_WithoutATable_CitesTheChapterOf2023()
    {
        string? reason = ArgumentConformance.ParameterViolation(Group(4), Group(8));
        Assert.NotNull(reason);
        Assert.Contains("ISO §2023:14.8.2.2", reason);
    }

    /// <summary>The compile-time reason at each edition: the typed INVOKE of the INTERFACE-typed receiver whose BY REFERENCE
    /// argument is PIC 9(6) against a PIC 9(4) formal. At 2002 the method is bound by its name alone (§2002:9.3.5) and the
    /// relation is §2002:14.7.1.2.1, rule 2; at 2023 the match (§2023:9.3.6) refuses it first.</summary>
    [Fact]
    public void ACompile_At2002_CitesTheChapterOf2002()
    {
        var r = CompilerDriver.Compile(new CompilerDriver.Options(TestRepo.SuiteCase("oo-interface-arg-mismatch"), EditionInfo.Of(2002),
            Path.Combine(Path.GetTempPath(), "WiseOwlCobol_PB6717_" + Guid.NewGuid().ToString("N")[..8] + ".dll"), CheckOnly: true,
            SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        string[] refusals = [.. r.Errors.Where(e => e.Contains("COBOL0828", StringComparison.Ordinal)
            && e.Contains("BY REFERENCE", StringComparison.Ordinal))];
        Assert.NotEmpty(refusals);
        Assert.All(refusals, e =>
        {
            Assert.Contains("ISO §2002:14.7.1.2.1", e);
            Assert.DoesNotContain("§2023:14.8.2", e);
            Assert.DoesNotContain("DYNAMIC LENGTH", e);
        });
    }

    /// <summary>⛔ NO COMPILER-SIDE CALLER LEAVES THE TABLE TO ITS DEFAULT. The default (null) is the run time's — the 2023 chapter,
    /// because the run time has no edition. A bind-time caller that omitted the argument would print the 2023 number at every
    /// edition again, so each call of the relation under <c>src/WiseOwl.Cobol.Compiler</c> names its clauses.</summary>
    [Fact]
    public void EveryCompilerCall_OfTheRelation_PassesItsEditionsClauses()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var call = new Regex(@"(?:ArgumentConformance|ReturningConformance)\.(CallArgumentViolation|ParameterViolation|ActiveClassFormalViolation|CallReturningViolation)\(([^;]*?)\)\s*(;|\)|is\b|\?)",
            RegexOptions.Singleline);
        int found = 0;
        foreach (string file in new[] { root, TestRepo.Src("WiseOwl.Cobol.Lowering") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            string code = Regex.Replace(Regex.Replace(File.ReadAllText(file), @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\r\n]*", "");
            foreach (Match m in call.Matches(code))
            {
                if (m.Groups[1].Value == "ActiveClassFormalViolation") continue;   // the compiler's own lane is OoConformance's
                found++;
                Assert.True(m.Groups[2].Value.Contains("lauses", StringComparison.Ordinal),
                    $"{Path.GetFileName(file)}: {m.Groups[1].Value}({m.Groups[2].Value}) does not pass its edition's "
                    + "ConformanceClauses, so its reason cites §2023 at every edition (kb/Work PB6717).");
            }
        }
        Assert.True(found >= 4, $"the scan found {found} compiler-side calls; the pattern no longer matches the code");
        string emitter = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Verbs", "OoEmitter.cs"));
        Assert.Contains("ConformanceChapter.Of(", emitter, StringComparison.Ordinal);
        Assert.Contains(".Field}", emitter, StringComparison.Ordinal);
    }
}
