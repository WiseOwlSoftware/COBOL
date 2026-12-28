// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// Item identification, done once (ISO §2023:14.6.4): the one mechanism that turns a
/// <see cref="Place"/> whose address is computed from run-time values (a subscript, a reference-modification
/// start/length, a Tier-B window offset) into a place whose address is frozen at the moment the statement begins.
/// <para>§2023:14.6.4 GR7 ("the identifiers within a statement are evaluated in left to right order as the first
/// operation of the execution of that statement") and a verb whose own general rules add no other timing (INSPECT
/// §2023:14.9.22.4 GR6: "Item identification for any identifier is done only once as the first operation in the
/// execution of the INSPECT statement"; GR19 extends it across a format 3's two passes) owes exactly that. A
/// <see cref="Place"/> carries its subscripts as expressions, so an emitter that simply builds it at each point
/// of use re-evaluates the subscript there: in <c>INSPECT YE(J) TALLYING J FOR ALL "A" REPLACING ALL "A" BY "Z"</c>,
/// which counts J up before the write-back, the replaced image would land in another occurrence than the one the
/// statement identified.</para>
/// <para>The binder decides what a statement identifies (<see cref="ItemIdentification.Freeze"/>, <c>OperandIdentification</c>) and records it as a <see cref="BoundIdentify"/>; this
/// renders the step (<see cref="Declare"/>) and orders a store's sender before its receiver (<see cref="SenderFirst"/>).</para>
/// </summary>
internal static class PlaceIdentification
{
    /// <summary>The one test of whether a store evaluates its sending value first: both the sender and the receiver identify an item at run time, so
    /// §2023:14.9.25.4 GR1's order (the sending operand is identified before the receiving one) is observable. <see cref="SenderFirst"/> and every family whose store
    /// keeps the order itself ask this, so the rule is stated once.</summary>
    public static bool SenderFirstApplies(BoundOperand sender, Place receiver) =>
        ItemIdentification.IdentifiesAtRunTime(sender) && ItemIdentification.IdentifiesAtRunTime(receiver);

    /// <summary>The sending operand is evaluated before the receiving operand is identified: the
    /// store <paramref name="store"/> of <paramref name="value"/> (the sending value) into
    /// <paramref name="receiver"/>, ordered so that every run-time step of evaluating the sender happens before any
    /// run-time step of identifying the receiver.
    /// <para><b>The rule.</b> ISO §2023:14.9.25.4 GR1: "If identifier-1 is reference-modified, subscripted, or is a
    /// function-identifier, the reference modifier, subscript, or function-identifier is evaluated only once,
    /// immediately before data is moved to the first of the receiving operands", and "Item identification for
    /// identifier-2 is performed immediately before the data is moved to the respective data item", the sender
    /// first, then each receiver. Which exception condition a statement raises when both sides fail is observable:
    /// §2023:14.9.49.4 GR11 selects the declarative by "the first one that occurs in the order of evaluation of the
    /// statement that causes the exception to exist".</para>
    /// <para><b>Why a store needs this at all.</b> A store renders as <c>&lt;receiver&gt; = &lt;value&gt;</c>, and C#
    /// evaluates the left operand's address first: <c>CobolTable.At(TB.T, CobolPosition&lt;PositionUse.Subscript&gt;.Read(I, …)) =
    /// CobolString.Store(CobolString.RefMod(X, …), 4)</c> range-tests the receiving subscript (EC-BOUND-SUBSCRIPT)
    /// before the sending reference modifier (EC-BOUND-REF-MOD), so <c>MOVE X(1:L) TO T(I)</c> would run the wrong USE
    /// declarative. A reference-modified receiver splices (<c>X = SpliceInto(X, start, length, value)</c>), whose
    /// start and length are converted before the value argument, so argument order inverts it the same way.
    /// When both sides identify at run time the value is evaluated into a block-scoped local first; otherwise the
    /// order is unobservable and the store is rendered directly.</para>
    /// <para>A caller whose verb identifies the receiver first (§2023:14.6.4 GR7's left-to-right default with the receiver
    /// written first, as INITIALIZE's identifier-1) does not call this.</para>
    /// <para>The local, <see cref="SendingValueLocal"/> of <paramref name="type"/>, is made only when <paramref name="keepsOrder"/> (the store keeps its statement's own order of
    /// identification) and <see cref="SenderFirstApplies"/>; otherwise the store is of <paramref name="value"/> itself. Null when the store has no tree.</para></summary>
    public static EmitStmt? SenderFirst(EmitBuilder b, bool keepsOrder, BoundOperand sender, Place receiver, EmitExpr value, EmitType type, Func<EmitExpr, EmitStmt?> store)
    {
        if (!keepsOrder || !SenderFirstApplies(sender, receiver)) return store(value);
        value = b.ExaminedInPlace(value);
        var sending = b.NewLocal(SendingValueLocal, EmitTypeText.Same(value.Type, InPlaceText.Examined) ? value.Type : type);
        return store(b.Load(b.LocalAt(sending))) is { } stored ? b.Block(b.LocalDecl(sending, value), stored) : null;
    }

    /// <summary>The block-scoped local <see cref="SenderFirst"/> evaluates the sending value into. Each use is its own
    /// block, and no store nests another, so one name serves every statement.</summary>
    internal const string SendingValueLocal = "__sending";

    /// <summary>An identification point as nodes: each fragment of <paramref name="step"/> is a <see cref="LocalDecl"/> of <paramref name="family"/> holding the position or
    /// the root's storage <see cref="PlaceTree"/> builds, and its local is declared to the place tree, so a place that names it (the debugging family's stores, which identify a
    /// receiver again into it: <see cref="IdentifyingLocal"/>) builds as nodes. An identification again assigns the local its statement-start step declared (§2023:14.6.4 GR7).
    /// A fragment the place tree cannot build is refused (<see cref="PlaceTree.UnbuiltPlaceException"/>). The tests of an operand's bounds
    /// (<see cref="IdentifiedFragment.WhenChecked"/>) are emitted where <paramref name="checking"/>'s statement checks the condition. Returns the step's statements.</summary>
    public static ImmutableArray<EmitStmt> Declare(EmitContext ctx, EmitFamily family, BoundIdentify step, EcState? checking = null)
    {
        var tree = ctx.RequiredTree("an identification point");
        var b = tree.Builder;
        using var scope = b.Family(family);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var fragment in step.Fragments)
        {
            if (fragment is { WhenChecked: true, Bounds: { } place })
            {
                foreach (var test in ItemIdentification.BoundsTests(place))
                    if (checking is not null && (checking.Checks(test.Condition) || (test.Subscript is not null && checking.Checks("EC-BOUND-SUBSCRIPT"))))
                        body.Add(b.Do(tree.Places.BoundsTest(test)));
                continue;
            }
            // A formal parameter passed on whole is no reference of it (§2023:14.9.23.4 GR10, §2023:14.9.4.4 GR12: "except as an argument"), so its bounds are tested only
            // where it is present; an omitted one stays omitted in the activated element (§2023:8.8.4.8.4 GR1c).
            if (fragment.Bounds is { } passed && ctx.Element.WholeFormalProbe(passed) is { } formal)
            {
                body.Add(b.If(b.Unary(UnaryOp.Not, ActivatedFormalEmitter.Omitted(b, tree, ctx.Element, formal)), b.Block(b.Do(tree.Places.BoundsTest(passed)))));
                continue;
            }
            var value = fragment.Value is { } position ? tree.Places.PositionOf(position)
                : fragment.Bounds is { } tested ? tree.Places.BoundsTest(tested) : tree.Places.RootStorage(fragment.Cell!);
            if (step.Again)
            {
                if (!tree.Places.TryLocal(fragment.Local, out var declared))
                    throw new InvalidOperationException($"an identification again of {fragment.Local}, which its statement-start step did not declare");
                body.Add(b.Do(b.Store(b.LocalAt(declared), value)));
                continue;
            }
            // A step the statement runs at several points (an operand of every implicit INITIALIZE or OPEN statement, a PERFORM's AFTER … FROM set at the
            // start and again in the loop around it) declares its locals at each, in one C# scope or in one inside the other, so each declaration has a name of its own.
            string name = LocalNames.Of(fragment.Local);
            int before = tree.Places.TimesIdentified(fragment.Local);
            var local = b.NewLocal(before == 0 ? name : $"{name}_{before}", value.Type);
            body.Add(b.LocalDecl(local, value));
            tree.Places.Declare(fragment.Local, local);
        }
        return body.ToImmutable();
    }
}
