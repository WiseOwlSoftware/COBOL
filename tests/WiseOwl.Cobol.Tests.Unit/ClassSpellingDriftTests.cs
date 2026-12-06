// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A DIAGNOSTIC NAMES AN ISO §2023:8.5.2.1 CLASS THROUGH THE ONE SPELLING, NEVER ITS OWN (kb/Work PB1400). The class
/// lattice (<c>CobolClass</c>) carries two REFINED members a CATEGORY-worded rule needs — numeric-edited of usage display
/// and of usage national — and <c>IntrinsicArgumentRules.Name</c> spells them as the class Table 2 gives them
/// ("alphanumeric (numeric-edited)"). The messages that spelled the enum themselves with
/// <c>ToString().ToLowerInvariant()</c> described a numeric-edited subscript, CALL / CANCEL target, BY VALUE argument or
/// report CODE operand as "class numericediteddeediting"; and <c>ExpressionBinder.NonNumericOperandKind</c> wrote the class OUT as a literal —
/// "group item … (class alphanumeric, ISO §2023:8.5)" — for every group, which told the user a GROUP-USAGE BIT group (class
/// boolean, §2023:8.5.2.5 GR3) and a GROUP-USAGE NATIONAL group (class national, §2023:8.5.2.10 GR3) were alphanumeric.
/// <para>The class of a place is spelled by <c>IntrinsicArgumentRules.ClassNameOf</c> (or <c>Name</c> over a class the
/// caller already holds); this sweep fails on an interpolated class word built from an enum's <c>ToString()</c>, and
/// on the literal group-class text that stood in the arithmetic-operand screen.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ClassSpellingDriftTests
{
    // "class {x.ToString()…}", "{x.ToString()…} class", ClassOf…(…).ToString() bound to a local, and an interpolated
    // class-named local ({cls.ToString()…}) whose "class " sits on the previous source line.
    private static readonly Regex OwnSpelling = new(
        @"class \{[^{}]*\.ToString\(\)|\{[^{}]*\.ToString\(\)[^{}]*\} class|ClassOf\w*\([^()]*\)\??\.ToString\(\)"
        + @"|\{\w*(?:[cC]ls|Class)\w*(?:\.Value)?\??\.ToString\(\)",
        RegexOptions.CultureInvariant);

    [Fact]
    public void NoDiagnostic_SpellsAClassFromTheEnumName()
    {
        string root = TestRepo.Src(["WiseOwl.Cobol.Compiler"]);
        var offenders = new[] { root, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}"))
            .SelectMany(f => File.ReadLines(f).Select((line, i) => (f, line, i)))
            .Where(t => OwnSpelling.IsMatch(t.line))
            .Select(t => $"{Path.GetRelativePath(TestRepo.Src(), t.f)}:{t.i + 1}: {t.line.Trim()}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "spell a class through IntrinsicArgumentRules.Name / ClassNameOf (kb/Work PB1400):\n"
            + string.Join("\n", offenders));
    }

    [Fact]
    public void TheArithmeticOperandScreen_AsksTheClassItNames()
    {
        string text = File.ReadAllText(TestRepo.Src(["WiseOwl.Cobol.Compiler", "Binding", "Procedure", "ExpressionBinder.cs"]));
        Assert.DoesNotContain("(class alphanumeric, ISO §2023:8.5)", text);
        Assert.DoesNotContain("a reference-modified operand (class alphanumeric", text);
        Assert.Contains("IntrinsicArgumentRules.ClassNameOf(p)", text);
    }

    // Name(…) over ClassOfItem's answer, inline or through a class local, in one interpolation hole.
    private static readonly Regex ItemClassThroughName = new(
        @"ClassOfItem\([^()]*\)\s*is\s*\{\s*\}\s*\w+\s*\?\s*(?:IntrinsicArgumentRules\.)?Name\(|Name\(\s*(?:IntrinsicArgumentRules\.)?ClassOfItem\(",
        RegexOptions.CultureInvariant);

    /// <summary>⛔ A DIAGNOSTIC THAT NAMES THE CLASS OF A DATA ITEM OR AN OPERAND ASKS <c>ClassNameOf</c> (kb/Work PB3192
    /// review R1-1). <c>ClassOfItem</c> answers "alphanumeric" for a strongly-typed group — §2023:15.3 AR2's reading of a
    /// function ARGUMENT — while §2023:8.5.2.1 makes its class the type-name everywhere else; the procedure-header BY VALUE
    /// screen (COBOL1553) spelled <c>Name(ClassOfItem(item))</c> and told the user a strongly-typed formal was of
    /// class alphanumeric. Every BY VALUE class screen (header formal, CALL, INVOKE, user function) and the
    /// operand-class exclusion screen names the class through the family; no source spells Name over ClassOfItem.</summary>
    [Fact]
    public void AClassScreenOverAnItemOrOperand_NamesTheClassThroughClassNameOf()
    {
        string root = TestRepo.Src(["WiseOwl.Cobol.Compiler"]);
        var offenders = new[] { root, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}"))
            .SelectMany(f => File.ReadLines(f).Select((line, i) => (f, line, i)))
            // the family's own body is the one place that composes Name over ClassOfItem, after the strong-group arm
            .Where(t => ItemClassThroughName.IsMatch(t.line) && !t.line.Contains("StrongGroupClassName(", StringComparison.Ordinal))
            .Select(t => $"{Path.GetRelativePath(TestRepo.Src(), t.f)}:{t.i + 1}: {t.line.Trim()}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "name an item's class through IntrinsicArgumentRules.ClassNameOf (kb/Work PB3192 R1-1):\n"
            + string.Join("\n", offenders));

        (string[] path, string member)[] screens =
        [
            (["Binding", "ProcedureHeaderScreen.cs"], "public void ByValueClass"),
            (["Binding", "Procedure", "Verbs", "CallBinder.cs"], "private void ValueClassScreen"),
            (["Binding", "Procedure", "Verbs", "OoBinder.cs"], "InvokeByValueOperandClass"),
            (["Binding", "Procedure", "Verbs", "UdfBinder.cs"], "ByValueArgumentClass"),
            (["Binding", "Procedure", "ExpressionBinder.cs"], "OperandClassExcluded"),
        ];
        foreach (var (path, member) in screens)
        {
            string text = File.ReadAllText(TestRepo.Src(["WiseOwl.Cobol.Compiler", .. path]));
            int at = text.IndexOf(member, StringComparison.Ordinal);
            Assert.True(at >= 0, $"{string.Join('/', path)}: anchor '{member}' not found");
            int window = text.IndexOf("IntrinsicArgumentRules.ClassNameOf(", at, StringComparison.Ordinal);
            Assert.True(window >= 0 && window - at < 1200,
                $"{string.Join('/', path)}: the class screen at '{member}' names its class without ClassNameOf");
        }
    }

    // "category {x.Category}", "of class {constant.Category}", "a {pic.Category} item", "{cat.ToString()…}" and any
    // "Category.ToString().ToLowerInvariant()": an interpolation hole that renders a PicCategory member's C# name. A hole
    // that goes through ItemCategory.CategoryName is the one spelling and is not matched.
    private static readonly Regex CategoryOwnSpelling = new(
        @"(?:category|class|a|an) \{(?![^{}]*CategoryName\()[^{}]*?(?:\b\w*Category\b|\bcat\??\.ToString\(\))[^{}]*\}"
        + @"|Category\??\.ToString\(\)\.ToLowerInvariant\(\)",
        RegexOptions.CultureInvariant);

    /// <summary>⛔ A DIAGNOSTIC NAMES AN ISO §2023:8.5.2.1 TABLE 2 CATEGORY THROUGH <c>ItemCategory.CategoryName</c>, NEVER
    /// THE <c>PicCategory</c> MEMBER'S NAME (kb/Work PB3229). The member names are coarser than Table 2 and are not its
    /// words: a SIGN clause on a PIC ZZ9 entry said "this entry is of category numericedited", a data-pointer was
    /// "pointer", and the CA1308 code fix (ToUpperInvariant) would only have shouted the same wrong word.</summary>
    [Fact]
    public void NoDiagnostic_SpellsACategoryFromTheEnumName()
    {
        var offenders = EnumNameSpellings(CategoryOwnSpelling);
        Assert.True(offenders.Count == 0,
            "spell a category through ItemCategory.CategoryName (kb/Work PB3229):\n" + string.Join("\n", offenders));
    }

    // "USAGE {x.Usage}", "usage {UsageOf(item)?.ToString()…}" and "Usage.ToString().ToUpperInvariant()": a hole that renders a
    // Usage member's C# name ("Packed", "Comp5", "PROGRAMPOINTER") where UsageFamilies.UsageWord holds the COBOL keyword.
    private static readonly Regex UsageOwnSpelling = new(
        @"(?i:usage) \{(?![^{}]*UsageWord\()[^{}]*?\bUsage(?:Of)?\b[^{}]*\}"
        + @"|Usage(?:Of\([^()]*\))?\??\.ToString\(\)\.ToUpperInvariant\(\)",
        RegexOptions.CultureInvariant);

    /// <summary>⛔ THE USAGE TWIN OF THE CATEGORY SWEEP (kb/Work PB3229's sibling sweep): a diagnostic names a USAGE through
    /// <c>UsageFamilies.UsageWord</c>, the §2023:13.18.60.2 keyword, never the <c>Usage</c> member's name — a RECORD VARYING
    /// depending item was "usage PACKED", an INSPECT or STRING operand "USAGE Comp5".</summary>
    [Fact]
    public void NoDiagnostic_SpellsAUsageFromTheEnumName()
    {
        var offenders = EnumNameSpellings(UsageOwnSpelling);
        Assert.True(offenders.Count == 0,
            "spell a usage through UsageFamilies.UsageWord (kb/Work PB3229):\n" + string.Join("\n", offenders));
    }

    /// <summary>The compiler's source lines <paramref name="spelling"/> matches. An internal invariant's exception text and
    /// a culture-invariant identity key (a <c>…Exception(</c> or <c>string.Create(</c> on the line or the two above) name
    /// the C# member on purpose and are exempt.</summary>
    private static System.Collections.Generic.List<string> EnumNameSpellings(Regex spelling)
    {
        string root = TestRepo.Src(["WiseOwl.Cobol.Compiler"]);
        return new[] { root, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}")
                        && !f.Contains($"{Path.DirectorySeparatorChar}bin{Path.DirectorySeparatorChar}"))
            .SelectMany(f =>
            {
                string[] lines = File.ReadAllLines(f);
                return lines.Select((line, i) => (f, line, i, window: string.Join("\n", lines[Math.Max(0, i - 2)..(i + 1)])));
            })
            .Where(t => spelling.IsMatch(t.line)
                        && !t.window.Contains("Exception(", StringComparison.Ordinal)
                        && !t.window.Contains("string.Create(", StringComparison.Ordinal))
            .Select(t => $"{Path.GetRelativePath(TestRepo.Src(), t.f)}:{t.i + 1}: {t.line.Trim()}")
            .ToList();
    }

    [Theory]
    [InlineData("$\"this entry is of category {pic.Category.ToString().ToLowerInvariant()} (PICTURE\"", true)]
    [InlineData("$\"of class {constant.Category} (§2023:13.10.4 GR1/GR2)\"", true)]
    [InlineData("$\"its PICTURE '{picText}' describes a {pic.Category} item.\"", true)]
    [InlineData("$\"this function's result is of category {cat.ToString().ToLowerInvariant()}\"", true)]
    [InlineData("$\"an item of category {p.Category}\"", true)]
    [InlineData("$\"is of category {ItemCategory.CategoryName(pic)} (PICTURE\"", false)]
    [InlineData("$\"shall be a {cat} DATA ITEM\"", false)]
    public void TheCategoryPattern_CatchesTheFormsItWasWrittenIn(string text, bool offends)
        => Assert.Equal(offends, CategoryOwnSpelling.IsMatch(text));

    [Theory]
    [InlineData("$\"usage {pic.Usage.ToString().ToUpperInvariant()}, category\"", true)]
    [InlineData("$\"a numeric item of USAGE {p.Usage} (SR1 admits usage \"", true)]
    [InlineData("$\"an elementary item of USAGE {ItemCategory.UsageOf(target.Item)?.ToString() ?? \"(none)\"}\"", true)]
    [InlineData("$\"a numeric item of USAGE {UsageFamilies.UsageWord(p.Usage)} (SR1\"", false)]
    [InlineData("$\"is an elementary item of USAGE {usage}, \"", false)]
    public void TheUsagePattern_CatchesTheFormsItWasWrittenIn(string text, bool offends)
        => Assert.Equal(offends, UsageOwnSpelling.IsMatch(text));

    [Theory]
    [InlineData("$\"{(IntrinsicArgumentRules.ClassOfItem(item) is { } cls ? IntrinsicArgumentRules.Name(cls) : \"unknown\")} \"", true)]
    [InlineData("$\"is of class {IntrinsicArgumentRules.Name(IntrinsicArgumentRules.ClassOfItem(item)!.Value)}\"", true)]
    [InlineData("$\"is of class {IntrinsicArgumentRules.ClassNameOf(item)}\"", false)]
    [InlineData("var cls = IntrinsicArgumentRules.ClassOfItem(item);", false)]
    public void TheItemClassPattern_CatchesTheFormsItWasWrittenIn(string text, bool offends)
        => Assert.Equal(offends, ItemClassThroughName.IsMatch(text));

}
