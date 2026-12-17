// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using OdoTail = WiseOwl.Cobol.Runtime.OdoTail;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE VARIABLE-LENGTH GROUP'S MEMBERS OF A RECORD STRUCT AS NODES (kb/Work PB7251; DESIGN §14.4): <c>CurrentImage</c>, the activation-boundary pair <c>AsVarImage</c> /
/// <c>FromVarImage</c>, the record layout (<c>__contiguous</c>, <c>__Contiguous</c>, <c>CurrentExtents</c>, <c>FromContiguousImage</c>), each a <see cref="MethodDecl"/> built by
/// <see cref="StructScope"/> from the ONE classification of the group's members (<see cref="VarParts"/>).
/// <para>⛔ NO LAMBDA CAPTURES A PARAMETER. <c>AsVarImage</c>'s <c>__agree</c> and <c>__byReference</c> and <c>FromVarImage</c>'s <c>__storage</c> reach the occurrences of a
/// table of variable-length elements as the STATE the mapping is handed (<see cref="Runtime.VarImageMode"/>; the runtime's state-taking <c>CurrentOccurrencesAs</c>,
/// <c>CreatedAs</c> and <c>StoreGroupTableComponent</c>), so every lambda is static, a table of fixed OCCURS is walked by a loop, and a back end that prints no closure
/// prints every member.</para>
/// </summary>
internal sealed partial class GroupImageCodec
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = SeedNodes.IntType;
    private static readonly EmitType VarGroup = RuntimeRefs.Types.CobolVarGroup;
    private static readonly EmitType VarComponentType = RuntimeRefs.Types.VarComponent;
    private static readonly EmitType FuncCreated = new GenericInstance(RuntimeRefs.Types.Func_2, [Int, RuntimeRefs.Types.CobolVarGroup]);

    // ── the parameters ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The OCCURS DEPENDING count <c>__odo</c> of the current-extent methods: a parameter when the group holds the table (<see cref="DataItem.HasOdoBeneath"/>).</summary>
    private static ImmutableArray<ParameterDecl> OdoParameters(StructScope s, DataItem group) =>
        DataItem.HasOdoBeneath(group) ? [s.Param("__odo", Int)] : [];

    private static EmitExpr OdoLoad(StructScope s) => s.B.Load(s.B.ParamAt(0, "__odo", Int));

    // ── CurrentImage ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A variable-length group's <c>CurrentImage()</c> — the §2023:14.9.11.4 GR7 implementor-defined
    /// DISPLAY format, documented as CONFORMANCE.md A.1 item 57: the members' images in
    /// declaration order, each FIXED member contributing exactly its <see cref="AsImageNode"/> recipe (the ONE
    /// member-image law — no second copy), each dynamic-length leaf its CURRENT content, each dynamic-capacity
    /// table every occurrence at its CURRENT capacity, each nested SCALAR variable-length group its own
    /// <c>CurrentImage()</c>, each FIXED-OCCURS table of variable-length group elements the concatenation of its
    /// occurrences', and the group's OCCURS DEPENDING table the prefix of its maximum image that its
    /// CURRENT count names (the <c>__odo</c> parameter, §2023:13.18.38.4 GR8). The geometry follows the §2023:15.50.4 RV7 LENGTH sum in CHARACTER POSITIONS —
    /// <c>FUNCTION LENGTH(G)</c> equals <c>CurrentImage().Length</c> (a NATIONAL member contributes the two bytes
    /// it occupies, A.1 item 57), and a table of variable-length ELEMENTS under OCCURS DEPENDING or dynamic
    /// capacity contributes each occurrence's own current image (<see cref="VarPartKind.OdoTable"/> and the
    /// dynamic-table element lane). DISPLAY and LENGTH read it; the static record codec
    /// (<c>AsImage</c>/<c>FromImage</c>) still excludes these groups (D9 — no fixed record window).</summary>
    public MethodDecl CurrentImageMethod(StructScope s, DataItem group)
    {
        // ONE classification (VarParts) feeds this composer, the boundary carrier and the record layout, so the
        // DISPLAY format, the crossing and the file image cannot disagree about what a member is.
        var parts = VarParts(group).Select(p => CurrentPartImage(s, p)).ToList();
        return s.Returning(RecordStructMembers.CurrentImageName, SeedNodes.StringType, s.Concat(parts), OdoParameters(s, group));
    }

    private EmitExpr CurrentPartImage(StructScope s, VarPart p)
    {
        var b = s.B;
        return p.Kind switch
        {
            VarPartKind.Fixed => AsImageNode(s, p.Field),
            VarPartKind.OdoFixed => OdoPrefixImage(s, p),
            VarPartKind.DynLeaf or VarPartKind.DynTable or VarPartKind.DynGroupTable => CurrentMemberImage(s, p, null),
            VarPartKind.Nested => b.Call(RecordStructMembers.CurrentImage(StructScope.StructOf(p.Item!), DataItem.HasOdoBeneath(p.Item!)),
                b.AddressOf(s.Place(p.Field), EmitRefKind.In), DataItem.HasOdoBeneath(p.Item!) ? [OdoLoad(s)] : []),
            VarPartKind.NestedTable => b.Call(RuntimeRefs.String.Concat, null, s.ConvertAll(s.Read(s.Place(p.Field)), ElementTypeOf(p.Field), SeedNodes.StringType,
                e => b.Call(RecordStructMembers.CurrentImage(StructScope.StructOf(p.Item!), false), b.AddressOf(ElementOf(e), EmitRefKind.In)))),
            // The first __odo occurrences, each at its own current extent (§2023:13.18.38.4 GR8).
            VarPartKind.OdoTable => b.Call(new MethodInstance(RuntimeRefs.CobolTable.ConcatImages, [ElementTypeOf(p.Field)]), null, s.Read(s.Place(p.Field)), OdoLoad(s),
                StaticLambda(s, ElementTypeOf(p.Field), SeedNodes.StringType,
                    e => b.Call(RecordStructMembers.CurrentImage(StructScope.StructOf(p.Item!), false), b.AddressOf(ElementOf(e), EmitRefKind.In)))),
            _ => throw new InvalidOperationException($"unknown variable-length part {p.Kind}"),
        };
    }

    /// <summary>The image of a member holding the OCCURS DEPENDING table, truncated to the table's current count.</summary>
    private static EmitExpr OdoPrefixImage(StructScope s, VarPart p) =>
        s.Substring(AsImageNode(s, p.Field), s.I(0), s.B.Binary(BinaryOp.Subtract, s.I(OdoMemberTail.Of(p).MemberWidth), CutAt(s, OdoMemberTail.Of(p).Tail, OdoLoad(s))));

    /// <summary>The element type of the table field <paramref name="f"/> (its array's element, or its dynamic-capacity table's type argument).</summary>
    private static EmitType ElementTypeOf(PhysicalModel.Physical f) => StructScope.Declared(f.Type) switch
    {
        ArrayType a => a.Element,
        GenericInstance { Args: [var element] } => element,
        var other => throw new InvalidOperationException($"the table field '{f.Name}' is of {other}, no table"),
    };

    /// <summary>The lambda <c>static (T __e) =&gt; body</c> of a <c>Func&lt;T, R&gt;</c>.</summary>
    private static EmitExpr StaticLambda(StructScope s, EmitType element, EmitType result, Func<EmitExpr, EmitExpr> body)
    {
        var b = s.B;
        var parameter = s.ElementParam("__e", element);
        return b.Lambda(null, [parameter], b.Block(b.Return(body(b.Load(b.ParamAt(0, "__e", StructScope.Declared(element)))))), new GenericInstance(RuntimeRefs.Types.Func_2, [element, result]), isStatic: true);
    }

    /// <summary>A dynamic-length member's / dynamic-capacity table's current image. <paramref name="agreeAtRun"/>: null — a sending read that agrees with the maximum
    /// when the member lies in the LINKAGE SECTION (storage the activating element wrote through ITS OWN description, §2023:14.2.3 GR8, which <c>PlaceRenderer.Read</c> already agrees on an
    /// elementary reference); the caller's <c>__agree</c> — the same, decided at run time (§2023:14.6.13.2 GR5).</summary>
    private static EmitExpr CurrentMemberImage(StructScope s, VarPart p, Func<EmitExpr>? agreeAtRun)
    {
        var b = s.B;
        var d = p.Item!;
        var field = s.Place(p.Field);
        if (d.IsDynamicTable)
            return b.Call(RuntimeRefs.CobolDynTable_1.CurrentImage.On(d.ElementTreeType()), s.Read(field), DynElementImage(s, d));
        // §2023:15.50.4 RV7b — a dynamic-length leaf's current content at its current length, as the image it occupies: a
        // NATIONAL leaf's characters are its UTF-16BE byte pairs (D-N1), exactly as a fixed national member's are
        // (AsImageNode), so the group's image is its storage and DISPLAY, LENGTH and CONVERT ANY agree.
        EmitExpr content = s.Read(field);
        if (d.Section is EntrySection.Linkage)
        {
            EmitExpr agreed = b.Call(RuntimeRefs.CobolDynString.Agree, null, content, s.I(d.DynMaxSize));
            content = agreeAtRun is null ? agreed : b.Conditional(agreeAtRun(), agreed, content);
        }
        return d.ImageUnit > 1 ? SeedNodes.NatBytes(b, content) : content;
    }

    /// <summary>The lambda that renders ONE element of the dynamic-capacity table <paramref name="d"/> as its image — what
    /// the table's current-extent image concatenates (<see cref="CurrentMemberImage"/>) and what its created element is
    /// carried as (<c>CobolDynTable.CreatedAs</c>, <see cref="AsVarImageMethod"/>).</summary>
    private static EmitExpr DynElementImage(StructScope s, DataItem d)
    {
        var b = s.B;
        var element = d.ElementTreeType();
        return StaticLambda(s, element, SeedNodes.StringType, e =>
        {
            // A GROUP element of fixed image renders through its AsImage; one that is itself a variable-length group
            // through its own CurrentImage - each occurrence at its own current extent.
            if (d.IsGroup)
                return d.ElementTransferImageCapable
                    ? b.Call(RecordStructMembers.AsImage(StructScope.StructOf(d)), b.AddressOf(ElementOf(e), EmitRefKind.In))
                    : b.Call(RecordStructMembers.CurrentImage(StructScope.StructOf(d), false), b.AddressOf(ElementOf(e), EmitRefKind.In));
            // A class pointer/object ELEMENT (a strong variable-length group's dynamic-capacity table of
            // them reaches the one-way CurrentImage only): each occurrence is its 8 positions exactly as a fixed table's
            // are (SlotImage) - the pointer's storage image of DOC-A.1-216, or the object's reserved placeholder. The
            // carrier never asks this arm: CurrentExtentImageCapable refuses a slot-carried element.
            if (SlotWindow.CarriedBySlot(d))
                return SlotWindow.CarriesTokenImage(d) ? SlotImageOf(b, d, e) : SeedNodes.SlotPlaceholder(b, d.ByteWidth);
            // The element lane mirrors PhysicalModel's numLeaf rule exactly: a NATIVE numeric element goes
            // through its byte-form lane (float via the distinctly-named IEEE lane), a string-carried element
            // (alphanumeric / edited / StoreAsImage) passes through. A USAGE BIT element is the third lane: its carrier is
            // the '0'/'1' string of its boolean positions, and its slice of the image is those positions PACKED into
            // ceil(n/8) characters (§2023:8.5.1.6.3, §2023:13.18.60.4 GR5) - the width ByteWidth gives the table's element,
            // which FromCurrentImage divides the carried content by.
            if (BitLayout.IsBitLeaf(d)) return SeedNodes.BitsPack(b, e, d.Pic!.Length);
            // A NATIONAL element is its characters' UTF-16BE byte pairs, the ElementWidth bytes the table's
            // elements are divided by (FromCurrentImage); the national-form NUMERIC composes the two as AsImageNode does (D-N7).
            if (!d.StoreAsImage && d.Pic is { HasImageByteForm: true })
            {
                var image = ImageOfCarrier(s.Ctx, b, e, d);
                return d.ImageUnit > 1 ? SeedNodes.NatBytes(b, image) : image;
            }
            return d.ImageUnit > 1 ? SeedNodes.NatBytes(b, e) : e;
        });
    }

    // ── the OCCURS DEPENDING tail ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The tail as the runtime states it: <c>new OdoTail(elem, max, comps[, lead, positionsPerCharacter[, trailing]])</c>, or <c>default</c> for a group that holds none.</summary>
    private static EmitExpr OdoTailNode(StructScope s, OdoTail odo)
    {
        var b = s.B;
        if (odo.Max <= 0) return b.Default(RuntimeRefs.Types.OdoTail);
        return b.New(RuntimeRefs.OdoTail.New, s.I(odo.Elem), s.I(odo.Max), s.I(odo.Comps), s.I(odo.Lead), s.I(odo.PositionsPerCharacter), s.I(odo.Trailing));
    }

    /// <summary>How many trailing characters of a member's maximum image lie beyond <paramref name="count"/> occurrences of its OCCURS DEPENDING table — <c>OdoTail.CutAt</c>.</summary>
    private static EmitExpr CutAt(StructScope s, OdoTail odo, EmitExpr count) =>
        s.B.Call(RuntimeRefs.OdoTail.CutAt, s.B.AddressOf(s.B.ValueAt(OdoTailNode(s, odo)), EmitRefKind.In), count);

    // ── AsVarImage ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A variable-length group's <c>AsVarImage()</c> — the boundary codec
    /// §2023:14.8.2.2 and §2023:14.8.3.2 need, the exact analogue of <c>AsImage</c>/<c>FromImage</c> for a group that has
    /// no fixed record window. Gated on <see cref="DataItem.CurrentExtentImageCapable"/>, THE ONE capability:
    /// a group whose extent DISPLAY can compose is a group whose extent a crossing can carry,
    /// and giving the crossing its own gate would be the second copy this repo's two-arm rule forbids.
    /// <para>The fixed members ride exactly the <see cref="AsImageNode"/> / <see cref="MemberFromImage"/>
    /// member-image law the record codec uses — the ONE recipe, no second spelling — at offsets computed with
    /// the variable-length components contributing ZERO, which is §2023:8.5.1.12.3's own convention.</para>
    /// <para>The parameters are the OCCURS DEPENDING count when the group holds the table and <c>__agree</c> — whether this is a STATEMENT's read of the group, which
    /// asks a LINKAGE dynamic-length member to agree with its DYNAMIC LENGTH clause (ISO §2023:14.6.13.2 GR5), as
    /// opposed to the activation boundary's own copy-out, which references nothing — and <c>__byReference</c>.</para></summary>
    public MethodDecl AsVarImageMethod(StructScope s, DataItem group)
    {
        var b = s.B;
        var parts = VarParts(group);
        int first = DataItem.HasOdoBeneath(group) ? 1 : 0;
        ImmutableArray<ParameterDecl> parameters =
        [
            .. OdoParameters(s, group),
            b.Stamp(new ParameterDecl("__agree", Bool, Nullability.Oblivious, b.Constant(Bool, false))),
            b.Stamp(new ParameterDecl("__byReference", Bool, Nullability.Oblivious, b.Constant(Bool, false))),
        ];
        EmitExpr Agree() => b.Load(b.ParamAt(first, "__agree", Bool));
        EmitExpr ByReference() => b.Load(b.ParamAt(first + 1, "__byReference", Bool));
        var statements = new List<EmitStmt>();
        var fixedParts = new List<EmitExpr>();
        // The carrier's components, each whole: its content; for a table of variable-length group
        // elements its occurrence carriers; for a dynamic-capacity table the element each INITIALIZED
        // table creates (ISO §2023:8.5.1.9.5, CobolDynTable.CreatedAs, null for a table without the phrase), which a BY
        // REFERENCE formal's fixed table sees past the capacity and creates from — stated only for
        // STORAGE (__byReference: a BY REFERENCE crossing's carrier), since a MOVE's sender and a BY CONTENT copy are
        // values; a spliced nested group's own components in place.
        var components = new List<(EmitExpr Expr, Local? Splice)>();
        int n = 0;
        foreach (var p in parts)
        {
            switch (p.Kind)
            {
                case VarPartKind.Fixed:
                    if (p.Field.Width > 0 || p.Field.BitRun is not null) fixedParts.Add(AsImageNode(s, p.Field));
                    break;
                case VarPartKind.OdoFixed:
                    // Rides the fixed run at the table's CURRENT count (the maximum at a boundary — the
                    // caller passes it): the carrier's fixed run is then as long as the sender's group is.
                    fixedParts.Add(OdoPrefixImage(s, p));
                    break;
                case VarPartKind.DynLeaf:
                    components.Add((Component(b, CurrentMemberImage(s, p, Agree)), null));
                    break;
                case VarPartKind.DynTable:
                    components.Add((b.New(RuntimeRefs.VarComponent.New, CurrentMemberImage(s, p, Agree), b.Constant(new ArrayType(VarGroup), null),
                        b.Conditional(ByReference(),
                            b.Call(new MethodInstance(RuntimeRefs.CobolDynTable_1.CreatedAs_Func_T_String.On(p.Item!.ElementTreeType()), []), s.Read(s.Place(p.Field)), DynElementImage(s, p.Item!)),
                            b.Constant(FuncCreated, null))), null));
                    break;
                case VarPartKind.DynGroupTable:
                    // ONE nested component: no characters of its own, its occurrences' carriers in it.
                    components.Add((b.New(RuntimeRefs.VarComponent.New, s.S(""), CurrentOccurrences(s, p, Agree(), ByReference()),
                        b.Conditional(ByReference(), CreatedAs(s, p, Agree()), b.Constant(FuncCreated, null))), null));
                    break;
                case VarPartKind.Nested:
                case VarPartKind.NestedTable:
                case VarPartKind.OdoTable:
                    // The nested group's own carrier (every occurrence's, in order, for a table), spliced in
                    // place: its fixed run extends ours and its components take the next slots (the flattening
                    // §2023:8.5.1.12 requires). An OCCURS DEPENDING table contributes the first __odo occurrences
                    // (the current count at a statement, the maximum at a boundary); the receiver loops to its
                    // own maximum below, and a slice the carrier did not carry is the GR9b excess part.
                    var carrier = b.NewLocal($"__n{n}", VarGroup);
                    statements.Add(b.LocalDecl(carrier, NestedCarrier(s, p, statements, n, first, Agree, ByReference, group)));
                    fixedParts.Add(b.Call(RuntimeRefs.CobolVarGroup.get_Fixed, b.Load(b.LocalAt(carrier))));
                    components.Add((b.Call(RuntimeRefs.CobolVarGroup.get_Components, b.Load(b.LocalAt(carrier))), carrier));
                    n++;
                    break;
                default:
                    throw ImageOnlyPartInCarrier(p);
            }
        }
        EmitExpr fixedRun = s.Concat(fixedParts);
        // a nested group's components are spliced between its siblings': the components are runs of arrays, each sibling run an array of its own and each nested carrier its Components
        EmitExpr componentArray;
        if (components.All(c => c.Splice is null))
            componentArray = b.ArrayInit(VarComponentType, [.. components.Select(c => c.Expr)]);
        else
        {
            var runs = new List<EmitExpr>();
            var pending = new List<EmitExpr>();
            foreach (var (expr, splice) in components)
            {
                if (splice is null) { pending.Add(expr); continue; }
                if (pending.Count > 0) runs.Add(b.ArrayInit(VarComponentType, [.. pending]));
                pending.Clear();
                runs.Add(expr);
            }
            if (pending.Count > 0) runs.Add(b.ArrayInit(VarComponentType, [.. pending]));
            componentArray = b.Call(RuntimeRefs.CobolVarGroup.Join, null, b.ArrayInit(new ArrayType(VarComponentType), [.. runs]));
        }
        statements.Add(b.Return(b.New(RuntimeRefs.CobolVarGroup.New, fixedRun, componentArray)));
        return b.Stamp(new MethodDecl(RecordStructMembers.AsVarImageName, parameters, VarGroup, Nullability.Oblivious, false, Visibility.Public, b.Block([.. statements]), []) { IsReadOnly = true });
    }

    /// <summary>A string as a <see cref="VarComponent"/> (its implicit conversion).</summary>
    private static EmitExpr Component(EmitBuilder b, EmitExpr content) =>
        b.Convert(content, VarComponentType, ConversionKind.UserDefined, isImplicit: true, userMethod: RuntimeRefs.VarComponent.op_Implicit);

    /// <summary>The occurrences' carriers of a dynamic-capacity table of variable-length group elements, each read as <c>AsVarImage(__agree, __byReference)</c>.</summary>
    private static EmitExpr CurrentOccurrences(StructScope s, VarPart p, EmitExpr agree, EmitExpr byReference)
    {
        var b = s.B;
        var element = p.Item!.ElementTreeType();
        var lambda = ModeLambda(s, element, mode => b.Call(RecordStructMembers.AsVarImage(StructScope.StructOf(p.Item!), false), b.AddressOf(ModeElement(s, element), EmitRefKind.In),
            ModeAgree(s, mode), ModeByReference(s, mode)), VarGroup);
        return b.Call(new MethodInstance(RuntimeRefs.CobolDynTable_1.CurrentOccurrencesAs_TState_Func_T_TState_TOut.On(element), [RuntimeRefs.Types.VarImageMode, VarGroup]),
            s.Read(s.Place(p.Field)), b.New(RuntimeRefs.VarImageMode.New, agree, byReference), lambda);
    }

    /// <summary>The element a BY REFERENCE carrier creates at an occurrence past the capacity: <c>CreatedAs</c> over <c>AsVarImage(__agree, true)</c>.</summary>
    private static EmitExpr CreatedAs(StructScope s, VarPart p, EmitExpr agree)
    {
        var b = s.B;
        var element = p.Item!.ElementTreeType();
        var lambda = ModeLambda(s, element, mode => b.Call(RecordStructMembers.AsVarImage(StructScope.StructOf(p.Item!), false), b.AddressOf(ModeElement(s, element), EmitRefKind.In),
            ModeAgree(s, mode), b.Constant(Bool, true)), VarGroup);
        return b.Call(new MethodInstance(RuntimeRefs.CobolDynTable_1.CreatedAs_TState_Func_T_TState_CobolVarGroup.On(element), [RuntimeRefs.Types.VarImageMode]),
            s.Read(s.Place(p.Field)), b.New(RuntimeRefs.VarImageMode.New, agree, b.Constant(Bool, true)), lambda);
    }

    private static ParamPlace ModeElement(StructScope s, EmitType element) => s.B.ParamAt(0, "__e", StructScope.Declared(element));

    private static EmitExpr ModeAgree(StructScope s, ParamPlace mode) => s.B.Load(s.B.FieldAt(s.B.Load(mode), RuntimeRefs.VarImageMode.Agree));

    private static EmitExpr ModeByReference(StructScope s, ParamPlace mode) => s.B.Load(s.B.FieldAt(s.B.Load(mode), RuntimeRefs.VarImageMode.ByReference));

    /// <summary>The lambda <c>static (T __e, VarImageMode __m) =&gt; body</c> of a <c>Func&lt;T, VarImageMode, R&gt;</c>.</summary>
    private static EmitExpr ModeLambda(StructScope s, EmitType element, Func<ParamPlace, EmitExpr> body, EmitType result)
    {
        var b = s.B;
        var mode = b.ParamAt(1, "__m", RuntimeRefs.Types.VarImageMode);
        return b.Lambda(null, [s.ElementParam("__e", element), s.Param("__m", RuntimeRefs.Types.VarImageMode)], b.Block(b.Return(body(mode))),
            new GenericInstance(RuntimeRefs.Types.Func_3, [element, RuntimeRefs.Types.VarImageMode, result]), isStatic: true);
    }

    /// <summary>The carrier of a nested variable-length group member: a scalar group's own, a fixed table's occurrences' concatenated, an OCCURS DEPENDING table's first <c>__odo</c>.</summary>
    private static EmitExpr NestedCarrier(StructScope s, VarPart p, List<EmitStmt> statements, int n, int first, Func<EmitExpr> agree, Func<EmitExpr> byReference, DataItem group)
    {
        var b = s.B;
        var field = s.Place(p.Field);
        var element = StructScope.StructOf(p.Item!);
        if (p.Kind is VarPartKind.Nested)
        {
            bool odo = DataItem.HasOdoBeneath(p.Item!);
            return b.Call(RecordStructMembers.AsVarImage(element, odo), b.AddressOf(field, EmitRefKind.In),
                odo ? [OdoLoad(s), agree(), byReference()] : [agree(), byReference()]);
        }
        // every occurrence it carries, in order, is its own carrier, which CobolVarGroup.Concat flattens
        var carriers = b.NewLocal($"__c{n}", new ArrayType(VarGroup));
        EmitExpr count = p.Kind is VarPartKind.OdoTable
            ? Clamped(s, OdoLoad(s), b.ArrayLength(s.Read(field)))
            : b.ArrayLength(s.Read(field));
        statements.Add(b.LocalDecl(carriers, b.NewArray(VarGroup, count)));
        statements.Add(s.ForEach(b.ArrayLength(b.Load(b.LocalAt(carriers))), i => [s.Assign(b.ElementAt(b.Load(b.LocalAt(carriers)), s.Load(i)),
            b.Call(RecordStructMembers.AsVarImage(element, false), b.AddressOf(b.ElementAt(s.Read(field), s.Load(i)), EmitRefKind.In), agree(), byReference()))]));
        return b.Call(RuntimeRefs.CobolVarGroup.Concat, null, b.Load(b.LocalAt(carriers)));
    }

    /// <summary><c>odo &gt; max ? max : odo &lt; 0 ? 0 : odo</c>: a count held to the table (<c>Math.Clamp(odo, 0, max)</c>, the clamp <c>CobolTable.ConcatVarImages</c> applies).</summary>
    private static EmitExpr Clamped(StructScope s, EmitExpr odo, EmitExpr max) =>
        s.B.Conditional(s.B.Binary(BinaryOp.Greater, odo, max), max, s.B.Conditional(s.B.Binary(BinaryOp.Less, odo, s.I(0)), s.I(0), odo));

    /// <summary><c>odo &lt; max ? odo : max</c>: <c>Math.Min(max, odo)</c>.</summary>
    private static EmitExpr AtMost(StructScope s, EmitExpr odo, int max) => s.B.Conditional(s.B.Binary(BinaryOp.Less, odo, s.I(max)), odo, s.I(max));

    /// <summary>The inverse of <see cref="DynElementImage"/>'s dynamic-table element lane, arm for arm: a group element distributes through its own <c>FromImage</c>, a USAGE BIT element
    /// unpacks its n positions from the ceil(n / 8) characters, a NATIVE numeric element decodes through its byte-form lane (a float through the distinctly-named IEEE lane), a
    /// string-carried element passes through. The seed occurrence is handed in so a group element keeps the arrays its initializer allocated.
    /// <para>A group element that holds message tags distributes through its <c>FromImage</c>, whose tags decode their token positions; a RECEIVE resolves a token of the sending run unit
    /// against the message's slots afterwards.</para></summary>
    private static EmitExpr TableElementFromImage(StructScope s, DataItem d)
    {
        var b = s.B;
        var element = d.ElementTreeType();
        var parameters = new[] { s.ElementParam("__e", element), s.Param("__x", SeedNodes.StringType) };
        EmitExpr E() => b.Load(b.ParamAt(0, "__e", StructScope.Declared(element)));
        EmitExpr X() => b.Load(b.ParamAt(1, "__x", SeedNodes.StringType));
        // A NATIONAL element's image is its UTF-16BE byte pairs (DynElementImage): decode them back to its characters first, then to the carrier (the inverse composition of AsImageNode's, design D-N7).
        EmitExpr x = d.ImageUnit > 1 ? b.Call(RuntimeRefs.NationalImage.FromStorage, null, X()) : X();
        EmitStmt[] body;
        if (d.IsGroup)
            body = [b.Do(b.Call(RecordStructMembers.FromImage(StructScope.StructOf(d)), b.AddressOf(ElementOf(E())), X())), b.Return(E())];
        else if (BitLayout.IsBitLeaf(d))
            body = [b.Return(b.Call(RuntimeRefs.CobolBits.Unpack, null, X(), s.I(d.Pic!.Length)))];
        else if (!d.StoreAsImage && d.Pic is { HasImageByteForm: true })
            body = [b.Return(CarrierFromChars(s.Ctx, b, d, x))];
        else
            body = [b.Return(x)];
        return b.Lambda(null, [.. parameters], b.Block([.. body]), new GenericInstance(RuntimeRefs.Types.Func_3, [element, SeedNodes.StringType, element]), isStatic: true);
    }

    /// <summary><c>__v.StoreGroupTableComponent(dynAt, table, __storage, static (__e, __x, __m) =&gt; { __e.FromVarImage(__x, __m); return __e; })</c>.</summary>
    private static EmitExpr GroupTableStore(StructScope s, VarPart p, int dynAt, EmitExpr carrier, EmitExpr storage)
    {
        var b = s.B;
        var element = p.Item!.ElementTreeType();
        var group = RuntimeRefs.Types.CobolVarGroup;
        EmitExpr E() => b.Load(b.ParamAt(0, "__e", StructScope.Declared(element)));
        var lambda = b.Lambda(null, [s.ElementParam("__e", element), s.Param("__x", group), s.Param("__m", Bool)],
            b.Block(b.Do(b.Call(RecordStructMembers.FromVarImage(StructScope.StructOf(p.Item!), false), b.AddressOf(ElementOf(E())), b.Load(b.ParamAt(1, "__x", group)), b.Load(b.ParamAt(2, "__m", Bool)))),
                b.Return(E())),
            new GenericInstance(RuntimeRefs.Types.Func_4, [element, group, Bool, element]), isStatic: true);
        return b.Call(new MethodInstance(RuntimeRefs.CobolVarGroup.StoreGroupTableComponent_Int32_CobolDynTable_T_TState_Func_T_CobolVarGroup_TState_T, [element, Bool]),
            carrier, s.I(dynAt), s.Read(s.Place(p.Field)), storage, lambda);
    }

    // ── the record layout ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>THE FILE-RECORD HALF (determination D-FRA) of a variable-length group: a record read back as ONE contiguous image
    /// (§2023:8.5.1.11.2 — what CurrentImage() wrote) is decomposed into the carrier by the ONE split rule,
    /// CobolContiguousLayout.Decompose, over the component layout below — the flattened VarParts walk, so a
    /// nested variable-length group's components are located exactly where FromVarImage's Slice expects them. The members: the layout object
    /// <c>__contiguous</c> and its property <c>__Contiguous</c>, <c>CurrentExtents</c> and <c>FromContiguousImage</c>.</summary>
    public IEnumerable<EmitMember> LayoutMembers(StructScope s, DataItem group)
    {
        var b = s.B;
        var parts = VarParts(group);
        int totalFixed = parts.Sum(p => p.FixedWidth);
        var layout = new List<LayoutComponent>();
        var tails = new List<int>();
        ContiguousLayout(group, 0, layout, tails);
        var odo = RecordOdo(group);
        // The OCCURS DEPENDING table of fixed-image elements is the layout's last component, and CobolContiguousLayout.Of
        // places it from the tail alone (the fixed run's last odo.Width characters, §2023:13.18.38.3 SR22): the walk's own
        // record of where the member holding it starts its table must be that place, or the two would disagree silently.
        if (tails.Count != (odo.Present && odo.Comps == 0 ? 1 : 0) || tails.Count == 1 && tails[0] != totalFixed - odo.Width)
            throw new InvalidOperationException(
                $"internal error: the OCCURS DEPENDING table of '{group.CobolName}' is not its layout's trailing component "
                + $"(walk {string.Join(", ", tails)}; tail at {totalFixed - odo.Width})");
        EmitExpr Ints(IEnumerable<int> xs) => b.SpanInit(Int, [.. xs.Select(x => b.Constant(Int, x))]);
        var layoutType = RuntimeRefs.Types.CobolContiguousLayout;
        // ⛔ ONE LAYOUT OBJECT PER RECORD TYPE: the same layout locates a key a variable-length
        // member precedes (CobolContiguousLayout.Position, read through __Contiguous by the SORT/MERGE key and the
        // indexed key registrations), so the decomposition and the key window cannot disagree. It also carries each
        // component's DYNAMIC LENGTH STRUCTURE, so the same object frames the record on the way out
        // (MediumImage) and unframes it on the way in (Decompose).
        var field = new FieldRef(s.Self, ContiguousField, layoutType, true);
        yield return b.Stamp(new FieldDecl(ContiguousField, layoutType, Nullability.Oblivious, true, true, Visibility.Private,
            [], b.Call(RuntimeRefs.CobolContiguousLayout.Of, null, s.I(totalFixed), Ints(layout.Select(l => l.FixedAt)), Ints(layout.Select(l => l.MaxSize)),
                Ints(layout.Select(l => l.LayoutCode)), Ints(layout.Select(l => l.TableWidth)), OdoTailNode(s, odo))));
        yield return b.Stamp(new PropertyDecl(ContiguousProperty, layoutType, Nullability.Oblivious, false, Visibility.Public, b.Block(b.Return(b.Load(b.FieldAt(null, field))))));
        EmitExpr Layout() => b.Load(b.FieldAt(null, field));
        // ⛔ THE EXTENT TABLE (D-FRA (v)): the WRITE / REWRITE / RELEASE side sends where each
        // component of CurrentImage() ends, and the READ / RETURN side decomposes by it when it describes the record
        // received — so every layout round-trips, however many variable-length members flank a fixed one.
        // A table of variable-length ELEMENTS under OCCURS DEPENDING has a run-time multiplicity of
        // components: the table states it by how many it describes (the layout above lists them at the maximum), and
        // a record that carries no table is decomposed at the count the READ / RETURN passes in __odo. The result says
        // whether the record stated its own count; when it did not, the landing decomposes it again at data-name-1's
        // value (PlaceRenderer.WriteVarGroupContiguous; determination D-FRA (viii)).
        bool hasOdo = DataItem.HasOdoBeneath(group);
        yield return s.Returning("CurrentExtents", RuntimeRefs.Types.RecordExtents,
            b.Call(RuntimeRefs.CobolContiguousLayout.ExtentsOf, Layout(),
                b.Call(RecordStructMembers.AsVarImage(s.Self, hasOdo), s.This, hasOdo ? [OdoLoad(s), b.Constant(Bool, false), b.Constant(Bool, false)] : [b.Constant(Bool, false), b.Constant(Bool, false)])),
            OdoParameters(s, group));
        var record = s.Param("__r", SeedNodes.StringType);
        var extents = b.Stamp(new ParameterDecl("__e", RuntimeRefs.Types.RecordExtents, Nullability.Nullable, null));
        var fixedForm = b.Stamp(new ParameterDecl("__fixedForm", Bool, Nullability.Oblivious, b.Constant(Bool, false)));
        var count = b.Stamp(new ParameterDecl("__odo", Int, Nullability.Oblivious, b.Constant(Int, int.MaxValue)));
        EmitExpr R() => b.Load(b.ParamAt(0, "__r", SeedNodes.StringType));
        EmitExpr E() => b.Load(b.ParamAt(1, "__e", RuntimeRefs.Types.RecordExtents));
        EmitExpr F() => b.Load(b.ParamAt(2, "__fixedForm", Bool));
        EmitExpr C() => b.Load(b.ParamAt(3, "__odo", Int));
        yield return b.Stamp(new MethodDecl("FromContiguousImage", [record, extents, fixedForm, count], Bool, Nullability.Oblivious, false, Visibility.Public,
            b.Block(b.Do(b.Call(RecordStructMembers.FromVarImage(s.Self, hasOdo), s.This, FromDefaults(b, hasOdo, b.Call(RuntimeRefs.CobolContiguousLayout.Decompose, Layout(), R(), E(), F(), C())))),
                b.Return(b.Call(RuntimeRefs.CobolContiguousLayout.StatesCount, Layout(), R(), E(), F()))), []));
    }

    /// <summary>The arguments of <c>FromVarImage(carrier)</c> with every default left to its method: the carrier alone is passed, as the text wrote it.</summary>
    private static ImmutableArray<EmitExpr> FromDefaults(EmitBuilder b, bool hasOdo, EmitExpr carrier) =>
        hasOdo ? [carrier, b.Constant(Bool, false), b.Constant(Int, int.MaxValue)] : [carrier, b.Constant(Bool, false)];

    /// <summary>The name of the layout object a variable-length group declares.</summary>
    private const string ContiguousField = "__contiguous";

    /// <summary>The name of the property that hands out the layout object.</summary>
    private const string ContiguousProperty = RecordStructMembers.ContiguousLayoutName;

    // ── FromVarImage ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A variable-length group's <c>FromVarImage</c>: its members taken from a carrier of its own shape, the OCCURS DEPENDING table to the receiving count (§2023:13.18.38.4 GR8a; the maximum by default,
    /// GR8b). ⛔ <c>__storage</c> — the boundary copy-in of a LINKAGE formal: §2023:14.2.3 GR8 makes the formal
    /// "occupy the same storage area as the argument", so a dynamic-length member keeps the argument's WHOLE
    /// content even when this description's LIMIT is smaller (the shortened copy was then written back over the
    /// caller's). A read through this description agrees with its maximum (CurrentMemberImage: §2023:14.6.13.2 GR5);
    /// every other store — a MOVE into the group — still truncates (§2023:8.5.1.10.4).</summary>
    public MethodDecl FromVarImageMethod(StructScope s, DataItem group)
    {
        var b = s.B;
        var parts = VarParts(group);
        int totalFixed = parts.Sum(p => p.FixedWidth);
        bool hasOdo = DataItem.HasOdoBeneath(group);
        ImmutableArray<ParameterDecl> parameters =
        [
            s.Param("__v", VarGroup),
            b.Stamp(new ParameterDecl("__storage", Bool, Nullability.Oblivious, b.Constant(Bool, false))),
            .. hasOdo ? [b.Stamp(new ParameterDecl("__odo", Int, Nullability.Oblivious, b.Constant(Int, int.MaxValue)))] : ImmutableArray<ParameterDecl>.Empty,
        ];
        EmitExpr V() => b.Load(b.ParamAt(0, "__v", VarGroup));
        EmitExpr Storage() => b.Load(b.ParamAt(1, "__storage", Bool));
        EmitExpr Odo() => b.Load(b.ParamAt(2, "__odo", Int));
        var image = b.NewLocal("__s", SeedNodes.StringType);
        EmitExpr Image() => b.Load(b.LocalAt(image));
        var statements = new List<EmitStmt>
        {
            b.LocalDecl(image, SeedNodes.StrStore(b, b.Call(RuntimeRefs.CobolVarGroup.get_Fixed, V()), totalFixed)),
        };
        int off = 0, dynAt = 0;
        foreach (var p in parts)
        {
            switch (p.Kind)
            {
                case VarPartKind.Fixed:
                case VarPartKind.OdoFixed:   // the whole maximum width: a carrier shorter than it pads (StrStore above)
                    if (p.Kind is VarPartKind.OdoFixed)
                    {
                        // §2023:13.18.38.4 GR8a: only the first __odo occurrences are used, so the table's remaining
                        // occurrences keep the content they have (the carrier's fixed run is spliced over the member's
                        // CURRENT image from the first unused occurrence on).
                        var tail = OdoMemberTail.Of(p);
                        int end = off + tail.MemberWidth;
                        statements.Add(b.If(b.Binary(BinaryOp.Less, Odo(), s.I(tail.Tail.Max)), b.Block(s.Assign(b.LocalAt(image),
                            s.Concat([s.Substring(Image(), s.I(0), s.I(off)),
                                b.Call(RuntimeRefs.OdoTail.KeepUnused, b.AddressOf(b.ValueAt(OdoTailNode(s, tail.Tail)), EmitRefKind.In),
                                    s.Substring(Image(), s.I(off), s.I(tail.MemberWidth)), AsImageNode(s, p.Field), Odo()),
                                s.Substring(Image(), s.I(end), b.Binary(BinaryOp.Subtract, b.Call(RuntimeRefs.String.get_Length, Image()), s.I(end)))])))));
                    }
                    // A message tag decodes its token positions as every token leaf does, so a variable-length message area decomposes like any
                    // other; a RECEIVE then resolves a token of the sending run unit against the message's slots (AsyncMessaging.Resolved).
                    statements.AddRange(MemberFromImage(s, p.Field, off, Image));
                    off = RecordLayout.Advance(off, p.Field.Width);
                    break;
                case VarPartKind.NestedTable:
                case VarPartKind.OdoTable:   // every occurrence it USES (§2023:13.18.38.4 GR8 a: __odo of them), to its maximum
                {
                    int width = p.FixedWidth / p.Occurs, count = p.DynCount / p.Occurs;
                    EmitExpr bound = p.Kind is VarPartKind.OdoTable ? AtMost(s, Odo(), p.Occurs) : s.I(p.Occurs);
                    int offNow = off, dynNow = dynAt;
                    statements.Add(s.ForEach(bound, i => [b.Do(b.Call(RecordStructMembers.FromVarImage(StructScope.StructOf(p.Item!), false), b.AddressOf(GroupImageCodec.Element(s, p.Field, i)),
                        b.Call(RuntimeRefs.CobolVarGroup.Slice, V(), s.At(offNow, i, width), s.I(width), s.At(dynNow, i, count), s.I(count)), Storage()))]));
                    off = RecordLayout.Advance(off, p.FixedWidth);
                    dynAt += p.DynCount;
                    break;
                }
                // ⛔ EACH COMPONENT IS STORED BY THE CARRIER'S ONE RECEIVING STORE OF ITS KIND, the
                // operation a cell-backed group's store (StorageCell.StoreVarGroupAt) calls too; the emitted text
                // names only where the component lives and how one element decodes.
                case VarPartKind.DynLeaf:
                    // §2023:8.5.1.10.4 — replace, truncate on the right to the LIMIT, never pad; a NATIONAL leaf's
                    // component is its UTF-16BE image, decoded first so the LIMIT counts POSITIONS.
                    statements.Add(s.Assign(s.Place(p.Field), b.Call(RuntimeRefs.CobolVarGroup.ReceivedDyn, V(), s.I(dynAt), s.I(p.Item!.DynMaxSize), Storage(),
                        b.Constant(Bool, p.Item.ImageUnit > 1))));
                    dynAt++;
                    break;
                case VarPartKind.DynTable:
                    // §2023:14.6.9.2's recreation when carried, §2023:14.6.9.4's space fill when not.
                    statements.Add(b.Do(b.Call(new MethodInstance(RuntimeRefs.CobolVarGroup.StoreTableComponent, [p.Item!.ElementTreeType()]), V(), s.I(dynAt), s.Read(s.Place(p.Field)),
                        s.I(p.Field.Width), s.I(p.Item!.ImageUnit), TableElementFromImage(s, p.Item!))));
                    dynAt++;
                    break;
                case VarPartKind.DynGroupTable:
                    // The same pair over the occurrences' own carriers, each stored by the element's own FromVarImage. The element's store is handed the receiving
                    // mode as state, so its lambda captures nothing.
                    statements.Add(b.Do(GroupTableStore(s, p, dynAt, V(), Storage())));
                    dynAt++;
                    break;
                case VarPartKind.Nested:
                {
                    bool nestedOdo = DataItem.HasOdoBeneath(p.Item!);
                    EmitExpr slice = b.Call(RuntimeRefs.CobolVarGroup.Slice, V(), s.I(off), s.I(p.FixedWidth), s.I(dynAt), s.I(p.DynCount));
                    statements.Add(b.Do(b.Call(RecordStructMembers.FromVarImage(StructScope.StructOf(p.Item!), nestedOdo), b.AddressOf(s.Place(p.Field)),
                        nestedOdo ? [slice, Storage(), Odo()] : [slice, Storage()])));
                    off = RecordLayout.Advance(off, p.FixedWidth);
                    dynAt += p.DynCount;
                    break;
                }
                default:
                    throw ImageOnlyPartInCarrier(p);
            }
        }
        return s.Mutating(RecordStructMembers.FromVarImageName, parameters, statements);
    }
}
