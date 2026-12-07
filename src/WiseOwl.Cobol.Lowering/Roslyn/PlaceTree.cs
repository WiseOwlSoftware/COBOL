// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ THE TREE TWIN OF <see cref="PlaceRenderer"/>'S ELEMENTARY ACCESS (kb/Work PB6869, PB6838; DESIGN-emit-tree.md section 4): the read, the write and the path of an
/// elementary place, built as <see cref="EmitBuilder"/> nodes typed from the path's own facts (<see cref="AccessSegment.Type"/>, <see cref="StorageTypes"/>), never from text. The
/// caller opens its family scope (<c>using (b.Family(EmitFamily.Move))</c>); every node made here carries it.
/// <para><b>Ownership.</b> The text members <c>PlaceRenderer.Read</c>, <c>PlaceRenderer.Write</c>, <c>PlaceRenderer.RenderPath</c> and <c>PositionRenderer.Render</c> stay until the
/// families that call them are converted, and each is deleted in the change that converts its last caller (kb/Work PB6869, "Deletions owed"): this class is then the one
/// renderer. <c>PlaceTreeDriftTests</c> holds it to the text over a fixed witness set meanwhile, so the two cannot disagree.</para>
/// <para><b>What it refuses, loudly.</b> A root guarded by a *-ARG-OMITTED condition whose presence is a method's parameter (kb/Work PB6872 built the program and function formal's), a
/// window or view place, a decorator, a bit or national group, and a position whose type the model does not state (a pointer displacement, a window offset) throw
/// <see cref="NotSupportedException"/> naming what is missing: the family package that needs one adds the fact and the arm, and a place it cannot build never prints as another.</para>
/// </summary>
internal sealed class PlaceTree
{
    private static readonly MethodRef TableAt = RuntimeRefs.CobolTable.At_TArray_Occurrence;
    private static readonly MethodRef TableAtOdo = RuntimeRefs.CobolTable.At_TArray_Occurrence_Occurrence_Int32_Int32;
    private static readonly MethodRef RefSending = RuntimeRefs.CobolDynTable_1.RefSending;
    private static readonly MethodRef RefReceiving = RuntimeRefs.CobolDynTable_1.RefReceiving;
    private static readonly MethodRef DynTableAt = RuntimeRefs.StorageCell.DynTableAt;
    private static readonly FieldRef CellRef = RuntimeRefs.StorageCell.Ref;
    private static readonly MethodRef CarrierGet = RuntimeRefs.ManagedPointer_1.get_Value;
    private static readonly MethodRef CarrierSet = RuntimeRefs.ManagedPointer_1.set_Value;
    private static readonly MethodRef OccurrenceOfLong = RuntimeRefs.Occurrence.op_Implicit_Int64;
    private static readonly MethodRef LongOfOccurrence = RuntimeRefs.Occurrence.op_Implicit_Occurrence_Returns_Int64;
    private static readonly MethodRef OccurrenceOfLiteral = RuntimeRefs.Occurrence.OfLiteral;
    private static readonly MethodRef DigitsOfString = RuntimeRefs.CobolPosition.Digits_String;
    private static readonly MethodRef DigitsOfLong = RuntimeRefs.CobolPosition.Digits_Int64;
    private static readonly MethodRef OmittedRef = RuntimeRefs.OmittedFormal.Ref;
    private static readonly MethodRef OmittedCarrier = RuntimeRefs.OmittedFormal.Carrier;
    private static readonly PrimitiveType BoolType = new(Primitive.Boolean);
    private static readonly EmitType OccurrenceType = RuntimeRefs.Types.Occurrence;
    private static readonly EmitType NumProfileType = RuntimeRefs.Types.NumProfile;
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    private readonly EmitBuilder _b;
    private readonly ModuleType _self;
    private readonly IReadOnlySet<string> _staticRootFields;
    private readonly IReadOnlySet<string> _staticIndexCells;
    private readonly Func<DataItem, string> _profileOwner;
    private readonly Dictionary<MethodLocal, Local> _locals = [];

    /// <summary>A builder of the program class <paramref name="selfType"/>'s code. <paramref name="staticRootFields"/> and <paramref name="staticIndexCells"/> are the unit's
    /// static members (<c>StorageTierSlice</c>): a name in neither is an instance member. <paramref name="profileOwner"/> names the class that declares an item's numeric profile.</summary>
    public PlaceTree(EmitBuilder builder, string selfType, IReadOnlySet<string> staticRootFields, IReadOnlySet<string> staticIndexCells, Func<DataItem, string> profileOwner)
    {
        _b = builder;
        _profileOwner = profileOwner;
        _self = new ModuleType(selfType);
        _staticRootFields = staticRootFields;
        _staticIndexCells = staticIndexCells;
    }

    /// <summary>Declare that the statement local <paramref name="identity"/> is <paramref name="local"/> of the method being built: every place and position that names the
    /// identity is the local. An undeclared one is a defect of the family that built the binder's place without declaring its local, and is refused when read.</summary>
    public void Declare(MethodLocal identity, Local local) => _locals.Add(identity, local);

    /// <summary>The value of <paramref name="p"/>: <c>PlaceRenderer.Read</c> of an elementary or table-element place (<see cref="MemberPlace"/>, <see cref="DynTablePlace"/>).</summary>
    public EmitExpr Read(Place p) => p switch
    {
        MemberPlace m when PlaceRenderer.ReadsForeignDynamicLength(m.Item) =>
            throw Unbuilt("a read of a dynamic-length LINKAGE item (the runtime's DynAgree agreement, kb/Work PB1118)"),
        MemberPlace m => Value(Walk(m.Path, AccessDir.Sending)),
        DynTablePlace d => Value(Walk(d.Path, AccessDir.Sending)),
        PlaceDecorator d => throw Unbuilt($"a read of a {d.GetType().Name} over a place (a slice, an image or a depending-count view)"),
        _ => throw Unbuilt($"a read of a {p.GetType().Name}"),
    };

    /// <summary>The statement that stores <paramref name="rhs"/> into <paramref name="p"/>: <c>PlaceRenderer.Write</c> of the same two places. A member stores through the sending
    /// accessor, a dynamic-table element through the receiving one (§2023:8.5.1.9.3), exactly as the text does.</summary>
    public EmitStmt Write(Place p, EmitExpr rhs)
    {
        if (p.Item.IsAsIfElementary)
            throw Unbuilt("a store into a bit or national group (it takes the generated FromBits / FromNat distribution, not a field store)");
        return p switch
        {
            MemberPlace m => Store(Walk(m.Path, AccessDir.Sending), rhs),
            DynTablePlace d => Store(Walk(d.Path, AccessDir.Receiving), rhs),
            PlaceDecorator d => throw Unbuilt($"a store into a {d.GetType().Name} over a place (a splice, an image or a depending-count view)"),
            _ => throw Unbuilt($"a store into a {p.GetType().Name}"),
        };
    }

    /// <summary>The type of the value an elementary or table-element place holds, from its path's last segment (the storage type the binder stated): the type <see cref="Read"/> yields and
    /// <see cref="Write"/> stores. A family that converts a store of a computed value asks it to choose the conversion into the place.</summary>
    public static EmitType ValueTypeOf(Place p) => p switch
    {
        MemberPlace m => StorageTypes.Of(m.Path.Segments[^1].Type),
        DynTablePlace d => StorageTypes.Of(d.Path.Segments[^1].Type),
        _ => throw Unbuilt($"the value type of a {p.GetType().Name}"),
    };

    /// <summary>The place <paramref name="path"/> designates for a reference of direction <paramref name="dir"/>: <c>PlaceRenderer.RenderPath</c>. A path that ends in the value
    /// of a carrier designates a property, which is no place: it is read with <see cref="Read"/> and written with <see cref="Write"/>.</summary>
    public EmitPlace PathPlace(AccessPath path, AccessDir dir) =>
        Walk(path, dir).Place ?? throw Unbuilt("the path of a carrier's value as a place (a property is no place; it is read and written through its accessors)");

    /// <summary>The count <paramref name="p"/> holds, as <c>PlaceRenderer.CountRead</c> reads it: a numeric item through its own profile, anything else by its digits.</summary>
    public EmitExpr CountRead(Place p) => p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false }
        ? PositionOfItem(Read(p), p.Item, PositionReadForm.Subscript)
        : PositionOfItem(Read(p), p.Item, PositionReadForm.Digits);

    // ── the walk ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Where a walk of a path stands: a <paramref name="Place"/>, or a <paramref name="Value"/> of a reference type (a dynamic table of cells; the value of a carrier,
    /// whose <paramref name="Carrier"/> is then the receiver of its accessors).</summary>
    private readonly record struct Access(EmitPlace? Place, EmitExpr? Value, EmitExpr? Carrier, StorageType Type);

    private Access Walk(AccessPath path, AccessDir dir)
    {
        Access at = default;
        foreach (var segment in path.Segments) at = Step(at, segment, dir);
        return at;
    }

    /// <summary>One step of a path. <see cref="AccessSegment"/> is closed, so a segment kind added to the model is a compile error here (CS8509) until it has its arm.</summary>
    private Access Step(Access at, AccessSegment segment, AccessDir dir) => segment switch
    {
        RootSegment { Guard: { } guard } root => Guarded(root, guard),
        RootFieldSegment root => RootField(root),
        LocalRootSegment local => Placed(_b.LocalAt(Local(local.Local)), segment),
        // A struct's field is reached through the struct's address, so the IL printer takes its field by address (ldflda) and the C# printer prints the chain.
        MemberSegment member => Placed(_b.FieldAt(_b.AddressOf(Place(at, "a member")),
            new FieldRef(StorageTypes.Of(at.Type), member.MemberClrName, StorageTypes.Of(segment.Type), false)), segment),
        CarrierValueSegment => CarrierValue(at, segment),
        CellBackingSegment => Placed(_b.FieldAt(Loaded(at), CellRef), segment),
        FixedTableSegment { Odo: null } table => Placed(_b.DerefAt(_b.Call(new MethodInstance(TableAt, [StorageTypes.Of(segment.Type)]), null,
            Loaded(at), ToOccurrence(PositionOf(table.OneBasedIndex)))), segment),
        FixedTableSegment { Odo: { } odo } table => Placed(_b.DerefAt(_b.Call(new MethodInstance(TableAtOdo, [StorageTypes.Of(segment.Type)]), null,
            Loaded(at), ToOccurrence(PositionOf(table.OneBasedIndex)), CountRead(odo.Depending), _b.Constant(Int, odo.MinOccurs), _b.Constant(Int, odo.MaxOccurs))), segment),
        DynTableSegment dynamic => Placed(_b.DerefAt(_b.Call(Instance(dir == AccessDir.Sending ? RefSending : RefReceiving, (GenericInstance)StorageTypes.Of(at.Type)),
            Loaded(at), ToOccurrence(PositionOf(dynamic.OneBasedIndex)))), segment),
        CellTableSegment cellTable => new Access(null, _b.Call(DynTableAt, Loaded(at),
            _b.Convert(ToLong(PositionOf(cellTable.Ordinal)), Int, ConversionKind.NumericNarrowUnchecked),
            _b.Constant(Int, cellTable.Min), _b.Constant(Int, cellTable.ElementWidth)), null, segment.Type),
    };

    /// <summary>A root guarded by a *-ARG-OMITTED condition (kb/Work PB971; §2023:14.9.4.4 GR12: referencing a parameter whose argument was omitted raises the condition): the root's storage passed
    /// through the runtime guard, which raises when the argument was omitted and yields the same storage. A storage root goes through by <c>ref</c> and the guard's <c>ref</c> result is the place; a
    /// carrier-resident formal's root IS its carrier, which the guard passes through as a value (<see cref="OmittedFormalGuard.PassesCarrier"/>) and the step to the carrier's value then reads.</summary>
    private Access Guarded(RootSegment root, OmittedFormalGuard guard)
    {
        var storage = root switch
        {
            RootFieldSegment field => RootField(field),
            LocalRootSegment local => Placed(_b.LocalAt(Local(local.Local)), root),
            _ => throw Unbuilt($"a guarded {root.GetType().Name}"),
        };
        var type = StorageTypes.Of(root.Type);
        var presence = Presence(guard.Presence);
        var kind = _b.Constant(RuntimeRefs.Types.ActivatedElementKind, (int)guard.Kind);
        var formal = _b.Constant(new PrimitiveType(Primitive.String), guard.FormalName);
        if (guard.PassesCarrier)
            return new Access(null, _b.Call(new MethodInstance(OmittedCarrier, [type]), null, Loaded(storage), presence, kind, formal), null, root.Type);
        return Placed(_b.DerefAt(_b.Call(new MethodInstance(OmittedRef, [type]), null, _b.AddressOf(Place(storage, "a guarded root"), EmitRefKind.Ref), presence, kind, formal)), root);
    }

    /// <summary>The boolean that is true when the argument was omitted: a program or function formal's presence member of the program class, read through its getter. A method formal's presence is a
    /// parameter of the method, which no program class's code can name: the OO classes keep their text (no <see cref="TreeEmission"/>), so it refuses rather than prints a name no tree declares.</summary>
    private EmitExpr Presence(OmittedPresence presence) => presence switch
    {
        OmittedPresence.Member member => _b.Call(new MethodRef(_self, "get_" + member.Name, [], BoolType, false, 0, MethodRole.Getter, [], false), _b.Load(_b.ThisAt(_self))),
        OmittedPresence.Parameter parameter => throw Unbuilt($"the presence parameter {parameter.Name} of a method formal (the OO classes carry no tree)"),
    };

    private Access RootField(RootFieldSegment root)
    {
        bool isStatic = _staticRootFields.Contains(root.MemberClrName);
        return Placed(_b.FieldAt(isStatic ? null : _b.Load(_b.ThisAt(_self)), new FieldRef(_self, root.MemberClrName, StorageTypes.Of(root.Type), isStatic)), root);
    }

    /// <summary>The value a carrier holds: the getter of its <c>Value</c>, with the carrier kept as the receiver of the setter a store calls.</summary>
    private Access CarrierValue(Access at, AccessSegment segment)
    {
        var carrier = Loaded(at);
        return new Access(null, _b.Call(Instance(CarrierGet, (GenericInstance)StorageTypes.Of(at.Type)), carrier), carrier, segment.Type);
    }

    /// <summary><paramref name="method"/>, a member of an open generic runtime type, as the member of that type applied to <paramref name="declaring"/>'s arguments.</summary>
    private static MethodRef Instance(MethodRef method, GenericInstance declaring) => method.On([.. declaring.Args]);

    private static Access Placed(EmitPlace place, AccessSegment segment) => new(place, null, null, segment.Type);

    private static EmitPlace Place(Access at, string what) => at.Place ?? throw Unbuilt(what + " reached through a value that is no place");

    /// <summary>The value a reference-type step is called or read through.</summary>
    private EmitExpr Loaded(Access at) => at.Place is { } place ? _b.Load(place) : at.Value ?? throw Unbuilt("a step with nothing before it");

    private EmitExpr Value(Access at) => at.Place is { } place ? _b.Load(place) : at.Value ?? throw Unbuilt("an empty path");

    private EmitStmt Store(Access at, EmitExpr rhs) => at switch
    {
        { Place: { } place } => _b.Do(_b.Store(place, rhs)),
        // A carrier's value is a property: its store is the accessor's call, which the C# printer prints as an assignment.
        { Carrier: { } carrier } => _b.Do(_b.Call(Instance(CarrierSet, (GenericInstance)carrier.Type), carrier, rhs)),
        _ => throw Unbuilt("a store into nothing"),
    };

    private Local Local(MethodLocal identity) =>
        _locals.TryGetValue(identity, out var local) ? local : throw Unbuilt($"the local {identity} that no family declared (PlaceTree.Declare)");

    private static UnbuiltPlaceException Unbuilt(string what) =>
        new($"PlaceTree builds no tree for {what} yet: the family package that first needs it adds the fact and the arm (kb/Work PB6869)");

    /// <summary>The place has a form <see cref="PlaceTree"/> states no tree for yet (kb/Work PB6878). A family that converts a store only where its places build asks
    /// <see cref="TryRead"/> and <see cref="TryWrite"/>, which answer false for exactly this and let every other failure through; a caller of <see cref="Read"/> or
    /// <see cref="Write"/> that expects the place to build sees it as the defect it is.</summary>
    public sealed class UnbuiltPlaceException(string message) : NotSupportedException(message);

    /// <summary><see cref="Read"/> of <paramref name="p"/>, or false when <paramref name="p"/> has a form no tree is stated for (<see cref="UnbuiltPlaceException"/>): the
    /// caller then keeps the text it wrote before it converted. Nothing but <see cref="UnbuiltPlaceException"/> is caught, and the builder allocates nothing a refused read leaves behind.</summary>
    public bool TryRead(Place p, [NotNullWhen(true)] out EmitExpr? value)
    {
        try { value = Read(p); return true; }
        catch (UnbuiltPlaceException) { value = null; return false; }
    }

    /// <summary><see cref="Write"/> of <paramref name="rhs"/> into <paramref name="p"/>, or false for a place with no tree (<see cref="TryRead"/>).</summary>
    public bool TryWrite(Place p, EmitExpr rhs, [NotNullWhen(true)] out EmitStmt? statement)
    {
        try { statement = Write(p, rhs); return true; }
        catch (UnbuiltPlaceException) { statement = null; return false; }
    }

    // ── positions (the tree twin of PositionRenderer.Render) ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>The tree of <paramref name="p"/>: a <c>long</c>, or an <see cref="Occurrence"/> where the position is a numeric item read through its profile or an integer past
    /// <c>long</c> (kept an occurrence so the diagnostic carries its exact value, kb/Work PB2938).</summary>
    public EmitExpr PositionOf(Position p) => p switch
    {
        PositionConstant c => LongConstant(c.Value),
        PositionWideConstant w => _b.Call(OccurrenceOfLiteral, null, _b.Constant(new PrimitiveType(Primitive.String), w.Value.ToString())),
        PositionIndexCell ix => IndexCell(ix.Cell),
        PositionItemRead r => PositionOfItem(Value(Walk(r.Path, AccessDir.Sending)), r.Item, r.Form),
        PositionLocal l => LocalPosition(l),
        PositionLocalElement e => _b.Load(_b.ElementAt(_b.Load(_b.LocalAt(Local(e.Vector.Local))), _b.Constant(Int, e.Index))),
        PositionBinary b => _b.Binary(Operator(b.Op), ToLong(PositionOf(b.Left)), ToLong(PositionOf(b.Right))),
        PositionNegate n => _b.Unary(UnaryOp.Negate, ToLong(PositionOf(n.Operand))),
        // A written parenthesis keeps the source's order of evaluation: the tree states the structure, and the printer parenthesizes where the structure needs it.
        PositionGroup g => PositionOf(g.Inner),
        // A pointer's displacement and a window's offset state no type of their own yet: the window families add them (kb/Work PB6869).
        PositionPointerOffset or PositionPointerDynBase or PositionOffset => throw Unbuilt($"a {p.GetType().Name} (its type is no fact of the model)"),
    };

    /// <summary>A compile-time position: an <c>int</c> constant widened where it fits (it prints as the bare digits every emitter wrote), else a <c>long</c> constant.</summary>
    private EmitExpr LongConstant(long value) => value is >= int.MinValue and <= int.MaxValue
        ? _b.Convert(_b.Constant(Int, (int)value), Long, ConversionKind.NumericWiden)
        : _b.Constant(Long, value);

    private EmitExpr IndexCell(string cell)
    {
        bool isStatic = _staticIndexCells.Contains(cell);
        return _b.Load(_b.FieldAt(isStatic ? null : _b.Load(_b.ThisAt(_self)), new FieldRef(_self, cell, Long, isStatic)));
    }

    private EmitExpr LocalPosition(PositionLocal l)
    {
        var local = _b.Load(_b.LocalAt(Local(l.Local)));
        if (!l.AsLong) return local;
        return EmitTypeText.Is(local.Type, Primitive.Int64) ? local : _b.Convert(local, Long, ConversionKind.NumericWiden);
    }

    private static BinaryOp Operator(PositionOperator op) => op switch
    {
        PositionOperator.Add => BinaryOp.Add,
        PositionOperator.Subtract => BinaryOp.Subtract,
        PositionOperator.Multiply => BinaryOp.Multiply,
        _ => throw new InvalidOperationException($"PlaceTree has no operator for {op}"),
    };

    /// <summary>The <c>CobolPosition&lt;TUse&gt;.Read</c> overload that takes a value of <paramref name="type"/>, or null when the runtime has none.</summary>
    private static MethodRef? PositionRead(EmitType type) => type switch
    {
        PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.CobolPosition_1.Read_Int64_RefNumProfile,
        PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.CobolPosition_1.Read_UInt64_RefNumProfile,
        PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.CobolPosition_1.Read_Int128_RefNumProfile,
        PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.CobolPosition_1.Read_UInt128_RefNumProfile,
        PrimitiveType { Kind: Primitive.String } => RuntimeRefs.CobolPosition_1.Read_String_RefNumProfile,
        _ => null,
    };

    /// <summary>A numeric item <paramref name="value"/> read as a position through its own profile (§2023:14.6.13.2 GR2), or by its digits: <c>PositionRenderer</c>'s item read.</summary>
    private EmitExpr PositionOfItem(EmitExpr value, DataItem item, PositionReadForm form)
    {
        if (form == PositionReadForm.Digits)
        {
            return EmitTypeText.Is(value.Type, Primitive.String) ? _b.Call(DigitsOfString, null, value)
                : EmitTypeText.Is(value.Type, Primitive.Int64) ? _b.Call(DigitsOfLong, null, value)
                : throw Unbuilt($"the digits of a {EmitTypeText.Format(value.Type)}");
        }
        var use = form == PositionReadForm.RefMod ? RuntimeRefs.Types.PositionUse_RefMod : RuntimeRefs.Types.PositionUse_Subscript;
        var read = PositionRead(value.Type)?.On(use) ?? throw Unbuilt($"a position read of a {EmitTypeText.Format(value.Type)}");
        return _b.Call(read, null, value, ProfileOf(item));
    }

    /// <summary>The numeric profile of <paramref name="item"/> passed by <c>in</c>: the static <c>_P_n</c> field of the class that declares the item (§2023:14.6.13.2 GR2 reads and stores an item through its
    /// own profile). A GLOBAL item of a containing program is declared by the container, whose profile a contained class names through it.</summary>
    public EmitExpr ProfileOf(DataItem item) =>
        _b.AddressOf(_b.FieldAt(null, new FieldRef(new ModuleType(_profileOwner(item)), item.ProfileName, NumProfileType, true)), EmitRefKind.In);

    private EmitExpr ToOccurrence(EmitExpr e) =>
        EmitTypeText.Same(e.Type, OccurrenceType) ? e : _b.Convert(e, OccurrenceType, ConversionKind.UserDefined, false, OccurrenceOfLong);

    private EmitExpr ToLong(EmitExpr e) =>
        EmitTypeText.Same(e.Type, OccurrenceType) ? _b.Convert(e, Long, ConversionKind.UserDefined, false, LongOfOccurrence) : e;
}
