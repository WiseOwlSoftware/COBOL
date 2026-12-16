// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Reflection;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// Every place the grammar lets the programmer write a NAME carries an ANTLR element label whose prefix classifies it
/// (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Guards"): <c>ref</c>, <c>qual</c>, <c>def</c>, <c>nn</c>, or
/// <c>name</c> in a name rule's own body. The cross-reference's completeness oracle reads each name's class from that
/// label, so a slot with no label, or two slots sharing one, would hide a name from it. The slots come from the
/// generated parser's ATN (<see cref="GrammarNameSlots"/>); nothing lists a slot or a rule.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class GrammarNameSlotDriftTests
{
    /// <summary>Every rule of the COBOL parser has exactly one classified label per name slot.</summary>
    [Fact]
    public void EveryNameSlotOfTheGrammar_CarriesItsOwnClassifyingLabel()
    {
        var analysis = new GrammarNameSlots.Analysis(typeof(CobolParserCore));
        IReadOnlyList<NameSlotFinding> findings = analysis.Findings();
        Assert.True(findings.Count == 0,
            $"{findings.Count} rule(s) of CobolParserCore whose name slots and classified labels are not one for one "
            + "(label each slot with a unique ref/qual/def/nn/name label, DESIGN-listing.md section 6.7.1):"
            + Environment.NewLine + string.Join(Environment.NewLine, findings));
    }

    /// <summary>A literal that names a symbol carries a <c>lit</c> label (section 6.7.1, "The program-name literal"): every such label
    /// holds a <c>literal</c> context, so it labels what it says, and a CALL's and a CANCEL's literal-1, the literals that name programs
    /// (§2023:14.9.4.3 SR2, §2023:14.9.5.3 SR2; §1985:X.5.2.3 SR1, §1985:X.5.3.3 SR1), are among them: the occurrence oracle reads them
    /// as reference slots, so a literal-1 that lost its label would be an unrecorded reference no test saw.</summary>
    [Fact]
    public void EveryLiteralSlotLabel_HoldsALiteral_AndCallAndCancelCarryOne()
    {
        var labels = typeof(CobolParserCore).GetNestedTypes(BindingFlags.Public)
            .SelectMany(t => t.GetFields(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly).Select(f => (Type: t, Field: f)))
            .Where(x => GrammarNameSlots.IsLiteralSlot(x.Field.Name)).ToList();
        Assert.All(labels, x => Assert.Equal(typeof(CobolParserCore.LiteralContext), x.Field.FieldType));
        Assert.Contains(labels, x => x.Type == typeof(CobolParserCore.CallTargetContext));
        Assert.Contains(labels, x => x.Type == typeof(CobolParserCore.CancelTargetContext));
    }

    /// <summary>The closure and the reference rules the design names (section 6.7.1) are what the ATN computes: the
    /// name rules hold <c>fileName</c> (one <c>cobolWord</c>) and <c>programName</c> (a <c>cobolWord</c> or a
    /// <c>reservedGatedWord</c>); <c>procedureName</c> and <c>dataReference</c> are reference rules, and the headers
    /// <c>sectionName</c> and <c>paragraphName</c>, whose one element is a transition into <c>procedureName</c>, are
    /// neither. So a check that found no slot at all cannot pass for a clean grammar.</summary>
    [Fact]
    public void TheNameRulesAndReferenceRules_AreComputedFromTheAtn()
    {
        var analysis = new GrammarNameSlots.Analysis(typeof(CobolParserCore));
        Assert.Contains("fileName", analysis.NameRules);
        Assert.Contains("programName", analysis.NameRules);
        Assert.Contains("procedureName", analysis.ReferenceRules);
        Assert.Contains("dataReference", analysis.ReferenceRules);
        Assert.DoesNotContain("sectionName", analysis.NameRules.Concat(analysis.ReferenceRules));
        Assert.DoesNotContain("paragraphName", analysis.NameRules.Concat(analysis.ReferenceRules));
        Assert.Equal(["procedureName"], analysis.SlotsOf("paragraphName").Select(s => s.Target));
        // procedureName: its head and its qualifier, each a cobolWord, an INTEGERLIT or a reservedGatedWord.
        Assert.Equal(6, analysis.SlotsOf("procedureName").Count);
        Assert.Equal(2, analysis.SlotsOf("procedureName").Count(s => s.Target == "INTEGERLIT"));
    }
}
