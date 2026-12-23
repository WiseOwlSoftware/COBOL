// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// ⭐ THE boolean-operator INTRODUCTION gate — ONE rule, asked once per SITE that hosts a top-level boolean expression,
/// in BOTH lanes. B-AND / B-OR / B-XOR / B-NOT are a COBOL-2002 introduction (ISO §2023:8.7.2) and the four boolean SHIFT
/// operators a COBOL-2023 one (§2023:8.8.2 GR8; Annex E.2 item 3), each checked through the ONE
/// <see cref="ConstructRegistry"/> funnel so the code and the §2023:4.2 severity are the registry's.
/// <para><b>Why it lives in the frontend.</b> A compile-time boolean expression (ISO §2023:7.3.7.2 — "formed in accordance
/// with 8.8.2") is evaluated by the conditional-compilation stage, before any compiler pass exists, from a directive
/// FRAGMENT parse the compilation-unit walk never reaches. The gate is no private body of
/// <c>VersionConformancePass</c>, which would let <c>&gt;&gt;DEFINE G AS B"1100" B-SHIFT-L 1</c> compile clean at 2002 and 2014
/// while the runtime twin <c>COMPUTE B1 = B1 B-SHIFT-L 1</c> is COBOL0900. Both lanes call
/// THIS body: the pass per grammar site, the directive stage per evaluated fragment.
/// <c>BooleanExpressionGateSiteDriftTests</c> enumerates the grammar sites and pins that each is gated and that the
/// body is written once.</para>
/// <para><b>Per site, not per node</b>: the tiers nest through parentheses and the relation form, so a gate hanging off
/// the tier rule would fire once per nesting level; one call per site with that site's operand(s) fires once. An argument
/// inside a site's operand is a site of its own (<see cref="BooleanOperatorTokens.Contains"/>), so its operator is not the
/// enclosing expression's and is reported once, where it stands.</para>
/// </summary>
public static class BooleanOperatorGate
{
    /// <summary>The operator constructs, each with the tokens that write it and the words its report names: the ONE table
    /// <see cref="Check"/> reports from and <see cref="Refuses"/> reads, so the two cannot disagree.</summary>
    private static readonly (string Construct, Func<int, bool> Writes, string What)[] OperatorConstructs =
    [
        (Constructs.BooleanOperators2002, BooleanOperatorTokens.IsBinaryOrNot, "the boolean operators (B-AND/B-OR/B-XOR/B-NOT)"),
        (Constructs.BooleanShiftOperators2023, BooleanOperatorTokens.IsShift, "the boolean shift operators (B-SHIFT-L/R/LC/RC)"),
    ];

    /// <summary>Report each boolean-operator construct <paramref name="operands"/> use that
    /// <paramref name="edition"/> has not introduced. The token classification is
    /// <see cref="BooleanOperatorTokens"/>, the ONE list.</summary>
    /// <param name="edition">The targeted edition.</param>
    /// <param name="sink">The caller's positioned diagnostic sink.</param>
    /// <param name="operands">The site's operand subtree(s); a null entry (an absent optional operand) is skipped.</param>
    public static void Check(EditionInfo edition, IDiagnosticSink sink, params IParseTree?[] operands)
    {
        foreach (var (construct, writes, what) in OperatorConstructs)
            if (Writes(operands, writes))
                ConstructRegistry.Check(edition, sink, construct, what);
    }

    /// <summary>The quiet twin of <see cref="Check"/> (<see cref="ConstructRegistry.GateErrorCodeAt"/>): whether
    /// <see cref="Check"/> reports an ERROR for <paramref name="operands"/> at <paramref name="edition"/>. A binder that finds a
    /// construct its edition lacks reads it, and where it is true that report is the whole answer (below
    /// COBOL-2002 a boolean-operator COMPUTE is no Format 2 the binder may ask rules of).</summary>
    public static bool Refuses(EditionInfo edition, params IParseTree?[] operands) =>
        OperatorConstructs.Any(c => Writes(operands, c.Writes) && ConstructRegistry.GateErrorCodeAt(edition, c.Construct) is not null);

    private static bool Writes(IParseTree?[] operands, Func<int, bool> isOperator) =>
        operands.Any(t => t is not null && BooleanOperatorTokens.Contains(t, isOperator));
}
