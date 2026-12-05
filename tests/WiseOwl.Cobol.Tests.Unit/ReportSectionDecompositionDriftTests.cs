// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.ReportSection;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPORT SECTION'S BINDER IS A DRIVER OVER ITS PARTS, AND IT ONLY SHRINKS (kb/Work PB6669; DESIGN-architecture-review.md
/// §8.3 (12)). <c>ReportSectionBinder</c> was carved whole out of <c>DataBinder</c> (PB2357), one 5,000-line type; the design
/// takes it apart in thirteen steps into the folder <c>Binding/ReportSection/</c>, namespace
/// <c>WiseOwl.Cobol.Compiler.Binding.ReportSection</c>. These pin the unit: every type of the namespace is in a file of its own
/// name in that folder, the geometry is static and pure over the model (it names no edition context: a caller passes the
/// year), every instance part derives from the one context <c>ReportSectionPart</c>, and the members the driver declares are a
/// ratchet each step lowers and none may raise. A count below the constant is red too, so the step that lowers it records the
/// new count.
/// </summary>
public sealed class ReportSectionDecompositionDriftTests
{
    private const string Namespace = "WiseOwl.Cobol.Compiler.Binding.ReportSection";

    /// <summary>The names <c>ReportSectionBinder</c> declares (methods, properties, fields, constants and nested types, an
    /// overload once, compiler-generated members aside), as step 1 (PB6669) left them. Each later step lowers it.</summary>
    private const int DriverMembers = 123;

    private static List<Type> PartTypes() =>
        [.. typeof(ReportSectionPart).Assembly.GetTypes()
            .Where(t => t.Namespace == Namespace && !t.IsNested && t.GetCustomAttribute<CompilerGeneratedAttribute>() is null)
            .OrderBy(t => t.Name, StringComparer.Ordinal)];

    private static string Folder() => TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "ReportSection");

    /// <summary>Every top-level type of the namespace is declared in the folder, in a file of its name, and every file of the
    /// folder is one of them.</summary>
    [Fact]
    public void EveryTypeOfTheUnit_IsInAFileOfItsName()
    {
        var types = PartTypes().Select(t => t.Name).ToList();
        var files = Directory.GetFiles(Folder(), "*.cs").Select(f => Path.GetFileNameWithoutExtension(f)!).Order(StringComparer.Ordinal).ToList();
        Assert.Contains(nameof(ReportSectionPart), types);
        Assert.Contains(nameof(ReportPageGeometry), types);
        Assert.Equal(types, files);
        foreach (string name in types)
        {
            string text = File.ReadAllText(Path.Combine(Folder(), name + ".cs"));
            Assert.True(Regex.IsMatch(text, $@"^namespace {Regex.Escape(Namespace)};", RegexOptions.Multiline), $"{name}.cs is not in {Namespace}");
            Assert.True(Regex.IsMatch(text, $@"^internal [a-z ]*(?:class|struct|record|interface|enum) {name}\b", RegexOptions.Multiline),
                $"{name}.cs does not declare {name} at its top level");
        }
    }

    /// <summary>The geometry is static and pure over the model: a static class, and no member of it takes, returns or holds an
    /// edition context (the edition, where a rule differs by it, is the year a caller passes), so it can report nothing.</summary>
    [Fact]
    public void TheGeometry_IsStatic_AndNamesNoEditionContext()
    {
        Type geometry = typeof(ReportPageGeometry);
        Assert.True(geometry.IsAbstract && geometry.IsSealed, "ReportPageGeometry is not a static class");
        const BindingFlags all = BindingFlags.DeclaredOnly | BindingFlags.Static | BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
        var named = geometry.GetMethods(all).SelectMany(m => m.GetParameters().Select(p => p.ParameterType).Append(m.ReturnType))
            .Concat(geometry.GetFields(all).Select(f => f.FieldType))
            .Where(t => t == typeof(EditionContext))
            .ToList();
        Assert.Empty(named);
        Assert.DoesNotContain("EditionContext", File.ReadAllText(Path.Combine(Folder(), nameof(ReportPageGeometry) + ".cs")), StringComparison.Ordinal);
    }

    /// <summary>The driver is an instance part: it derives from the one context, so a member moved between it and a part keeps
    /// its text.</summary>
    [Fact]
    public void TheDriver_DerivesFromTheContext() =>
        Assert.Equal(typeof(ReportSectionPart), typeof(ReportSectionBinder).BaseType);

    /// <summary>The ratchet: the names the driver declares equal <see cref="DriverMembers"/>. A step that moves members out
    /// lowers the constant in the same change; a member added to the driver is the god class growing back.</summary>
    [Fact]
    public void TheDriver_DeclaresNoMoreMembersThanItsLastStepLeft()
    {
        const BindingFlags all = BindingFlags.DeclaredOnly | BindingFlags.Static | BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
        var names = typeof(ReportSectionBinder).GetMembers(all)
            .Where(m => m is not ConstructorInfo && m is not MethodBase { IsSpecialName: true } && !m.Name.Contains('<')
                        && m.GetCustomAttribute<CompilerGeneratedAttribute>() is null)
            .Select(m => m.Name)
            .Distinct(StringComparer.Ordinal)
            .Count();
        Assert.True(names == DriverMembers,
            $"ReportSectionBinder declares {names} names, and its ratchet is {DriverMembers} (DESIGN-architecture-review.md §8.3 (12)): "
            + (names > DriverMembers
                ? "a rule of the report section belongs in a part of Binding/ReportSection/, never back in the driver."
                : "a step moved members out; record the new count in DriverMembers in the same change."));
    }
}
