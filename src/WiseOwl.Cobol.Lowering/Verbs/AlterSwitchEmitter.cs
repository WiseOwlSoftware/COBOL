// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ ALTER, THE ALTERABLE GO TO AND AN INDEPENDENT SEGMENT'S STATE AS EMIT-TREE NODES (kb/Work PB6838 package 2-7; ANSI X3.23-1985; CONTROL_FLOW_DESIGN D4). The program class's members
/// (<see cref="Fields"/>, <see cref="SegmentState"/>) are <see cref="FieldDecl"/>, <see cref="PropertyDecl"/> and <see cref="MethodDecl"/> nodes the dispatcher's door takes; the
/// statements are nodes put where the text stood.
/// </summary>
internal sealed class AlterSwitchEmitter(EmitContext ctx, DispatchState dispatch, DebugTriggerEmitter debug)
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Void = new(Primitive.Void);

    /// <summary>Declare one mutable <c>private int _alter_&lt;para&gt; = &lt;defaultPc&gt;;</c> per altered paragraph (D4 — the C#-native replacement for the legacy slot table), collected from
    /// every <see cref="BoundGoToAlterable"/> in the bound program. Called from the dispatcher emission BEFORE the paragraph bodies render, so the dispatcher cases can reference the fields.
    /// Default = the written GO TO target's pc, or −1 for a never-written target-less <c>GO TO.</c> (undefined until ALTERed; −1 exits the <c>while ((uint)__pc &lt; (uint)__N)</c> dispatcher
    /// loop — D4's run-unit-end realization). The fields are instance fields: ALTER state is per-program-instance, and ISO §2023:14.6.2.3.2 resets it via a fresh instance.</summary>
    public static ImmutableArray<EmitMember> Fields(BoundProgram bound, EmitBuilder b)
    {
        using var family = b.Family(EmitFamily.AlterAndGoToDepending);
        var fields = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var para in bound.Paragraphs)
            foreach (var s in para.Statements)
                CollectFields(s, fields);
        return [.. fields.Select(f => (EmitMember)Field(b, f.Key, f.Value, "ALTERable GO TO target pc (control-flow design D4; instance — ALTER state is per-program-instance, ISO §2023:14.6.2.3.2 resets it via a fresh instance)"))];
    }

    private static FieldDecl Field(EmitBuilder b, string name, int value, string note) =>
        b.Stamp(new FieldDecl(name, Int, Nullability.Oblivious, false, false, Visibility.Private, [], b.Constant(Int, value))) with
        {
            Comments = [b.Stamp(new Comment(note, CommentPlacement.EndOfLine))],
        };

    /// <summary>⛔ AN INDEPENDENT SEGMENT'S INITIAL STATE (CONTROL_FLOW_DESIGN D4). §1985:XVI.1.4.3: "On subsequent transfers of control to the segment, an independent segment is also in its
    /// initial state when" control reaches it from a segment with a different segment-number by falling through, by a SORT or MERGE entering its procedure, or by an explicit transfer; it is
    /// in its LAST-USED state when control returns to it implicitly (the end of a PERFORM range, a SORT or MERGE procedure, a declarative) or by EXIT PROGRAM. §1985:VI.6.7.4 GR1 names what
    /// the initial state changes: "Modified GO TO statements in independent segments may, under some circumstances, be returned to their initial states". So the dispatcher keeps the segment
    /// control is in (<c>__seg</c>): every pc it enters whose segment differs from <c>__seg</c> calls <c>__EnterSegment</c>, which returns that segment's alterable GO TOs to the targets they
    /// were written with; each <c>__Dispatch</c> call restores the caller's <c>__seg</c> when it returns, which is the last-used return (an EXIT PROGRAM returns to another program instance,
    /// whose <c>__seg</c> nothing changed). §1985:XVI.3.3.1 lets only an ALTER of the segment's own sections set such a GO TO (COBOL6877, asked at COBOL-85 and under --permissive,
    /// <c>Segmentation.MeaningKept</c>, the only editions that reach here), so the reset never undoes an ALTER executed in the segment since control entered it. The table is a byte per pc
    /// because the range screen (COBOL6819, same editions) has refused every number above 99. Emitted only where an independent segment holds an alterable GO TO; <paramref name="emitted"/>
    /// is whether it emitted.</summary>
    public static ImmutableArray<EmitMember> SegmentState(BoundProgram bound, EmitBuilder b, ModuleType self, out bool emitted)
    {
        emitted = false;
        if (bound.Segments is not { } segments) return [];
        var bySegment = new SortedDictionary<int, Dictionary<string, int>>();
        for (int pc = 0; pc < bound.Paragraphs.Count; pc++)
        {
            if (!SegmentNumber.IsIndependent(segments[pc])) continue;
            var fields = new Dictionary<string, int>(StringComparer.Ordinal);
            foreach (var s in bound.Paragraphs[pc].Statements) CollectFields(s, fields);
            if (fields.Count == 0) continue;
            if (!bySegment.TryGetValue(segments[pc], out var into)) bySegment[segments[pc]] = into = new(StringComparer.Ordinal);
            foreach (var (field, defaultPc) in fields) into.TryAdd(field, defaultPc);
        }
        if (bySegment.Count == 0) return [];
        emitted = true;
        using var family = b.Family(EmitFamily.AlterAndGoToDepending);
        var byte_ = new PrimitiveType(Primitive.Byte);
        // each pc's segment-number (§1985:XVI.3.2.4 GR1), the table DispatchEmitter.SegmentOf reads
        var table = b.Stamp(new PropertyDecl("__SegOf", new GenericInstance(RuntimeRefs.Types.ReadOnlySpan_1, [byte_]), Nullability.Oblivious, true, Visibility.Private,
            b.Block(b.Return(b.SpanInit(byte_, [.. segments.Select(segment => (EmitExpr)b.Constant(byte_, (byte)segment))])))));
        // The instance starts in the segment of its first nondeclarative procedure, where every segment is still in its initial state, and the activation's own __Dispatch restores that
        // segment when it returns. So a later CALL of the same instance enters its program in the last-used state (a re-entered program is not a transfer from "a segment with a
        // different segment-number"), and only a fresh instance (CANCEL, an INITIAL program) starts initial again.
        int entrySegment = bound.EntryPc < segments.Count ? segments[bound.EntryPc] : 0;
        var current = Field(b, "__seg", entrySegment, "the segment control is in (§1985:XVI.1.4.3; control-flow design D4)");
        return [table, current, EnterSegment(b, self, bySegment)];
    }

    /// <summary><c>private void __EnterSegment(int segment)</c>: control enters <c>segment</c>, and an independent segment enters in its initial state (§1985:XVI.1.4.3; §1985:VI.6.7.4 GR1).</summary>
    private static MethodDecl EnterSegment(EmitBuilder b, ModuleType self, SortedDictionary<int, Dictionary<string, int>> bySegment)
    {
        var segment = b.Load(b.ParamAt(0, "segment", Int));
        var sections = bySegment.Select(entry => b.Section([entry.Key], b.Block(
            [.. entry.Value.Select(field => Store(b, self, field.Key, b.Constant(Int, field.Value)))]))).ToImmutableArray();
        var body = b.Block(Store(b, self, "__seg", segment), b.Commented(b.Switch(segment, sections),
            "an independent segment enters in its initial state (§1985:XVI.1.4.3; §1985:VI.6.7.4 GR1)"));
        return b.Stamp(new MethodDecl("__EnterSegment", [b.Stamp(new ParameterDecl("segment", Int, Nullability.Oblivious, null))], Void, Nullability.Oblivious, false, Visibility.Private,
            body, []));
    }

    /// <summary>The store of <paramref name="value"/> to the instance field <paramref name="name"/> of the program class <paramref name="self"/>.</summary>
    private static EmitStmt Store(EmitBuilder b, ModuleType self, string name, EmitExpr value) =>
        b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, name, Int, false)), value));

    // ── the statements ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The alterable GO TO transfers to the CURRENT field value (D4: <c>__pc = _alter_X; __atExit = false; goto __xfer;</c>) — the written target until an ALTER executes, then the most
    /// recent ALTER's destination; −1 (a never-ALTERed target-less GO TO, undefined per ANSI-85) exits the dispatcher loop. Like every transfer out of a paragraph it leaves through the
    /// dispatcher's transfer label, never a bare <c>break</c> a lowered container could capture. X3.23-1985 USE FOR DEBUGGING (VCR 7.17): an altered GO TO transfer is DEBUG-CONTENTS
    /// SPACES (Transfer), DEBUG-LINE the GO TO statement's own line.</summary>
    public void EmitGoTo(BoundGoToAlterable g)
    {
        var b = dispatch.Builder;
        using var family = b.Family(EmitFamily.AlterAndGoToDepending);
        var self = ctx.Tree?.Self ?? throw new InvalidOperationException("internal: an alterable GO TO stands in a program class (ALTER is a COBOL-85 construct)");
        var target = b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, g.AlterField, Int, false)));
        StatementNodes.Put(ctx, [.. dispatch.DebugCauseNodes(ctx.Element, b, self, "Transfer", g.SourceLine), .. dispatch.ExplicitTransferOutNodes(target)]);
    }

    /// <summary>ALTER assigns each entry's new destination pc into the target paragraph's field at the ALTER site (ANSI X3.23-1985 ALTER GR — subsequent executions of the GO TO transfer to
    /// proc-2), then runs the debugging sections the ALTER triggers (<see cref="DebugTriggerEmitter.EmitAlterTriggers"/>).</summary>
    public void EmitAlter(BoundAlter al)
    {
        var b = dispatch.Builder;
        using var family = b.Family(EmitFamily.AlterAndGoToDepending);
        var self = ctx.Tree?.Self ?? throw new InvalidOperationException("internal: ALTER stands in a program class (it is a COBOL-85 construct)");
        var stores = al.Entries.Select(e => Store(b, self, e.AlterField, b.Constant(Int, e.NewPc))).ToList();
        StatementNodes.Put(ctx, [.. stores, .. StatementNodes.Written(ctx, b, () => debug.EmitAlterTriggers(al))]);
    }

    /// <summary>Collect alterable-GO-TO fields from a statement and every nested statement — recursing over the generated <see cref="BoundStatementTree.StatementChildren"/> (PHASE-07 Step 6g),
    /// the ONE drift-proof enumeration of every nesting container the binder produces, so a new container node is covered automatically. A missed container would reference an undeclared
    /// field and fail the generated-C# compile LOUDLY, never run silently wrong.</summary>
    private static void CollectFields(BoundStatement s, Dictionary<string, int> fields)
    {
        if (s is BoundGoToAlterable g) fields.TryAdd(g.AlterField, g.DefaultPc);
        foreach (var child in s.StatementChildren())
            CollectFields(child, fields);
    }
}
