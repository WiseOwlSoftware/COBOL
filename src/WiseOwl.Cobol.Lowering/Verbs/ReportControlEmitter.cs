// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>THE CONTROL CLAUSE (ISO §2023:13.18.16): the registration of each control level with the engine as delegates that read, restore and compare its data item, and the fields that hold
/// a subscript each GENERATE and TERMINATE identifies.</summary>
internal sealed class ReportControlEmitter(EmitContext ctx, NumericRenderer num, ConditionRenderer cond, BoundaryImages images, ReportClauseEmitter clauses) : ReportEmitter(ctx)
{
    private static readonly EmitType WriteImage = new GenericInstance(RuntimeRefs.Types.Action_1, [Str]);
    private static readonly EmitType ImagesEqual = new GenericInstance(RuntimeRefs.Types.Func_3, [Str, Str, Bool]);

    /// <summary>One CONTROL hierarchy level (§2023:13.18.16), major→minor: get/set image delegates over the typed storage — the activation boundary's one image pair
    /// (<c>BoundaryImages.BoundaryImage</c> / <c>BoundaryStore</c>), reused verbatim.</summary>
    public EmitStmt Control(ReportModel r, ReportControlModel ctl, ImmutableArray<EmitStmt>.Builder identification)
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
            return b.Commented(AddControl(true, clauses.Getter([], b.Constant(Str, ""), isStatic: true), Setter(_ => [], isStatic: true), null),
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
            return b.Commented(AddControl(false, clauses.Getter([], b.Call(RuntimeRefs.Int64.ToString_, index, Invariant())),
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
            return b.Commented(AddControl(false, clauses.Getter([], key),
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
        return AddControl(false, clauses.Getter([], images.BoundaryImage(place)), Setter(set), equal);
    }

    /// <summary>The static equality delegate <c>(__a, __b) =&gt; test</c> of two saved control images.</summary>
    private EmitExpr Equality(Func<(EmitExpr Left, EmitExpr Right), EmitExpr> test)
    {
        var b = B;
        return b.Lambda(null, [b.Stamp(new ParameterDecl("__a", Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__b", Str, Nullability.Oblivious, null))],
            b.Block(b.Return(test((b.Load(b.ParamAt(0, "__a", Str)), b.Load(b.ParamAt(1, "__b", Str)))))), ImagesEqual, isStatic: true);
    }

    /// <summary>The image setter <c>__v =&gt; { … }</c> of a CONTROL item: <paramref name="store"/> of the parameter <c>__v</c>.</summary>
    private EmitExpr Setter(Func<EmitExpr, ImmutableArray<EmitStmt>> store, bool isStatic = false) =>
        B.Lambda(null, [B.Stamp(new ParameterDecl("__v", Str, Nullability.Oblivious, null))], B.Block(store(B.Load(B.ParamAt(0, "__v", Str)))), WriteImage, isStatic);
}
