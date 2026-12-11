// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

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
/// <para><b>Freeze</b> hoists each such run-time fragment into a caller-supplied local (<c>hoist</c> emits
/// <c>var __t = &lt;fragment&gt;;</c> and returns the local's name) and returns the place rewritten to read the
/// locals. A caller freezes every operand of the statement in SOURCE order (left to right, §2023:14.6.4), before the first
/// one is read or stored. A fragment that is a bare integer literal is left alone. A place kind this does not know
/// how to rewrite — a leaf with no run-time address (a register place, a RENAMES span) or a decoration that answers
/// a question about the operand's extent — is returned unchanged: the conservative answer is the unrewritten fragment,
/// never a wrong one.</para>
/// </summary>
internal static class PlaceIdentification
{
    /// <summary>The ONE hoist every verb emitter hands <see cref="Freeze(Place, Func{string, string})"/>: it writes
    /// <c>var __identN = &lt;fragment&gt;;</c> at the current point of the statement's emission and returns the local's
    /// name. A verb freezes ALL of its operands before it reads or stores any (§2023:14.6.4 GR7), so the locals are assigned
    /// at the head of the statement. INVOKE and the debug triggers share it; a verb the binder identifies for (BoundIdentify) does not use it.</summary>
    public static Func<string, string> Hoister(EmitContext ctx) => fragment =>
    {
        string name = $"__ident{ctx.Names.NextIdentTmp()}";
        ctx.Writer.Line($"var {name} = {fragment};");
        return name;
    };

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

    /// <summary>⛔ AN IDENTIFICATION POINT RENDERED (<see cref="BoundIdentify"/>; ISO §2023:14.6.4 GR7): each fragment the binder identified is
    /// evaluated into its statement local, in the step's (source) order, before the statement it precedes reads or stores anything. The binder decided
    /// what is identified and which local reads it; this only spells each declaration, and the statement emitter writes the lines.</summary>
    public static IEnumerable<string> Declarations(BoundIdentify step)
    {
        foreach (var fragment in step.Fragments)
        {
            // Exactly one of Value and Cell is set (IdentifiedFragment), so a fragment with no position is a cell.
            string value = fragment.Value is { } position ? PositionRenderer.Render(position) : PlaceRenderer.RootStorage(fragment.Cell!);
            yield return $"var {LocalNames.Of(fragment.Local)} = {value};";
        }
    }

    /// <summary>The operand with its data reference frozen — a field operand's <see cref="Place"/>; a literal, a
    /// figurative or a function result has no run-time address of its own and is returned unchanged. ⛔ A FUNCTION
    /// RESULT IS NOT THEREBY IDENTIFIED: only a function-bearing subscript of its argument was hoisted at bind time
    /// (<c>StatementBinder.SubscriptSegments</c>, <c>ProcedureBindState.PendingPreOps</c>), so a verb that identifies
    /// its operands once evaluates each function result into a local itself (<c>InspectEmitter.EmitBody</c>'s
    /// <c>Once</c>).</summary>
    public static BoundOperand? Freeze(BoundOperand? op, Func<string, string> hoist) =>
        op is BoundFieldOperand f ? f with { Place = Freeze(f.Place, hoist) } : op;

    /// <summary>⛔ A RECEIVER IDENTIFIED AT ITS STORE INTO LOCALS A FREEZE DECLARED — <paramref name="place"/> with its k-th
    /// run-time fragment the assignment of the fragment into <c>locals[k]</c> (<see cref="IdentifyingLocal"/>, <see cref="IdentifyingCell"/>: the text spells
    /// <c>(locals[k] = fragment)</c> and <see cref="PlaceTree"/> builds the same store), where <paramref name="locals"/> are the names
    /// <see cref="FreezeIntoLocals"/> hoisted the SAME place's fragments into, in its order. The store that renders it evaluates
    /// each fragment exactly where it would have (after the sending operand, §2023:14.9.25.4 GR1 and <see cref="SenderFirst"/>), once, and
    /// leaves the value in the local, so a reader of the frozen place afterwards (a debugging section's DEBUG-SUB-n and DEBUG-CONTENTS)
    /// describes the occurrence the store identified. A statement whose rules identify a receiver "immediately before the data is moved to
    /// the respective data item" (§1985:VI.6.19.4 GR2) asks this at the receiver's store; the statement-start freeze stands for a path that
    /// never reached it.</summary>
    public static Place IdentifyInto(Place place, IReadOnlyList<string> locals)
    {
        var into = new IntoLocals(locals);
        var identifying = ItemIdentification.Freeze(place, into);
        if (into.Taken != locals.Count)
            throw new InvalidOperationException($"the place identified at its store has {into.Taken} run-time fragments where its freeze hoisted {locals.Count}");
        return identifying;
    }

    /// <summary><see cref="IdentifyInto"/>'s hoist: the k-th fragment is an <see cref="IdentifyingLocal"/> (a cell an <see cref="IdentifyingCell"/>) into the k-th local.</summary>
    private sealed class IntoLocals(IReadOnlyList<string> locals) : IIdentificationHoist
    {
        public int Taken { get; private set; }

        public Position Hoist(Position position) => new PositionLocal(new IdentifyingLocal(Next(), position));

        public MethodLocal HoistCell(RootFieldSegment root) => new IdentifyingCell(Next(), root);

        private CSharpLocal Next() => Taken < locals.Count
            ? new CSharpLocal(locals[Taken++])
            : throw new InvalidOperationException($"the place identified at its store has more run-time fragments than the {locals.Count} its freeze hoisted");
    }

    /// <summary>⛔ A STATEMENT'S OPERAND FROZEN INTO STATEMENT LOCALS, EACH A NODE WHERE IT BUILDS: <paramref name="place"/> with every run-time address fragment evaluated
    /// into a local declared at the current point of the statement's emission, whose names are added to <paramref name="locals"/> in the freeze's order. When the unit lowers
    /// a tree and <see cref="PlaceTree"/> builds the fragment, the declaration is a <see cref="LocalDecl"/> of <paramref name="family"/> and the local is declared to
    /// <see cref="PlaceTree"/>, so a place frozen on it, or identified into it again at a store (<see cref="IdentifyInto"/>), builds as nodes; any other fragment is
    /// <see cref="Hoister"/>'s text under the same name, and a place that names it keeps its text.</summary>
    public static Place FreezeIntoLocals(EmitContext ctx, EmitFamily family, Place place, ICollection<string> locals) =>
        ItemIdentification.Freeze(place, new StatementLocals(ctx, family, locals));

    /// <summary><see cref="FreezeIntoLocals"/>'s hoist.</summary>
    private sealed class StatementLocals(EmitContext ctx, EmitFamily family, ICollection<string> locals) : IIdentificationHoist
    {
        public Position Hoist(Position position) =>
            CSharpLocal.Position(Declare(places => places.PositionOf(position), () => PositionRenderer.Render(position)));

        public MethodLocal HoistCell(RootFieldSegment root) =>
            new CSharpLocal(Declare(places => places.RootStorage(root), () => PlaceRenderer.RootStorage(root)));

        private string Declare(Func<PlaceTree, EmitExpr> node, Func<string> text)
        {
            if (ctx.Tree is { } tree)
            {
                var b = tree.Builder;
                using var scope = b.Family(family);
                if (PlaceTree.TryBuild(() => node(tree.Places), out var value))
                {
                    string declared = $"__ident{ctx.Names.NextIdentTmp()}";
                    var local = b.NewLocal(declared, value.Type);
                    ctx.Writer.Node(b.LocalDecl(local, value));
                    tree.Places.Declare(new CSharpLocal(declared), local);
                    locals.Add(declared);
                    return declared;
                }
            }
            string name = Hoister(ctx)(text());
            locals.Add(name);
            return name;
        }
    }

    /// <summary>The statements that identify <paramref name="place"/> again into the <paramref name="locals"/> its freeze declared — one
    /// <c>locals[k] = fragment;</c> per run-time fragment, in <see cref="Freeze(Place, Func{string, string})"/>'s order, each later fragment
    /// reading the locals already re-assigned — for a statement whose rules identify an operand at a point of their own that is no single store
    /// (an implicit INITIALIZE statement, §2023:14.9.20.4 GR3). <see cref="IdentifyInto"/> is the store-shaped twin.</summary>
    public static IReadOnlyList<string> IdentifyAgain(Place place, IReadOnlyList<string> locals)
    {
        var statements = new List<string>(locals.Count);
        Freeze(place, fragment =>
        {
            if (statements.Count == locals.Count)
                throw new InvalidOperationException($"the place identified again has more run-time fragments than the {locals.Count} its freeze hoisted");
            string local = locals[statements.Count];
            statements.Add($"{local} = {fragment};");
            return local;
        });
        if (statements.Count != locals.Count)
            throw new InvalidOperationException($"the place identified again has {statements.Count} run-time fragments where its freeze hoisted {locals.Count}");
        return statements;
    }

    /// <summary>The place with every run-time address fragment hoisted through <paramref name="hoist"/>, which returns the C# text the
    /// frozen place renders in the fragment's stead (a local's name; <see cref="IdentifyInto"/>'s assignment into one). The walk is
    /// the bound tree's (<see cref="ItemIdentification.Freeze"/>); this renders each fragment it finds and names the local.</summary>
    public static Place Freeze(Place place, Func<string, string> hoist) => ItemIdentification.Freeze(place, new TextHoist(hoist));

    /// <summary>The C# hoist: a position is rendered (<see cref="PositionRenderer"/>) and a cell is read through its root's storage,
    /// never through the guard; the local is the backend's own (a <see cref="CSharpLocal"/>, never a name on a member root).</summary>
    private sealed class TextHoist(Func<string, string> hoist) : IIdentificationHoist
    {
        public Position Hoist(Position position) => CSharpLocal.Position(hoist(PositionRenderer.Render(position)));

        public MethodLocal HoistCell(RootFieldSegment root) => new CSharpLocal(hoist(PlaceRenderer.RootStorage(root)));
    }
}
