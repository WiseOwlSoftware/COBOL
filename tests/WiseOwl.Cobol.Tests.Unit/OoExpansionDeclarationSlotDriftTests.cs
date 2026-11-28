// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Generated;
using WiseOwl.Cobol.Compiler.Oo;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE GR6 DECLARATION SLOTS ARE TOTAL OVER THE GRAMMAR'S DEFINING POSITIONS (kb/Work PB6237). ISO §2023:11.3.4 GR6 /
/// §2023:11.6.4 GR4: "Parameter-name-1 may be specified within this class definition only where an object-class-name or an
/// interface-name is permitted." The screen (<c>OoExpansion.AddSkeleton</c>) asks the parse tree which word stands in a
/// DECLARATION slot, through <see cref="OoExpansion.DeclarationSlots"/>; the grammar marks every position that defines a word
/// with a <c>def</c>-prefixed label on a name rule (<c>defIndexNameList1=indexNameList</c>). A hand-written list missed the
/// index-name list, so a parameter-name written as an index-name was substituted silently. This pins that every name rule the
/// grammar defines a word through is either a slot of the table or named here with the reason it is no slot a definition's
/// entries reach, so a name rule added to the grammar cannot be missed again.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class OoExpansionDeclarationSlotDriftTests
{
    /// <summary>The name rules a <c>def</c> label sits on that are NOT declaration slots, each with why.</summary>
    private static readonly Dictionary<Type, string> NotSlots = new()
    {
        [typeof(CobolParserCore.ClassNameContext)] = "an object-class-name is permitted here (§2023:11.3.4 GR6)",
        [typeof(CobolParserCore.InterfaceNameContext)] = "an interface-name is permitted here (§2023:11.3.4 GR6)",
        [typeof(CobolParserCore.OoParameterNameContext)] = "the USING clause's own formal (a parameter-name declares itself)",
        [typeof(CobolParserCore.ProcedureNameContext)] = "a paragraph or section header: its word stands under ParagraphName or SectionName, both slots",
        [typeof(CobolParserCore.CdSeriesNameContext)] = "wraps a data-name, which is the data-name slot",
        [typeof(CobolParserCore.ProgramNameContext)] = "PROGRAM-ID / FUNCTION-ID: a class, factory, object or method definition contains no program unit",
        [typeof(CobolParserCore.ProgramPrototypeNameContext)] = "a REPOSITORY specifier of the definition's own element: the §2023:8.3.2.2 census of that element refuses the word beside the formal",
        [typeof(CobolParserCore.FunctionNameContext)] = "a REPOSITORY specifier of the definition's own element: the §2023:8.3.2.2 census of that element refuses the word beside the formal",
    };

    [Fact]
    public void EveryNameRuleTheGrammarDefinesAWordThrough_IsASlotOrIsExempt()
    {
        var defined = typeof(CobolParserCore).GetNestedTypes(BindingFlags.Public)
            .Where(t => typeof(ParserRuleContext).IsAssignableFrom(t))
            .SelectMany(t => t.GetFields(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly))
            .Where(f => f.Name.StartsWith("def", StringComparison.Ordinal)
                && (f.FieldType.Name.EndsWith("NameContext", StringComparison.Ordinal)
                    || f.FieldType.Name.EndsWith("NameListContext", StringComparison.Ordinal)))
            .Select(f => f.FieldType)
            .Distinct()
            .ToList();
        Assert.NotEmpty(defined);   // a reflection that finds nothing proves nothing
        var missing = defined
            .Where(t => !OoExpansion.DeclarationSlots.ContainsKey(t) && !NotSlots.ContainsKey(t))
            .Select(t => t.Name)
            .Order()
            .ToList();
        Assert.True(missing.Count == 0,
            "name rules the grammar defines a word through that OoExpansion.DeclarationSlots does not ask (a parameter-name "
            + "written there would be substituted silently, §2023:11.3.4 GR6) and this test does not exempt: " + string.Join(", ", missing));
    }

    [Fact]
    public void NoRuleIsBothASlotAndExempt_AndEveryExemptionNamesARealDefinition()
    {
        Assert.Empty(NotSlots.Keys.Where(OoExpansion.DeclarationSlots.ContainsKey).Select(t => t.Name));
        var defined = typeof(CobolParserCore).GetNestedTypes(BindingFlags.Public)
            .SelectMany(t => t.GetFields(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly))
            .Where(f => f.Name.StartsWith("def", StringComparison.Ordinal))
            .Select(f => f.FieldType)
            .ToHashSet();
        Assert.Empty(NotSlots.Keys.Where(t => !defined.Contains(t)).Select(t => t.Name));
    }
}
