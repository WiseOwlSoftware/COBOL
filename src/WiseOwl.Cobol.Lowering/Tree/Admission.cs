// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One reason the IL emitter does not take a module.</summary>
/// <param name="Span">The COBOL statement the node lies in, or null outside every <see cref="StatementScope"/>.</param>
/// <param name="Text">The reason, in a few words.</param>
public sealed record AdmissionReason(StatementSpan? Span, string Text)
{
    /// <inheritdoc/>
    public override string ToString() => Span is null ? Text : $"{Text} ({Span.File}:{Span.Line})";
}

/// <summary>The verdict of <see cref="Admission.Decide"/>.</summary>
/// <param name="Admitted">True when the IL emitter takes the module.</param>
/// <param name="Reasons">Why not: every distinct reason; empty when admitted.</param>
public sealed record AdmissionResult(bool Admitted, ImmutableArray<AdmissionReason> Reasons);

/// <summary>
/// The one admission predicate: whether the IL emitter takes an <see cref="EmitModule"/>. It walks the tree that would be
/// printed, so the decision cannot disagree with the program: there is no pre-scan of the bound tree and the IL emitter has no refusal logic of its own.
/// The IL emitter prints every construct family (<see cref="EmitFamilies"/>); a node of none (<see cref="EmitFamily.None"/>) declines the module: a defect the checker reports too,
/// so a module never reaches IL with an unattributed node.
/// </summary>
public static class Admission
{
    /// <summary>Decide whether the IL emitter takes <paramref name="module"/>.
    /// Every node of the tree is judged where <see cref="EmitAttribution.Walk"/> attributes it: the units first, then the module's own declaration.</summary>
    public static AdmissionResult Decide(EmitModule module)
    {
        ArgumentNullException.ThrowIfNull(module);
        var seen = new HashSet<string>();
        var reasons = new List<AdmissionReason>();
        EmitAttribution.Walk(module, node =>
        {
            if (node.Family == EmitFamily.None && $"a {node.Kind} was built outside every family scope" is var text && seen.Add(text))
                reasons.Add(new AdmissionReason(node.Span, text));
            return true;
        });
        return new AdmissionResult(reasons.Count == 0, [.. reasons]);
    }
}
