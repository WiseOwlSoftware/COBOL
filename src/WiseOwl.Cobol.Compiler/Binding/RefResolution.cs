// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What the reference resolver answered for one written data reference — exactly one of three things.</summary>
public enum RefOutcome
{
    /// <summary>The reference denotes storage: <see cref="RefResolution.Place"/> is set.</summary>
    Place,
    /// <summary>The SOURCE is wrong and the resolver has REPORTED the rule it breaks — an undefined name
    /// (§2023:8.4.2.1), a subscript on a non-table item (§2023:8.4.2.3.3 SR2), something in a subscript position that is not
    /// a subscript (§2023:8.4.2.3.2), a reference to a declaration that was itself refused, …. A caller binds a refusal
    /// node; the statement funnel's refusal ledger fails the compile (COBOL2362) if the claim was false.</summary>
    Reported,
    /// <summary>A LEGAL reference in a shape WiseOwl COBOL has not built. The resolver has already put it on the
    /// unbuilt-operand ledger, so the statement funnel announces it (COBOL1756) even if the caller dropped it;
    /// <see cref="RefResolution.Shape"/> names which shape, and <see cref="DeferredShapes"/> names who owns
    /// building it.</summary>
    Deferred,
}

/// <summary>The text and the owner of each <see cref="DeferredShape"/> — ONE table, read by the ledger note, the
/// refusal nodes and the drift test.</summary>
public static class DeferredShapes
{
    /// <summary>The run-time guard text for <paramref name="shape"/>, naming its owner.</summary>
    public static string Describe(DeferredShape shape) => shape switch
    {
        DeferredShape.UnroutedSpecialRegister =>
            "a special register in a position that does not yet read it (ISO §2023:8.4.3.14 / §2023:8.4.3.15)",
        DeferredShape.DynamicWholeTable =>
            "a whole OCCURS DYNAMIC table in this position",
        DeferredShape.NestedClassBacking =>
            "a REDEFINES view whose backing has no access path in this position",
        DeferredShape.UnbuiltAccessPath =>
            "a table reference with no access path in this position",
        DeferredShape.NumericRefModSubstrate =>
            "reference modification of a numeric item with no character image",
        DeferredShape.SegmentWithoutStatement =>
            "an expression subscript outside a statement",
        DeferredShape.DeferredSegmentOperand =>
            "a subscript whose operand is not yet implemented",
        _ => throw new ArgumentOutOfRangeException(nameof(shape), shape, "DeferredShape without a description (kb/Work PB1030)"),
    };
}

/// <summary>⛔ THE REFERENCE RESOLVER'S ANSWER, CLOSED. A bare <c>Place?</c> answer would leave a null meaning one of three incompatible things — the name identifies nothing (reported), the
/// source is otherwise wrong (sometimes reported), or the shape is legal and not built (never reported) — so every
/// caller would guess, and guess differently: report its own "unresolvable" error on top of the
/// resolver's COBOL1639, bind a run-time <c>NotImplemented</c> for an ILLEGAL subscript
/// (<c>DISPLAY E("A")</c> would compile with a warning and abort the run unit), or tell the
/// cases apart only by whether the statement happened to draw an error. The answer is one of
/// <see cref="RefOutcome"/>'s three, a caller's refusal node is chosen FROM it (<see cref="Refusal"/>,
/// <see cref="OperandError"/>, <see cref="ExprError"/>, <see cref="BoolError"/>), and a silent null is
/// unrepresentable: a Reported answer is checked by the refusal ledger, a Deferred one is on the unbuilt
/// ledger before the caller sees it.</summary>
public sealed class RefResolution
{
    /// <summary>Which of the three answers this is.</summary>
    public RefOutcome Outcome { get; }

    /// <summary>The storage the reference denotes — non-null exactly when <see cref="Outcome"/> is
    /// <see cref="RefOutcome.Place"/>.</summary>
    public Place? Place { get; }

    /// <summary>The deferred shape — meaningful only when <see cref="Outcome"/> is <see cref="RefOutcome.Deferred"/>.</summary>
    public DeferredShape Shape { get; }

    /// <summary>The reference as written, for the refusal nodes' text.</summary>
    public string Written { get; }

    /// <summary>The storage of an item whose DESCRIPTION was refused where it is written (<see cref="Model.PicInfo.IsPlaceholder"/>), on the
    /// <see cref="RefOutcome.Reported"/> answer the reference then has; null on every other answer. It is no operand: nothing is known of
    /// the item's class, category, usage or size, so no statement may judge or build with it. It serves the few rules
    /// that turn on which item a reference names and not on what the item is (a constant record's item is not a receiving operand).</summary>
    internal Place? DescriptionRefused { get; private init; }

    private RefResolution(RefOutcome outcome, Place? place, DeferredShape shape, string written)
    {
        Outcome = outcome; Place = place; Shape = shape; Written = written;
    }

    internal static RefResolution Resolved(Place place, string written) => new(RefOutcome.Place, place, default, written);

    /// <summary>This answer with its place written at <paramref name="reference"/> (<see cref="WrittenPositions"/>).</summary>
    internal RefResolution At(Antlr4.Runtime.ParserRuleContext reference) =>
        Place is { } place ? new(Outcome, place.PlacedAt(reference), Shape, Written) : this;

    internal static RefResolution Refused(string written) => new(RefOutcome.Reported, null, default, written);

    /// <summary>The answer for a reference that is itself well formed and names an item whose description was refused.</summary>
    internal static RefResolution RefusedDescriptionOf(Place place, string written) => new(RefOutcome.Reported, null, default, written) { DescriptionRefused = place };

    internal static RefResolution Deferred(DeferredShape shape, string written) => new(RefOutcome.Deferred, null, shape, written);

    /// <summary>The unbuilt-ledger / run-time guard text of a <see cref="RefOutcome.Deferred"/> answer.</summary>
    public string Feature => $"reference '{Written}' — {DeferredShapes.Describe(Shape)}";

    private void RequireNoPlace()
    {
        if (Outcome == RefOutcome.Place)
            throw new InvalidOperationException($"reference '{Written}' resolved; it has no refusal (kb/Work PB1030)");
    }

    /// <summary>The place, or null with a diagnostic GUARANTEED — for a position whose caller has no node that can
    /// carry a deferral (a helper answering "place or already reported", a pointer or object-reference operand
    /// screened for its category next). A <see cref="RefOutcome.Deferred"/> shape is reported there as
    /// recognized-not-implemented (COBOL0899, an error: the staged-loud posture the receiving chokepoint
    /// takes), so the caller's null always means "reported" and its own category diagnostic is never issued for
    /// a reference that did not resolve.</summary>
    public Place? PlaceOrReported(EditionContext edition)
    {
        if (Outcome == RefOutcome.Deferred)
            edition.Error(Editions.Diagnostics.DiagnosticCatalog.ReferenceShapeNotImplemented,
                $"{Feature}: WiseOwl COBOL does not yet implement this reference shape in this position (DESIGN §1.4)");
        return Place;
    }

    /// <summary>The STATEMENT-level node for a reference that did not resolve:a callee-reported
    /// <see cref="BoundRejected"/> for <see cref="RefOutcome.Reported"/>, a <see cref="BoundUnsupported"/> for
    /// <see cref="RefOutcome.Deferred"/>.</summary>
    public BoundStatement Refusal(EditionContext edition)
    {
        RequireNoPlace();
        return Outcome == RefOutcome.Reported ? BoundRejected.Reported(edition) : new BoundUnsupported(Feature);
    }

    /// <summary>The OPERAND-level node for a reference that did not resolve.</summary>
    public BoundOperandError OperandError(EditionContext edition)
    {
        RequireNoPlace();
        return Outcome == RefOutcome.Reported
            ? BoundFailure.Refused<BoundOperandError>(edition, $"reference '{Written}'")
            : BoundFailure.Carry<BoundOperandError>(Feature, unbuilt: true);   // already on the unbuilt ledger (the resolver put it there)
    }

    /// <summary>The EXPRESSION-level node for a reference that did not resolve.</summary>
    public BoundExprError ExprError(EditionContext edition)
    {
        RequireNoPlace();
        return Outcome == RefOutcome.Reported
            ? BoundFailure.Refused<BoundExprError>(edition, $"reference '{Written}'")
            : BoundFailure.Carry<BoundExprError>(Feature, unbuilt: true);
    }

    /// <summary>The CONDITION-level node for a reference that did not resolve.</summary>
    public BoundBoolError BoolError(EditionContext edition)
    {
        RequireNoPlace();
        return Outcome == RefOutcome.Reported
            ? BoundFailure.Refused<BoundBoolError>(edition, $"reference '{Written}'")
            : BoundFailure.Carry<BoundBoolError>(Feature, unbuilt: true);
    }
}
