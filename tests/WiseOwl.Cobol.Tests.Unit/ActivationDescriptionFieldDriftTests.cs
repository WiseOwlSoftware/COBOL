// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY FACT AN ACTIVATION DESCRIPTION CARRIES IS ASKED BY A RELATION (kb/Work PB480 / PB1576). A UNIVERSAL INVOKE
/// carries each operand's <see cref="ActivationDescription"/> to the generated dispatch switch, which asks the standard's
/// two relations of it (ISO §2023:9.3.6 MATCH, <see cref="ActivationMatch"/>; §2023:14.8.2 / §2023:14.8.3 CONFORMANCE, <see cref="ArgumentConformance"/> / <see cref="ReturningConformance"/>) and converts
/// a group it admitted in another shape (<see cref="UniversalGroupCarrier"/>). A field that is built and carried but
/// read by neither is a rule the relations silently skip — the shape of the string descriptor this replaced, which
/// carried JUSTIFIED but no relation honoured the group prefix. So each public field must be read in the relations'
/// or the carrier's source, and the compiler's one node form (<c>ActivationDescriptionTree.Of</c>, reflection over
/// the same properties) spells every one of them.
/// </summary>
public sealed class ActivationDescriptionFieldDriftTests
{
    /// <summary>The files of the relations over a pair of descriptions (kb/Work PB6606): the match, the pair-mode
    /// identity, the argument and the returning conformance, and the helpers more than one of them reads.</summary>
    internal static readonly string[] ActivationRelationFiles =
        ["ActivationMatch.cs", "ActivationSignature.cs", "ArgumentConformance.cs", "ReturningConformance.cs", "ActivationClauses.cs"];

    [Fact]
    public void EveryDescriptionField_IsReadByARelationOrTheCarrier()
    {
        string relations = string.Concat(ActivationRelationFiles.Select(f =>
            File.ReadAllText(TestRepo.At("src", "WiseOwl.Cobol.Runtime", "Control", f))));
        string carrier = File.ReadAllText(TestRepo.At("src", "WiseOwl.Cobol.Runtime", "Control", "CobolInvokeArg.cs"));
        var props = typeof(ActivationDescription).GetProperties(BindingFlags.Public | BindingFlags.Instance);
        Assert.True(props.Length >= 15, $"only {props.Length} properties — the reflection no longer sees the description");
        foreach (var p in props)
            Assert.True(relations.Contains("." + p.Name, StringComparison.Ordinal)
                        || carrier.Contains("." + p.Name, StringComparison.Ordinal),
                $"ActivationDescription.{p.Name} is carried across a universal INVOKE but no relation or carrier reads it");
    }

    [Fact]
    public void TheRenderer_SpellsEveryNonDefaultField()
    {
        var d = new ActivationDescription
        {
            Shape = ActivationShape.ObjectReference, Category = "c", Clauses = "k", ClausePhrases = ["p"],
            ContentRestriction = "r", PointerType = "t", LocaleExternal = "en-US",
            LocaleFromLiteral = true, AnyLength = true, AnyLengthClauses = "a", Positions = 7, Usage = "u", StrongType = "s",
            Table16 = Table16Category.NumericNoninteger, BinaryWidth = true,
            Atoms = [new GroupAtom(GroupAtomKind.Fixed, 7, 7)], ObjectKind = ObjectReferenceKind.ObjectClass, ObjectName = "C", Factory = true,
            Only = true, ObjectNameIsParameter = true, Optional = true, ByValue = true, ObjectClasses = ["c", "base"],
            ObjectInterfaces = ["i"],
        };
        string text = WiseOwl.Cobol.Backend.CSharp.Printing.CSharpExprPrinter.OutsideAnyType.Print(WiseOwl.Cobol.Lowering.ActivationDescriptionTree.Of(d));
        foreach (var p in typeof(ActivationDescription).GetProperties(BindingFlags.Public | BindingFlags.Instance))
            Assert.Contains(p.Name + " = ", text);
    }
}
