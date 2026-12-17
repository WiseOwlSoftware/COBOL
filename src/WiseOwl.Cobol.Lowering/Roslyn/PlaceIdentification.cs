// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ ITEM IDENTIFICATION, DONE ONCE (ISO §2023:14.6.4) — the ONE mechanism that turns a
/// <see cref="Place"/> whose address is computed from RUN-TIME values (a subscript, a reference-modification
/// start/length, a Tier-B window offset) into a place whose address is FROZEN at the moment the statement begins.
/// <para>§2023:14.6.4 GR7 — "the identifiers within a statement are evaluated in left to right order as the first
/// operation of the execution of that statement" — and a verb whose own general rules add no other timing (INSPECT
/// §2023:14.9.22.4 GR6: "Item identification for any identifier is done only once as the first operation in the
/// execution of the INSPECT statement"; GR19 extends it across a format 3's two passes) owes exactly that. A
/// <see cref="Place"/> carries its subscripts as RENDER-TIME text, so an emitter that simply renders it at each point
/// of use re-evaluates the subscript there: <c>INSPECT YE(J) TALLYING J FOR ALL "A" REPLACING ALL "A" BY "Z"</c>
/// counted J up before the write-back, so the replaced image landed in <c>YE(4)</c>, not the <c>YE(1)</c> the
/// statement identified.</para>
/// <para>The binder decides what a statement identifies (<see cref="ItemIdentification.Freeze"/>, <c>OperandIdentification</c>) and records it as a <see cref="BoundIdentify"/>; this
/// renders the step (<see cref="Declarations"/>, <see cref="Declare"/>) and orders a store's sender before its receiver (<see cref="SenderFirst(BoundOperand, Place, string, Func{string, string})"/>).</para>
/// </summary>
internal static class PlaceIdentification
{
    /// <summary>⛔ THE SENDING OPERAND IS EVALUATED BEFORE THE RECEIVING OPERAND IS IDENTIFIED — the
    /// store <paramref name="store"/> of <paramref name="value"/> (the rendered sending value) into
    /// <paramref name="receiver"/>, ordered so that every run-time step of evaluating the sender happens before any
    /// run-time step of identifying the receiver.
    /// <para><b>The rule.</b> ISO §2023:14.9.25.4 GR1: "If identifier-1 is reference-modified, subscripted, or is a
    /// function-identifier, the reference modifier, subscript, or function-identifier is evaluated only once,
    /// immediately before data is moved to the first of the receiving operands", and "Item identification for
    /// identifier-2 is performed immediately before the data is moved to the respective data item" — the sender
    /// first, then each receiver. Which exception condition a statement raises when both sides fail is observable:
    /// §2023:14.9.49.4 GR11 selects the declarative by "the first one that occurs in the order of evaluation of the
    /// statement that causes the exception to exist".</para>
    /// <para><b>Why a store needs this at all.</b> A store renders as <c>&lt;receiver&gt; = &lt;value&gt;</c>, and C#
    /// evaluates the left operand's address first: <c>CobolTable.At(TB.T, CobolPosition&lt;PositionUse.Subscript&gt;.Read(I, …)) =
    /// CobolString.Store(CobolString.RefMod(X, …), 4)</c> range-tests the receiving subscript (EC-BOUND-SUBSCRIPT)
    /// before the sending reference modifier (EC-BOUND-REF-MOD), so <c>MOVE X(1:L) TO T(I)</c> ran the wrong USE
    /// declarative. A reference-modified receiver splices (<c>X = SpliceInto(X, start, length, value)</c>), whose
    /// start and length are converted before the value argument, so the same inversion reached it by argument order.
    /// When both sides identify at run time the value is evaluated into a block-scoped local first; otherwise the
    /// order is unobservable and the store is rendered as it always was.</para>
    /// <para>A caller whose verb identifies the receiver FIRST (§2023:14.6.4 GR7)'s left-to-right default with the receiver
    /// written first, as INITIALIZE's identifier-1) does not call this.</para></summary>
    public static string SenderFirst(BoundOperand sender, Place receiver, string value, Func<string, string> store) =>
        SenderFirstApplies(sender, receiver)
            ? $"{{ var {SendingValueLocal} = {value}; {store(SendingValueLocal)} }}"
            : store(value);

    /// <summary>⛔ THE ONE TEST OF WHETHER A STORE EVALUATES ITS SENDING VALUE FIRST (kb/Work PB6874): both the sender and the receiver identify an item at run time, so
    /// §2023:14.9.25.4 GR1's order (the sending operand is identified before the receiving one) is observable. The text (<see cref="SenderFirst"/>) and every converted family
    /// (<c>AlphanumericMove</c>, <c>SetNodes</c>) ask this, so the rule is stated once.</summary>
    public static bool SenderFirstApplies(BoundOperand sender, Place receiver) =>
        ItemIdentification.IdentifiesAtRunTime(sender) && ItemIdentification.IdentifiesAtRunTime(receiver);

    /// <summary>⛔ <see cref="SenderFirst(BoundOperand, Place, string, Func{string, string})"/> AS NODES, THE ONE NODE FORM OF §2023:14.9.25.4 GR1's ORDER: when <paramref name="keepsOrder"/> (the store keeps its statement's own order of identification) and <see cref="SenderFirstApplies"/>, the block of
    /// <see cref="SendingValueLocal"/>, of <paramref name="type"/>, holding <paramref name="value"/>, and the store <paramref name="store"/> makes of the local; otherwise the
    /// store of <paramref name="value"/> itself. Null when the store has no tree. Every converted family's store asks it (<c>AlphanumericMove</c>, <c>NumericMove</c>,
    /// <c>GroupMove</c>, <c>SetNodes</c>), so the local's name, its scope and the test are stated once in text and once in nodes.</summary>
    public static EmitStmt? SenderFirst(EmitBuilder b, bool keepsOrder, BoundOperand sender, Place receiver, EmitExpr value, EmitType type, Func<EmitExpr, EmitStmt?> store)
    {
        if (!keepsOrder || !SenderFirstApplies(sender, receiver)) return store(value);
        var sending = b.NewLocal(SendingValueLocal, type);
        return store(b.Load(b.LocalAt(sending))) is { } stored ? b.Block(b.LocalDecl(sending, value), stored) : null;
    }

    /// <summary>The block-scoped local <see cref="SenderFirst(BoundOperand, Place, string, Func{string, string})"/> evaluates the sending value into, in text and in nodes. Each use is its own
    /// block, and no store nests another, so one name serves every statement.</summary>
    internal const string SendingValueLocal = "__sending";

    /// <summary>⛔ AN IDENTIFICATION POINT RENDERED, EACH FRAGMENT A NODE WHERE IT BUILDS: <paramref name="step"/>'s declarations as the statement emitter's
    /// text would spell them, except that when the unit lowers a tree and <see cref="PlaceTree"/> builds the fragment, the declaration is a <see cref="LocalDecl"/> of
    /// <paramref name="family"/> and the local is declared to <see cref="PlaceTree"/>, so a place that names it (the debugging family's stores, which identify a
    /// receiver again into it: <see cref="IdentifyingLocal"/>) builds as nodes; any other fragment is the text declaration under the same name, and a place that names
    /// it keeps its text, which <paramref name="writeText"/> (the caller's own line writer) records.</summary>
    public static void Declare(EmitContext ctx, EmitFamily family, BoundIdentify step, Action<string> writeText)
    {
        foreach (var fragment in step.Fragments)
        {
            string name = LocalNames.Of(fragment.Local);
            if (ctx.Tree is { } tree)
            {
                var b = tree.Builder;
                using var scope = b.Family(family);
                if (PlaceTree.TryBuild(() => fragment.Value is { } position ? tree.Places.PositionOf(position) : tree.Places.RootStorage(fragment.Cell!), out var value))
                {
                    // an identification again assigns the local its statement-start step declared (§2023:14.6.4 GR7); one whose local the text declared stays text
                    if (step.Again)
                    {
                        if (!tree.Places.TryLocal(fragment.Local, out var declared)) { writeText($"{name} = {PositionOrRoot(fragment)};"); continue; }
                        ctx.Writer.Node(b.Do(b.Store(b.LocalAt(declared), value)));
                        continue;
                    }
                    var local = b.NewLocal(name, value.Type);
                    ctx.Writer.Node(b.LocalDecl(local, value));
                    tree.Places.Declare(fragment.Local, local);
                    continue;
                }
            }
            string text = PositionOrRoot(fragment);
            writeText($"{(step.Again ? "" : "var ")}{name} = {text};");
        }
    }

    /// <summary>⛔ AN IDENTIFICATION POINT WHOSE LOCALS ARE THE VARIABLES OF A CLOSURE ENVIRONMENT: <see cref="Declare"/>, except that each fragment the tree builds is
    /// assigned into a captured variable of <paramref name="environment"/> (<see cref="PlaceTree.Capture"/>) rather than declared as a local, and its local is added to
    /// <paramref name="fields"/>, the environment's variables (<see cref="EmitBuilder.DisplayClass"/>). A statement whose accessors read its identified storage from inside
    /// lambdas (a CALL's BY REFERENCE carriers, ISO §2023:14.9.4.4 GR3a and §2023:14.2.3 GR8) declares its identification this way, inside the environment's scope; a fragment
    /// the tree does not build keeps its text declaration, which no node names.</summary>
    public static void DeclareCaptured(EmitContext ctx, TreeEmission tree, EmitFamily family, BoundIdentify step, int environment, ICollection<Local> fields, Action<string> writeText)
    {
        var b = tree.Builder;
        using var scope = b.Family(family);
        foreach (var fragment in step.Fragments)
        {
            string name = LocalNames.Of(fragment.Local);
            if (step.Again || !PlaceTree.TryBuild(() => fragment.Value is { } position ? tree.Places.PositionOf(position) : tree.Places.RootStorage(fragment.Cell!), out var value))
            {
                writeText($"{(step.Again ? "" : "var ")}{name} = {PositionOrRoot(fragment)};");
                continue;
            }
            var local = b.NewLocal(name, value.Type);
            fields.Add(local);
            tree.Places.Declare(fragment.Local, local);
            tree.Places.Capture(local, environment);
            ctx.Writer.Node(b.Do(b.Store(b.Captured(environment, local), value)));
        }
    }

    /// <summary>⛔ THE SCOPE OF A CLOSURE ENVIRONMENT'S CAPTURED IDENTIFICATION: the statements that declare the captured locals (<see cref="DeclareCaptured"/>) and every statement that
    /// reads them stand in one <see cref="EmitBuilder.DisplayClass"/>. A statement that captures opens the frame around itself; a statement that wraps it and reads the same
    /// identified places after it (the after-statement fires of a debugging section, which read the triggering CALL's identified operand, X3.23-1985 USE FOR DEBUGGING GR5 d and
    /// §1985:IV.4.3.8) opens it first, around both, and the inner statement joins it. When nothing was captured, the statements stand as they were written.</summary>
    public static T InCaptureFrame<T>(EmitContext ctx, TreeEmission tree, Func<CaptureFrame, T> body)
    {
        if (tree.Places.Frame is { } open) return body(open);
        var b = tree.Builder;
        var frame = new CaptureFrame(b);
        T result = default!;
        ImmutableArray<EmitStmt> scope;
        tree.Places.Frame = frame;
        try { scope = StatementDoor.Capture(ctx.Writer, b, () => result = body(frame)); }
        finally { tree.Places.Frame = null; }
        if (frame.Fields.Count == 0)
            foreach (var statement in scope) ctx.Writer.Node(statement);
        else
            ctx.Writer.Node(b.DisplayClass(frame.Environment, [.. frame.Fields], capturesThis: true, b.Block(scope)));
        return result;
    }

    /// <summary>One open capture frame (<see cref="InCaptureFrame"/>): its closure environment, allocated when first named, and the variables captured into it.</summary>
    public sealed class CaptureFrame(EmitBuilder b)
    {
        private int? _environment;

        /// <summary>The frame's closure environment.</summary>
        public int Environment => _environment ??= b.NewEnvironment();

        /// <summary>The environment's variables, in the order they were captured.</summary>
        public List<Local> Fields { get; } = [];
    }

    private static string PositionOrRoot(IdentifiedFragment fragment) =>
        fragment.Value is { } at ? PositionRenderer.Render(at) : PlaceFacts.RootStorage(fragment.Cell!);
}
