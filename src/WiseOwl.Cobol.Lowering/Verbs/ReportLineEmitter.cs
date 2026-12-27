// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The compose method of a report LINE (ISO §2023:13.18.14 COLUMN, §2023:13.18.53 SOURCE, §2023:13.18.63 VALUE): each printable item placed at its column with
/// its value. A SOURCE goes through the one MOVE conversion (<c>ElementaryMoveConverter.Convert</c>), which is §2023:13.18.53.4 GR1's "SOURCE specifies the sending operand of an implicit
/// MOVE statement to the printable item", and a VALUE through the one VALUE recipe (§2023:13.18.63).</summary>
internal sealed class ReportLineEmitter(EmitContext ctx, ElementaryMoveConverter converter, EcState ecState, ReportClauseEmitter clauses, ReportVaryingEmitter varying, ReportPresenceEmitter presence)
    : ReportEmitter(ctx)
{
    private const string ItemWithoutValue = "no function was activated, so the item has no value: the next report item (§2023:14.9.16.4 GR8)";

    /// <summary>The DATA DIVISION emitter of this unit, which the report lane reaches for exactly one thing:
    /// <see cref="DataEmitter.ValueOf"/>, the one §2023:13.18.63 VALUE recipe a format-4 operand is initialized by.</summary>
    private DataEmitter Data => Ctx.DataDivision;

    /// <summary>The locals of one compose method: the line buffer, the §2023:13.18.14.4 GR7 horizontal counter when some operand is relative, and the
    /// §2023:13.18.38.4 GR12 step anchors of the line's repeating entries.</summary>
    private sealed record ComposeLocals(Local Line, Local? HorizontalCounter, IReadOnlyDictionary<int, Local> Anchors)
    {
        public Local Hc => HorizontalCounter ?? throw new InvalidOperationException("a report line with no relative COLUMN operand has no horizontal counter (§2023:13.18.14.4 GR7)");
    }

    /// <summary>One report line's compose method: a space-filled buffer of the report's line width, each
    /// printable item placed at its COLUMN (§2023:13.18.14) with the value the §2023:13.18.53.4 GR1/GR3 implicit MOVE
    /// produces, evaluated when the engine invokes the method, i.e. at presentation time, after LINE-COUNTER
    /// was set to this line's number (§2023:13.18.35.4 GR6). A field-local PRESENT WHEN chain guards its placements
    /// (§2023:13.18.41.4 GR2b, an absent item places nothing and never advances the horizontal counter, GR3f);
    /// a multiple COLUMN entry places once per operand (§2023:13.18.14.4 GR12) with its VARYING counters stepped
    /// per repetition (§2023:13.18.64.4 GR3); a relative (PLUS) operand places against the line's horizontal
    /// counter (§2023:13.18.14.4 GR7/GR8/GR9).</summary>
    public MethodDecl Compose(ReportModel r, ReportGroupModel group, int gi, ReportLineModel line, int li)
    {
        var b = B;
        var body = new List<EmitStmt>();
        var ln = b.NewLocal("__ln", RuntimeRefs.Types.ReportLineImage);
        body.Add(b.LocalDecl(ln, b.Call(RuntimeRefs.CobolReport.NewLine, Engine(r))));
        // The horizontal counter (§2023:13.18.14.4 GR7, the rightmost occupied column, 0 at line start) exists
        // only when some operand is relative; every placed item then updates it (GR9).
        Local? hc = null;
        if (line.Fields.Any(f => f.Columns.Any(c => c.Relative)))
        {
            hc = b.NewLocal("__hc", Int);
            body.Add(b.Commented(b.LocalDecl(hc, b.Constant(Int, 0)), "the §2023:13.18.14.4 GR7 horizontal counter"));
        }
        // The step anchors of this line's repeating entries (§2023:13.18.38.4 GR12): each holds the base column of
        // one printable placement, written by its first repetition and read (never rewritten) by the rest, so
        // the displacement Σ ordinal × integer-3 lands on the column the item occupies in repetition 0.
        var anchors = new Dictionary<int, Local>();
        foreach (var a in line.Fields.SelectMany(f => f.Columns)
                     .Where(c => c.Kind == ReportColumnKindModel.AnchorSeed)
                     .Select(c => c.AnchorId).Distinct().Order())
        {
            anchors[a] = b.NewLocal($"__ra{a}", Int);
            body.Add(b.Commented(b.LocalDecl(anchors[a], b.Constant(Int, 0)), "§2023:13.18.38.4 GR12 — a repeating entry's step anchor"));
        }
        var locals = new ComposeLocals(ln, hc, anchors);
        foreach (var f in line.Fields)
            body.AddRange(FieldPlacements(r, gi, ReportPresenceEmitter.PresencePlan.SlotOf(presence.PlanOf(r, group).Fields, f), f, locals));
        // the buffer's characters: ReportLineImage's override of Object.ToString, called through the declaration it overrides (ECMA-335 III.4.2 callvirt), so the receiver is the object
        body.Add(b.Return(b.Call(RuntimeRefs.Object.ToString_, b.Convert(b.Load(b.LocalAt(ln)), new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false))));
        return b.Stamp(new MethodDecl($"__RPT_C_{r.CsIndex}_{gi}_{li}", [], Str, Nullability.Oblivious, false, Visibility.Private, b.Block([.. body]), [])) with
        {
            Comments = [b.Stamp(new Comment($"{r.Name} {group.Kind} line {li + 1}", CommentPlacement.OwnLine))],
        };
    }

    /// <summary>The placement of <paramref name="image"/> at <paramref name="column"/> of the line (<c>CobolReport.Place</c>, which tests the §2023:13.18.14.4 GR4
    /// column overlap and GR5 page width as it places).</summary>
    private EmitStmt Place(ReportModel r, ComposeLocals locals, EmitExpr column, EmitExpr image) =>
        B.Do(B.Call(RuntimeRefs.CobolReport.Place, Engine(r), B.Load(B.LocalAt(locals.Line)), column, image));

    private EmitStmt Assign(Local local, EmitExpr value, string comment) => B.Commented(B.Do(B.Store(B.LocalAt(local), value)), comment);

    private EmitExpr Plus(EmitExpr left, int right) => B.Binary(BinaryOp.Add, left, I(right));

    /// <summary>One printable entry's placements in the compose body (see <see cref="Compose"/>). The COBOL-85 shape, one absolute operand, unconditional, no VARYING,
    /// in an all-absolute line, is its single placement.</summary>
    /// <param name="r">The report.</param>
    /// <param name="gi">The group's index in its report, the engine's <c>ReportGroup.Index</c>.</param>
    /// <param name="presentSlot">The item's slot in the group's presence snapshot (<see cref="ReportPresenceEmitter.PresencePlan"/>),
    /// −1 when it carries no PRESENT WHEN chain, no GROUP INDICATE clause and no repetition guard.</param>
    /// <param name="f">The printable entry, with one COLUMN operand or several.</param>
    /// <param name="locals">The compose method's own variables, the line buffer among them.</param>
    private List<EmitStmt> FieldPlacements(ReportModel r, int gi, int presentSlot, ReportFieldModel f, ComposeLocals locals)
    {
        var b = B;
        int width = f.PrintItem.DisplayTextWidth;
        if (locals.HorizontalCounter is null && f.Columns.Count == 1 && presentSlot < 0 && f.Varyings.Count == 0)
        {
            int before = ecState.ArgumentEvaluations;
            var single = new List<EmitStmt>();
            var image = FieldImage(r, f, 0, single);
            single.Add(Place(r, locals, I(f.Columns[0].AbsoluteLeftmost(width)), image));
            return clauses.WithoutValue(before, single, ItemWithoutValue);
        }
        // The placement's presence: all three suppressors §2023:13.18.63.4 GR22 names ("a GROUP INDICATE, PRESENT
        // WHEN, or OCCURS clause with the DEPENDING phrase may suppress the appearance of the item"), in one test:
        // the PRESENT WHEN chain (§2023:13.18.41.4 GR2b) and every enclosing repeating entry's OCCURS … DEPENDING test
        // (§2023:13.18.38.4 GR13) as the group's presence snapshot recorded them before any LINE clause was processed;
        // and the GROUP INDICATE condition, which §2023:13.18.28.4 GR1 makes "the same effect as a
        // PRESENT WHEN clause" whose condition the engine owns and adds to the slot (ReportGroup.SetGroupIndicated).
        // An absent item places nothing and never advances the horizontal counter, so an indicated item
        // with a relative COLUMN operand needs nothing of its own.
        // A chain naming the counter of the entry's own multiple COLUMN clause has one slot per placement (PresenceSlotCount),
        // read inside the placement loop; every other chain has the one slot, read once for all placements.
        bool slotPerPlacement = presentSlot >= 0 && ReportPresenceEmitter.PresenceSlotCount(f) > 1;
        EmitExpr IsPresent(int slot) => b.Call(RuntimeRefs.CobolReport.IsPresent, Engine(r), I(gi), I(slot));
        List<EmitExpr> tests = presentSlot >= 0 && !slotPerPlacement ? [IsPresent(presentSlot)] : [];
        // An absent repetition 0 of a STEPped entry still fixes the step anchors: §2023:13.18.38.4 GR12b measures every later
        // repetition from the column the items occupy in the preceding repetition, and a wholly absent field occupies none, so its
        // layout is the one its entry takes when present: every operand's hoisted seed is written outside every
        // presence test (the field's and each placement's) at the column the operands before it would leave the horizontal
        // counter on. The hoist serves a wholly absent field and an absent operand 0; a later operand (repetition > 0) of a
        // PRESENT field has its anchor rewritten from the live counter inside the field guard (below).
        var statements = AnchorSeeds(f, locals);
        var guarded = new List<EmitStmt>();
        for (int rep = 0; rep < f.Columns.Count; rep++)
        {
            // VARYING counters (§2023:13.18.64.4 GR3/GR4): each placement runs in its own block that declares every counter in
            // scope at the value its declaring entry's occurrence gives it, so a SOURCE, a subscript or a FROM/BY
            // expression names a counter by its one compose-local variable whichever placement of whichever field reads it.
            // A present operand's anchor is the column GR8 gives it now: an absent earlier operand never advanced the horizontal
            // counter (§2023:13.18.41.4 GR2b), so the hoisted seed (which assumes every earlier operand present) would put
            // this operand at a column no GR8 computation reaches. Operand 0 reads the same counter the hoisted
            // seed does, so only a later operand needs the rewrite.
            var spec = f.Columns[rep];
            if (rep > 0 && spec.Kind == ReportColumnKindModel.AnchorSeed)
                guarded.Add(Assign(locals.Anchors[spec.AnchorId], Plus(Read(locals.Hc), spec.Value),
                    "§2023:13.18.14.4 GR8 — the live counter, an absent earlier operand left it in place"));
            int evaluated = ecState.ArgumentEvaluations;
            var occurrence = varying.VaryingCounters(r, f.Varyings, rep);
            var placement = new List<EmitStmt>();
            // The operand this repetition takes (§2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4, the one cycling reader is
            // ReportFieldModel.SourceAt). The index is the repetition ordinal, so a PRESENT WHEN that suppresses
            // the item does not shift the assignment (GR23's last sentence).
            var image = FieldImage(r, f, rep, placement);
            if (ecState.ArgumentEvaluations > evaluated)
            {
                // an item without a value leaves the horizontal counter where it was, as an absent one does (§2023:13.18.41.4 GR2b), so the value is formed before the counter moves
                var formed = b.NewLocal(Ctx.Names.Next(NameStems.ReportImage), Str);
                placement.Add(b.LocalDecl(formed, image));
                image = Read(formed);
            }
            switch (spec.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    // GR6 b)-d): LEFT, RIGHT or CENTER fixes the leftmost column from integer-1 and the printable-size
                    // (ReportColumnSpec.AbsoluteLeftmost, the one computation the bind-time width walk uses too).
                    placement.Add(Place(r, locals, I(spec.AbsoluteLeftmost(width)), image));
                    if (locals.HorizontalCounter is { } absoluteHc)
                        placement.Add(Assign(absoluteHc, I(spec.AbsoluteRightmost(width)), "§2023:13.18.14.4 GR9"));
                    break;
                case ReportColumnKindModel.Relative:
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Hc), spec.Value), "§2023:13.18.14.4 GR8 — leftmost = horizontal counter + integer-2"));
                    placement.Add(Place(r, locals, Read(locals.Hc), image));
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Hc), width - 1), "§2023:13.18.14.4 GR9"));
                    break;
                case ReportColumnKindModel.AnchorSeed:
                    // Repetition 0 of a STEP'd repeating entry whose COLUMN operand is relative: place as GR8
                    // says AND remember the column, because §2023:13.18.38.4 GR12 measures the later repetitions from
                    // the column this one occupies, not from the horizontal counter (which holds its rightmost); the
                    // anchor is the one written for this operand, repetition 0's hoisted seed (AnchorSeeds), or, for a later
                    // operand, the live-counter rewrite at the top of this iteration.
                    placement.Add(Place(r, locals, Read(locals.Anchors[spec.AnchorId]), image));
                    placement.Add(Assign(locals.Hc, Plus(Read(locals.Anchors[spec.AnchorId]), width - 1), "§2023:13.18.14.4 GR9"));
                    break;
                default:
                    placement.Add(b.Commented(Place(r, locals, Plus(Read(locals.Anchors[spec.AnchorId]), spec.Value), image),
                        $"§2023:13.18.38.4 GR12 — {spec.Value} columns right of repetition 0"));
                    if (locals.HorizontalCounter is { } stepHc)
                        placement.Add(Assign(stepHc, Plus(Read(locals.Anchors[spec.AnchorId]), spec.Value + width - 1), "§2023:13.18.14.4 GR9"));
                    break;
            }
            if (slotPerPlacement)
                occurrence.Add(b.Commented(b.If(IsPresent(presentSlot + rep), b.Block([.. placement])),
                    $"presence at placement {rep + 1} (§2023:13.18.41.4 GR2b)"));
            else occurrence.AddRange(placement);
            occurrence = clauses.WithoutValue(evaluated, occurrence, ItemWithoutValue);
            if (f.Varyings.Count > 0)
                guarded.Add(b.Commented(b.Block([.. occurrence]), $"VARYING counters at placement {rep + 1} (§2023:13.18.64.4 GR3)", CommentPlacement.OwnLine));
            else guarded.AddRange(occurrence);
        }
        if (tests.Count > 0)
            statements.Add(b.Commented(b.If(b.Chain(LogicalOp.AndAlso, tests), b.Block([.. guarded])),
                "presence (§2023:13.18.41.4 GR2b / §2023:13.18.28.4 GR1 / §2023:13.18.38.4 GR13)"));
        else statements.AddRange(guarded);
        return statements;
    }

    /// <summary>The step anchor of every operand of <paramref name="f"/>'s multiple COLUMN clause that is the seed of one
    /// (<see cref="ReportColumnKindModel.AnchorSeed"/>), written before any presence test (§2023:13.18.38.4 GR12: "the column repetition 0
    /// would occupy"). Each seed is the column its operand takes when every operand before it is present (§2023:13.18.14.4
    /// GR8/GR9), tracked as a base expression plus a constant: the column the operand would occupy for a later repetition when its whole
    /// field is absent. A field that IS present rewrites each later operand's anchor from the live counter just before the placement
    /// (<see cref="FieldPlacements"/>), because an absent earlier operand never advanced it (§2023:13.18.41.4 GR2b).</summary>
    private List<EmitStmt> AnchorSeeds(ReportFieldModel f, ComposeLocals locals)
    {
        var seeds = new List<EmitStmt>();
        if (!f.Columns.Any(c => c.Kind == ReportColumnKindModel.AnchorSeed)) return seeds;
        Func<EmitExpr> basis = () => Read(locals.Hc);
        int delta = 0;
        int width = f.PrintItem.DisplayTextWidth;
        foreach (var c in f.Columns)
            switch (c.Kind)
            {
                case ReportColumnKindModel.Absolute:
                    (basis, delta) = (() => I(0), c.AbsoluteRightmost(width));
                    break;
                case ReportColumnKindModel.Relative:
                    delta += c.Value + width - 1;
                    break;
                case ReportColumnKindModel.AnchorSeed:
                {
                    var anchor = locals.Anchors[c.AnchorId];
                    seeds.Add(Assign(anchor, Plus(basis(), delta + c.Value), "§2023:13.18.14.4 GR8 + §2023:13.18.38.4 GR12"));
                    (basis, delta) = (() => Read(anchor), width - 1);
                    break;
                }
                default:
                {
                    var anchor = locals.Anchors[c.AnchorId];
                    (basis, delta) = (() => Read(anchor), c.Value + width - 1);
                    break;
                }
            }
        return seeds;
    }

    /// <summary>One printable item's image at repetition <paramref name="rep"/>: the
    /// operand §2023:13.18.63.4 GR23 / §2023:13.18.53.4 GR4 assign to that repetition, rendered by the rule its own clause
    /// carries.
    /// <para>Two clauses, two rules, and they are not the same rule. A SOURCE operand is "the
    /// sending operand of an implicit MOVE statement in which the data item referenced by identifier-1 is moved
    /// to the printable item" (§2023:13.18.53.4 GR1), so it goes through the orchestrator's one MOVE conversion
    /// (<c>ElementaryMoveConverter.Convert</c>, PIC-governed alignment and editing, JUSTIFIED honoured). A VALUE operand is an
    /// initialization: §2023:13.18.63.4 GR21 imports GR7 ("aligned … except that initialization is not affected by a
    /// JUSTIFIED clause and no editing takes place") and GR8, and §2023:13.18.63.3 SR34 imports SR11 (an
    /// alphanumeric-edited or national-edited picture's editing characters "do not cause editing of the initial
    /// value"), so it goes through the one VALUE recipe the working-storage lane uses
    /// (<see cref="ValueInitializer.InitializerFrom"/>). Routing a VALUE through the MOVE would apply all three
    /// excluded transforms and print wrong answers.</para>
    /// <para>The synthetic print item is StoreAsImage for numerics, so both paths yield the printable CHARACTER
    /// image for every category (the display format / edit-mask / string-store renders).</para></summary>
    /// <param name="r">The report.</param>
    /// <param name="f">The printable entry.</param>
    /// <param name="rep">The placement index within this field (one per COLUMN operand). The entry-wide
    /// repetition ordinal (what §2023:13.18.63.4 GR23 counts when it assigns "successive operands to successive
    /// repeating printable items", and what §2023:13.18.38's replay makes span the OCCURS repetitions too) is
    /// <see cref="ReportFieldModel.RepetitionOrdinal"/> + this index.</param>
    /// <param name="before">The compose statements before the placement that reads the image: the SOURCE operand's steps and a PROHIBITED transfer's rule-7 keep
    /// (see <see cref="KeptOnProhibitedInexact"/>).</param>
    private EmitExpr FieldImage(ReportModel r, ReportFieldModel f, int rep, List<EmitStmt> before)
    {
        // The SOURCE operand's own steps (a function activation, a §2023:15.4 subscript store) run here, once
        // per placement, before the value is read: §2023:13.18.53.4 GR1/GR2's implicit MOVE / COMPUTE "is executed implicitly
        // whenever the associated item is printed", and the transfer below is rendered up to three times.
        before.AddRange(clauses.Steps(f.SourceAt(f.RepetitionOrdinal + rep).Steps));
        var (plain, rounding, compute) = TransferImage(r, f, rep, raiseOnSizeError: false);
        var image = clauses.UnderPresentingChecking(plain, () => TransferImage(r, f, rep, raiseOnSizeError: false).Image);
        // The RAISING final transfer exists only for an implicit COMPUTE (a MOVE cannot raise) in a compilation group that
        // uses exception checking at all (else no statement can set the flag: the zero-scaffolding gate). EC-SIZE-TRUNCATION
        // enabled implies the family enabled, so it is rendered with the checked kernels too.
        var raising = compute && ecState.Active
            ? clauses.RenderChecked(() => TransferImage(r, f, rep, raiseOnSizeError: true).Image)
            : null;
        if (rounding == CobolRounding.Prohibited) return KeptOnProhibitedInexact(f, image, raising, before);
        return raising is null ? image : B.Conditional(K.RuntimeTruncationChecking(), raising, image);
    }

    /// <summary>§2023:14.7.4.3 rule 7 in a printable item's implicit COMPUTE. "If the
    /// PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant
    /// identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and the
    /// content of the resultant identifier is unchanged": a SOURCE ... ROUNDED MODE IS PROHIBITED operand (§2023:13.18.53.4
    /// GR2) and a SUM counter printed with ROUNDED MODE IS PROHIBITED (§2023:13.18.54.4 GR4) are implicit COMPUTE
    /// statements whose resultant is the printable item, with no SIZE ERROR phrase. Every landing raises
    /// <c>CobolSizeError.ProhibitedInexact</c> before it stores, so while the presenting statement does not enable
    /// EC-SIZE-TRUNCATION the image is formed inside the one rule-7 keep
    /// (<see cref="SizeErrorScope.ProhibitedInexactKeep"/>) and the presentation continues (docs/conformance
    /// DOC-A.1-70): uncaught, the raise would end the run unit.
    /// The printable item's unchanged content is SPACES: a printable item is not storage, it is a horizontal division of
    /// a report line whose value "is determined solely by a SOURCE, SUM, or VALUE clause" (§2023:13.8.6.2.3), and each
    /// presentation composes the line afresh from a space-filled buffer (<c>CobolReport.NewLine</c>), so before the
    /// implicit COMPUTE its columns hold spaces, placed at the item's columns, so the horizontal
    /// counter and the column-overlap test see the item exactly as they would a stored one.
    /// <para>Under the presenting statement's EC-SIZE-TRUNCATION checking (<paramref name="raising"/>, see
    /// <see cref="FieldImage"/>) there is no keep: the condition is set to exist and §2023:14.6.13.1.3 processes it, so the
    /// raise leaves the compose for the statement's guard.</para></summary>
    private EmitExpr KeptOnProhibitedInexact(ReportFieldModel f, EmitExpr image, EmitExpr? raising, List<EmitStmt> before)
    {
        var b = B;
        var kept = b.NewLocal(Ctx.Names.Next(NameStems.ReportImage), Str);
        before.Add(b.Commented(b.LocalDecl(kept, b.Constant(Str, new string(' ', f.PrintItem.DisplayTextWidth))), "the unchanged printable item (§2023:14.7.4.3 GR7)"));
        var keep = SizeErrorScope.ProhibitedInexactKeep(b, Ctx.Names, [b.Do(b.Store(b.LocalAt(kept), image))]);
        before.Add(raising is null
            ? keep
            : b.Commented(b.If(K.RuntimeTruncationChecking(), b.Block(b.Do(b.Store(b.LocalAt(kept), raising))), b.Block(keep)),
                "the presenting statement's checking"));
        return Read(kept);
    }

    /// <summary>The image of <see cref="FieldImage"/>, the ROUNDING MODE of its transfer (§2023:14.7.4) and whether
    /// the transfer is an implicit COMPUTE: the one transfer that has a RAISING form (<paramref name="raiseOnSizeError"/>,
    /// <c>ElementaryMoveConverter.Convert</c>'s; a MOVE and a VALUE ignore it).</summary>
    private (EmitExpr Image, CobolRounding Rounding, bool Compute) TransferImage(ReportModel r, ReportFieldModel f, int rep, bool raiseOnSizeError)
    {
        var b = B;
        BoundOperand source;
        // The transfer's ROUNDING MODE (§2023:14.7.4). Only a report value clause's own ROUNDED phrase sets it:
        // §2023:13.18.53.4 GR2 for a SOURCE operand and §2023:13.18.54.4 GR4 for a SUM counter's printable face. With no
        // phrase the transfer is §2023:13.18.53.4 GR1's MOVE / GR4's MOVE, which truncates.
        var rounding = CobolRounding.Truncation;
        switch (f.SourceAt(f.RepetitionOrdinal + rep))
        {
            case FieldValueSource v:
                // §2023:13.18.63: an initialization, not the §2023:13.18.53.4 GR1 implicit MOVE (see the remarks above).
                return (Data.ValueOf(f.PrintItem, v.Raw), rounding, false);
            case FieldReferenceSource { Value: { } operand }:
                // SOURCE identifier-1 (§2023:13.18.53.4 GR1's implicit MOVE sender), bound by the one operand binder: a
                // storage item with its subscripts and reference modification, a LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15
                // SR1, composed at presentation time, AFTER the §2023:13.18.35.4 GR6 counter update, so a PH line's
                // LINE-COUNTER prints the PH's own line number), a sum counter or a VARYING counter. One conversion.
                source = operand;
                break;
            case FieldReferenceSource bad:
                return (K.Loud(Str, $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            case FieldSumSource s:
                // The SUM counter is the printable entry's source item (§2023:13.18.54.4 GR4, "the content of the
                // sum counter is moved, according to the general rules of the MOVE statement, to the printable
                // item"), reached through the one sum-counter place the procedure division also reads and writes:
                // one identity, one accessor, one conversion. The counter is indexed by its
                // entry ordinal (GR1): `First(Id == name)` would pick whichever entry spelled its data-name
                // first.
                var sum = r.Sums[s.CounterId];
                // §2023:13.18.54.4 GR4: with the clause's ROUNDED phrase "the content of the sum counter is computed
                // according to the general rules for the COMPUTE statement with the ROUNDED phrase".
                var counter = new BoundFieldOperand(new ReportSumCounterPlace(r.CsIndex, s.CounterId, sum.Family.Register));
                // Only the ROUNDED face is a COMPUTE; without the phrase GR4's transfer is a MOVE, which cannot raise.
                bool sumCompute = sum.Rounding != CobolRounding.Truncation;
                var moved = converter.Convert(counter, f.PrintItem, rounding: sum.Rounding, raiseOnSizeError: raiseOnSizeError && sumCompute,
                    compute: sumCompute ? ImplicitCompute.Rounded : ImplicitCompute.None);
                // …but only while the counter's size error indicator is unset (GR4: "If the associated size error
                // indicator is set, an EC-REPORT-SUM-SIZE exception condition is set to exist and the printable item
                // is filled with spaces"). The engine answers the indicator and raises the
                // condition; the fill is unconditional, so it is decided here and not by the raise.
                return (b.Conditional(b.Call(RuntimeRefs.CobolReport.SumPresentable, Engine(r), I(s.CounterId)), moved,
                    b.Constant(Str, new string(' ', f.PrintItem.DisplayTextWidth))), sum.Rounding, sumCompute);
            case FieldComputeSource { Value: { } expr } cs:
                // §2023:13.18.53.4 GR2, "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE
                // statement that is executed implicitly whenever the associated item is printed. If the ROUNDED
                // phrase is specified, the implicit COMPUTE statement has the corresponding ROUNDED phrase."
                // The COMPUTE's receiving operand is the printable item, so the transfer is the one conversion
                // every other operand takes, with the clause's rounding mode.
                return (converter.Convert(new BoundComputedOperand(expr), f.PrintItem, rounding: cs.Rounding, raiseOnSizeError: raiseOnSizeError,
                    compute: cs.HasRoundedPhrase ? ImplicitCompute.Rounded : ImplicitCompute.Unrounded), cs.Rounding, true);
            case FieldComputeSource bad:
                return (K.Loud(Str, $"report {r.Name}: SOURCE '{bad.Written}' was rejected at bind (ISO §2023:13.18.53.3 SR4)"), rounding, false);
            default:
                return (K.Loud(Str, $"report {r.Name}: SOURCE operand not resolvable to storage (ISO §2023:13.18.53.3 SR4)"), rounding, false);
        }
        // §1985:VI.6.19.4 GR5 / §2023:14.9.25.4 GR4: a GROUP sender's implicit MOVE converts nothing.
        return (MoveClassifier.IsGroupSender(source)
            ? converter.GroupSenderImage(source, f.PrintItem)
            : converter.Convert(source, f.PrintItem, rounding: rounding), rounding, false);
    }

    // A format-4 VALUE operand's raw text is never recognized into a BoundOperand (a quoted literal, an ALL
    // literal, a figurative, else a numeric literal) to push it through
    // `converter.Convert`, i.e. through §2023:13.18.53.4 GR1's implicit MOVE: §2023:13.18.63.4 GR21/GR7/GR8 and
    // §2023:13.18.63.3 SR34/SR11 say a VALUE is an initialization and exclude exactly the transforms a MOVE applies,
    // so a raw-text→BoundOperand recognition chain would be a second, DIVERGENT copy of the decode
    // `ValueInitializer` already owns (its figurative/ALL/edited arms, the CCVS alphanumeric-on-numeric
    // leniency, the LOCALE compose). `FieldImage` calls that one recipe.
}
