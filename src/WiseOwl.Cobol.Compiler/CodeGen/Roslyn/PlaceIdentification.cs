// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;

namespace WiseOwl.Cobol.Compiler.CodeGen.Roslyn;

/// <summary>
/// ⛔ ITEM IDENTIFICATION, DONE ONCE (ISO §2023:14.6.4; kb/Work PB1123) — the ONE mechanism that turns a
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
/// a question about the operand's extent — is returned unchanged: the conservative answer is the pre-PB1123 one,
/// never a wrong one.</para>
/// </summary>
internal static class PlaceIdentification
{
    /// <summary>The ONE hoist every verb emitter hands <see cref="Freeze(Place, Func{string, string})"/>: it writes
    /// <c>var __identN = &lt;fragment&gt;;</c> at the current point of the statement's emission and returns the local's
    /// name. A verb freezes ALL of its operands before it reads or stores any (§2023:14.6.4 GR7), so the locals are assigned
    /// at the head of the statement. UNSTRING and INSPECT (kb/Work PB1123) share it, and so does any verb adopted
    /// next.</summary>
    public static Func<string, string> Hoister(EmitContext ctx) => fragment =>
    {
        string name = $"__ident{ctx.Names.NextIdentTmp()}";
        ctx.Writer.Line($"var {name} = {fragment};");
        return name;
    };

    /// <summary>⛔ THE SENDING OPERAND IS EVALUATED BEFORE THE RECEIVING OPERAND IS IDENTIFIED (kb/Work PB3261) — the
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
        IdentifiesAtRunTime(sender) && IdentifiesAtRunTime(receiver)
            ? $"{{ var {SendingValueLocal} = {value}; {store(SendingValueLocal)} }}"
            : store(value);

    /// <summary>The block-scoped local <see cref="SenderFirst"/> evaluates the sending value into. Each use is its own
    /// block, and no store nests another, so one name serves every statement.</summary>
    private const string SendingValueLocal = "__sending";

    /// <summary>⛔ DOES IDENTIFYING THIS OPERAND EVALUATE ANYTHING AT RUN TIME? — the question <see cref="SenderFirst"/>
    /// asks of each side. A field operand answers by its <see cref="Place"/>; a literal, a figurative constant, the
    /// predefined NULL and an operand already refused evaluate nothing; every other operand (a function-identifier's
    /// value, an arithmetic expression, a record area) is evaluated when it is read, and answers true.</summary>
    public static bool IdentifiesAtRunTime(BoundOperand operand) => operand switch
    {
        BoundFieldOperand f => IdentifiesAtRunTime(f.Place),
        BoundStringLiteral or BoundNumericLiteral or BoundFigurative or BoundAllLiteral or BoundPredefinedNull
            or BoundOperandError => false,
        _ => true,
    };

    /// <summary>True when identifying <paramref name="place"/> evaluates something at run time: an address fragment
    /// <see cref="Freeze(Place, Func{string, string})"/> would hoist (a subscript, a reference modifier, a window
    /// offset — asked of Freeze itself, so the two cannot drift), an occurs-depending length (§2023:14.6.4 step 6, which
    /// reads the DEPENDING ON item and may raise EC-BOUND-ODO), a reference modification's range test, or the guard
    /// of a formal that may be omitted (EC-PROGRAM-ARG-OMITTED).
    /// <para>⛔ A REFERENCE MODIFICATION IS RANGE-TESTED AT RUN TIME WHATEVER ITS POSITIONS (kb/Work PB3261 review
    /// R1-1). ISO §2023:8.4.3.3.4 GR5c: "The sum of leftmost-position and length minus the value one shall be less than or
    /// equal to the number of positions in the data item referenced by identifier-1", and every read and splice of a
    /// <see cref="RefModPlace"/> tests it when it executes (<c>StrRefMod</c> / <c>StrSpliceInto</c>), raising
    /// EC-BOUND-REF-MOD. Integer-literal positions are no exception: over a DYNAMIC LENGTH or ANY LENGTH identifier-1
    /// the number of positions is the item's current one, so <c>MOVE DL(1:5) TO T(I)</c> with DL holding two
    /// characters failed the sender's test only after the receiver's subscript, and over a fixed-size item a literal
    /// out of range binds (with its warning) where EC-BOUND-REF-MOD checking is on
    /// (<c>RefModBinder.LiteralRefModRangeViolation</c>). Answering "can this test fail?" would restate that
    /// screen here; a test that cannot fail costs the hoist one block-scoped local, so the answer is the rule's,
    /// true.</para></summary>
    public static bool IdentifiesAtRunTime(Place place)
    {
        bool runTime = false;
        Freeze(place, fragment => { runTime = true; return fragment; });
        return runTime || EvaluatesBesidesItsAddress(place);
    }

    /// <summary>The run-time steps of identification that leave no fragment for <see cref="Freeze(Place, Func{string,
    /// string})"/> to hoist. ⛔ A LITERAL SUBSCRIPT IS STILL TESTED AT RUN TIME WHERE THE TABLE'S EXTENT IS (kb/Work
    /// PB370): §2023:13.18.38.4 GR7 — "At the time the subject of entry is referenced or any data item subordinate or
    /// superordinate to the subject of entry is referenced, the value of the data item referenced by data-name-1 shall
    /// fall within the bounds from integer-1 through integer-2" — is tested by the table step itself
    /// (<see cref="OdoReferenceCheck"/>), and an OCCURS DYNAMIC element is located against the table's current capacity
    /// (§2023:8.5.1.9.3), so <c>MOVE N (I) TO O (1)</c> over an occurs-depending O raised the receiver's EC-BOUND-ODO before
    /// the sender's EC-BOUND-SUBSCRIPT while Freeze, which leaves a bare literal alone, answered "nothing".</summary>
    /// <para>⛔ ONE ARM PER Place KIND, NO DISCARD (kb/Work PB6269; DESIGN-architecture-review §8.5 wave 2): a new kind is a
    /// compile error here, never a silent "nothing evaluates".</para>
    private static bool EvaluatesBesidesItsAddress(Place place) => place switch
    {
        OdoGroupPlace or RefModPlace or DynTablePlace => true,
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            => EvaluatesBesidesItsAddress(((PlaceDecorator)place).Inner),
        MemberPlace m => PathEvaluates(m.Path),
        RedefViewPlace v => PathEvaluates(v.Backing),
        RenamesPlace or CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or DebugRegisterPlace
            or ExceptionObjectPlace => false,
    };

    /// <summary>A path step that evaluates whatever its subscript: a formal's omitted-argument guard
    /// (EC-PROGRAM-ARG-OMITTED), an occurs-depending bound test, an OCCURS DYNAMIC element.</summary>
    private static bool PathEvaluates(AccessPath path) =>
        path.Segments is [RootSegment { Guard: not null }, ..]
        || path.Segments.Any(s => s is FixedTableSegment { Odo: not null } or DynTableSegment);

    /// <summary>The operand with its data reference frozen — a field operand's <see cref="Place"/>; a literal, a
    /// figurative or a function result has no run-time address of its own and is returned unchanged. ⛔ A FUNCTION
    /// RESULT IS NOT THEREBY IDENTIFIED: only a function-bearing subscript of its argument was hoisted at bind time
    /// (<c>StatementBinder.SubscriptSegments</c>, <c>ProcedureBindState.PendingPreOps</c>), so a verb that identifies
    /// its operands once evaluates each function result into a local itself (<c>InspectEmitter.EmitBody</c>'s
    /// <c>Once</c>, kb/Work PB5184).</summary>
    public static BoundOperand? Freeze(BoundOperand? op, Func<string, string> hoist) =>
        op is BoundFieldOperand f ? f with { Place = Freeze(f.Place, hoist) } : op;

    /// <summary>⛔ A RECEIVER IDENTIFIED AT ITS STORE INTO LOCALS A FREEZE DECLARED (kb/Work PB5385) — <paramref name="place"/> with its k-th
    /// run-time fragment rendered <c>(locals[k] = fragment)</c>, where <paramref name="locals"/> are the names
    /// <see cref="Freeze(Place, Func{string, string})"/> hoisted the SAME place's fragments into, in its order. The store that renders it evaluates
    /// each fragment exactly where it would have (after the sending operand, §2023:14.9.25.4 GR1 and <see cref="SenderFirst"/>), once, and
    /// leaves the value in the local, so a reader of the frozen place afterwards (a debugging section's DEBUG-SUB-n and DEBUG-CONTENTS)
    /// describes the occurrence the store identified. A statement whose rules identify a receiver "immediately before the data is moved to
    /// the respective data item" (§1985:VI.6.19.4 GR2) asks this at the receiver's store; the statement-start freeze stands for a path that
    /// never reached it.</summary>
    public static Place IdentifyInto(Place place, IReadOnlyList<string> locals)
    {
        int k = 0;
        var identifying = Freeze(place, fragment => k < locals.Count
            ? $"({locals[k++]} = {fragment})"
            : throw new InvalidOperationException($"the place identified at its store has more run-time fragments than the {locals.Count} its freeze hoisted"));
        if (k != locals.Count)
            throw new InvalidOperationException($"the place identified at its store has {k} run-time fragments where its freeze hoisted {locals.Count}");
        return identifying;
    }

    /// <summary>The statements that identify <paramref name="place"/> again into the <paramref name="locals"/> its freeze declared — one
    /// <c>locals[k] = fragment;</c> per run-time fragment, in <see cref="Freeze(Place, Func{string, string})"/>'s order, each later fragment
    /// reading the locals already re-assigned — for a statement whose rules identify an operand at a point of their own that is no single store
    /// (an implicit INITIALIZE statement, §2023:14.9.20.4 GR3; kb/Work PB5385). <see cref="IdentifyInto"/> is the store-shaped twin.</summary>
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
    /// frozen place renders in the fragment's stead (a local's name; <see cref="IdentifyInto"/>'s assignment into one).</summary>
    public static Place Freeze(Place place, Func<string, string> hoist) => place switch
    {
        MemberPlace m => m with { Path = FreezePath(m.Path, hoist) },
        DynTablePlace d => d with { Path = FreezePath(d.Path, hoist) },
        RedefViewPlace v => FreezeView(v, hoist),
        // The decorations that carry an address of their own: the slice, and the occurs-depending wrapper whose INNER
        // is the addressed storage. A reference modifier is evaluated AFTER its identifier's subscripts (§2023:14.6.4
        // steps 6/7), so the inner is frozen first.
        RefModPlace r => FreezeRefMod(r, hoist),
        OdoGroupPlace o => o with { Inner = Freeze(o.Inner, hoist) },
        // The other decorations (a table(ALL) enumeration, a storage-form view) answer a question about the operand, not
        // its address.
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace => place,
        // The kinds with no run-time address fragment of their own. ⛔ ONE ARM PER Place KIND, NO DISCARD (kb/Work PB6269;
        // DESIGN-architecture-review §8.5 wave 2): a new kind that carries a run-time subscript is a compile error here,
        // where a discard returned it unfrozen and IdentifiesAtRunTime answered false for it.
        RenamesPlace or CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or DebugRegisterPlace
            or ExceptionObjectPlace => place,
    };

    /// <summary>A window's address fragments, and — for a window over a class's own STORAGE CELL — the CELL ITSELF.
    /// ⛔ THE CELL A CLASS LIVES IN IS A RUN-TIME ADDRESS FRAGMENT TOO (kb/Work PB2087). The root that names it is a
    /// member the activation machinery RE-SEATS: a method's per-activation cell (LOCAL-STORAGE claimed onto a cell) and an
    /// area formal's data-address pointer are instance members saved and re-seeded at every activation of the method
    /// (§2023:8.6.4), and a BASED item's cell follows its pointer. A place that rendered the root at each access therefore
    /// followed it: an INVOKE of the same method, while the argument's view was still live as the formal of the
    /// activated element, redirected the view to the INNER activation's storage — although ISO §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", the area identified when the statement began (§2023:14.6.4 7;
    /// §2023:14.9.23.4 GR7a / §2023:14.9.4.4 GR3a). So the cell is held in a statement-local, and the backing — the cell's image,
    /// <c>Ref</c>, in every cell-backed class — and every coding that names the same cell are re-anchored on it. A
    /// formal's *-ARG-OMITTED guard stays on the new root (the hoist reads the cell without it, because §2023:14.9.4.4 GR12 /
    /// §2023:14.9.23.4 GR10 exempt a reference "as an argument", and an omitted formal's cell is a real, blank one), so a
    /// reference through the place is still checked where it was. A cell reached through a dynamic-capacity table's
    /// element (more than a root) keeps its own rendering: its receiving accessor grows the table (§2023:8.5.1.9.3). A cell
    /// rooted at a method LOCAL (<see cref="LocalRootSegment"/>: a cell this hoist already holds, a recreated table's
    /// element cell) is no member any activation re-seats, so it is the statement's own already and is not hoisted again
    /// (kb/Work PB4380).</summary>
    private static RedefViewPlace FreezeView(RedefViewPlace v, Func<string, string> hoist)
    {
        var frozen = v with
        {
            Backing = FreezePath(v.Backing, hoist),
            Offset = Hoist(v.Offset, hoist),
            Coding = FreezeCoding(v.Coding, hoist),
            Cell = v.Cell is { } cell ? FreezePath(cell, hoist) : null,
            DynOrdinal = v.DynOrdinal is { } ordinal ? Hoist(ordinal, hoist) : null,
        };
        if (v.Cell is not { Segments: [RootFieldSegment root] }) return frozen;
        // The hoist reads the cell's storage, never through the guard; the local is the backend's own (a CSharpLocal,
        // never a name on a member root: kb/Work PB4380).
        var local = new CSharpLocal(hoist(PlaceRenderer.RootStorage(root)));
        var anchored = new AccessPath([new LocalRootSegment(local, root.Guard is { } g ? g with { PassesCarrier = true } : null)]);
        return frozen with
        {
            Backing = anchored.Add(CellBackingSegment.Instance),
            Cell = anchored,
            Coding = frozen.Coding is CellWindowCoding c && c.Cell is { Segments: [RootFieldSegment cr] }
                     && cr.MemberClrName == root.MemberClrName
                ? c with { Cell = anchored } : frozen.Coding,
        };
    }

    private static RefModPlace FreezeRefMod(RefModPlace r, Func<string, string> hoist)
    {
        var inner = Freeze(r.Inner, hoist);
        var start = Hoist(r.Start, hoist);
        var length = r.Length is null ? null : Hoist(r.Length, hoist);
        return r with { Inner = inner, Start = start, Length = length };
    }

    /// <summary>A cell window's own address fragments (kb/Work PB1042): the cell path — which, inside a
    /// dynamic-capacity table's element, carries that table's subscript — and the component ordinal, which carries a
    /// subscript term per enclosing fixed table.
    /// <para>A <see cref="BitWindow"/>'s offset is not hoisted, because no verb that identifies its operands here can
    /// receive a USAGE BIT item with a run-time subscript: a BY REFERENCE bit argument's subscripts "consist of only
    /// fixed-point numeric literals or arithmetic expressions … in which all operands are numeric literals" (ISO
    /// §2023:14.9.4.3 SR6, COBOL1683; INVOKE's twin is §2023:14.9.23.3 SR12), and INSPECT, STRING and UNSTRING take only
    /// usage display or national operands (§2023:14.9.22.3 SR1, §2023:14.9.43.3 SR1, §2023:14.9.48.3 SR4). The view's byte <see cref="RedefViewPlace.Offset"/>, which every other coding reads, is
    /// hoisted above.</para></summary>
    private static WindowCoding? FreezeCoding(WindowCoding? coding, Func<string, string> hoist) => coding switch
    {
        SlotWindow s => s with { Cell = FreezePath(s.Cell, hoist) },
        DynSlotWindow d => d with { Cell = FreezePath(d.Cell, hoist), Ordinal = Hoist(d.Ordinal, hoist) },
        VarGroupWindow g => g with { Cell = FreezePath(g.Cell, hoist), DynBase = Hoist(g.DynBase, hoist) },
        _ => coding,
    };

    private static AccessPath FreezePath(AccessPath path, Func<string, string> hoist)
    {
        if (!path.HasIndex) return path;
        var segments = new List<AccessSegment>(path.Segments.Count);
        foreach (var s in path.Segments)
            segments.Add(s switch
            {
                FixedTableSegment f => f with { OneBasedIndex = Hoist(f.OneBasedIndex, hoist) },
                DynTableSegment d => d with { OneBasedIndex = Hoist(d.OneBasedIndex, hoist) },
                CellTableSegment c => c with { Ordinal = Hoist(c.Ordinal, hoist) },   // kb/Work PB1042
                _ => s,
            });
        return new AccessPath(segments);
    }

    /// <summary>A self-evaluating position (<see cref="Position.IsSelfEvaluating"/>) is the same at any time; everything
    /// else is a run-time read, hoisted into a statement local (kb/Work PB2151: the constancy test is structural, never
    /// a scan of text).</summary>
    private static Position Hoist(Position position, Func<string, string> hoist) =>
        position.IsSelfEvaluating ? position : CSharpLocal.Position(hoist(PositionRenderer.Render(position)));
}
