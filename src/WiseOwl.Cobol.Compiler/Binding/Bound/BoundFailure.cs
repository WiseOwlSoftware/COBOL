// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ THE ONE FAILURE A BOUND ERROR NODE CARRIES, IN EVERY VALUE CHANNEL. An error node
/// can never compile SILENTLY into a run-time abort: it is obtained only as a REFUSAL (the source is wrong and the site
/// reported the rule; the one statement funnel fails the compile with the ledger's descriptor if the statement drew no
/// error), as an UNBUILT shape (WiseOwl COBOL's gap, announced by that funnel as COBOL1756), or CARRIED from another channel's
/// node already on the ledger. The rule is written here once; each channel's error node (<see cref="BoundExprError"/>,
/// <see cref="BoundOperandError"/>, <see cref="BoundBoolError"/>, <see cref="BoundConditionError"/>) wraps one and keeps a
/// private constructor, so every channel has the same four factories and the same unbuilt mark. The four copies this
/// replaced had drifted: the boolean channel had no Report or Unbuilt, and the condition node no unbuilt mark at all.</summary>
public readonly record struct BoundFailure
{
    /// <summary>What could not be bound — the text of the run-time guard.</summary>
    public string Feature { get; }

    /// <summary>True for a shape WiseOwl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt { get; }

    private BoundFailure(string feature, bool unbuilt) { Feature = feature; IsUnbuilt = unbuilt; }

    /// <summary>The source is wrong and the caller has reported the rule it breaks: the refusal goes on the ledger under the
    /// channel's descriptor (<see cref="IBoundErrorNode{TSelf}.RefusalLedger"/>: COBOL2362, <c>UnreportedRefusal</c>, unless the
    /// channel names its own), which fails the compile if nothing else did.</summary>
    public static TNode Refused<TNode>(EditionContext edition, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.NoteRefusal(TNode.RefusalLedger, TNode.RefusalNote(feature));
        return TNode.Of(new(feature, unbuilt: false));
    }

    /// <summary>Report <paramref name="message"/> under <paramref name="rule"/> and return the refusal — the operand twin of
    /// <see cref="BoundRejected.Report(EditionContext, Editions.Diagnostics.DiagnosticDescriptor, string)"/>.</summary>
    public static TNode Report<TNode>(EditionContext edition, Editions.Diagnostics.DiagnosticDescriptor rule,
        string message, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.Error(rule, message);
        return Refused<TNode>(edition, feature);
    }

    /// <summary>The same for the message an arm states, with the site's <paramref name="values"/>.</summary>
    public static TNode Report<TNode>(EditionContext edition, Editions.Diagnostics.DiagnosticArm arm, string feature,
        params ReadOnlySpan<object?> values) where TNode : IBoundErrorNode<TNode> =>
        Report<TNode>(edition, arm.Descriptor, arm.Render(edition.Edition, values), feature);

    /// <summary>A legal shape WiseOwl COBOL has not built — announced by the statement funnel (COBOL1756).</summary>
    public static TNode Unbuilt<TNode>(EditionContext edition, string feature) where TNode : IBoundErrorNode<TNode>
    {
        edition.NoteUnbuilt(feature);
        return TNode.Of(new(feature, unbuilt: true));
    }

    /// <summary>The SAME failure carried into another value channel — already on the ledger, so not re-noted.</summary>
    public static TNode Carry<TNode>(string feature, bool unbuilt) where TNode : IBoundErrorNode<TNode> =>
        TNode.Of(new(feature, unbuilt));
}

/// <summary>A value channel's error node (<see cref="BoundFailure"/>): it wraps the one failure, and only
/// <see cref="BoundFailure"/>'s factories make one (<see cref="Of"/> is implemented explicitly, so it is reachable only through
/// the constraint those factories carry).</summary>
public interface IBoundErrorNode<TSelf> where TSelf : IBoundErrorNode<TSelf>
{
    /// <summary>The node carrying <paramref name="failure"/>.</summary>
    static abstract TSelf Of(BoundFailure failure);

    /// <summary>The descriptor an unreported refusal in this channel fails the compile under.</summary>
    static virtual Editions.Diagnostics.DiagnosticDescriptor RefusalLedger => Editions.Diagnostics.DiagnosticCatalog.UnreportedRefusal;

    /// <summary>The ledger's wording of a refused <paramref name="feature"/>.</summary>
    static virtual string RefusalNote(string feature) => feature;
}
