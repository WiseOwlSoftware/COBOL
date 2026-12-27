// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// <b>An invocation site</b>, everything the §2023:14.9.23 binder reads off a statement, abstracted so the
/// §2023:8.4.3.4 inline form reaches the same receiver resolution, the same roster selection and the same §2023:14.8
/// conformance. §2023:8.4.3.4.4 GR1 does not merely resemble INVOKE, it defines the inline form as one of four
/// INVOKE statements, and §2023:8.4.3.4.3 SR3 requires that statement to be valid under §2023:14.9.23's own syntax
/// rules, so a second activation path would be a second answer to one rule.
/// </summary>
internal sealed class InvocationSite
{
    /// <summary>The argument operands in written order.</summary>
    public required IReadOnlyList<InvocationArg> Args { get; init; }

    /// <summary>Whether an argument phrase was written at all (INVOKE's USING, or the inline form's
    /// parenthesised list). Distinct from an empty <see cref="Args"/>: the standard class BASE's methods (ISO §2023:16.2,
    /// no USING phrase in either header) reject the phrase, not merely a non-empty one.</summary>
    public required bool ArgsWritten { get; init; }

    /// <summary>The literal-1 that names the method, or null when a constant-name stands for it (§2023:13.10.3 SR2): the reference written is
    /// then the constant's.</summary>
    public Core.LiteralContext? MethodName { get; init; }

    /// <summary>INVOKE's written RETURNING identifier; null for the inline form.</summary>
    public Core.DataReferenceContext? ReturningRef { get; init; }

    /// <summary>The inline form: "a returning item is implicitly specified in the activating element when a
    /// function or inline method invocation is referenced" (ISO §2023:14.8.3.1), so the activation delivers into
    /// §2023:8.4.3.4.4 GR1c temporary rather than into a written identifier.</summary>
    public bool ReturningImplicit { get; init; }

    /// <summary>How the site names itself in a diagnostic: <c>INVOKE</c> or
    /// <c>the inline method invocation of</c>.</summary>
    public required string Verb { get; init; }

    /// <summary>The inline form as the source writes it, through this site's segment; empty for INVOKE, whose result goes to a written
    /// identifier.</summary>
    public string Written { get; init; } = "";

    /// <summary>Set by the resolved-invocation tail when <see cref="ReturningImplicit"/> holds: the
    /// §2023:8.4.3.4.4 GR1 b)/c) temporary the activation delivers into, which the inline expression then reads.
    /// </summary>
    public Place? ImplicitReturningPlace { get; set; }

    /// <summary>The INVOKE statement's own reading of the site (§2023:14.9.23.2).</summary>
    public static InvocationSite OfInvokeStatement(Core.InvokeStatementContext inv)
    {
        var raw = inv.invokeUsing()?.invokeArgument() ?? [];
        var args = new InvocationArg[raw.Length];
        for (int i = 0; i < raw.Length; i++) args[i] = InvocationArg.OfInvokeArgument(raw[i]);
        return new InvocationSite
        {
            Args = args,
            ArgsWritten = inv.invokeUsing() is not null,
            MethodName = inv.invokeMethodName().litMethodName1,
            ReturningRef = inv.invokeReturning()?.receivingIdentifier().dataReference(),
            Verb = "INVOKE",
        };
    }

    /// <summary>One <c>:: literal-1 [ ( arguments ) ]</c> segment of an inline method invocation
    /// (§2023:8.4.3.4.2); <paramref name="written"/> is the invocation through it.</summary>
    public static InvocationSite OfInlineSegment(Core.InlineInvocationSegmentContext seg, string written)
    {
        var raw = seg.argumentList()?.argument() ?? [];
        var args = new InvocationArg[raw.Length];
        for (int i = 0; i < raw.Length; i++) args[i] = InvocationArg.OfInlineArgument(raw[i]);
        return new InvocationSite
        {
            Args = args,
            MethodName = seg.litMethodName1,
            ArgsWritten = seg.argumentList() is not null,   // the pair holds at least one argument (§2023:8.4.3.4.2)
            ReturningImplicit = true,
            Verb = "the inline method invocation of",
            Written = written,
        };
    }
}
