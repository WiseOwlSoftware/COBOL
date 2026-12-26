// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The report engines' construction (<see cref="EmitReportConstruction"/>): the engine with its §2023:13.18.39.4 geometry, each group with its compose table,
/// the CODE clause, the CONTROL get/set delegates (§2023:13.18.16) and the SUM counters with their additions (§2023:13.18.54).</summary>
internal sealed partial class ReportSectionEmitter
{
    /// <summary>The local each report group's construction is held in while the engines are built, by report and group ordinal: a SUM counter registers with the group
    /// that prints it, and a rolled total with the group that contains its addend, in its own report or another's (§2023:13.18.54.4 GR7, SR4 g)).</summary>
    private readonly Dictionary<(int Report, int Group), Local> _groups = [];

    /// <summary>The per-instance report-engine construction (inside <c>__Activate</c>'s once-per-instance block, right after the file registration, or an OO class
    /// half's constructor — hazard: the report FD must be registered BEFORE the engine's first write, REPORT_WRITER_DESIGN §4): the engine with its
    /// §2023:13.18.39.4 geometry, each group with its compose table, the CODE clause (§2023:13.18.12), the CONTROL get/set delegates (§2023:13.18.16) and the
    /// SUM counters (§2023:13.18.54).</summary>
    public ImmutableArray<EmitStmt> EmitReportConstruction()
    {
        var reports = ctx.Data.Reports.Declared;
        if (reports.Count == 0) return [];
        var b = B;
        using var scope = b.Family(EmitFamily.ReportScreenCommunicationSections);
        _groups.Clear();
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var r in reports)
        {
            if (r.File is null) continue;   // diagnosed at bind (§2023:13.18.46) — compile already failed
            statements.Add(b.Do(b.Store(Tree.Places.ReportEnginePlace(r.CsIndex, 0), b.ObjectInit(
                b.New(RuntimeRefs.CobolReport.New, b.Constant(Str, r.Name), UseTierEmitter.FileKey(b, r.File, Tree.Self), I(r.LineWidth), I(r.EnginePageWidth), b.Constant(Bool, r.Paged),
                    I(r.PageLimit), I(r.Heading), I(r.FirstDetail), I(r.LastControlHeading), I(r.LastDetail), I(r.Footing)),
                b.PropertyInit(RuntimeRefs.CobolReport.Edition, I(ctx.Data.DialectLevel))))));
            if (r.Code is { } code) statements.Add(Code(r, code));
            foreach (var (group, gi) in r.Groups.Select((g, i) => (g, i)))
                statements.AddRange(Group(r, group, gi));
            var identification = ImmutableArray.CreateBuilder<EmitStmt>();
            foreach (var ctl in r.Controls) statements.Add(Control(r, ctl, identification));
            if (identification.Count > 0)
                statements.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetControlIdentification, Engine(r),
                    b.Lambda(null, [], b.Block(identification.ToImmutable()), RuntimeRefs.Types.Action, isStatic: false))),
                    "the control data items each GENERATE and TERMINATE identifies as its first act (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3)"));
            statements.AddRange(Sums(r));
        }
        statements.AddRange(CrossEngineAdditions(reports));
        // ⛔ NO USE BEFORE REPORTING HOOK IS INSTALLED HERE. The declarative run before a group is
        // produced is selected per STATEMENT (§2023:14.9.49.4 GR4 — "FORMATS 1 AND 2"), so it travels with the GENERATE /
        // TERMINATE call as the selector ReportWriterEmitter.EmitBeforeReportingSelectors writes; an engine-wide hook installed by the
        // declaring program would run the declaring program's NON-global declaratives for a contained program's
        // GENERATE of a GLOBAL report, and could never run the contained program's own.
        return statements.ToImmutable();
    }

    /// <summary>The instance method <paramref name="name"/> of the unit's class as a delegate of <paramref name="delegateType"/> over <c>this</c>.</summary>
    private EmitExpr OwnMethod(string name, ImmutableArray<EmitType> parameters, EmitType returns, EmitType delegateType)
    {
        var self = Tree.Self;
        return B.MethodGroup(new MethodRef(self, name, parameters, returns, false, 0), delegateType, B.Load(B.ThisAt(self)));
    }

    /// <summary>A delegate of no parameter returning <paramref name="value"/> after <paramref name="steps"/>.</summary>
    private EmitExpr Getter(ImmutableArray<EmitStmt> steps, EmitExpr value, bool isStatic = false) =>
        B.Lambda(null, [], B.Block([.. steps, B.Return(value)]), ReadImage, isStatic);

    /// <summary>The image setter <c>__v =&gt; { … }</c> of a CONTROL item: <paramref name="store"/> of the parameter <c>__v</c>.</summary>
    private EmitExpr Setter(Func<EmitExpr, ImmutableArray<EmitStmt>> store, bool isStatic = false) =>
        B.Lambda(null, [B.Stamp(new ParameterDecl("__v", Str, Nullability.Oblivious, null))], B.Block(store(B.Load(B.ParamAt(0, "__v", Str)))), WriteImage, isStatic);

    /// <summary>The CODE clause (§2023:13.18.12): the characters every logical record of this report begins with (GR1). A
    /// literal is a constant; an identifier is READ by the engine at each body group (GR3 — the value is used
    /// until the next evaluation), through the one boundary image read the CONTROL operands use.</summary>
    private EmitStmt Code(ReportModel r, ReportCodeModel code)
    {
        var b = B;
        if (code.Literal is { } literal)
            return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetCode, Engine(r), Getter([], b.Constant(Str, literal), isStatic: true))), "CODE literal-1 (§2023:13.18.12.4 GR1)");
        if (code.Value is { } codePlace)   // a function-bearing subscript's store runs at each read
        {
            int evaluated = ecState.ArgumentEvaluations;
            var read = new List<EmitStmt>(Steps(code.Steps));
            read.Add(b.Return(images.BoundaryImage(codePlace)));
            read = WithoutValue(evaluated, read, CodeWithoutValue, b.Return(b.Call(RuntimeRefs.CobolReport.CodeInForce, Engine(r), I(code.Length))));
            return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.SetCode, Engine(r), b.Lambda(null, [], b.Block([.. read]), ReadImage, isStatic: false))), "CODE identifier-1 (§2023:13.18.12.4 GR3)");
        }
        return EmitText.LoudStmt(b, $"report {r.Name}: CODE identifier '{code.Written}' does not resolve to a place this backend can read (ISO §2023:13.18.12.4 GR3)");
    }

    /// <summary>One report group's construction: <c>var __rg = new ReportGroup(kind, name, level, lines)</c>, its presence probe, its OR PAGE and NEXT GROUP, and its
    /// registration with the engine. A conditioned line carries its slot in the group's presence snapshot, which the engine takes once per presentation, BEFORE any
    /// LINE processing (§2023:13.18.41.4 GR2); an unconditional line takes the three-argument construction. A line that seeds or steps from a §2023:13.18.38.4
    /// GR12c/GR12d step anchor adds the anchor pair, which then forces the slot argument to be written out even when it is −1. A first line whose LINE clause
    /// carries the NEXT PAGE phrase (§2023:13.18.35.2 Format 1) adds it.</summary>
    private IEnumerable<EmitStmt> Group(ReportModel r, ReportGroupModel group, int gi)
    {
        var b = B;
        var plan = PlanOf(r, group);
        var lineCtor = RuntimeRefs.ReportGroupLine.New;
        EmitExpr Line(ReportLineModel l, int li)
        {
            EmitExpr Omitted(int position) => b.Omitted(lineCtor, position);
            bool anchored = l.Anchor > 0;
            EmitExpr slot = plan.Lines.TryGetValue(l, out int ls) ? I(ls) : anchored ? I(-1) : Omitted(3);
            return b.New(lineCtor, b.Constant(RuntimeRefs.Types.ReportLineKind, (int)l.Kind.ToRuntime()), I(l.Value),
                OwnMethod($"__RPT_C_{r.CsIndex}_{gi}_{li}", [], Str, ReadImage), slot,
                anchored ? I(l.Anchor) : Omitted(4), anchored ? I(l.RelativeBase) : Omitted(5),
                l.NextPage ? b.Constant(Bool, true) : Omitted(6));
        }
        var lines = group.Lines.Count == 0
            ? (EmitExpr)b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.ReportGroupLine]), null)
            : b.ArrayInit(RuntimeRefs.Types.ReportGroupLine, [.. group.Lines.Select(Line)]);
        var rg = b.NewLocal($"__rg{r.CsIndex}_{gi}", RuntimeRefs.Types.ReportGroup);
        _groups[(r.CsIndex, gi)] = rg;
        yield return b.LocalDecl(rg, b.New(RuntimeRefs.ReportGroup.New, b.Constant(RuntimeRefs.Types.ReportGroupKind, (int)group.Kind.ToRuntime()),
            b.Constant(Str, group.Name ?? ""), I(group.ControlLevel), lines));
        if (plan.Tests.Count > 0)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.SetPresence, Read(rg), I(plan.Tests.Count),
                OwnMethod($"__RPT_P_{r.CsIndex}_{gi}", [Flags], new PrimitiveType(Primitive.Void), new GenericInstance(RuntimeRefs.Types.Action_1, [Flags]))));
        // The entries a GROUP INDICATE clause gates (§2023:13.18.28.4 GR1): the engine adds its condition to their slots.
        if (plan.Indicated.ToList() is { Count: > 0 } indicated)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.SetGroupIndicated, Read(rg), b.ArrayInit(Int, [.. indicated.Select(I)])));
        // The OR PAGE phrase of a control heading (§2023:13.18.57.2) — the engine reprints the
        // heading after each page advance (§2023:13.18.57.4 GR6c).
        if (group.OrPage)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.set_OrPage, Read(rg), b.Constant(Bool, true)));
        // The NEXT GROUP clause (§2023:13.18.37) — the bound runtime record; the engine applies it after the group's last line (GR2).
        if (group.NextGroup is { } ng)
            yield return b.Do(b.Call(RuntimeRefs.ReportGroup.set_NextGroup, Read(rg), b.New(RuntimeRefs.ReportNextGroup.New,
                b.Constant(RuntimeRefs.Types.ReportNextGroupKind, (int)ng.Kind), I(ng.Value), b.Constant(Bool, ng.Reset))));
        yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddGroup, Engine(r), Read(rg)));
    }

    /// <summary>The construction of report group <paramref name="gi"/> of <paramref name="r"/>, held in its local (<see cref="Group"/>).</summary>
    private EmitExpr GroupOf(ReportModel r, int gi) =>
        _groups.TryGetValue((r.CsIndex, gi), out var rg) ? Read(rg)
        : throw new InvalidOperationException($"report {r.Name}: group {gi} is named by a SUM registration before (or without) its construction — the report has no file, which bind refused (§2023:13.18.46)");

    /// <summary>One CONTROL hierarchy level (§2023:13.18.16), major→minor: get/set image delegates over the typed storage — the activation boundary's one image pair
    /// (<c>BoundaryImages.BoundaryImage</c> / <c>BoundaryStore</c>), reused verbatim.</summary>
    private EmitStmt Control(ReportModel r, ReportControlModel ctl, ImmutableArray<EmitStmt>.Builder identification)
    {
        if (ctl.Held.Count == 0) return ControlDelegates(r, ctl);
        // ⛔ A SUBSCRIPT READ AT RUN TIME IS HELD (ReportControlModel.Held): the engine's identification assigns each one to a field of the
        // element, and the delegates read the field, so one GENERATE or TERMINATE saves, tests, swaps and restores one data item.
        var b = B;
        var self = Tree.Self;
        var bindings = new List<IDisposable>();
        try
        {
            foreach (var (local, value) in ctl.Held)
            {
                var position = Tree.Places.PositionOf(value);
                var name = $"__heldControl_{local.Report}_{local.Level}_{local.Subscript}";
                _heldControlFields.Add((name, position.Type));
                var field = b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, name, position.Type, false));
                identification.Add(b.Do(b.Store(field, position)));
                bindings.Add(Tree.Places.Bind(local, field));
            }
            return ControlDelegates(r, ctl);
        }
        finally
        {
            foreach (var binding in bindings) binding.Dispose();
        }
    }

    /// <summary>The fields the held control subscripts live in (<see cref="Control"/>), by name and type.</summary>
    private readonly List<(string Name, EmitType Type)> _heldControlFields = [];

    /// <summary>The fields of the held control subscripts the report construction named (<see cref="Control"/>), taken once it is emitted.</summary>
    internal ImmutableArray<EmitMember> TakeHeldControlFields(EmitBuilder b)
    {
        var fields = _heldControlFields.Select(f => (EmitMember)(b.Stamp(new FieldDecl(f.Name, f.Type, Nullability.Oblivious, false, false, Visibility.Private, [])) with
        {
            Comments = [b.Stamp(new Comment("a CONTROL operand's subscript, identified by each GENERATE and TERMINATE (ISO §2002:13.16.15.3 GR3)", CommentPlacement.EndOfLine))],
        })).ToImmutableArray();
        _heldControlFields.Clear();
        return fields;
    }

    /// <summary>The registration of one control level's get, set and equality delegates (<see cref="Control"/>).</summary>
    private EmitStmt ControlDelegates(ReportModel r, ReportControlModel ctl)
    {
        var b = B;
        var add = RuntimeRefs.CobolReport.AddControl;
        EmitStmt AddControl(bool isFinal, EmitExpr get, EmitExpr set, EmitExpr? equal) =>
            b.Do(b.Call(add, Engine(r), b.Constant(Bool, isFinal), get, set, equal ?? b.Omitted(add, 3)));
        if (ctl.IsFinal)
            return b.Commented(AddControl(true, Getter([], b.Constant(Str, ""), isStatic: true), Setter(_ => [], isStatic: true), null),
                "FINAL (§2023:13.18.16.4 GR2 — never breaks)");
        // ⛔ NOT "ISO §2023:13.18.16.3 SR3" — SR3 is
        // "Data-name-1 shall not be subject to any OCCURS clauses" — a real clause answering a
        // different question. The §2023:13.18.16.3 SHAPE rules (SR3/SR5/SR7) and the §2023:13.18.60.3 SR10 INDEX
        // rule are REJECTED AT BIND TIME by ReportGroupRules.ControlOperandShapeViolation (an INDEX operand except at COBOL-85, below)
        // never reaches this loop otherwise. What survives here is ONE implementation limit, labelled as one: an
        // unresolved operand — the shapes ReferenceResolver returns null for, which today are the
        // dynamic-capacity table entry and a leaf beneath one (both ALSO rejected at bind, by the IsTable
        // arm), so this limb is a backstop for a resolver shape not yet enumerated.
        // ⛔ A REFERENCE-MODIFIED OPERAND IS SAVED AND COMPARED AS ITS SLICE, NOT AS THE WHOLE ITEM.
        // §2023:13.18.16.3 SR4 expressly permits the ref-mod and §2023:13.18.16.4 GR3 then defines
        // the prior control as having "the same data description as the corresponding data item" — which
        // for a reference-modified operand is the §2023:8.4.3.3.4 GR5 unique data item, the slice. The
        // positions are integer literals (SR4), so the view needs no expression machinery: it is the ONE
        // ref-mod view builder, reached by item instead of by parse context.
        if (ctl.Place is not { } place)
            return EmitText.LoudStmt(b, $"report {r.Name}: CONTROL operand '{ctl.Display}' does not resolve to a place "
                + "this backend can save and restore as the prior control value (ISO §2023:13.18.16.4 GR3)");
        var places = Tree.Places;
        // ⛔ AN INDEX DATA ITEM CONTROL SAVES AND COMPARES ITS OCCURRENCE NUMBER. COBOL-85 provides for
        // it: "If the control data item is an index data item, the relation test is for the comparison of two index
        // data items" (§1985:XIII.3.7.4 GR3b), and the binder admits it only there (EditionInfo.ControlOperandMayBeIndexDataItem).
        // An index item has no digits, so the character-image channel below (FormatDisplay over a zero-digit profile)
        // would render every value as the same empty image and no break would ever be seen: the key is the value, in the
        // invariant culture, and the restore stores the value back the way SET stores one (SetEmitter.StoreSetTarget).
        if (place.DescribedItem is { Pic.Usage: Usage.Index })
        {
            var index = num.FieldNum(place).Node;
            if (index.Type is not PrimitiveType { Kind: Primitive.Int64 })
                throw new InvalidOperationException($"report {r.Name}: the index data item CONTROL '{ctl.Display}' reads as a {EmitTypeText.Format(index.Type)}, not the long an occurrence number is");
            // the invariant culture as the IFormatProvider it implements (an argument's interface conversion, written explicit, B2)
            EmitExpr Invariant() => b.Convert(b.Call(RuntimeRefs.CultureInfo.get_InvariantCulture, null), RuntimeRefs.Types.IFormatProvider, ConversionKind.Reference, isImplicit: false);
            return b.Commented(AddControl(false, Getter([], b.Call(RuntimeRefs.Int64.ToString_, index, Invariant())),
                Setter(v => [Tree.Places.WriteCarrier(place, b.Call(RuntimeRefs.Int64.Parse, null, v, Invariant()))]), null),
                "index data item CONTROL (§1985:XIII.3.7.4 GR3b)");
        }
        // ⛔ A FLOATING-POINT CONTROL ITEM SAVES AND RESTORES ITS BIT PATTERN. No syntax
        // rule of §2023:13.18.16.3 excludes a floating-point data-name-1, and GR3's prior control has "the same
        // data description as the corresponding data item", so GR4 a)'s store and restore are same-usage
        // copies. The character-image channel below has no float restore (a string→double assignment),
        // and a DISPLAY image is a ROUNDED rendering besides, so the item was a run-time loud at program
        // activation. The float arm reads the item on its OWN carrier (the same-usage MOVE read), keys it
        // by its bits (CobolReport.FloatControlKey), writes it back through the item's own encoding, and
        // breaks on a VALUE change (CobolReport.FloatControlEqual). A reference-modified operand denotes a
        // character slice, not the item (§2023:8.4.3.3.4 GR5/GR6 — Place.DescribedItem is null for it), and keeps
        // the character arm.
        if (place.DescribedItem is { Pic: { IsFloat: true } fpic })
        {
            var carrier = NumericRenderer.FloatCarrier(Tree.Places, place, SendingRef.SameUsageMove);
            var key = b.Call(fpic.IsSingle ? RuntimeRefs.CobolReport.FloatControlKey_Single : RuntimeRefs.CobolReport.FloatControlKey_Double, null, carrier);
            return b.Commented(AddControl(false, Getter([], key),
                Setter(v => [Tree.Places.WriteCarrier(place, b.Call(fpic.IsSingle ? RuntimeRefs.CobolReport.FloatControlSingle : RuntimeRefs.CobolReport.FloatControlDouble, null, v))]),
                b.MethodGroup(RuntimeRefs.CobolReport.FloatControlEqual, ImagesEqual)), "floating-point CONTROL (§2023:13.18.16.4 GR3/GR4)");
        }
        // The prior-control save/compare/restore key is the item's CHARACTER IMAGE (§2023:13.18.16.4 GR3 —
        // representation-faithful for every category): read via the one boundary image read; the
        // restore decodes through StoreDisplay for a native numeric leaf (the NumericImagePlace shape),
        // or splices the image for string-carried storage. A reference-modified operand is a slice whatever carries its item (GR3,
        // §2023:8.4.3.3.4 GR5), so its characters go back through the slice and never through the item's numeric profile.
        Func<EmitExpr, ImmutableArray<EmitStmt>> set = BoundaryFacts.CallPlaceIsString(place)
            ? v => [images.BoundaryStore(place, v)]
            : v =>
            {
                var current = places.Read(place);
                return [places.Write(place, NumValue.CarrierOfDisplay(b, v, places.Profile(place.Item), current))];
            };
        // ⛔ THE BREAK TEST IS THE PROGRAM'S COMPARISON. §2023:12.3.6.4 GR11c: the program
        // collating sequences "are used to determine the truth value of any alphanumeric comparisons and
        // national comparisons … Implicitly specified by the presence of a CONTROL clause", and §2023:13.18.16.4
        // GR3's test is one "for equality with the corresponding prior control" — an operand of the SAME
        // data description, so the comparison class is the item's own against itself, asked of the ONE
        // class rule a relation condition asks (ConditionRenderer.WeightsFor over the operand's category — a reference-
        // modified operand answers the slice's category, §2023:8.4.3.3.4 GR6c). No sequence ⇒ no argument:
        // the engine's code-unit compare of two equal-length images IS that comparison.
        var cat = CollatingSelection.OperandCategory(new BoundFieldOperand(place));
        var collation = cond.WeightsFor(cat, cat).Collation;
        // ⛔ A NUMERIC CONTROL IS COMPARED AS TWO NUMERIC OPERANDS. §1985:XIII.3.7.4 GR3a: "If
        // the control data item is a numeric data item, the relation test is for the comparison of two numeric
        // operands", and zero is "a unique value regardless of the sign" (§1985:VI.6.3.1.1.1; §2023:8.8.4.2.4).
        // An image-carried numeric item (zoned, packed or a REDEFINES view) can hold -0 and +0 as two different
        // images, so its break test decodes both images through the item's own profile; every other numeric
        // item's image is a function of its value, and the engine's equal-length image compare is the test.
        EmitExpr? equal = BoundaryFacts.IsImageCarriedNumeric(place)
            ? Equality(a => b.Call(RuntimeRefs.CobolReport.NumericControlEqual, null, a.Left, a.Right, places.Profile(place.Item)))
            : collation is null ? null
            : Equality(a => b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.CobolString.Compare_String_String_CobolCollation, null, a.Left, a.Right, collation), I(0)));
        return AddControl(false, Getter([], images.BoundaryImage(place)), Setter(set), equal);
    }

    /// <summary>The static equality delegate <c>(__a, __b) =&gt; test</c> of two saved control images.</summary>
    private EmitExpr Equality(Func<(EmitExpr Left, EmitExpr Right), EmitExpr> test)
    {
        var b = B;
        return b.Lambda(null, [b.Stamp(new ParameterDecl("__a", Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__b", Str, Nullability.Oblivious, null))],
            b.Block(b.Return(test((b.Load(b.ParamAt(0, "__a", Str)), b.Load(b.ParamAt(1, "__b", Str)))))), ImagesEqual, isStatic: true);
    }

    /// <summary>The SUM counters of <paramref name="r"/> (§2023:13.18.54): each counter's registration with the group that prints it and its generate-driven terms.
    /// ⛔ ONE CARRIER, NEVER A NARROWING CAST. The counter, every addend and
    /// the term's total are Int128 end to end — the carrier the compiler gives every 19–38-digit numeric
    /// item — and GR1's digit count (up to the 31 digit positions a numeric PICTURE may describe,
    /// §2023:13.18.40.3 SR14) is the engine's capacity. An alignment or a term
    /// total past Int128 is past every counter's capacity: the checked Align raises CobolSizeError and the
    /// checked term sum OverflowException, and the engine takes either as GR3's size error.
    /// The arithmetic MODE (§2023:11.9.5.2 GR1 NATIVE / GR3 STANDARD-DECIMAL — both name the SUM clause) selects
    /// how each ADDEND is evaluated: an arithmetic-expression addend renders through the unit's own lane
    /// (a CobolDec SDIDI under STANDARD-DECIMAL, landed by NumericRenderer.AlignNode's Dec arm), exactly as the
    /// same expression in a COMPUTE would. The ACCUMULATION itself is one aligned addition of two
    /// fixed-point values ≤ 31 digits each, whose ≤ 32-digit exact result both engines represent without
    /// rounding (§2023:8.8.1.5.2 — a 34-digit SDIDI never rounds a ≤ 34-digit value), so the Int128 addition IS
    /// the standard-decimal result as well as the native one.</summary>
    private IEnumerable<EmitStmt> Sums(ReportModel r)
    {
        var b = B;
        foreach (var sum in r.Sums)
        {
            int printedGi = r.Groups.IndexOf(sum.PrintedIn);
            // A conditioned SUM entry passes its slot in its group's presence snapshot — absent at a
            // presentation suppresses the end-of-group reset (§2023:13.18.41.4 GR3g / §2023:13.18.54.4 GR10), and the
            // printable face reads the same snapshot, so one answer governs both halves.
            int slot = PresencePlan.SlotOf(PlanOf(r, sum.PrintedIn).Sums, sum);
            // GR1's digit count rides the registration: it is the counter's capacity, and an addition past it is
            // the GR3 size error that sets the entry's indicator.
            yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddSum, Engine(r), I(sum.Id), I(sum.ResetLevel), GroupOf(r, printedGi),
                slot >= 0 ? I(slot) : b.Omitted(RuntimeRefs.CobolReport.AddSum, 3)));
            // ONE TERM PER `SUM … [UPON …]` GROUP (§2023:13.18.54.3 SR1 + §2023:13.18.54.4 GR1/GR7c2):
            // the counter belongs to the ENTRY, the UPON filter belongs to its own group, and GR9
            // sums a group's addends together. Each addend is the bound identifier's value — subscripts and
            // all — rendered through the ONE numeric renderer, so a table addend is an ordinary indexed read
            // rather than a run-time loud.
            foreach (var term in sum.Terms)
            {
                // ⛔ A ROLLED TOTAL IS NOT THIS TERM'S GENERATE-DRIVEN ADDITION: GR9 sums a clause's
                // addends "separately according to the above rules", and a data-name-1 addend's rule is GR7 a)/b) —
                // added when ITS group is processed — so it registers with that group (RegisterRolled) and
                // this term keeps only the addends a GENERATE adds. A term of rolled addends alone adds nothing here.
                var driven = term.Addends.Where(a => !a.Rolled).ToList();
                if (driven.Count == 0) continue;
                // null = no UPON phrase (GR7 c) 1) — every GENERATE for this report). An UPON phrase whose
                // operands were ALL rejected registers the EMPTY filter instead, so a suppressed COBOL2046
                // accumulates on NOTHING rather than on everything: the absence of the phrase and the
                // failure to resolve it are opposite answers, and the fallback has to be the narrow one.
                // A detail of ANOTHER report fires on that report's GENERATE, so it registers with that report's
                // engine (CrossEngineAdditions); only the details of THIS report stay in the local filter.
                var upon = term.Upon.Where(d => d.Detail is not null).ToList();
                var local = upon.Where(d => ReferenceEquals(d.Owner, r)).ToList();
                EmitExpr? filter = term.Upon.Count == 0 ? b.Constant(Names, null)
                    : upon.Count == 0 ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Str]), null)
                    : local.Count > 0 ? b.ArrayInit(Str, [.. local.Select(d => (EmitExpr)b.Constant(Str, d.Detail!.Name!))])
                    : null;
                if (filter is null) continue;
                var addend = SumAddition(r, sum, driven.Select(a => new SumOperand(a.Value, sum.CountersNamedBy(a))), $"report {r.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                yield return b.Do(b.Call(RuntimeRefs.CobolReport.AddSumTerm, Engine(r), I(sum.Id), addend, filter));
            }
        }
    }

    /// <summary>⛔ ONE ADDITION INTO A SUM COUNTER, AS A CLOSURE — the generate-driven term and the rolled addition both
    /// are this. ISO §2023:13.18.54.4 GR3: "The adding is consistent with the
    /// general rules of the ADD statement with the ON SIZE ERROR phrase or, in the case of an arithmetic expression,
    /// the COMPUTE statement with the ON SIZE ERROR phrase", and GR9 sums the addends together — so ONE addition is
    /// <c>ADD addend-1 … addend-n TO counter</c>: the addends' sum is the one initial evaluation
    /// (<c>NumericRenderer.Sum</c>), combined with the counter's content at the WIDER of the two scales
    /// and stored ONCE at the counter's scale with its capacity, its ROUNDED mode and its size-error test (the
    /// receiver's profile — GR1). The counter's content arrives as the closure's argument and the stored content is the
    /// closure's value. A null addend was refused at bind, and the closure then fails loudly rather than add nothing.
    /// <para>The combination is the final transfer into the counter (<c>outermost</c>), so under ARITHMETIC IS STANDARD, whose techniques "used in handling … the SUM
    /// clause" are standard arithmetic's (§2002:11.8.4.2 GR2), the standard intermediate data item is rounded to 31 digits as an ADD statement's is
    /// (§2002:8.8.1.3.1.3 situation 3).</para>
    /// <para>⛔ AN ADDEND WITHOUT A VALUE LEAVES THE OTHERS (GR9: "the result is the same as when all the addends were summed separately according to the above rules and the results
    /// added together"). No condition leaves the closure as a whole: each addend is evaluated in its own window (<see cref="Addend"/>), and so is each VARYING counter
    /// (<see cref="VaryingCounters"/>), whose failure is passed on to the addends that name it and to no other.</para>
    /// <para>⛔ A ROLLED ADDEND'S OWN VARYING COUNTERS (§2023:13.18.64.4 GR3): the SOURCE operand of the entry a rolled total (<paramref name="source"/>)
    /// adds may name a VARYING counter in scope at that entry, whose value is the entry's own occurrence's — a compose-local when the entry PRINTS. The
    /// addition runs when the entry's group is processed, so it declares the same locals for the occurrence it adds, by the ONE emission the compose uses
    /// (<see cref="VaryingCounters"/>), before the addends that read them.</para></summary>
    private EmitExpr SumAddition(ReportModel r, ReportSumModel sum, IEnumerable<SumOperand> addends, string rejected, ReportItemOccurrence? source = null)
    {
        var b = B;
        var family = sum.Family;
        // The SUM clause is ONE operation of the arithmetic its addends put in force (§2002:8.8.1.3), decided at bind.
        using var arithmetic = sum.NativeArithmetic is { } native ? ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        var rcv = new ReceiverContext(family.Scale, Real: false, sum.Rounding, Checks: SizeChecks.All,
            IntegerDigits: Math.Max(0, (family.Register.Pic?.DigitPositions ?? 0) - family.Scale), Rounded: sum.HasRoundedPhrase);
        var list = addends.ToList();
        var counter = b.NewLocal("__c", Wide);
        var body = new List<EmitStmt>();
        var valued = new CounterValues();
        // The counters an addend names stand at the occurrence whose value it is: a rolled addend's source entry's, or, for an addend
        // read at a GENERATE, this sum counter's own (§2023:13.18.64.4 GR3, GR4; §2023:13.18.54.4 GR1).
        if (list.Any(a => a.Counters.Count > 0))
            body.AddRange(source is null ? VaryingCounters(r, sum.Varyings, 0, valued)
                : VaryingCounters(source.Family.Report, source.Varyings, source.Family.Columns > 1 ? source.Coordinates[^1] : 0, valued));
        // An addend's operand-evaluation steps run inside the closure, before the addition reads it,
        // in addend order: the addition IS the addends' evaluation (GR3's ADD / COMPUTE).
        var values = new List<NumX>();
        foreach (var a in list)
            if (a.Value is { } value) values.Add(Addend(value, valued.Of(a.Counters), rcv, body));
        var apply = list.Any(a => a.Value is null)
            ? K.Loud(Wide, rejected)
            : values.Count == 0
                ? Read(counter)
                : NumericRenderer.StoreNode(num.SumInto(new NumX(Read(counter), family.Scale), "+", num.SumOf(values, rcv), rcv),
                    family.Scale, Tree.Places.Profile(family.Register), sum.Rounding, raiseOnSizeError: true);
        body.Add(b.Return(apply));
        return Closures.Lambda(b, [counter], [.. body], Apply, isStatic: false);
    }

    /// <summary>An addend of one addition: its value, null when it was refused at bind, and the VARYING counters it names.</summary>
    private readonly record struct SumOperand(BoundExpr? Value, IReadOnlyList<ReportVaryingModel> Counters);

    /// <summary>One addend of a SUM clause as an operand of the addition, its operand-evaluation steps added to <paramref name="body"/>. An addend that evaluates a function's arguments can
    /// be left without a value (<see cref="WithoutValue"/>), and so can one that names a VARYING counter that can be (<paramref name="counters"/>, the answers of those): it is held in a
    /// local that adds nothing until the evaluation has given it a value, and the other addends are added (§2023:13.18.54.4 GR9).</summary>
    private NumX Addend(BoundExpr addend, ImmutableArray<Local> counters, in ReceiverContext rcv, List<EmitStmt> body)
    {
        var b = B;
        int evaluated = ecState.ArgumentEvaluations;
        var evaluation = new List<EmitStmt>(Steps(StepsOf(addend)));
        var value = num.Sum([InnerOf(addend)], rcv, binaryResultants: false);
        if (counters.IsEmpty && ecState.ArgumentEvaluations == evaluated)
        {
            body.AddRange(evaluation);
            return value;
        }
        var held = value.Held(b, node =>
        {
            var local = b.NewLocal(ctx.Names.Next(NameStems.IntermediateEntry), node.Type);
            body.Add(b.LocalDecl(local, b.Default(node.Type)));
            evaluation.Add(b.Do(b.Store(b.LocalAt(local), node)));
            return Read(local);
        });
        body.AddRange(WhereValued(counters, WithoutValue(evaluated, evaluation, AddendWithoutValue)));
        return held;
    }

    /// <summary>⛔ THE ADDITIONS A COUNTER RECEIVES FROM SOMETHING THAT IS NOT ITS OWN REPORT'S GENERATE LOOP, registered
    /// once EVERY report's engine and groups exist — a registration names the OTHER engine's object, so
    /// it cannot be written while that engine is still unconstructed:
    /// <list type="bullet">
    /// <item><b>UPON on a detail of another report</b> (§2023:13.18.54.4 GR7c.2, SR7's report-name qualifier): the event is
    /// that detail's GENERATE, executed against ITS report's engine, so the addition registers there
    /// (<c>AddGenerateTrigger</c>), once per appearance of the detail in the phrase.</item>
    /// <item><b>A rolled total</b> (GR6/GR7 a)/b)): the addition registers with the report GROUP that contains data-name-1
    /// (<c>AddRolled</c>) and happens when that group is processed — in a counter's own report or another's (SR4 g)).
    /// Additions on one group run in the order registered, and the order is the edition's
    /// (<see cref="DialectBehavior.SumAdditionsInDependencyOrder"/>): from 2002 an addition that READS a
    /// counter follows the additions INTO it (<see cref="InDependencyOrder"/>); at 1985 a group's crossfooting runs
    /// counter by counter in the order the counters are defined, then its rolling forward
    /// (<see cref="RegisterInDefinitionOrder"/>).</item>
    /// </list></summary>
    private IEnumerable<EmitStmt> CrossEngineAdditions(IReadOnlyList<ReportModel> reports)
    {
        var b = B;
        var live = reports.Where(rr => rr.File is not null).ToList();   // an RD with no file failed at bind
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var term in sum.Terms)
                {
                    var driven = term.Addends.Where(a => !a.Rolled).ToList();
                    var remote = term.Upon.Where(d => d.Detail is not null && !ReferenceEquals(d.Owner, target)).ToList();
                    if (driven.Count == 0 || remote.Count == 0) continue;
                    var addend = SumAddition(target, sum, driven.Select(a => new SumOperand(a.Value, sum.CountersNamedBy(a))), $"report {target.Name}: SUM addend was rejected at bind (ISO §2023:13.18.54.3 SR5)");
                    foreach (var d in remote)
                        yield return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.AddGenerateTrigger, Engine(d.Owner!), b.Constant(Str, d.Detail!.Name!), Engine(target),
                            I(sum.Id), addend)), $"UPON a detail of report {d.Owner!.Name} (ISO §2023:13.18.54.4 GR7c.2)");
                }

        // Written order: report by report, each report's counters in counter-id order (the order their entries are
        // defined), each counter's addends as written.
        var pending = new List<RolledRegistration>();
        foreach (var target in live)
            foreach (var sum in target.Sums)
                foreach (var a in sum.Terms.SelectMany(t => t.Addends).Where(a => a.Rolled))
                    foreach (var o in a.RolledFrom)
                        pending.Add(new(target, sum, o));
        var registrations = DialectBehaviors.IsActive(DialectBehavior.SumAdditionsInDependencyOrder, ctx.Data.DialectLevel)
            ? InDependencyOrder(pending).Select(p => RegisterRolled(p.Target, p.Sum, [p.Source]))
            : RegisterInDefinitionOrder(pending);
        foreach (var registration in registrations) yield return registration;
    }

    /// <summary>One rolled addition owed to counter <see cref="Sum"/> of report <see cref="Target"/> by the entry
    /// occurrence <see cref="Source"/> (§2023:13.18.54.4 GR6/GR7).</summary>
    private readonly record struct RolledRegistration(ReportModel Target, ReportSumModel Sum, ReportItemOccurrence Source)
    {
        /// <summary>A crossfoot (§1985:XIII.3.19.4 GR9a): the addend is defined in the counter's own report group.</summary>
        public bool CrossFoots => ReferenceEquals(Sum.PrintedIn, Source.Family.Group);
    }

    /// <summary>The 2002 and later order of a group's rolled additions — §2023:13.18.54.4 GR6: "The additions necessary to
    /// compute its value are completed before the adding of the operand into the current sum counter". Each step takes
    /// the first registration no still-pending one feeds: a registration R reads counter C when its source IS C's
    /// occurrence, and is fed by every pending registration of the SAME group that adds into C. Written order otherwise.</summary>
    private static List<RolledRegistration> InDependencyOrder(List<RolledRegistration> written)
    {
        var pending = new List<RolledRegistration>(written);
        var ordered = new List<RolledRegistration>(written.Count);
        while (pending.Count > 0)
        {
            int next = -1;
            for (int i = 0; i < pending.Count && next < 0; i++)
            {
                bool fed = false;
                for (int j = 0; j < pending.Count && !fed; j++)
                    fed = j != i && ReferenceEquals(pending[j].Source.Family.Group, pending[i].Source.Family.Group)
                        && pending[i].Source.Sum is { } read && ReferenceEquals(pending[j].Sum, read);
                if (!fed) next = i;
            }
            if (next < 0) next = 0;   // a cycle (SR4 e), already refused at bind): written order
            ordered.Add(pending[next]);
            pending.RemoveAt(next);
        }
        return ordered;
    }

    /// <summary>⛔ THE 1985 ORDER OF A GROUP'S ROLLED ADDITIONS. §1985:XIII.3.20.4 GR10 processes a
    /// control footing by a) crossfooting, then b) rolling forward. §1985:XIII.3.19.4 GR9a orders the crossfooting:
    /// "Crossfooting is performed according to the sequence in which sum counters are defined within the control footing
    /// report group. That is, all crossfooting into the first sum counter defined in the control footing report group is
    /// completed, and then all crossfooting into the second sum counter defined in the control footing report group is
    /// completed." So an addend counter defined LATER in the group is read before its own crossfoot, and
    /// "When one of the addends is the sum counter defined by the data description entry in which that SUM clause
    /// appears, the initial value of that sum counter at the time of summation is used in the summing operation".
    /// All of one counter's crossfoot addends are therefore ONE addition (the closure reads every addend, the counter
    /// itself included, before it stores), registered in counter-id order, which is the order the entries are defined;
    /// a counter appears as an addend as many times as it is written (GR10's "as many times as the addend is referenced").
    /// The rolling forward follows, an addition per addend, reading counters whose crossfooting is complete.</summary>
    private IEnumerable<EmitStmt> RegisterInDefinitionOrder(List<RolledRegistration> written)
    {
        foreach (var counter in written.Where(p => p.CrossFoots).GroupBy(p => p.Sum, ReferenceEqualityComparer.Instance))
        {
            var first = counter.First();
            yield return RegisterRolled(first.Target, first.Sum, [.. counter.Select(p => p.Source)]);
        }
        foreach (var p in written.Where(p => !p.CrossFoots))
            yield return RegisterRolled(p.Target, p.Sum, [p.Source]);
    }

    /// <summary>Register ONE addition into <paramref name="rolledSum"/> of the addends <paramref name="sources"/>, all of
    /// one report group, on that group (§2023:13.18.54.4 GR7 a)/b)). The addition is the ADD of every source's value
    /// (<see cref="SumAddition"/>), and its presence slot is the sources' one slot: several sources are one addition only
    /// at 1985 (<see cref="RegisterInDefinitionOrder"/>), whose report groups have no PRESENT WHEN clause and no OCCURS
    /// clause, so every slot there is −1.</summary>
    private EmitStmt RegisterRolled(ReportModel rolledTarget, ReportSumModel rolledSum, IReadOnlyList<ReportItemOccurrence> sources)
    {
        var b = B;
        var source = sources[0];
        var sourceReport = source.Family.Report;
        int gi = sourceReport.Groups.IndexOf(source.Family.Group);
        // GR11 — the slot of the addend entry in its group's presence snapshot; −1 is unconditional.
        int SlotOf(ReportItemOccurrence o) => o.Sum is { } counter
            ? PresencePlan.SlotOf(PlanOf(sourceReport, counter.PrintedIn).Sums, counter)
            : PresencePlan.SlotOf(PlanOf(sourceReport, o.Family.Group).Items, o);
        int slot = SlotOf(source);
        if (sources.Count > 1 && sources.Any(o => SlotOf(o) != -1 || o.CountersNamed().Count > 0))
            throw new InvalidOperationException($"report {rolledTarget.Name}: a crossfoot of several addends into one counter "
                + "(§1985:XIII.3.19.4 GR9a) names an addend whose presence is conditional or whose value depends on a VARYING "
                + "counter, which no 1985 report group can have");
        string names = string.Join(", ", sources.Select(o => $"'{o.Family.Name}'"));
        var addend = SumAddition(rolledTarget, rolledSum, sources.Select(o => new SumOperand(o.Value, o.CountersNamed())),
            $"report {rolledTarget.Name}: the value of data-name-1 {names} is not a number a sum counter can add (ISO §2023:13.18.54.4 GR6)",
            sources.Count == 1 ? source : null);
        // The group's OWN counter arithmetic (roll forward: the addend is a counter; crossfoot: the counter is the group's
        // own) precedes its USE BEFORE REPORTING declarative; a data entry into another group's counter follows it.
        bool crossFoot = source.Sum is not null || ReferenceEquals(rolledSum.PrintedIn, source.Family.Group);
        return b.Commented(b.Do(b.Call(RuntimeRefs.CobolReport.AddRolled, Engine(rolledTarget), GroupOf(sourceReport, gi), I(rolledSum.Id), I(slot), addend, b.Constant(Bool, crossFoot))),
            $"rolled total of {names} (ISO §2023:13.18.54.4 GR6/GR7)");
    }
}
