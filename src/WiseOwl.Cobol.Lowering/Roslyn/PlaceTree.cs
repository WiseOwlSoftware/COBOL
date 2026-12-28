// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The elementary access of a place, as nodes: the read, the write and the path of an
/// elementary place, built as <see cref="EmitBuilder"/> nodes typed from the path's own facts (<see cref="AccessSegment.Type"/>, <see cref="StorageTypes"/>), never from text. The
/// caller opens its family scope (<c>using (b.Family(EmitFamily.Move))</c>); every node made here carries it.
/// <para><b>What it refuses, loudly.</b> A form it states no tree for throws <see cref="UnbuiltPlaceException"/> naming what is missing (each <c>Unbuilt</c> call
/// names one); a caller that converts only where its places build asks <see cref="TryRead"/> or <see cref="TryWrite"/>, and a place it cannot build never prints as another.</para>
/// </summary>
internal sealed partial class PlaceTree
{
    private static readonly MethodRef TableAt = RuntimeRefs.CobolTable.At_TArray_Occurrence;
    private static readonly MethodRef TableAtOdo = RuntimeRefs.CobolTable.At_TArray_Occurrence_Occurrence_Int32_Int32;
    private static readonly MethodRef RefSending = RuntimeRefs.CobolDynTable_1.RefSending;
    private static readonly MethodRef RefReceiving = RuntimeRefs.CobolDynTable_1.RefReceiving;
    private static readonly MethodRef DynTableAt = RuntimeRefs.StorageCell.DynTableAt;
    private static readonly MethodRef DynTableCapacity = RuntimeRefs.CobolDynTable_1.get_Capacity;
    private static readonly MethodRef OdoExtent = RuntimeRefs.CobolTable.OdoExtent;
    private static readonly MethodRef CellImage = RuntimeRefs.StorageCell.get_Ref;
    private static readonly MethodRef CarrierGet = RuntimeRefs.ManagedPointer_1.get_Value;
    private static readonly MethodRef CarrierSet = RuntimeRefs.ManagedPointer_1.set_Value;
    private static readonly MethodRef OccurrenceOfLong = RuntimeRefs.Occurrence.op_Implicit_Int64;
    private static readonly MethodRef LongOfOccurrence = RuntimeRefs.Occurrence.op_Implicit_Occurrence_Returns_Int64;
    private static readonly MethodRef OccurrenceOfLiteral = RuntimeRefs.Occurrence.OfLiteral;
    private static readonly MethodRef DigitsOfString = RuntimeRefs.CobolPosition.Digits_String;
    private static readonly MethodRef DigitsOfLong = RuntimeRefs.CobolPosition.Digits_Int64;
    private static readonly MethodRef OmittedRef = RuntimeRefs.OmittedFormal.Ref;
    private static readonly MethodRef OmittedCarrier = RuntimeRefs.OmittedFormal.Carrier;
    private static readonly MethodRef WindowInto = RuntimeRefs.CobolString.WindowInto;
    private static readonly MethodRef Displacement = RuntimeRefs.CobolTable.Displacement_Occurrence_Int64_Int64;
    private static readonly MethodRef DisplacementOdo = RuntimeRefs.CobolTable.Displacement_Occurrence_Int64_Int64_Occurrence_Int32_Int32;
    private static readonly MethodRef RequirePositiveSubscript = RuntimeRefs.CobolTable.RequirePositiveSubscript;
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly MethodRef RefMod = RuntimeRefs.CobolString.RefMod;
    private static readonly MethodRef SpliceInto = RuntimeRefs.CobolString.SpliceInto;
    private static readonly MethodRef BoolFromCharacters = RuntimeRefs.CobolBool.FromCharacters;
    private static readonly MethodRef SpecifiedRefModLength = RuntimeRefs.CobolString.SpecifiedRefModLength;
    private static readonly MethodRef Position32 = RuntimeRefs.CobolNum.Position32;
    private static readonly MethodRef WideOfOccurrence = RuntimeRefs.Occurrence.op_Implicit_Occurrence_Returns_Int128;
    private static readonly MethodRef StringLength = RuntimeRefs.String.get_Length;
    private static readonly MethodRef MaxLong = RuntimeRefs.Math.Max_Int64_Int64;
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly EmitType OccurrenceType = RuntimeRefs.Types.Occurrence;
    private static readonly EmitType NumProfileType = RuntimeRefs.Types.NumProfile;
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    private readonly EmitBuilder _b;
    private readonly NameAllocator _names;     // the unit's numbering (NameLifetime.Unit): a data-name-1 search's label
    private readonly ModuleType _self;
    private readonly Func<string, bool> _isStaticMember;
    private readonly Func<string, string?> _profileOwner;
    private readonly Func<string, CallBridge?> _bridgeTo;
    private readonly IReadOnlySet<string> _cellProperties;
    private readonly BoundUnit? _container;
    private readonly int _level;   // how many programs contain the unit
    private readonly IReadOnlySet<string> _pointerFields;
    private readonly Dictionary<MethodLocal, Local> _locals = [];
    private readonly Dictionary<MethodLocal, int> _identified = [];

    /// <summary>The renderer of a <see cref="PositionEvaluated"/> (<c>ClauseSubscriptMembers.Call</c>), wired by the unit's emitters.</summary>
    internal Func<PositionEvaluated, EmitExpr>? EvaluatedPosition { get; set; }
    private readonly Dictionary<MethodLocal, EmitPlace> _boundPlaces = [];   // a position local that is no local of the body: a lambda's parameter, or a variable its environment captured

    /// <summary>A builder of the program class <paramref name="selfType"/>'s code. <paramref name="isStaticMember"/> answers whether a data member
    /// is in the unit's static storage: <c>StorageTierSlice.IsStaticMember</c>, the one rule the declarations follow too (a root field, an ADDRESS-OF cell, a BASED bridge's address, an index cell; <see cref="StaticStorage"/>). <paramref name="profileOwner"/> maps each <c>NumProfile</c> field the unit's code may
    /// name to the qualified name of the program class that declares it (<c>TreeEmission.ProfileOwners</c>): the unit's own class, or a containing program's for a GLOBAL item.
    /// <paramref name="bridgeTo"/> answers the class's bridge over a member of a containing program's global storage (<see cref="BoundUnit.BridgeTo"/>): a root or an index cell the bridge aliases by reference
    /// is the variable its getter returns, never a field of the class, and a storage cell the value its getter returns, which is no place. So is a root that <paramref name="cellProperties"/> names:
    /// the cells that are properties of the class rather than fields (an EXTERNAL area's run-unit cell, a BASED item's dereferencing cell; <c>ObjectCellEmitter.CellProperties</c>). <paramref name="container"/> is the program that
    /// directly contains the unit, or null: a walk out (<see cref="ContainerWalk"/>) passes its class and those of the programs round it (<see cref="ReportEngine"/>).
    /// <paramref name="pointerFields"/> are the implicit data-address pointers of the unit's BASED items (<c>ManagedPointer</c> fields;
    /// <c>ObjectCellEmitter.PointerFields</c>): the members a <see cref="PositionPointerOffset"/> reads.</summary>
    public PlaceTree(EmitBuilder builder, NameAllocator names, string selfType, Func<string, bool> isStaticMember,
        Func<string, string?> profileOwner, Func<string, CallBridge?> bridgeTo,
        IReadOnlySet<string> cellProperties, BoundUnit? container, IReadOnlySet<string> pointerFields)
    {
        _pointerFields = pointerFields;
        _b = builder;
        _names = names;
        _self = new ModuleType(selfType);
        _isStaticMember = isStaticMember;
        _profileOwner = profileOwner;
        _bridgeTo = bridgeTo;
        _cellProperties = cellProperties;
        _container = container;
        _level = container is null ? 0 : container.Level + 1;
    }

    /// <summary>Declare that the statement local <paramref name="identity"/> is <paramref name="local"/> of the method being built: every place and position that names the
    /// identity is the local, and a local of a <c>ref</c> type (a CORRESPONDING operand's anchor) is the storage it refers to. An undeclared one is a defect of
    /// the family that built the binder's place without declaring its local, and is refused when read. A statement emitted again declares its local again, and the later
    /// declaration is the one its places name.</summary>
    public void Declare(MethodLocal identity, Local local) => _locals[identity] = local;

    /// <summary>The local a method activation holds one of its own roots in (an OO method's LOCAL-STORAGE or LINKAGE root, ISO §2023:8.6.4, or a carrier-resident
    /// formal's carrier, §2023:14.2.3 GR8): a local named by its identity (<see cref="LocalNames.Of"/>) and typed as the access path model types the root's storage
    /// (<see cref="StorageTypes.Of(StorageType)"/>), declared (<see cref="Declare"/>) so every place that starts at it builds. The caller states its declaration.</summary>
    public Local DeclareRoot(LocalRootSegment root)
    {
        var local = _b.NewLocal(LocalNames.Of(root.Local), StorageTypes.Of(root.Type));
        Declare(root.Local, local);
        return local;
    }

    /// <summary>Declare that the method being built reads each of its parameters as the local of <paramref name="locals"/> named for it (<see cref="MethodParameter"/>): a formal's
    /// presence parameter (<see cref="OmittedProbe.MethodFlag"/>, a <c>bool</c> TRUE when the argument was omitted) and its area parameter, which a forward of the formal passes on.
    /// The method's body names its parameters as locals and <see cref="Closures.Body"/> makes each the parameter, the enclosing method's in a local function's body: the one
    /// parameter mapping. Every method declares its own parameters before its body, replacing the last method's.</summary>
    public void DeclareParameters(ImmutableArray<Local> locals)
    {
        _parameters.Clear();
        foreach (var local in locals) _parameters.Add(local.Name, local);
    }

    private readonly Dictionary<string, Local> _parameters = [];

    /// <summary>The one binding of a statement local to a place that is no local of the body, for the returned scope's life: a lambda's own parameter (<see cref="ParamPlace"/>, a
    /// table(ALL) enumeration's index vector, which the runtime hands each element and range lambda), or the local <see cref="Closures.Lambda"/> turns into one. Every position that names <paramref name="identity"/> inside the scope reads
    /// <paramref name="place"/>; a binding of an identity already bound is an internal fault (two scopes of one statement local never nest).</summary>
    public IDisposable Bind(MethodLocal identity, EmitPlace place)
    {
        if (!_boundPlaces.TryAdd(identity, place))
            throw new InvalidOperationException($"internal: the statement local '{identity}' is bound again inside the scope that binds it");
        return new Binding(_boundPlaces, identity);
    }

    /// <summary>The lambda <c>v =&gt; value</c> of <c>Func&lt;long[], T&gt;</c> over the index vector <c>v</c> of the table(ALL) enumeration <paramref name="all"/> (a table(ALL)
    /// argument, §2023:15.3 AR13; a whole table's DEBUG-CONTENTS), its parameter bound (<see cref="Bind"/>) while <paramref name="value"/> is built, so every position over the vector
    /// reads it. It is no static lambda: an element of a program's table reads the program's fields.</summary>
    public Lambda OverIndices(TableAllPlace all, EmitType result, Func<EmitExpr> value)
    {
        var vector = new ArrayType(Long);
        var parameter = _b.Stamp(new ParameterDecl(LocalNames.Of(all.Indices.Local), vector, Nullability.Oblivious, null));
        EmitExpr body;
        using (Bind(all.Indices.Local, _b.ParamAt(0, parameter.Name, vector))) body = value();
        return _b.Lambda(null, [parameter], _b.Block(_b.Return(body)), new GenericInstance(RuntimeRefs.Types.Func_2, [vector, result]), isStatic: false);
    }

    private sealed class Binding(Dictionary<MethodLocal, EmitPlace> bound, MethodLocal identity) : IDisposable
    {
        public void Dispose() => bound.Remove(identity);
    }

    /// <summary>The variable <paramref name="identity"/> names: the place it is bound to (<see cref="Bind"/>), else the local a family declared.</summary>
    private EmitPlace VariableAt(MethodLocal identity) =>
        _boundPlaces.TryGetValue(identity, out var bound) ? bound : _b.LocalAt(Local(identity));

    /// <summary>How many times an identification point declared <paramref name="identity"/> before this one (<see cref="PlaceIdentification.Declare"/>), which counts it.</summary>
    public int TimesIdentified(MethodLocal identity)
    {
        int before = _identified.GetValueOrDefault(identity);
        _identified[identity] = before + 1;
        return before;
    }

    /// <summary>The local a family declared for <paramref name="identity"/> (<see cref="Declare"/>), or false when no family declared it.</summary>
    public bool TryLocal(MethodLocal identity, [NotNullWhen(true)] out Local? local) => _locals.TryGetValue(identity, out local);

    /// <summary>The value of <paramref name="p"/>: an elementary or table-element place (<see cref="MemberPlace"/>, <see cref="DynTablePlace"/>), and of
    /// a REDEFINES view whose window is the byte window (a <see cref="RedefViewPlace"/> of no <see cref="RedefViewPlace.Coding"/>) or a bit, national or dynamic-length slot window
    /// (<see cref="CodedWindowWrite"/>'s three codings): the characters of the class's one backing at
    /// the view's offset and width (§2023:13.18.44.4 GR1, the same storage area). A number held as its image and a boolean item, reached through a subscript that can be out of
    /// range, are <c>NumericImage.SelectedImage</c> and <c>CobolBool.Selected</c> of what is there: with no occurrence selected they are zero, as a number held on its native
    /// carrier is, where an item of another category is empty.</summary>
    public EmitExpr Read(Place p)
    {
        var stored = ReadStored(p);
        if (p.Item is not { IsElementary: true, IsDynamicLength: false, Pic: { Category: PicCategory.Numeric or PicCategory.Boolean } pic }
            || !EmitTypeText.Is(stored.Type, Primitive.String) || !CanSelectNone(p)) return stored;
        return pic.Category is PicCategory.Numeric ? _b.Call(RuntimeRefs.NumericImage.SelectedImage, null, stored, Profile(p.Item))
            : _b.Call(RuntimeRefs.CobolBool.Selected, null, stored, _b.Constant(Int, pic.Length));
    }

    /// <summary>Whether a subscript of <paramref name="p"/>'s fixed tables can be out of range, a run-time value or a constant that is (<see cref="Position.IsOccurrenceOf"/>): in
    /// the path of the storage, and for a window in the terms of its offset.</summary>
    internal static bool CanSelectNone(Place p)
    {
        return p switch
        {
            Compiler.Binding.Model.MemberPlace m => InPath(m.Path),
            DynTablePlace d => InPath(d.Path),
            RedefViewPlace v => WindowCanSelectNone(v) || InPath(v.Backing),
            _ => false,
        };

        static bool InPath(AccessPath path) => path.Segments.Any(s => s switch
        {
            FixedTableSegment t => !t.OneBasedIndex.IsOccurrenceOf(t.Highest),
            CellTableSegment c => CanSelectNone(c.Ordinal),
            _ => false,
        });
    }

    /// <summary>Whether a term of the offset of the window <paramref name="v"/> can be out of range.</summary>
    private static bool WindowCanSelectNone(RedefViewPlace v) => CanSelectNone(v.Offset) || v.Bit is { } bit && CanSelectNone(bit.Offset);

    /// <summary>Whether a subscript term of <paramref name="position"/> can be out of range. A local holds an offset an identification point computed, whatever its terms were.</summary>
    private static bool CanSelectNone(Position position) => position switch
    {
        PositionLocal => true,
        PositionOffset o => CanSelectNone(o.Origin) || o.Terms.Any(t => t.Bound is { } bound && !t.Index.IsOccurrenceOf(bound.Highest)),
        PositionBinary b => CanSelectNone(b.Left) || CanSelectNone(b.Right),
        PositionGroup g => CanSelectNone(g.Inner),
        _ => false,
    };

    /// <summary>Where <paramref name="p"/> stands, for a statement that passes its storage on: a <c>long</c> below zero when a subscript selects no occurrence, a window's position
    /// or zero otherwise, and null when every subscript is known to select one. A dynamic-capacity table is asked its current capacity, after the statement referenced the element
    /// (<see cref="ReferenceElements"/>); the table inside an occurrence out of range has none. A slice stands where its item does.</summary>
    public EmitExpr? SelectionOf(Place p)
    {
        return p.Undecorated switch
        {
            RefModPlace slice => SelectionOf(slice.Inner),
            MemberPlace m => Along(m.Path, null),
            DynTablePlace d => Along(d.Path, null),
            RedefViewPlace v => Along(v.Backing, WindowCanSelectNone(v) ? PositionAsLong(v.Bit is { } bit ? bit.Offset : v.Offset) : null),
            _ => null,
        };

        EmitExpr? Along(AccessPath path, EmitExpr? position)
        {
            List<EmitExpr> tests = [];
            for (int i = 0; i < path.Segments.Count; i++)
                if (path.Segments[i] is FixedTableSegment t && !t.OneBasedIndex.IsOccurrenceOf(t.Highest))
                    tests.Add(Selects(t.OneBasedIndex, LongConstant(t.Highest)));
                else if (path.Segments[i] is DynTableSegment d)
                    tests.Add(Selects(d.OneBasedIndex, Capacity(path.Segments.Take(i).Aggregate(default(Access), (at, s) => Step(at, s, AccessDir.Sending)))));
            return tests.Count == 0 ? position
                : _b.Conditional(_b.Chain(LogicalOp.AndAlso, [.. tests]), position ?? LongConstant(0), LongConstant(-1));
        }
    }

    /// <summary>Whether <paramref name="oneBasedIndex"/> selects an occurrence of a table of <paramref name="highest"/>, with no condition set (<c>CobolTable.Selects</c>).</summary>
    private EmitExpr Selects(Position oneBasedIndex, EmitExpr highest) => _b.Call(RuntimeRefs.CobolTable.Selects, null, ToOccurrence(PositionOf(oneBasedIndex)), highest);

    /// <summary><see cref="Read"/>'s dispatch: what the storage of <paramref name="p"/> holds.</summary>
    private EmitExpr ReadStored(Place p) => p switch
    {
        // a dynamic-length LINKAGE item is read through a description that does not own its storage, so §2023:14.6.13.2 GR5's agreement with this one's maximum is asked at every
        // sending read (§2023:14.2.3 GR8: the formal occupies the argument's storage, which the caller wrote through its own DYNAMIC LENGTH clause)
        MemberPlace m when PlaceFacts.ReadsForeignDynamicLength(m.Item) =>
            _b.Call(RuntimeRefs.CobolDynString.Agree, null, Value(Walk(m.Path, AccessDir.Sending)), _b.Constant(Int, m.Item.DynMaxSize)),
        MemberPlace { Item.HeldInPlace: true } held => InPlaceText.AsString(_b, Value(Walk(held.Path, AccessDir.Sending))),
        MemberPlace m => Value(Walk(m.Path, AccessDir.Sending)),
        DynTablePlace d => Value(Walk(d.Path, AccessDir.Sending)),
        RedefViewPlace { Coding: null } v => WindowRead(v, v.Width),
        // a coded window (§2023:13.18.44.4 GR1, the storage association stated in the member's own units): a USAGE BIT member's bit positions of the area
        // (CobolBits.ReadWindow), a national member's UTF-16BE pairs transcoded to its value (NationalImage.ReadWindow, the offset counted from zero), and a dynamic-length
        // member's content on its cell's slot, agreed with this description's maximum (§2023:14.6.13.2 GR5, CobolDynString.Agree)
        RedefViewPlace { Coding: BitWindow bits } v =>
            AreaRead(v, RuntimeRefs.StorageCell.BitWindow, RuntimeRefs.CharacterArea.BitWindow, Int32Of(bits.Offset), _b.Constant(Int, bits.Bits)),
        RedefViewPlace { Coding: NationalWindow national } v =>
            AreaRead(v, RuntimeRefs.StorageCell.NationalWindow, RuntimeRefs.CharacterArea.NationalWindow, Int32Of(v.Offset), _b.Constant(Int, national.Positions)),
        RedefViewPlace { Coding: DynSlotWindow slot } v => _b.Call(RuntimeRefs.CobolDynString.Agree, null, SlotContent(v, slot), _b.Constant(Int, v.ViewItem.DynMaxSize)),
        RedefViewPlace { Coding: SlotWindow slot } v => SlotRead(v, slot),
        // a variable-length group of a cell-backed class read plainly is its contiguous image at its maximum count (§2023:8.5.1.11.2; the operand's current count is the
        // occurs-depending wrapper's decision, CurrentImage, §2023:13.18.38.4 GR8)
        RedefViewPlace { Coding: VarGroupWindow g } v => CellContiguous(v, g, _b.Constant(Int, g.Odo.Max), transfer: false),
        // a slice of a view of characters is read where it stands, whatever the length of the item
        RefModPlace r when ViewInPlace(r.Inner, AccessDir.Sending) is { } v => PartCall(v, AccessDir.Sending, v.Kernels.Slice,
            [v.At, v.Size, SliceStart(r), SliceLength(r), _b.Constant(Bool, r.AllowZeroLength)]),
        RefModPlace { Inner: MemberPlace m } r when FormalInPlace(m) => _b.Call(RuntimeRefs.TextViews.Slice, null, FormalCarrier(m), SliceStart(r), SliceLength(r), _b.Constant(Bool, r.AllowZeroLength)),
        RefModPlace r => _b.Call(RefMod, null, SliceBase(r), SliceStart(r), SliceLength(r), _b.Constant(Bool, r.AllowZeroLength)),
        // a group read as the unique data item a reference modification forms over it (§2023:8.4.3.3.3 SR1): an alphanumeric group's storage image, a bit or national group's
        // positions (§2023:8.4.3.3.4 GR5a), each sent to its current extent when it is an occurs-depending group (§2023:13.18.38.4 GR8)
        GroupImagePlace g => SendingGroupImage(g.Inner, transfer: false, "reference modification of group"),
        BitImagePlace or NatImagePlace => ElementaryAs(((PlaceDecorator)p).Inner, AccessDir.Sending),
        // a numeric item viewed as the bytes it occupies (§2023:8.4.3.3.4 GR6's unique data item over it; a RENAMES span's leaf), and a national item viewed as its
        // UTF-16BE pairs (docs/conformance D-N1)
        NumericImagePlace n => NumericImage(n.Inner),
        NationalBytesPlace n => _b.Call(RuntimeRefs.NationalImage.Bytes, null, Read(n.Inner)),
        _ => ReadRegister(p),
    };

    /// <summary>The one store of a numeric carrier value into a receiver, for every statement that stores a number (MOVE, the arithmetic statements, ACCEPT, SET, the report
    /// engine's CONTROL restore, a record struct's cell members): <paramref name="carrier"/> is the value on the receiver's native carrier, or the <c>Int128</c> a store
    /// returned for a fixed-point receiver. A place that holds its storage image (<see cref="PlaceFacts.HoldsNumericImage"/>) takes the image the one encoder makes of the
    /// value (<see cref="NumValue.ImageOfCarrier"/>), every other place the value on its carrier (<see cref="NumValue.OnCarrier"/>): <see cref="CarrierForm"/>, the one
    /// answer to the storage question, which no verb asks itself.</summary>
    public EmitStmt WriteCarrier(Place p, EmitExpr carrier) => Write(p, CarrierForm(p, carrier));

    /// <summary>The form <see cref="WriteCarrier"/> stores <paramref name="carrier"/> in at <paramref name="p"/>: the storage image, or the value on the native carrier. A MOVE
    /// that evaluates its sender before it identifies the receiver holds this form (<c>PlaceIdentification.SenderFirst</c>).</summary>
    public EmitExpr CarrierForm(Place p, EmitExpr carrier) =>
        PlaceFacts.HoldsNumericImage(p) ? NumValue.ImageOfCarrier(_b, carrier, p.Item, Profile(p.Item)) : NumValue.OnCarrier(_b, carrier, p.Item);

    /// <summary>The statement that stores <paramref name="rhs"/> into <paramref name="p"/>. A member stores through the sending
    /// accessor, a dynamic-table element through the receiving one (§2023:8.5.1.9.3); a byte-window view splices into its backing
    /// (<see cref="WindowWrite(RedefViewPlace, EmitExpr, bool)"/>). A bit or national group receiving as an elementary item takes its value through <see cref="WriteGroupValue"/>.</summary>
    public EmitStmt Write(Place p, EmitExpr rhs)
    {
        if (p is RefModPlace slice) return SliceWrite(slice, rhs, repeat: false);
        // the spliced image or positions of a group a reference modification formed its unique data item over, distributed back; an
        // occurs-depending group's image takes WriteGroupImage's §2023:13.18.38.4 GR8 direction split, its bit or national positions refuse
        if (p is GroupImagePlace image) return WriteGroupImage(image.Inner, rhs, "reference modification into group");
        if (p is BitImagePlace or NatImagePlace) return ElementaryWrite(((PlaceDecorator)p).Inner, rhs, AccessDir.Receiving);
        // the spliced bytes decoded back into the item they view, so a splice round-trips whatever the item's byte form
        if (p is NumericImagePlace n) return Write(n.Inner, CarrierOfNumericImage(n.Inner, rhs));
        if (p is NationalBytesPlace nb)
            return Write(nb.Inner, _b.Call(RuntimeRefs.NationalImage.ReadWindow, null, rhs, _b.Constant(Int, 0), _b.Constant(Int, nb.Inner.Item.ImageWidth)));
        if (p.Item.IsAsIfElementary && p is MemberPlace _ or DynTablePlace _ or OdoGroupPlace _) return ElementaryWrite(p, rhs, AccessDir.Receiving);
        return p switch
        {
            MemberPlace { Item.HeldInPlace: true } held => Store(Walk(held.Path, AccessDir.Sending), InPlaceText.Text(_b, rhs)),
            MemberPlace m => Store(Walk(m.Path, AccessDir.Sending), rhs),
            DynTablePlace d => AfterValue(d, rhs, value => Store(Walk(d.Path, AccessDir.Receiving), value)),
            RedefViewPlace v => WriteView(v, rhs),
            OdoGroupPlace o => Write(o.Inner, rhs),
            _ => WriteRegister(p, rhs),
        };
    }

    /// <summary>The store of <paramref name="source"/>'s content into <paramref name="held"/>, an item of the same description (<see cref="BoundHoldContent"/>): what the source
    /// place holds, neither decoded nor checked. Two numeric places of different storage, a native carrier and an image, exchange the storage bytes.</summary>
    public EmitStmt CopyContent(Place source, Place held) =>
        source.Item.Pic is { Category: PicCategory.Numeric } && PlaceFacts.HoldsNumericImage(source) != PlaceFacts.HoldsNumericImage(held)
            ? Write(new NumericImagePlace(held), Read(new NumericImagePlace(source)))
            : Write(held, Read(source));

    /// <summary>A store into an element of a dynamic-capacity table, the value evaluated first. An assignment evaluates the address on its left, and a call its receiver, before
    /// the value, and the receiving accessor creates the element as it is evaluated: a value that reads the table would find an element that did not exist when the statement read
    /// it. A sending reference past the current capacity is EC-BOUND-SUBSCRIPT (§2023:8.5.1.9.2, §2023:8.4.2.3.4 GR2), whether or not the same operand is also received into
    /// (<c>ADD 1 TO N (3)</c>). <paramref name="store"/> builds the store from the evaluated value, which a local named <paramref name="name"/> holds unless it is one already. A
    /// store into any other place is built from <paramref name="value"/> itself.</summary>
    private EmitStmt AfterValue(Place receiver, EmitExpr value, Func<EmitExpr, EmitStmt> store, string name = "__stored")
    {
        if (value is Constant or DefaultValue or Load { Place: LocalPlace or ParamPlace } || PlaceFacts.DynamicElement(receiver) is null) return store(value);
        var held = _b.NewLocal(name, value.Type);
        return _b.Block(_b.LocalDecl(held, value), store(_b.Load(_b.LocalAt(held))));
    }

    /// <summary>The store of <paramref name="rhs"/> through the window of the REDEFINES view <paramref name="v"/>: the byte window
    /// (<see cref="WindowWrite(RedefViewPlace, EmitExpr, bool)"/>) or the window's own coding (<see cref="CodedWindowWrite"/>), which is the value alphabet a bit or national group view is written in too
    /// (§2023:13.18.29.4 GR1b, GR2b).</summary>
    private EmitStmt WriteView(RedefViewPlace v, EmitExpr rhs, bool recordReceipt = true) => AfterValue(v, rhs, value => WriteWindow(v, value, recordReceipt));

    /// <summary><see cref="WriteView"/>'s store of an evaluated value, by the window's coding.</summary>
    private EmitStmt WriteWindow(RedefViewPlace v, EmitExpr rhs, bool recordReceipt) => v.Coding switch
    {
        null => WindowWrite(v, rhs, recordReceipt),
        BitWindow or NationalWindow or DynSlotWindow or SlotWindow => CodedWindowWrite(v, rhs, recordReceipt),
        // a variable-length group of a cell-backed class receiving a character value: a contiguous image (§2023:8.5.1.11.2), decomposed by the one take step (D-FRA) with each
        // component's layout code bare of its structure (the contiguous image is the data alone), the cell reached receiving (§2023:8.5.1.9.3)
        VarGroupWindow g => Received(v, recordReceipt, _b.Do(_b.Call(RuntimeRefs.StorageCell.StoreContiguousAt, Value(Walk(g.Cell, AccessDir.Receiving)), Int32Of(v.Offset),
            _b.Constant(Int, v.Width), Int32Of(g.DynBase), CellLayoutNodes.Span(_b, g.DynFixedAt), CellLayoutNodes.Span(_b, g.DynMax), CellLayoutNodes.Span(_b, g.DynUnitCodes), CellLayoutNodes.Span(_b, g.DynTable), CellLayoutNodes.OdoTail(_b, g.Odo), rhs,
            _b.Constant(RuntimeRefs.Types.RecordExtents, null), _b.Constant(Bool, false), _b.Constant(Int, int.MaxValue)))),
    };

    /// <summary>The carrier that is the storage of the function result <paramref name="result"/> (<see cref="Compiler.Binding.Model.FormalCarrier.Result"/>): its path without the step
    /// from the carrier to the image.</summary>
    public EmitExpr ResultCarrier(MemberPlace result) => PathValue(new AccessPath([result.Path.Segments[0]]), AccessDir.Sending);

    /// <summary>The place <paramref name="path"/> designates for a reference of direction <paramref name="dir"/>. A path that ends in the value
    /// of a carrier designates a property, which is no place: it is read with <see cref="Read"/> and written with <see cref="Write"/>.</summary>
    public EmitPlace PathPlace(AccessPath path, AccessDir dir) =>
        Walk(path, dir).Place ?? throw Unbuilt("the path of a carrier's value as a place (a property is no place; it is read and written through its accessors)");

    /// <summary>The value <paramref name="path"/> designates for a reference of direction <paramref name="dir"/>: the load of the place it ends at, or the value its last step
    /// returns (a dynamic table reached through a storage cell's accessor, <c>StorageCell.DynTableAt</c>). A reader that takes the value and stores nothing through it (a
    /// runtime instance a call is made on) asks this; a store asks <see cref="PathPlace"/>.</summary>
    public EmitExpr PathValue(AccessPath path, AccessDir dir) => Value(Walk(path, dir));

    /// <summary>One occurrence <paramref name="occurrence"/> of a table, located and not decoded: the tests of a reference (its subscripts' ranges,
    /// a based item's address, an omitted formal) run, and no content is judged. A view's window is taken at length zero.</summary>
    public EmitExpr Located(Place occurrence) => occurrence switch
    {
        MemberPlace m => PathValue(m.Path, AccessDir.Sending),
        DynTablePlace t => PathValue(t.Path, AccessDir.Sending),
        RedefViewPlace v => WindowRead(v, 0),
        _ => throw Unbuilt($"one occurrence of a table located as a {occurrence.GetType().Name}"),
    };

    /// <summary>The count <paramref name="p"/> holds, read as a subscript is (<see cref="PositionItemRead.FormOf"/>).</summary>
    public EmitExpr CountRead(Place p) => PositionOfItem(Read(p), p.Item, PositionItemRead.FormOf(p.Item, PositionReadForm.Subscript));

    /// <summary>data-name-1's value for the occurs-depending group <paramref name="group"/>, as it is: neither tested nor clamped.</summary>
    public EmitExpr CountOf(OdoGroupPlace group) => ToOccurrence(CountRead(group.Depending));

    /// <summary>The characters of the view <paramref name="v"/>'s window at <paramref name="length"/> positions.</summary>
    private EmitExpr WindowRead(RedefViewPlace v, int length) => WindowRead(v, _b.Constant(Int, length));

    /// <summary>The characters of the view <paramref name="v"/>'s window at a length the program computes: an occurs-depending group's current extent.</summary>
    private EmitExpr WindowRead(RedefViewPlace v, EmitExpr length) => AreaRead(v, RuntimeRefs.StorageCell.Window, RuntimeRefs.CharacterArea.Window, WindowStart(v), length);

    /// <summary>The one read of a view's area, by what holds the area: a cell-backed class's through its <c>StorageCell</c> (<paramref name="ofCell"/>), a REDEFINES
    /// class's through the address of its <c>CharacterArea</c> (<paramref name="ofArea"/>); both copy the window's own positions. The two take the same <paramref name="window"/>
    /// arguments and answer by the same rule; the area comes first, so a based item's address is tested before its offset is read (§2023:13.18.5.4 GR3, GR4).</summary>
    private EmitExpr AreaRead(RedefViewPlace v, MethodRef ofCell, MethodRef ofArea, params ImmutableArray<EmitExpr> window) =>
        AreaCall(v, AccessDir.Sending, new(ofCell, ofArea), window);

    /// <summary>The call of a member of what holds the area of <paramref name="v"/>, its cell's or its <c>CharacterArea</c>'s.</summary>
    private EmitExpr AreaCall(RedefViewPlace v, AccessDir dir, AreaKernel kernel, ImmutableArray<EmitExpr> arguments) =>
        v.Cell is { } cell ? _b.Call(kernel.OfCell, Value(Walk(cell, dir)), [.. arguments]) : _b.Call(kernel.OfArea, AreaOf(v, dir), [.. arguments]);

    /// <summary>The address of the <c>CharacterArea</c> the view <paramref name="v"/> of a class with no cell reads and stores through.</summary>
    private EmitExpr AreaOf(RedefViewPlace v, AccessDir dir) => _b.AddressOf(Walk(v.Backing, dir).Place ?? throw Unbuilt("the area of a REDEFINES class that is no variable"));

    /// <summary>The one store into a view's area, the receiving twin of <see cref="AreaRead"/>: the area reached receiving (one inside an element of a dynamic-capacity
    /// table is created by the receiving accessor, §2023:8.5.1.9.3), every position outside the window kept (§2023:13.18.44.4 GR1). Both store the
    /// window in place. A view of a pointer-located class records the store on its cell (<see cref="Received"/>).</summary>
    private EmitStmt AreaWrite(RedefViewPlace v, bool recordReceipt, MethodRef ofCell, MethodRef ofArea, params ImmutableArray<EmitExpr> window) =>
        Received(v, recordReceipt, _b.Do(AreaCall(v, AccessDir.Receiving, new(ofCell, ofArea), window)));

    /// <summary>The store of <paramref name="image"/> through the byte window of the view <paramref name="v"/> (<see cref="AreaWrite(RedefViewPlace, bool, MethodRef, MethodRef, ImmutableArray{EmitExpr})"/>).</summary>
    private EmitStmt WindowWrite(RedefViewPlace v, EmitExpr image, bool recordReceipt = true) => WindowWrite(v, _b.Constant(Int, v.Width), image, recordReceipt);

    /// <summary><see cref="WindowWrite(RedefViewPlace, EmitExpr, bool)"/> over the first <paramref name="length"/> positions of the window.</summary>
    private EmitStmt WindowWrite(RedefViewPlace v, EmitExpr length, EmitExpr image, bool recordReceipt) =>
        AreaWrite(v, recordReceipt, RuntimeRefs.StorageCell.StoreWindow, RuntimeRefs.CharacterArea.StoreWindow, WindowStart(v), length, image);

    /// <summary>Whether the storage image of the group <paramref name="group"/> is the characters of its window: an alphanumeric or a national group view. Its current
    /// extent is then a window of that length, so no position past it is referenced.</summary>
    private static bool ImageIsWindow(Place group) => group is RedefViewPlace { ViewItem.IsGroup: true, Coding: null or NationalWindow };

    /// <summary>The store <paramref name="store"/> through the view <paramref name="v"/>, recorded as a receiving reference on its area's cell when the view is one of a class located by a
    /// data-address pointer whose description holds a table of a fixed or DEPENDING occurrence count (<see cref="PlaceFacts.RecordsReceipt"/>): one block of the store and
    /// <c>StorageCell.Received</c> of the window's offset and width, so a caller that embeds the store where one statement stands keeps the record with it. A window in an element
    /// cell of one of the area's dynamic-capacity tables passes the subscript path its cell path took (each level's component ordinal and one-based occurrence number, outermost
    /// first), so the record lands on the area's cell, the one a boundary watches; a cell path of any other shape is an internal fault.</summary>
    private EmitStmt Received(RedefViewPlace v, bool recordReceipt, EmitStmt store)
    {
        if (!recordReceipt || !PlaceFacts.RecordsReceipt(v) || v is not { Cell.Segments: [RootSegment area, ..] cell }) return store;
        var areaCell = Value(Walk(new AccessPath([area]), AccessDir.Sending));
        // a bit item's reference is to its bits: the other items of its byte (§2023:8.5.1.6.3) were not stored into
        var bits = v.Coding as BitWindow;
        var offset = ToLong(PositionOf(bits?.Offset ?? v.Offset));
        var width = _b.Constant(Int, bits?.Bits ?? v.Width);
        if (cell.Count == 1)
            return _b.Block(store, _b.Do(_b.Call(bits is null ? RuntimeRefs.StorageCell.Received_Int64_Int32 : RuntimeRefs.StorageCell.ReceivedBits_Int64_Int32, areaCell, offset, width)));
        var path = ImmutableArray.CreateBuilder<EmitExpr>(cell.Count - 1);
        for (int i = 1; i < cell.Count; i += 2)
        {
            if (cell[i] is not CellTableSegment table || i + 1 >= cell.Count || cell[i + 1] is not DynTableSegment occurrence)
                throw new InvalidOperationException("a cell window's path must be its area, then one table and occurrence pair per dynamic-capacity "
                    + $"level, never [{string.Join(", ", cell.Select(static s => s.GetType().Name))}] (an internal error)");
            path.Add(ToLong(PositionOf(table.Ordinal)));
            path.Add(ToLong(PositionOf(occurrence.OneBasedIndex)));
        }
        return _b.Block(store, _b.Do(_b.Call(bits is null ? RuntimeRefs.StorageCell.Received_ReadOnlySpan_Int64_Int64_Int32
            : RuntimeRefs.StorageCell.ReceivedBits_ReadOnlySpan_Int64_Int64_Int32, areaCell, _b.SpanInit(Long, path.ToImmutable()), offset, width)));
    }

    /// <summary>A boundary copy of a GROUP's whole image (<c>BoundaryImages.BoundaryCopy</c>: the write half of a BY REFERENCE argument's view or universal box, and a
    /// formal's copy-in; <paramref name="v"/> is the group's full allocation, an occurs-depending wrapper unwrapped): the activated element's image of the whole group, stored
    /// through the view's window without recording a receiving reference (<see cref="Received"/>). The image covers every position of the group whichever ones the activated
    /// element stored into, so recording it would make a store into one occurrence a reference to all of them; the activated element's own references were recorded on its own
    /// area, and a store that reaches this storage only so is still recognised by its effect (<c>VarGroupConversion.OverlaidTable</c>).</summary>
    public EmitStmt WriteGroupCopy(RedefViewPlace v, EmitExpr image) => WriteView(v, image, recordReceipt: false);

    /// <summary>The store of <paramref name="rhs"/> through the coded window of <paramref name="v"/>: a USAGE BIT member's boolean
    /// positions, stored first to exactly its count with §2023:14.6.8.6's boolean-ZERO fill (<c>CobolBool.Store</c>) and stored into the area bit by bit
    /// (<c>CobolBits.WriteWindow</c>: two members may share one byte, §2023:8.5.1.6.3); a national member's positions spliced as UTF-16BE pairs (<c>NationalImage.StoreWindow</c>);
    /// a dynamic-length member's content stored on its cell's slot (<c>StorageCell.SetDynAt</c>, a national one as its UTF-16BE bytes), the cell reached receiving
    /// (§2023:8.5.1.9.3). Every other byte of the area is untouched (§2023:13.18.44.4 GR1). A view of a pointer-located class records the store on its cell, as the byte window does
    /// (<see cref="Received"/>).</summary>
    private EmitStmt CodedWindowWrite(RedefViewPlace v, EmitExpr rhs, bool recordReceipt)
    {
        if (v.Coding is DynSlotWindow slot)
        {
            var content = v.ViewItem.ImageUnit > 1 ? _b.Call(RuntimeRefs.NationalImage.Bytes, null, rhs) : rhs;
            return Received(v, recordReceipt, _b.Do(_b.Call(RuntimeRefs.StorageCell.SetDynAt, Value(Walk(slot.Cell, AccessDir.Receiving)), Int32Of(slot.Ordinal), content)));
        }
        // a pointer-class member's managed slot of the shared area, its own positions given the value's pointer image by the runtime's one store beside the slot and no other
        // member's positions touched (§2023:13.18.44.4 GR1; §2023:14.9.3.4 GR9): CobolPtr.SlotWrite, the twin of SlotRead
        if (v.Coding is SlotWindow pointerSlot)
            return EmitTypeText.Same(rhs.Type, v.ViewItem.ElementTreeType())
                ? Received(v, recordReceipt, _b.Do(_b.Call(new MethodInstance(RuntimeRefs.CobolPtr.SlotWrite, [v.ViewItem.ElementTreeType()]), null,
                    Value(Walk(pointerSlot.Cell, AccessDir.Receiving)), Int32Of(v.Offset), rhs)))
                : throw Unbuilt($"a store of a {EmitTypeText.Format(rhs.Type)} into the {EmitTypeText.Format(v.ViewItem.ElementTreeType())} slot of a pointer-class member (the slot holds the reference, never its image)");
        return v.Coding switch
        {
            BitWindow bits => AreaWrite(v, recordReceipt, RuntimeRefs.StorageCell.StoreBitWindow, RuntimeRefs.CharacterArea.StoreBitWindow,
                Int32Of(bits.Offset), _b.Call(RuntimeRefs.CobolBool.Store, null, rhs, _b.Constant(Int, bits.Bits), _b.Constant(Bool, false))),
            NationalWindow national => AreaWrite(v, recordReceipt, RuntimeRefs.StorageCell.StoreNationalWindow, RuntimeRefs.CharacterArea.StoreNationalWindow,
                Int32Of(v.Offset), _b.Constant(Int, national.Positions), rhs),
            _ => throw new InvalidOperationException($"CodedWindowWrite has no arm for a {v.Coding!.GetType().Name}"),
        };
    }

    /// <summary>The content of a dynamic-length member on its cell's slot: <c>StorageCell.DynAt</c> of the member's ordinal, a national member's
    /// UTF-16BE bytes transcoded to its characters (<c>NationalImage.FromStorage</c>).</summary>
    private EmitExpr SlotContent(RedefViewPlace v, DynSlotWindow slot)
    {
        var content = _b.Call(RuntimeRefs.StorageCell.DynAt, Value(Walk(slot.Cell, AccessDir.Sending)), Int32Of(slot.Ordinal));
        return v.ViewItem.ImageUnit > 1 ? _b.Call(RuntimeRefs.NationalImage.FromStorage, null, content) : content;
    }

    /// <summary>A position as the <c>int</c> a runtime window helper takes (<see cref="ToInt32"/>).</summary>
    public EmitExpr Int32Of(Position position) => ToInt32(PositionOf(position));

    /// <summary><paramref name="e"/> as the <c>int</c> a runtime window helper takes: an <c>int</c> position (a component ordinal base) as it is, one of
    /// constants alone narrowed, and any other by <c>CobolTable.WindowPosition</c>, which marks the position of an occurrence out of range.</summary>
    private EmitExpr ToInt32(EmitExpr e) => EmitTypeText.Is(e.Type, Primitive.Int32) ? e
        : IsFixed(e) ? _b.Convert(ToLong(e), Int, ConversionKind.NumericNarrowUnchecked)
        : _b.Call(RuntimeRefs.CobolTable.WindowPosition, null, ToLong(e));

    /// <summary>Whether <paramref name="e"/> is made of constants alone: a position the layout fixes, inside its record.</summary>
    private static bool IsFixed(EmitExpr e) => e switch
    {
        Constant => true,
        Conversion c => IsFixed(c.Operand),
        Binary b => IsFixed(b.Left) && IsFixed(b.Right),
        _ => false,
    };

    /// <summary>The store of a figurative constant's fill character or an <c>ALL literal</c>'s literal, <paramref name="seed"/>, into the slice <paramref name="p"/>: the seed
    /// repeated character by character over every position of the slice (§2023:8.3.3.6.4 GR2, sized against the data item §2023:8.4.3.3.4 GR5 makes the slice), whose length
    /// is a run-time value, so the repetition is the runtime's.</summary>
    public EmitStmt WriteFill(RefModPlace p, EmitExpr seed) => SliceWrite(p, seed, repeat: true);

    /// <summary>The store of <paramref name="characters"/> into the slice <paramref name="r"/>: <c>CobolString.SpliceInto</c> of its inner item's characters at the slice's
    /// leftmost position and length, written back into the inner item (§2023:8.4.3.3.4 GR5: the slice is a subset of identifier-1's storage). The splice is the §2023:14.6.8 alignment of the slice's own run-time length, so a storing family passes its characters unfitted. A
    /// boolean slice takes them as boolean positions (determination D-B5) and is padded with boolean zero (§2023:14.6.8.6); a <paramref name="repeat"/> store is the fill. <paramref name="positions"/> is the slice's length where the statement
    /// fixed it already.</summary>
    private EmitStmt SliceWrite(RefModPlace r, EmitExpr characters, bool repeat, EmitExpr? positions = null)
    {
        bool boolean = !repeat && r.Inner.Item.OperandPic is { Category: PicCategory.Boolean };
        var value = boolean ? _b.Call(BoolFromCharacters, null, characters) : characters;
        EmitStmt Splice(EmitExpr taken)
        {
            ImmutableArray<EmitExpr> slice = [SliceStart(r), positions is null ? SliceLength(r) : ToOccurrence(positions), taken, _b.Constant(Char, boolean ? '0' : ' '), _b.Constant(Bool, r.AllowZeroLength), _b.Constant(Bool, repeat)];
            // a slice of a view of characters is stored where it stands, whatever the length of the item
            return ViewInPlace(r.Inner, AccessDir.Receiving) is { } v
                ? PartWrite(v, v.Kernels.StoreSlice, [v.At, v.Size, .. slice])
                : r.Inner is MemberPlace m && FormalInPlace(m) ? _b.Do(_b.Call(RuntimeRefs.TextViews.StoreSlice, null, [FormalCarrier(m), .. slice]))
                : Write(r.Inner, _b.Call(SpliceInto, null, [SpliceBase(r), .. slice]));
        }
        // the slice is received into, not the positions beside it that the splice keeps: its element is created before they are read (§2023:8.5.1.9.3)
        return PlaceFacts.DynamicElement(r.Inner) is null ? Splice(value)
            : AfterValue(r.Inner, value, taken => _b.Block([.. ReferenceElements([r.Inner], AccessDir.Receiving), Splice(taken)]), "__taken");
    }

    /// <summary><paramref name="p"/> as a view of characters, of national positions or of an elementary item's bits, whose parts are read and stored where they stand, or null when it is none. The same test
    /// serves a slice (§2023:8.4.3.3.4 GR5) and, of a view of characters (<see cref="CharactersInPlace"/>), the receiver of a STRING and the sender of an UNSTRING; the other form of storage reached
    /// in place is the carrier of a formal (<see cref="FormalInPlace"/>). A numeric item is not one, nor a boolean item whose subscript may select no occurrence: its read is then its zeros (<see cref="Read"/>), which no area holds.
    /// <paramref name="atMaximum"/> gives an occurs-depending group its maximum length, as an argument passed BY REFERENCE has (§2023:14.8.2.2).</summary>
    private PartwiseView? ViewInPlace(Place p, AccessDir dir, bool atMaximum = false) => p switch
    {
        RedefViewPlace { Coding: null } v when HoldsCharacters(v.Item, CanSelectNone(v)) => new(v, CharacterKernels, WindowStart(v), _b.Constant(Int, v.Width)),
        RedefViewPlace { Coding: NationalWindow national } v when HoldsCharacters(v.Item, CanSelectNone(v)) => new(v, NationalKernels, Int32Of(v.Offset), _b.Constant(Int, national.Positions)),
        RedefViewPlace { Coding: BitWindow bits } v when HoldsCharacters(v.Item, CanSelectNone(v)) => new(v, BitKernels, Int32Of(bits.Offset), _b.Constant(Int, bits.Bits)),
        // a dynamic-length item's content stands in a cell of its own and is as long as it is now (§2023:8.5.1.10.4)
        RedefViewPlace { Coding: DynSlotWindow slot } v => DynamicInPlace(v, slot, dir),
        // an occurs-depending group is as long as its current extent, or its maximum where it receives data-name-1 with the rest (§2023:13.18.38.4 GR8)
        OdoGroupPlace o => ViewInPlace(o.Inner, dir, atMaximum) is not { } whole ? null : !atMaximum && PlaceFacts.UsesCurrentExtent(o, dir) ? whole with { Size = CurrentPositions(o) } : whole,
        GroupImagePlace or BitImagePlace or NatImagePlace => ViewInPlace(((PlaceDecorator)p).Inner, dir, atMaximum),
        // a level-66 THROUGH alias of items in one area is a window of it (§2023:13.18.45.4 GR2)
        RenamesPlace when PlaceFacts.Window(p) is { } span => ViewInPlace(span, dir),
        _ => null,
    };

    /// <summary><see cref="ViewInPlace"/> of characters or national positions, and the operations the receiver of a STRING (§2023:14.9.43.4 GR7)
    /// has on them. The statement takes no item of usage bit.</summary>
    private (PartwiseView View, TextKernels Kernels)? CharactersInPlace(Place p, AccessDir dir) => ViewInPlace(p, dir) is { Kernels.Text: { } text } v ? (v, text) : null;

    private PartwiseView DynamicInPlace(RedefViewPlace v, DynSlotWindow slot, AccessDir dir)
    {
        bool national = v.ViewItem.ImageUnit > 1;
        return new(v, national ? NationalKernels : CharacterKernels, _b.Constant(Int, national ? 0 : 1), SlotLength(v, slot, dir));
    }

    /// <summary>The number of characters of a dynamic-length member's content. A sending operand's content agrees with its description (§2023:14.6.13.2 GR5).</summary>
    private EmitExpr SlotLength(RedefViewPlace v, DynSlotWindow slot, AccessDir dir)
    {
        EmitExpr size = _b.Call(RuntimeRefs.StorageCell.DynLength, Value(Walk(slot.Cell, dir)), Int32Of(slot.Ordinal));
        if (v.ViewItem.ImageUnit > 1) size = _b.Binary(BinaryOp.Divide, size, _b.Constant(Int, v.ViewItem.ImageUnit));
        return dir is AccessDir.Sending ? _b.Call(RuntimeRefs.CobolDynString.AgreedLength, null, size, _b.Constant(Int, v.ViewItem.DynMaxSize)) : size;
    }

    /// <summary>The current length of the item at <paramref name="p"/> in characters, or <paramref name="bytes"/>, as a sending operand, when it is known without the characters: that
    /// of a dynamic-length item, or of a formal parameter. Null for any other place.</summary>
    public EmitExpr? LengthInPlace(Place p, bool bytes = false)
    {
        var length = p switch
        {
            RedefViewPlace { Coding: DynSlotWindow slot } v => SlotLength(v, slot, AccessDir.Sending),
            MemberPlace m when FormalInPlace(m) => _b.Call(RuntimeRefs.TextViews.SentPositions, null, FormalCarrier(m)),
            { Item: { IsElementary: true, IsDynamicLength: true } } and not RefModPlace => _b.Call(StringLength, Read(p)),
            _ => null,
        };
        return length is not null && bytes && p.Item.ImageUnit > 1 ? _b.Binary(BinaryOp.Multiply, length, _b.Constant(Int, p.Item.ImageUnit)) : length;
    }

    /// <summary>The statement that gives the dynamic-length item at <paramref name="p"/> the length <paramref name="size"/> where its content stands (§2023:14.9.39.4 GR39), or null
    /// when a string of the element holds it. <paramref name="notAvailable"/> is the address of the flag set when the storage cannot be had.</summary>
    public EmitStmt? ResizeInPlace(Place p, EmitExpr size, EmitExpr notAvailable) => p switch
    {
        RedefViewPlace { Coding: DynSlotWindow slot } v => Received(v, recordReceipt: true, _b.Do(_b.Call(RuntimeRefs.StorageCell.DynResize,
            Value(Walk(slot.Cell, AccessDir.Receiving)), [Int32Of(slot.Ordinal), size, _b.Constant(Bool, v.ViewItem.ImageUnit > 1), notAvailable]))),
        MemberPlace formal when FormalInPlace(formal) => _b.Do(_b.Call(RuntimeRefs.TextViews.Resize, null, FormalCarrier(formal), size, notAvailable)),
        _ => null,
    };

    /// <summary>The call of <paramref name="kernel"/> on what holds the positions of <paramref name="v"/>: its area, or the cell of a dynamic-length item's content.</summary>
    private EmitExpr PartCall(PartwiseView v, AccessDir dir, AreaKernel kernel, ImmutableArray<EmitExpr> arguments) => v.View.Coding is DynSlotWindow slot
        ? _b.Call(kernel.OfCell, _b.Call(dir is AccessDir.Sending ? RuntimeRefs.StorageCell.DynSending : RuntimeRefs.StorageCell.DynContent,
            Value(Walk(slot.Cell, dir)), Int32Of(slot.Ordinal)), [.. arguments])
        : AreaCall(v.View, dir, kernel, arguments);

    /// <summary>The store of part of <paramref name="v"/> by <paramref name="kernel"/>.</summary>
    private EmitStmt PartWrite(PartwiseView v, AreaKernel kernel, ImmutableArray<EmitExpr> arguments) =>
        Received(v.View, recordReceipt: true, _b.Do(PartCall(v, AccessDir.Receiving, kernel, arguments)));

    /// <summary>A view stored part by part (<see cref="ViewInPlace"/>): the operations of its positions, where it starts, and how many positions it has.</summary>
    private sealed record PartwiseView(RedefViewPlace View, PartKernels Kernels, EmitExpr At, EmitExpr Size);

    /// <summary>One operation on an area, as its cell has it and as its <c>CharacterArea</c> does.</summary>
    private readonly record struct AreaKernel(MethodRef OfCell, MethodRef OfArea);

    /// <summary>The operations on part of a view for one kind of position, and the carrier of a view of a cell; <paramref name="Text"/> is null for bits.</summary>
    private sealed record PartKernels(AreaKernel Slice, AreaKernel StoreSlice, MethodRef Carrier, TextKernels? Text);

    /// <summary>The further operations on a view of characters or national positions: the receiver of a STRING.</summary>
    private sealed record TextKernels(AreaKernel SliceAt, AreaKernel StringTransfer);

    private static readonly PartKernels CharacterKernels = new(new(RuntimeRefs.StorageCell.Slice, RuntimeRefs.CharacterArea.Slice),
        new(RuntimeRefs.StorageCell.StoreSlice, RuntimeRefs.CharacterArea.StoreSlice), RuntimeRefs.StorageCell.Carrier, new TextKernels(new(RuntimeRefs.StorageCell.SliceAt, RuntimeRefs.CharacterArea.SliceAt),
        new(RuntimeRefs.StorageCell.StringTransfer, RuntimeRefs.CharacterArea.StringTransfer)));

    private static readonly PartKernels NationalKernels = new(new(RuntimeRefs.StorageCell.NationalSlice, RuntimeRefs.CharacterArea.NationalSlice),
        new(RuntimeRefs.StorageCell.StoreNationalSlice, RuntimeRefs.CharacterArea.StoreNationalSlice), RuntimeRefs.StorageCell.NationalCarrier, new TextKernels(new(RuntimeRefs.StorageCell.NationalSliceAt, RuntimeRefs.CharacterArea.NationalSliceAt),
        new(RuntimeRefs.StorageCell.NationalStringTransfer, RuntimeRefs.CharacterArea.NationalStringTransfer)));

    private static readonly PartKernels BitKernels = new(new(RuntimeRefs.StorageCell.BitSlice, RuntimeRefs.CharacterArea.BitSlice),
        new(RuntimeRefs.StorageCell.StoreBitSlice, RuntimeRefs.CharacterArea.StoreBitSlice), RuntimeRefs.StorageCell.BitCarrier, Text: null);

    /// <summary>Whether <paramref name="m"/> is a formal parameter read and stored through its carrier (<c>ManagedPointer&lt;string&gt;</c>), whose characters
    /// <c>TextViews</c> reaches in the argument's cell: the other of the two forms of <see cref="ViewInPlace"/>.</summary>
    private static bool FormalInPlace(MemberPlace m) =>
        m.Path.Segments is [.., CarrierValueSegment { Type: StorageType.Scalar { Carrier.Kind: CarrierKind.String } }] && m.Item.IsElementary && HoldsCharacters(m.Item, canSelectNone: false);

    private static bool HoldsCharacters(DataItem item, bool canSelectNone) =>
        item is not { IsElementary: true, Pic.Category: PicCategory.Numeric } && !(canSelectNone && item is { IsElementary: true, Pic.Category: PicCategory.Boolean });

    /// <summary>The carrier of the formal <paramref name="m"/> (<see cref="FormalInPlace"/>).</summary>
    private EmitExpr FormalCarrier(MemberPlace m) => Walk(m.Path, AccessDir.Sending).Carrier ?? throw Unbuilt("the carrier of a formal reached through no carrier");

    /// <summary>The store of <paramref name="image"/>, all the characters of <paramref name="slice"/> a statement examined and changed (INSPECT), a local. The item was examined as a sending operand
    /// (§2023:14.9.22.4 GR1), so a slice to the end of an occurs-depending group ends here where it ended then, and not at the group's maximum length.</summary>
    public EmitStmt WriteExamined(RefModPlace slice, EmitExpr image) => SliceWrite(slice, image, repeat: false, positions: _b.Call(StringLength, image));

    /// <summary>Whether the positions of <paramref name="into"/> can be stored a part at a time, where they stand (<see cref="WriteChanged"/>).</summary>
    public bool StoresParts(Place into)
    {
        var whole = into is RefModPlace r ? r.Inner : into;
        return ViewInPlace(whole, AccessDir.Sending) is not null || whole is MemberPlace m && FormalInPlace(m);
    }

    /// <summary>The store of the part of <paramref name="into"/> (<see cref="StoresParts"/>) a statement that examined it changed: <paramref name="characters"/> from the 1-based position
    /// <paramref name="leftmost"/> on, an <c>int</c> that is zero when nothing changed. The statement examined the item as a sending operand (INSPECT, §2023:14.9.22.4 GR1), so an
    /// occurs-depending group is as long here as it was then. The item is the receiving operand whether or not a position changed.</summary>
    public EmitStmt WriteChanged(Place into, EmitExpr leftmost, EmitExpr characters)
    {
        var whole = into;
        EmitExpr position = leftmost;
        if (into is RefModPlace slice)
        {
            whole = slice.Inner;
            // the slice was examined, so its leftmost position is within the item
            position = _b.Binary(BinaryOp.Subtract, _b.Binary(BinaryOp.Add, ToLong(PositionOf(slice.Start)), ToLong(leftmost)), LongConstant(1));
            if (whole.Item.OperandPic is { Category: PicCategory.Boolean }) characters = _b.Call(BoolFromCharacters, null, characters);
        }
        ImmutableArray<EmitExpr> part = [ToOccurrence(position), ToOccurrence(_b.Call(StringLength, characters)), characters, _b.Constant(Char, ' '), _b.Constant(Bool, false), _b.Constant(Bool, false)];
        var view = ViewInPlace(whole, AccessDir.Sending);
        var store = _b.If(_b.Binary(BinaryOp.NotEqual, leftmost, _b.Constant(Int, 0)), _b.Block(_b.Do(
            view is not null ? PartCall(view, AccessDir.Receiving, view.Kernels.StoreSlice, [view.At, view.Size, .. part])
            : _b.Call(RuntimeRefs.TextViews.StoreSlice, null, [FormalCarrier((MemberPlace)whole), .. part]))));
        // the element the receiving operand names is created here when it does not exist (§2023:8.5.1.9.3)
        return _b.Block([.. ReferenceElements([into], AccessDir.Receiving), view is null ? store : Received(view.View, recordReceipt: true, store)]);
    }

    /// <summary>The receiver of a STRING whose characters are stored where they stand, or null when <paramref name="into"/> has no such storage (<see cref="ViewInPlace"/>,
    /// <see cref="FormalInPlace"/>): each transfer then costs the characters it moves and never the receiver (§2023:14.9.43.4 GR7), and it has stored them when it ends, which is the
    /// in-place statement of D-STR1 and D-STR2. <paramref name="name"/> names the locals.</summary>
    public StringTarget? StringReceiver(Place into, string name)
    {
        var whole = into is RefModPlace r ? r.Inner : into;
        var held = CharactersInPlace(whole, AccessDir.Receiving);
        var view = held?.View;
        var formal = whole is MemberPlace m && FormalInPlace(m) ? m : null;
        if (view is null && formal is null) return null;
        var declared = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitExpr at, size;
        if (into is RefModPlace slice)
        {
            // where the slice stands is asked once, here, where identifier-3 is read, so its range test keeps its turn among the identifiers (§2023:14.6.4 GR7)
            var (start, count) = (_b.NewLocal(name + "At", Int), _b.NewLocal(name + "Size", Int));
            declared.Add(_b.LocalDecl(count));
            ImmutableArray<EmitExpr> range = [SliceStart(slice), SliceLength(slice), _b.Constant(Bool, slice.AllowZeroLength), _b.AddressOf(_b.LocalAt(count), EmitRefKind.Out)];
            declared.Add(_b.LocalDecl(start, view is null ? _b.Call(RuntimeRefs.TextViews.SliceAt, null, [FormalCarrier(formal!), .. range])
                : PartCall(view, AccessDir.Receiving, held!.Value.Kernels.SliceAt, [view.At, view.Size, .. range])));
            (at, size) = (_b.Load(_b.LocalAt(start)), _b.Load(_b.LocalAt(count)));
        }
        // a whole dynamic-length receiver has its maximum size (determination D-DL2) and grows as characters are moved into it
        else if (whole.Item is { IsElementary: true, IsDynamicLength: true } dynamic)
        {
            (at, size) = (_b.Constant(Int, 1), _b.Constant(Int, dynamic.DynMaxSize));
            if (view is { View: { Coding: DynSlotWindow slot } window })
                return new StringTarget([], size, sending => Received(window, recordReceipt: true, _b.Do(_b.Call(RuntimeRefs.StorageCell.DynStringTransfer,
                    Value(Walk(slot.Cell, AccessDir.Receiving)), [Int32Of(slot.Ordinal), size, _b.Constant(Bool, dynamic.ImageUnit > 1), .. sending]))));
        }
        else if (view is not null) (at, size) = (view.At, view.Size);
        else
        {
            var positions = _b.NewLocal(name + "Size", Int);
            declared.Add(_b.LocalDecl(positions, _b.Call(RuntimeRefs.TextViews.Positions, null, FormalCarrier(formal!))));
            (at, size) = (_b.Constant(Int, 1), _b.Load(_b.LocalAt(positions)));
        }
        return new StringTarget(declared.ToImmutable(), size, sending => view is null
            ? _b.Do(_b.Call(RuntimeRefs.TextViews.StringTransfer, null, [FormalCarrier(formal!), at, size, .. sending]))
            : PartWrite(view, held!.Value.Kernels.StringTransfer, [at, size, .. sending]));
    }

    /// <summary>A receiver of a STRING stored in place (<see cref="StringReceiver"/>): the locals that locate it, its size in positions, and the statement that moves one sending
    /// operand, from the operand's characters, its delimiter, and the addresses of the pointer and the overflow flag.</summary>
    internal sealed record StringTarget(ImmutableArray<EmitStmt> Declared, EmitExpr Size, Func<ImmutableArray<EmitExpr>, EmitStmt> Transfer);

    /// <summary>The carrier of a BY REFERENCE argument that is a view of characters of a cell (<c>StorageCell.Carrier</c>), which knows the characters it is, or a
    /// reference-modified part of such a view or of a formal (<c>TextViews.SliceCarrier</c>); null when
    /// <paramref name="p"/> is another place, or a dynamic-length item whose stores the activation records (<see cref="Received"/>).
    /// "For an argument ... described as an occurs-depending group item passed by reference, the maximum length is used" (§2023:14.8.2.2); a slice of it is of the group's
    /// current extent (<paramref name="atMaximum"/> false).</summary>
    public EmitExpr? CharactersCarrier(Place p, bool atMaximum = true) => p switch
    {
        // a formal passed on is the carrier it came in, so the depth is one however many activations pass it on
        MemberPlace formal when FormalInPlace(formal) => FormalCarrier(formal),
        RefModPlace slice => CharactersCarrier(slice.Inner, atMaximum: false) is { } whole ? SliceCarrier(whole, slice) : null,
        RedefViewPlace { Coding: DynSlotWindow slot } v => PlaceFacts.RecordsReceipt(v) ? null
            : _b.Call(RuntimeRefs.StorageCell.DynCarrier, Value(Walk(slot.Cell, AccessDir.Sending)), Int32Of(slot.Ordinal), _b.Constant(Int, v.ViewItem.DynMaxSize),
                _b.Constant(Bool, v.ViewItem.ImageUnit > 1)),
        _ => ViewInPlace(p, AccessDir.Receiving, atMaximum) is { View.Cell: { } cell } v
            ? _b.Call(v.Kernels.Carrier, Value(Walk(cell, AccessDir.Sending)), v.At, v.Size) : null,
    };

    /// <summary>The storage area of a reference-modified part of a formal held in its carrier (<c>TextViews.SliceArea</c>), whose own area is <paramref name="area"/>, or null for
    /// any other slice.</summary>
    public EmitExpr? FormalSliceArea(RefModPlace slice, EmitExpr area) => slice.Inner is MemberPlace { Item: { Pic: { } pic, IsDynamicLength: false } } formal && FormalInPlace(formal)
        ? _b.Call(RuntimeRefs.TextViews.SliceArea, null, area, PositionBits(pic), FormalCarrier(formal), SliceStart(slice), SliceLength(slice), _b.Constant(Bool, slice.AllowZeroLength))
        : null;

    /// <summary>The number of bits one position of an item of characters takes in its area.</summary>
    private EmitExpr PositionBits(PicInfo pic) => _b.Constant(Int, pic.Usage switch
    {
        Usage.Bit => 1,
        Usage.National => NationalImage.BytesPerNational * BitLayout.BitsPerCharacter,
        _ => BitLayout.BitsPerCharacter,
    });

    /// <summary>The storage area of a whole item of varying length that is held in a carrier, a formal or an ANY LENGTH RETURNING item (<c>TextViews.RecordArea</c>):
    /// <paramref name="area"/>, its argument's, or the one of its own record. Null for any other place.</summary>
    public EmitExpr? VaryingArea(Place p, EmitExpr? area) =>
        p is MemberPlace { Item: { Pic: { } pic } and ({ IsAnyLength: true } or { IsDynamicLength: true }), Path.Segments: [.., CarrierValueSegment] } item
            ? _b.Call(RuntimeRefs.TextViews.RecordArea, null, area ?? _b.Constant(RuntimeRefs.Types.CellPointer, null), PositionBits(pic), _b.Constant(Bool, item.Item.IsDynamicLength),
                FormalCarrier(item))
            : null;

    /// <summary>The storage area of a reference-modified part of a dynamic-length item, whose own area is <paramref name="area"/> (<c>TextViews.DynamicSliceArea</c>).</summary>
    public EmitExpr DynamicSliceArea(RefModPlace slice, EmitExpr area) =>
        _b.Call(RuntimeRefs.TextViews.DynamicSliceArea, null, area, _b.Constant(Int, slice.Inner.Item.ImageUnit), SliceStart(slice), SliceLength(slice),
            _b.Constant(Bool, slice.AllowZeroLength));

    private EmitExpr SliceCarrier(EmitExpr whole, RefModPlace slice) =>
        _b.Call(RuntimeRefs.TextViews.SliceCarrier, null, whole, SliceStart(slice), SliceLength(slice), _b.Constant(Bool, slice.AllowZeroLength));

    /// <summary>The characters a receiving slice is spliced into: a group's image as a receiving operand presents it (§2023:13.18.38.4 GR8), a
    /// depending-inside occurs-depending group its maximum length and a depending-outside one its current extent, which the store then splices back (<see cref="WriteGroupImage"/>);
    /// any other inner item its read.</summary>
    private EmitExpr SpliceBase(RefModPlace r) => r.Inner switch
    {
        GroupImagePlace g => GroupImageAs(g.Inner, AccessDir.Receiving, "reference modification into group", transfer: false),
        BitImagePlace or NatImagePlace => ElementaryAs(((PlaceDecorator)r.Inner).Inner, AccessDir.Receiving),
        _ => SliceBase(r),
    };

    /// <summary>The characters of a reference-modified slice's inner item: its read, which must be a string.</summary>
    private EmitExpr SliceBase(RefModPlace r) => Characters(r.Inner);

    private EmitExpr Characters(Place item)
    {
        var characters = Read(item);
        return EmitTypeText.Is(characters.Type, Primitive.String) ? characters : throw Unbuilt($"the characters of a {EmitTypeText.Format(characters.Type)} reference-modified as a string");
    }

    /// <summary>The leftmost position of a slice (§2023:8.4.3.3.4 GR5b) as the runtime's <see cref="Occurrence"/>.</summary>
    private EmitExpr SliceStart(RefModPlace r) => ToOccurrence(PositionOf(r.Start));

    /// <summary>The length of a slice: the omitted-length sentinel for "to the end" (§2023:8.4.3.3.4 GR5c), a non-negative literal as written, and any other length through
    /// <c>CobolString.SpecifiedRefModLength</c>, which keeps it apart from the sentinel.</summary>
    private EmitExpr SliceLength(RefModPlace r) => SliceLengthOf(r.Length);

    private EmitExpr SliceLengthOf(Position? length) => length switch
    {
        null => ToOccurrence(LongConstant(CobolString.OmittedRefModLength)),
        { Int32Literal: >= 0 } fixedLength => ToOccurrence(PositionOf(fixedLength)),
        { } specified => _b.Call(SpecifiedRefModLength, null, ToOccurrence(PositionOf(specified))),
    };

    /// <summary>A reference-modification slice over an already-built character VALUE (a ref-modified function result, §2023:8.4.3.2.3 SR1: read-only), from the model's
    /// <see cref="RefModSpec"/>: <see cref="Read"/>'s slice arm over <paramref name="value"/> in place of the inner item's read.</summary>
    public EmitExpr RefModOfValue(EmitExpr value, RefModSpec rm) =>
        _b.Call(RefMod, null, value, ToOccurrence(PositionOf(rm.Start)), SliceLengthOf(rm.Length), _b.Constant(Bool, rm.AllowZeroLength));

    /// <summary>The number of positions a slice holds at execution, an <c>int</c>: the measure a store into the slice's storage fits to
    /// (§2023:8.4.3.3.4 GR6's unique data item, whose length is a run-time value). A specified length is its value narrowed by the runtime's saturating
    /// <c>CobolNum.Position32</c> (a non-negative literal as written); an omitted one is identifier-1's positions from the leftmost position to the end, floored at zero
    /// (§2023:8.4.3.3.4 GR5c), identifier-1's positions being its static count or, for an item whose length is a run-time value, the length of its read.</summary>
    public EmitExpr SlicePositions(RefModPlace r)
    {
        if (r.Length is { } length)
        {
            return length.Int32Literal is >= 0 and var literal ? _b.Constant(Int, literal)
                : _b.Call(Position32, null, _b.Convert(_b.Call(SpecifiedRefModLength, null, ToOccurrence(PositionOf(length))), Wide,
                    ConversionKind.UserDefined, false, WideOfOccurrence));
        }
        var inner = r.StaticInnerPositions is { } size ? LongConstant(size) : _b.Convert(SlicedPositions(r), Long, ConversionKind.NumericWiden);
        var rest = _b.Binary(BinaryOp.Add, _b.Binary(BinaryOp.Subtract, inner, ToLong(PositionOf(r.Start))), LongConstant(1));
        return _b.Convert(_b.Call(MaxLong, null, _b.Constant(Long, 0L), rest), Int, ConversionKind.NumericNarrowUnchecked);
    }

    /// <summary>The test of <paramref name="p"/>'s own bounds with no read of its content, an <c>int</c> nothing uses
    /// (<see cref="IdentifiedFragment.Bounds"/>), and a call, for it stands as a statement: a slice's <c>CobolString.RefModStartOffset</c> against identifier-1's positions (§2023:8.4.3.3.4 GR5c), an
    /// occurs-depending group's current extent, whose computation tests data-name-1 (§2023:13.18.38.4 GR7).</summary>
    public EmitExpr BoundsTest(Place p) => p switch
    {
        RefModPlace r => RefModStartOffset(new RefModSpec(r.Start, r.Length, r.AllowZeroLength), SlicedPositions(r)),
        OdoGroupPlace { Item.GroupUsage: GroupUsage.Bit } o => CurrentPositions(o),
        OdoGroupPlace o => CurrentChars(o),
        _ => throw new InvalidOperationException($"the bounds of a {p.GetType().Name}, which tests none of its own (ItemIdentification.TestsBounds)"),
    };

    /// <summary>One test of an operand's bounds with no access of the operand: a subscript against its table (<c>CobolTable.Displacement</c>, the test a table step's
    /// <c>CobolTable.At</c> makes), or the place's own bounds (<see cref="BoundsTest(Place)"/>).</summary>
    public EmitExpr BoundsTest(ItemIdentification.BoundsTest test) => test switch
    {
        { Subscript: null } => BoundsTest(test.Place),
        { Subscript: { } subscript, Highest: { } highest } => TermDisplacement(new OffsetTerm(subscript, 1, new OccurrenceBound(highest, test.Odo))),
        { Subscript: { } subscript } => _b.Call(RequirePositiveSubscript, null, ToOccurrence(PositionOf(subscript))),
    };

    /// <summary>The value <paramref name="value"/>, a <c>long</c>, after the tests of the bounds of <paramref name="p"/> as a sending operand, in the order of its
    /// identification, with no access of its storage: a subscript of a dynamic-capacity table is tested against the current capacity (§2023:8.5.1.9.2).</summary>
    public EmitExpr AfterBoundsTests(Place p, long value)
    {
        EmitExpr result = LongConstant(value);
        foreach (var test in ItemIdentification.BoundsTests(p))
        {
            var made = test is { DynamicTable: { } table, Subscript: { } subscript }
                ? _b.Call(Displacement, null, ToOccurrence(PositionOf(subscript)), Capacity(Walk(table, AccessDir.Sending)), LongConstant(1))
                : BoundsTest(test);
            result = _b.Call(RuntimeRefs.CobolTable.AfterTest, null, result, ToLong(made));
        }
        return result;
    }

    /// <summary>Identifier-1's positions under a slice, an <c>int</c>: its static count or, for an item whose length is a run-time value, the length of its read.</summary>
    private EmitExpr SlicedPositions(RefModPlace r) => r.StaticInnerPositions is { } size ? _b.Constant(Int, size) : VaryingPositions(r.Inner);

    /// <summary>The number of positions an item whose length is a run-time value has now, an <c>int</c>: where it stands when that tells it (<see cref="LengthInPlace"/>), else the
    /// length of its read.</summary>
    public EmitExpr VaryingPositions(Place item) => LengthInPlace(item) ?? _b.Call(StringLength, Characters(item));

    /// <summary>The 1-based leftmost character of a view's window, its 0-based offset plus one narrowed to the runtime's <c>int</c>.
    /// An offset of <c>int</c> terms alone (a leaf walk's own loop counter, <see cref="CSharpLocal"/>) adds as an <c>int</c> (<see cref="Arithmetic"/>) and needs no narrowing.</summary>
    private EmitExpr WindowStart(RedefViewPlace v)
    {
        var start = Arithmetic(BinaryOp.Add, PositionOf(v.Offset), LongConstant(1));
        return ToInt32(start);
    }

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
        // A cell identified again at a store (DebugTriggerIdentification): the cell read through its root, assigned into the local its freeze declared, is the value walked on.
        LocalRootSegment { Local: IdentifyingCell cell } => new Access(null, _b.Store(_b.LocalAt(Local(cell.Into)), RootStorage(cell.Root)), null, segment.Type),
        LocalRootSegment local => Placed(RootVariable(local), segment),
        // A struct's field is reached through the struct's address, so the IL emitter takes its field by address (ldflda) and the C# printer prints the chain.
        MemberSegment member => Placed(_b.FieldAt(_b.AddressOf(Place(at, "a member")),
            new FieldRef(StorageTypes.Of(at.Type), member.MemberClrName, StorageTypes.Of(segment.Type), false)), segment),
        CarrierValueSegment => CarrierValue(at, segment),
        CellBackingSegment => new Access(null, _b.Call(CellImage, Loaded(at)), null, segment.Type),
        FixedTableSegment { Odo: null } table => Placed(_b.DerefAt(_b.Call(new MethodInstance(TableAt, [StorageTypes.Of(segment.Type)]), null,
            Loaded(at), ToOccurrence(PositionOf(table.OneBasedIndex)))), segment),
        FixedTableSegment { Odo: { } odo } table => Placed(_b.DerefAt(_b.Call(new MethodInstance(TableAtOdo, [StorageTypes.Of(segment.Type)]), null,
            Loaded(at), ToOccurrence(PositionOf(table.OneBasedIndex)), CountRead(odo.Depending), _b.Constant(Int, odo.MinOccurs), _b.Constant(Int, odo.MaxOccurs))), segment),
        DynTableSegment dynamic => Placed(_b.DerefAt(DynamicElement(at, dynamic, dir)), segment),
        CellTableSegment cellTable => new Access(null, _b.Call(DynTableAt, Loaded(at),
            Int32Of(cellTable.Ordinal),
            _b.Constant(Int, cellTable.Min), _b.Constant(Int, cellTable.ElementWidth)), null, segment.Type),
    };

    /// <summary>The reference to one element of a dynamic-capacity table, by the accessor of its direction (§2023:8.5.1.9.2, §2023:8.5.1.9.3).</summary>
    private Call DynamicElement(Access table, DynTableSegment element, AccessDir dir) =>
        _b.Call(Instance(dir == AccessDir.Sending ? RefSending : RefReceiving, (GenericInstance)StorageTypes.Of(table.Type)), Loaded(table), ToOccurrence(PositionOf(element.OneBasedIndex)));

    /// <summary>The operands a statement references before it reads or stores anything through them. A statement's own read or store of an operand is the reference in every
    /// other case (<see cref="Read"/>'s sending accessor, <see cref="Write"/>'s receiving one). Two kinds of statement need the element first: an activation passes the storage
    /// on, which the activated element may never touch, while the operands are evaluated before control is transferred (§2023:14.9.4.4 GR3a, §2023:14.9.23.4 GR7a,
    /// §2023:8.4.3.2.4 GR6a); and a statement may read an operand that is only received into: STRING keeps the positions of identifier-3 it does not write (§2023:14.9.43.4
    /// GR7, §2023:14.9.43.3 SR10), SET leaves a conditional variable of length zero unchanged (§2023:14.9.39.4 GR6, GR7), and ACCEPT ignores a transfer that exceeds an empty dynamic-length item (§2023:14.9.1.4 GR4b). Each statement of this list references the dynamic-capacity table element of one operand; an operand in no such table contributes nothing.
    /// <list type="bullet">
    ///   <item><see cref="AccessDir.Receiving"/>: identifier-3 of a STRING, a dynamic-length conditional variable of a SET, a dynamic-length receiver of an ACCEPT, and a BY REFERENCE argument and the returning item of a CALL or an INVOKE (§2023:14.9.4.3 SR5, SR9;
    ///     §2023:14.9.23.3 SR20, SR22). §2023:8.5.1.9.3 creates the element past the current capacity, and passing the expected capacity is EC-BOUND-OVERFLOW (§2023:8.5.1.9.6
    ///     GR1), raised under this statement's checking.</item>
    ///   <item><see cref="AccessDir.Sending"/>: the argument of a function (docs/conformance D-DYNREF): an element past the current capacity is EC-BOUND-SUBSCRIPT
    ///     (§2023:8.5.1.9.2, §2023:8.4.2.3.4 GR2), and nothing is created.</item>
    /// </list></summary>
    public ImmutableArray<EmitStmt> ReferenceElements(IEnumerable<Place?> operands, AccessDir dir)
    {
        var referenced = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var operand in operands)
        {
            if (operand is null || PlaceFacts.DynamicElement(operand) is not { } element) continue;
            var table = Walk(new AccessPath([.. element.Segments.SkipLast(1)]), dir);
            referenced.Add(_b.Commented(_b.Do(DynamicElement(table, (DynTableSegment)element.Segments[^1], dir)),
                dir == AccessDir.Receiving ? "§2023:8.5.1.9.3 - the receiving operand's element is created here when it does not exist"
                    : "§2023:8.5.1.9.2 - a sending operand's element is within the current capacity"));
        }
        return referenced.ToImmutable();
    }

    /// <summary>A root guarded by a *-ARG-OMITTED condition (§2023:14.9.4.4 GR12: referencing a parameter whose argument was omitted raises the condition): the root's
    /// storage passed through the runtime guard, which raises when the argument was omitted and yields the same storage. A storage root goes through by <c>ref</c> and the guard's
    /// <c>ref</c> result is the place; a carrier-resident formal's root is its carrier, which the guard passes through as a value (<see cref="OmittedFormalGuard.PassesCarrier"/>) and
    /// the step to the carrier's value then reads.</summary>
    private Access Guarded(RootSegment root, OmittedFormalGuard guard)
    {
        var storage = root switch
        {
            RootFieldSegment field => RootField(field),
            LocalRootSegment local => Placed(RootVariable(local), root),
        };
        if (guard.PassesCarrier) return new Access(null, OmittedChecked(Loaded(storage), guard), null, root.Type);
        var type = StorageTypes.Of(root.Type);
        var presence = Presence(guard.Presence);
        var kind = _b.Constant(RuntimeRefs.Types.ActivatedElementKind, (int)guard.Kind);
        var formal = _b.Constant(new PrimitiveType(Primitive.String), guard.FormalName);
        return Placed(_b.DerefAt(_b.Call(new MethodInstance(OmittedRef, [type]), null, _b.AddressOf(Place(storage, "a guarded root"), EmitRefKind.Ref), presence, kind, formal)), root);
    }

    /// <summary>The value <paramref name="carrier"/> a formal parameter is reached through (its carrier, its storage cell, its data-address pointer), passed through the runtime
    /// guard that raises when the argument was omitted (<c>OmittedFormal.Carrier</c>).</summary>
    public EmitExpr OmittedChecked(EmitExpr carrier, OmittedFormalGuard guard) =>
        _b.Call(new MethodInstance(OmittedCarrier, [carrier.Type]), null, carrier, Presence(guard.Presence),
            _b.Constant(RuntimeRefs.Types.ActivatedElementKind, (int)guard.Kind), _b.Constant(new PrimitiveType(Primitive.String), guard.FormalName));

    /// <summary>A reference that happens without an access: <c>if (presence) OmittedFormal.Raise(kind, "formal");</c>, the raise <see cref="Guarded"/>'s guard makes, for a reference
    /// whose storage is not accessed where it is referenced. A CALL's RETURNING item is identified "at the beginning of the execution of the CALL statement" (§2023:14.9.4.4 GR3a),
    /// which is a reference to it (GR12), while the value is stored only when the activated program delivers it, inside an activation whose own checking scope the raise would
    /// not be in.</summary>
    public EmitStmt OmittedReferenceRaise(OmittedFormalGuard guard) =>
        _b.If(Presence(guard.Presence), _b.Block(_b.Do(_b.Call(RuntimeRefs.OmittedFormal.Raise, null,
            _b.Constant(RuntimeRefs.Types.ActivatedElementKind, (int)guard.Kind), _b.Constant(new PrimitiveType(Primitive.String), guard.FormalName)))));

    /// <summary>The boolean that is TRUE when the argument was omitted (<see cref="OmittedProbe"/>, the formal's one presence fact): a program or function formal's presence member
    /// of the program class (<see cref="OmittedProbe.Carrier.PresenceMember"/>), read through its getter; a method formal's, the parameter of the method its emitter declared
    /// (<see cref="DeclareParameters"/>).</summary>
    private EmitExpr Presence(OmittedProbe presence) => presence switch
    {
        OmittedProbe.Carrier carrier => _b.Call(new MethodRef(_self, "get_" + carrier.PresenceMember, [], Bool, false, 0, MethodRole.Getter, [], false), _b.Load(_b.ThisAt(_self))),
        OmittedProbe.MethodFlag flag => MethodParameter(flag.FlagParam),
    };

    /// <summary>The parameter <paramref name="name"/> of the method being built, read as the local its body names it by (<see cref="DeclareParameters"/>).</summary>
    public EmitExpr MethodParameter(string name) => _parameters.TryGetValue(name, out var local)
        ? _b.Load(_b.LocalAt(local))
        : throw new InvalidOperationException($"PlaceTree: the parameter {name} of a method formal, which the method being built did not declare (DeclareParameters)");

    /// <summary>The engine of the report at <paramref name="reportIndex"/> (<c>ReportModel.CsIndex</c>): the program class's instance field <see cref="MemberNames.ReportEngineField"/>
    /// names, which holds the <c>CobolReport</c> that maintains the report's LINE-COUNTER and PAGE-COUNTER (§2023:8.4.3.15.4 GR1). A GLOBAL report's counters are global
    /// (§2023:13.14.4 GR1), so a contained program references them (§2023:8.4.6.2.1): the report is one engine, a field of the program that declares it,
    /// <paramref name="depth"/> programs out (<c>BoundReportCounterRef.Depth</c>), read through that program's instance (<see cref="Outer"/>).</summary>
    public EmitExpr ReportEngine(int reportIndex, int depth) => _b.Load(ReportEnginePlace(reportIndex, depth));

    /// <summary>The engine field <see cref="ReportEngine"/> reads, as the place the declaring program's report construction stores (depth 0).</summary>
    public EmitPlace ReportEnginePlace(int reportIndex, int depth)
    {
        var (declaring, instance) = Outer(depth);
        return _b.FieldAt(instance, new FieldRef(declaring, MemberNames.ReportEngineField(reportIndex), RuntimeRefs.Types.CobolReport, false));
    }

    /// <summary>The engine field of the screen record numbered <paramref name="ordinal"/> (<c>ScreenModel.Ordinal</c>): an instance field of the program that declares
    /// the record, <paramref name="depth"/> programs out (<c>ScreenScope.Depth</c>), read through that program's instance (<see cref="Outer"/>). A GLOBAL screen record is
    /// one engine (§2023:13.18.27.4 GR2), so the attributes a contained program sets are the ones its container displays.</summary>
    public EmitPlace ScreenEnginePlace(int ordinal, int depth)
    {
        var (declaring, instance) = Outer(depth);
        return _b.FieldAt(instance, new FieldRef(declaring, MemberNames.ScreenEngineField(ordinal), RuntimeRefs.Types.CobolScreen, false));
    }

    /// <summary>The instance of the program class <paramref name="depth"/> programs out of the unit (0, the unit's own) and its type: <c>this</c> read through the
    /// fields that hold a containing program's instance (<see cref="ContainerWalk"/>). A depth past the unit's containers is a binder defect, refused as one.</summary>
    private (ModuleType Declaring, EmitExpr Instance) Outer(int depth)
    {
        if (depth < 0 || depth > _level)
            throw new InvalidOperationException($"a member declared {depth} program(s) out of a unit with {_level} container(s)");
        return ContainerWalk.Out(_b, _self, _b.Load(_b.ThisAt(_self)), _level, depth, levels => new ModuleType(_container!.Out(levels - 1).ClassName));
    }

    /// <summary>How many programs contain the unit (<see cref="BoundUnit.Level"/>).</summary>
    public int Level => _level;

    /// <summary>The call of <paramref name="member"/>, an instance method that the class of the containing program <paramref name="level"/> levels inside the outermost one declares, on that program's instance.</summary>
    public EmitExpr CallOnContainer(MethodRef member, int level, params EmitExpr[] arguments)
    {
        if (level < _level && Outer(_level - level) is var (declaring, instance) && declaring.Equals(member.DeclaringType)) return _b.Call(member, instance, [.. arguments]);
        throw new InvalidOperationException($"{member.Name} is a member of a class that contains no program of the unit being emitted");
    }

    private Access RootField(RootFieldSegment root) =>
        _cellProperties.Contains(root.MemberClrName) || _bridgeTo(root.MemberClrName) is { Kind: CallBridgeKind.Cell }
            ? new Access(null, _b.Call(new MethodRef(_self, "get_" + root.MemberClrName, [], StorageTypes.Of(root.Type), false, 0, MethodRole.Getter, [], false),
                _b.Load(_b.ThisAt(_self))), null, root.Type)
            : Placed(Member(root.MemberClrName, StorageTypes.Of(root.Type)), root);

    /// <summary>The value of the root <paramref name="root"/> names, read through its storage and never through a guard: the cell a statement
    /// holds while it identifies a class's storage once (<see cref="PlaceIdentification.Declare"/>).</summary>
    public EmitExpr RootStorage(RootFieldSegment root) => Value(RootField(root));

    /// <summary>A member of the unit that holds storage: its field, of the unit's static storage (<c>StorageTierSlice.IsStaticMember</c>, <see cref="StaticStorage"/>) or of the instance, or, for a contained program's GLOBAL bridge, the
    /// variable the bridge's getter returns (the containing program's storage, ISO §2023:13.18.27.4 GR2).</summary>
    private EmitPlace Member(string name, EmitType type)
    {
        if (IsReferenceBridge(name)) return Bridge(name, type);
        return _isStaticMember(name) ? StaticStorage.Member(_b, _self, name, type) : _b.FieldAt(_b.Load(_b.ThisAt(_self)), new FieldRef(_self, name, type, false));
    }

    private bool IsReferenceBridge(string name) => _bridgeTo(name) is { } bridge && ProgramClassEmitter.IsByReference(bridge.Kind);

    /// <summary>The variable the by-reference property <paramref name="name"/> of the program class returns, read through its getter.</summary>
    private EmitPlace Bridge(string name, EmitType type) =>
        _b.DerefAt(_b.Call(new MethodRef(_self, "get_" + name, [], new ByRefType(type, EmitRefKind.Ref), false, 0, MethodRole.Getter, [], false), _b.Load(_b.ThisAt(_self))));

    /// <summary>The value a carrier holds: the getter of its <c>Value</c>, with the carrier kept as the receiver of the setter a store calls.</summary>
    private Access CarrierValue(Access at, AccessSegment segment)
    {
        var carrier = Loaded(at);
        return new Access(null, _b.Call(Instance(CarrierGet, (GenericInstance)StorageTypes.Of(at.Type)), carrier), carrier, segment.Type);
    }

    /// <summary><paramref name="method"/>, a member of an open generic runtime type, as the member of that type applied to <paramref name="declaring"/>'s arguments.</summary>
    internal static MethodRef Instance(MethodRef method, GenericInstance declaring) => method.On([.. declaring.Args]);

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

    /// <summary>The storage a declared local stands for: the local itself, or for a <c>ref</c> local the place it refers to.</summary>
    private EmitPlace StorageOf(Local local) => local.Type is ByRefType ? _b.DerefAt(_b.Load(_b.LocalAt(local))) : _b.LocalAt(local);

    private Local Local(MethodLocal identity) =>
        _locals.TryGetValue(identity, out var local) ? local : throw Unbuilt($"the local {identity} that no family declared (PlaceTree.Declare)");

    /// <summary>The storage a local root names: the place it is bound to (<see cref="Bind"/>: a recreated table's element cell), the local a family
    /// declared.</summary>
    private EmitPlace RootVariable(LocalRootSegment root) =>
        _boundPlaces.TryGetValue(root.Local, out var bound) ? bound : StorageOf(Local(root.Local));

    private static UnbuiltPlaceException Unbuilt(string what) =>
        new($"PlaceTree builds no tree for {what} yet: the family package that first needs it adds the fact and the arm");

    /// <summary>The place has a form <see cref="PlaceTree"/> states no tree for yet. A family that converts a store only where its places build asks
    /// <see cref="TryRead"/> and <see cref="TryWrite"/>, which answer false for exactly this and let every other failure through; a caller of <see cref="Read"/> or
    /// <see cref="Write"/> that expects the place to build sees it as the defect it is.</summary>
    public sealed class UnbuiltPlaceException(string message) : NotSupportedException(message);

    /// <summary><see cref="Read"/> of <paramref name="p"/>, or false when <paramref name="p"/> has a form no tree is stated for (<see cref="UnbuiltPlaceException"/>): the
    /// caller then takes its own path. Nothing but <see cref="UnbuiltPlaceException"/> is caught, and the builder allocates nothing a refused read leaves behind.</summary>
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

    /// <summary><paramref name="build"/>'s node, or false when a place it reaches has no tree (<see cref="UnbuiltPlaceException"/>, as <see cref="TryRead"/>): the caller takes its
    /// own path.</summary>
    public static bool TryBuild<T>(Func<T> build, [NotNullWhen(true)] out T? node) where T : EmitNode
    {
        try { node = build(); return true; }
        catch (UnbuiltPlaceException) { node = null; return false; }
    }

    // ── a group's storage image and leaf vector ───────────────────────────────

    /// <summary>The character image of a GROUP, whatever its storage shape: a record struct's generated <c>AsImage()</c>; a REDEFINES view's window, which is its storage (a
    /// national group view's byte window, §2023:13.18.60.4 GR8 with D-N1's two bytes a position; a bit group view's boolean positions packed, §2023:13.18.60.4 GR5 and
    /// §2023:8.5.1.6.3, as a record-struct bit group's <c>AsImage</c> packs them); a level-66 alias's composed span (§2023:13.18.45.4 GR2) and the DEBUG-ITEM register, whose reads are
    /// their images; an occurs-depending wrapper's inner image (its sending slice is <see cref="SendingGroupImage"/>'s). A group with no image is the Tier-C island, a value that
    /// fails loud naming the item and <paramref name="context"/>, the operation. <paramref name="transfer"/> asks the one-way capability (<see cref="Place.TransferImageCapable"/>,
    /// which admits a class pointer or object leaf), as a MOVE's sending group and DISPLAY do; a comparison and every read-back leave it false.</summary>
    public EmitExpr GroupImage(Place group, bool transfer, string context = "whole-group image of") => group switch
    {
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => WindowRead(v, v.Width),
        RedefViewPlace { Coding: BitWindow bits, ViewItem.IsGroup: true } v => _b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null, Read(v), _b.Constant(Int, bits.Bits)),
        RedefViewPlace or RenamesPlace or DebugRegisterPlace => Read(group),
        // the wrapper is unwrapped before the capability guard: a wrapper over a REDEFINES view's window has the window's image
        OdoGroupPlace o => GroupImage(o.Inner, transfer, context),
        _ when !(transfer ? group.TransferImageCapable : group.ImageCapable) => Loud(Text, ImagelessGroup.Reason(group.Item, context)),
        MemberPlace m => Selected(m, StructCall(m.Path, AccessDir.Sending, RecordStructMembers.AsImage)),
        DynTablePlace d => Selected(d, StructCall(d.Path, AccessDir.Sending, RecordStructMembers.AsImage)),
        _ => throw new InvalidOperationException($"PlaceTree.GroupImage has no arm for a {group.GetType().Name}"),
    };

    /// <summary><paramref name="image"/>, the image or the carrier of the record struct at <paramref name="group"/>, or no character when a subscript of its path selects no
    /// occurrence (docs/conformance D-FATAL-UNCHECKED: a group out of range has no content, as its window has none). The empty record a table answers there gives no character
    /// for a field held as characters, so only a group with a field that is not (<see cref="HoldsValues"/>) asks the question, a second reading of its subscripts
    /// after the composed image has tested them; and so does a value <paramref name="composed"/> at the group's own length whatever its fields give (a national group's).</summary>
    private EmitExpr Selected(Place group, EmitExpr image, bool composed = false)
    {
        var path = group switch
        {
            MemberPlace m => m.Path,
            DynTablePlace d => d.Path,
            _ => throw new InvalidOperationException($"a {group.GetType().Name}, which holds no record struct"),
        };
        var levels = path.Segments.OfType<FixedTableSegment>().Where(t => !t.OneBasedIndex.IsOccurrenceOf(t.Highest)).ToList();
        if (levels.Count == 0 || !composed && !HoldsValues(group.Item)) return image;
        var tests = levels.Select(t => Selects(t.OneBasedIndex, LongConstant(t.Highest)));
        var imageOf = EmitTypeText.Is(image.Type, Primitive.String) ? RuntimeRefs.CobolTable.ImageOf_String_Boolean : RuntimeRefs.CobolTable.ImageOf_CobolVarGroup_Boolean;
        return _b.Call(imageOf, null, image, _b.Chain(LogicalOp.AndAlso, [.. tests]));
    }

    /// <summary>Whether a field of <paramref name="item"/> is held as a value whose storage image is composed from it, not as characters: a number on its native carrier, a
    /// pointer.</summary>
    private static bool HoldsValues(DataItem item) =>
        item.IsGroup ? item.Children.Any(HoldsValues) : !EmitTypeText.Is(item.ElementTreeType(), Primitive.String);

    /// <summary>The VALUE of a GROUP operand in a sending context, the dispatch over §2023:13.18.29.4's three kinds of group written once: an alphanumeric group (GR3) sends its
    /// storage image (<see cref="SendingGroupImage"/>); a bit group is "treated as though it were an elementary data item of usage bit … described with PICTURE 1(m)" (GR1b), so
    /// it sends its boolean positions, the struct's <c>AsBits()</c>; a national group (GR2b) its national positions, the struct's <c>AsNat()</c>; a REDEFINES view of either its
    /// window, whose coding is the value alphabet. An occurs-depending group sends only the part its data-name-1 names at the start of the operation (§2023:13.18.38.4 GR8).
    /// <paramref name="transfer"/> is the alphanumeric arm's one-way capability (<see cref="GroupImage"/>); the bit and national arms have no pointer-leaf shape.</summary>
    public EmitExpr SendingGroupValue(Place group, string context = "whole-group image of", bool transfer = false) =>
        !group.Item.IsAsIfElementary ? SendingGroupImage(group, transfer, context) : ElementaryAs(group, AccessDir.Sending);

    /// <summary>The read twin of <see cref="WriteGroupValue"/>: the value of a group operand a verb reads, rewrites and stores back in the receiving direction (STRING's
    /// identifier-3, §2023:14.9.43.4 GR7: every position the transfer does not touch keeps its content). It follows the store's extent law (<see cref="PlaceFacts.UsesCurrentExtent"/>):
    /// an occurs-depending group whose data-name-1 lies inside it is read at its maximum length, as §2023:13.18.38.4 GR8b sizes a receiving operand, every other group as
    /// <see cref="SendingGroupValue"/> reads it.</summary>
    public EmitExpr ReceivingGroupValue(Place group, string context = "whole-group image of") =>
        !group.Item.IsAsIfElementary ? GroupImageAs(group, AccessDir.Receiving, context, transfer: false) : ElementaryAs(group, AccessDir.Receiving);

    /// <summary>The character image of the group <paramref name="group"/> as a sending operand: an occurs-depending group sends only the part of its table area its data-name-1
    /// names at the start of the operation (§2023:13.18.38.4 GR8, both arms), its inner's image cut to its current extent in characters (<c>CobolTable.OdoExtentChars</c>); every
    /// other group is <see cref="GroupImage"/>.</summary>
    public EmitExpr SendingGroupImage(Place group, bool transfer, string context = "whole-group image of") => GroupImageAs(group, AccessDir.Sending, context, transfer);

    /// <summary>A group operand's character image as seen in direction <paramref name="dir"/>: the current-extent slice when the occurs-depending group uses its current extent
    /// (<see cref="PlaceFacts.UsesCurrentExtent"/>), else the full (maximum) image.</summary>
    private EmitExpr GroupImageAs(Place group, AccessDir dir, string context, bool transfer) => group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir)
        ? ImageIsWindow(o.Inner) ? WindowRead((RedefViewPlace)o.Inner, CurrentChars(o))
        : _b.Call(RuntimeRefs.String.Substring_Int32_Int32, GroupImage(o.Inner, transfer, context), _b.Constant(Int, 0), CurrentChars(o))
        : GroupImage(group, transfer, context);

    /// <summary>The one reader of a bit or national GROUP's VALUE: its positions (<see cref="GroupPositions"/>), cut to §2023:13.18.38.4 GR8's current extent in direction
    /// <paramref name="dir"/> when an occurs-depending table lies beneath it.</summary>
    private EmitExpr ElementaryAs(Place group, AccessDir dir) => group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir)
        ? _b.Call(RuntimeRefs.String.Substring_Int32_Int32, GroupPositions(o.Inner, AccessDir.Sending), _b.Constant(Int, 0), CurrentPositions(o))
        : GroupPositions(group, AccessDir.Sending);

    /// <summary>The positions a bit or national group holds: a REDEFINES view's window read (its coding is the value alphabet), else the struct's generated <c>AsBits()</c> or
    /// <c>AsNat()</c> on the group's place, a dynamic-table element reached in direction <paramref name="dir"/> (receiving where a store splices into it, §2023:8.5.1.9.3); an
    /// occurs-depending wrapper read plainly is its inner.</summary>
    private EmitExpr GroupPositions(Place group, AccessDir dir) => group switch
    {
        RedefViewPlace v => Read(v),
        OdoGroupPlace o => GroupPositions(o.Inner, dir),
        MemberPlace m => Selected(m, StructCall(m.Path, AccessDir.Sending, ChannelMember(group.Item)), composed: group.Item.GroupUsage is GroupUsage.National),
        DynTablePlace d => Selected(d, StructCall(d.Path, dir, ChannelMember(group.Item)), composed: group.Item.GroupUsage is GroupUsage.National),
        _ => throw new InvalidOperationException($"the positions of a bit or national {group.GetType().Name}, which no bit or national group is"),
    };

    /// <summary>An occurs-depending group's current extent in character positions of its storage image (§2023:13.18.38.4 GR8): <c>CobolTable.OdoExtentChars</c> of data-name-1
    /// over the wrapper's own geometry.</summary>
    private EmitExpr CurrentChars(OdoGroupPlace o) => _b.Call(RuntimeRefs.CobolTable.OdoExtentChars, null, ToOccurrence(CountRead(o.Depending)), _b.Constant(Int, o.MinOccurs),
        _b.Constant(Int, o.MaxOccurs), _b.Constant(Int, o.FixedUnits), _b.Constant(Int, o.ElemUnits), _b.Constant(Int, o.TrailingUnits), _b.Constant(Int, o.PositionsPerCharacter));

    /// <summary>The current size of an occurs-depending group operand (§2023:13.18.38.4 GR8), an <c>int</c> in the positions of its value channel, the length of the string
    /// <see cref="SendingGroupValue"/> reads: an alphanumeric group's character positions of its storage image (<see cref="CurrentChars"/>); a bit group's bit positions,
    /// <c>CobolTable.OdoExtentTrimmed</c> (the last occurrence's trailing filler not counted); a national group's national positions, its character extent over the bytes per
    /// national position (<see cref="NationalImage.BytesPerNational"/>, D-N1). A receiver's size at execution (ACCEPT, UNSTRING: <c>ReceivingStore.CharacterPositions</c>) and the
    /// area a reference modifier of an address-identifier tests (§2023:8.4.3.3.4 GR5, <c>PtrEmitter</c>) ask it too, so the size and the value cannot disagree.</summary>
    public EmitExpr CurrentPositions(OdoGroupPlace o) => !o.Item.IsAsIfElementary ? CurrentChars(o)
        : o.Item.GroupUsage is GroupUsage.Bit
        ? _b.Call(RuntimeRefs.CobolTable.OdoExtentTrimmed, null, ToOccurrence(CountRead(o.Depending)), _b.Constant(Int, o.MinOccurs), _b.Constant(Int, o.MaxOccurs),
            _b.Constant(Int, o.FixedUnits), _b.Constant(Int, o.ElemUnits), _b.Constant(Int, o.TrailingUnits))
        : _b.Binary(BinaryOp.Divide, CurrentChars(o), _b.Constant(Int, NationalImage.BytesPerNational));

    /// <summary>The one writer of a GROUP operand's VALUE, the receiving twin of <see cref="SendingGroupValue"/> over the same three kinds of group (§2023:13.18.29.4): a bit group
    /// takes its boolean positions and a national group its national positions (<see cref="ElementaryWrite"/>, GR1b and GR2b), an alphanumeric group its character image
    /// (<see cref="WriteGroupImage"/>, GR3), a REDEFINES view its window's own store, whose coding is the value alphabet. A verb that reads a group's value, rewrites it and stores it
    /// back (INSPECT, STRING's receiver) stores through this, in the alphabet it read. <paramref name="dir"/> is the §2023:13.18.38.4 GR8 extent law of the store: receiving keeps
    /// GR8b's maximum length for a depending-inside table; sending splices over the current extent whatever the depending position, the store of a statement whose rules size the
    /// operand "as a sending data item" (INSPECT, §2023:14.9.22.4 GR1), so it writes back exactly as much as it read.</summary>
    public EmitStmt WriteGroupValue(Place group, EmitExpr value, string context, AccessDir dir = AccessDir.Receiving) => group switch
    {
        RedefViewPlace => Write(group, value),
        { Item.IsAsIfElementary: true } => ElementaryWrite(group, value, dir),
        OdoGroupPlace o when PlaceFacts.UsesCurrentExtent(o, dir) => ReceiveInto(o, value, fromFile: false),
        _ => WriteGroupImage(group, value, context),
    };

    /// <summary>The store of a bit or national GROUP's VALUE, the receiving twin of <see cref="ElementaryAs"/>. A bit group receiving as "an elementary data item of usage bit …
    /// described with PICTURE 1(m)" (§2023:13.18.29.4 GR1b) takes its boolean positions through the struct's <c>FromBits</c>, a national group (GR2b) its national positions through
    /// <c>FromNat</c>, each called on the receiving accessor of a dynamic-table element (§2023:8.5.1.9.3); a REDEFINES view takes them through its window's store. When the group
    /// uses its current extent in direction <paramref name="dir"/> (§2023:13.18.38.4 GR8a, data-name-1 outside the group) only the current extent is stored, spliced over the
    /// inner's positions, a bit splice padding boolean zero; else (GR8b) the maximum length.</summary>
    private EmitStmt ElementaryWrite(Place group, EmitExpr value, AccessDir dir) => group switch
    {
        RedefViewPlace v => WriteView(v, value),
        OdoGroupPlace o when PlaceFacts.UsesCurrentExtent(o, dir) => ElementaryWrite(o.Inner, _b.Call(WindowInto, null, GroupPositions(o.Inner, AccessDir.Receiving),
            _b.Constant(Int, 1), CurrentPositions(o), value, _b.Constant(Char, o.Item.GroupUsage is GroupUsage.Bit ? '0' : ' ')), AccessDir.Receiving),
        OdoGroupPlace o => Tested(o, ElementaryWrite(o.Inner, value, AccessDir.Receiving)),
        MemberPlace m => _b.Do(StructCall(m.Path, AccessDir.Sending, StoreMember(group.Item), value)),
        DynTablePlace d => AfterValue(d, value, held => _b.Do(StructCall(d.Path, AccessDir.Receiving, StoreMember(group.Item), held))),
        _ => throw new InvalidOperationException($"a store of the value of a bit or national {group.GetType().Name}, which no bit or national group is"),
    };

    /// <summary>The struct member that stores a bit or national group's value.</summary>
    private static Func<ModuleType, MethodRef> StoreMember(DataItem group) =>
        group.GroupUsage is GroupUsage.Bit ? RecordStructMembers.FromBits : RecordStructMembers.FromNat;

    /// <summary>The struct member that answers a bit or national group's value.</summary>
    private static Func<ModuleType, MethodRef> ChannelMember(DataItem group) =>
        group.GroupUsage is GroupUsage.Bit ? RecordStructMembers.AsBits : RecordStructMembers.AsNat;

    /// <summary>The one store of a character image into a GROUP receiver (§2023:14.9.25.4 GR4: a group receiver is "filled without consideration for the individual elementary or
    /// group items", no conversion): the generated <c>FromImage</c> distributes the image into the leaves, on the receiving accessor of a dynamic-table element (§2023:8.5.1.9.3). A
    /// REDEFINES view's storage image is its window (a national group view's byte window; a bit group view's packed bits unpacked to its m boolean positions first,
    /// §2023:13.18.60.4 GR5); a level-66 alias and the DEBUG-ITEM register distribute it through their own stores. An occurs-depending group with data-name-1 outside takes only
    /// its current extent (§2023:13.18.38.4 GR8a, <see cref="ReceiveInto"/>), with data-name-1 inside the maximum length (GR8b). A group with no image is the Tier-C island, a
    /// statement that fails loud naming the item and <paramref name="context"/>. <paramref name="fromFile"/> says that a file may have carried the image, so the positions of a
    /// pointer or message-tag leaf hold its TOKEN and the group is asked for <see cref="Place.RecordImageCapable"/>: a file record area, and the receiver of a group MOVE, whose
    /// only sender without the receiver's type is the record a READ INTO implies (<see cref="DataItem.IsImpliedRecord"/>).</summary>
    public EmitStmt WriteGroupImage(Place group, EmitExpr image, string context = "whole-group image of", bool fromFile = false) => group switch
    {
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => AfterValue(v, image, value => WindowWrite(v, value)),
        RedefViewPlace { Coding: BitWindow bits, ViewItem.IsGroup: true } v => Write(v, _b.Call(RuntimeRefs.CobolBits.Unpack, null, image, _b.Constant(Int, bits.Bits))),
        // a level-66 alias is an alphanumeric group over the storage it spans (§2023:13.18.45.4 GR2): its group image is its value, distributed into its leaves
        RenamesPlace n => WriteRenames(n, image),
        RedefViewPlace or DebugRegisterPlace => Write(group, image),
        _ when !(fromFile ? group.RecordImageCapable : group.ImageCapable) => LoudStatement(ImagelessGroup.Reason(group.Item, context)),
        OdoGroupPlace o when PlaceFacts.UsesCurrentExtent(o, AccessDir.Receiving) => ReceiveInto(o, image, fromFile),
        OdoGroupPlace o => Tested(o, WriteGroupImage(o.Inner, image, context, fromFile)),
        MemberPlace m => _b.Do(StructCall(m.Path, AccessDir.Sending, RecordStructMembers.FromImage, image)),
        DynTablePlace d => AfterValue(d, image, value => _b.Do(StructCall(d.Path, AccessDir.Receiving, RecordStructMembers.FromImage, value))),
        _ => throw new InvalidOperationException($"PlaceTree.WriteGroupImage has no arm for a {group.GetType().Name}"),
    };

    /// <summary>A receiving store of a whole occurs-depending group with data-name-1 inside it (§2023:13.18.38.4 GR8 b), after the test GR7 asks of every reference to the
    /// group: the store itself reads no count (<see cref="OdoGroupPlace.TestedWhenReceived"/>).</summary>
    private EmitStmt Tested(OdoGroupPlace o, EmitStmt store) => ReceivingTest(o) is { } test ? _b.Block(test, store) : store;

    /// <summary>The test of data-name-1 a reference to <paramref name="receiver"/> as a receiving operand makes when its store reads no count; null when there is none.</summary>
    public EmitStmt? ReceivingTest(Place receiver) => receiver is OdoGroupPlace { TestedWhenReceived: true } o ? _b.Do(BoundsTest(o)) : null;

    /// <summary>A receiving store over an occurs-depending group's current extent (§2023:13.18.38.4 GR8a, data-name-1 outside): the stored prefix spliced over the live image, the
    /// positions past the count unmodified. A zero extent is a no-op store, never a reference-modification violation: the window is the compiler's, not a reference modification
    /// the program wrote (<c>CobolString.WindowInto</c>).</summary>
    private EmitStmt ReceiveInto(OdoGroupPlace o, EmitExpr image, bool fromFile) =>
        ImageIsWindow(o.Inner) ? AfterValue(o.Inner, image, value => WindowWrite((RedefViewPlace)o.Inner, CurrentChars(o), value, recordReceipt: true))
        : WriteGroupImage(o.Inner, _b.Call(WindowInto, null, GroupImage(o.Inner, transfer: fromFile), _b.Constant(Int, 1), CurrentChars(o), image, _b.Constant(Char, ' ')),
            "occurs-depending group receive", fromFile);

    /// <summary>The full-image store into a group at a storage boundary (a FILE STATUS group, a file record area, an activation's copy-in and copy-out), never the
    /// §2023:13.18.38.4 GR8 slice: an occurs-depending group's inner takes the whole image; every other group is <see cref="WriteGroupImage"/>'s.</summary>
    public EmitStmt WriteFullGroupImage(Place group, EmitExpr image, string context = "whole-group image of") =>
        group is OdoGroupPlace o ? WriteFullGroupImage(o.Inner, image, context) : WriteGroupImage(group, image, context);

    /// <summary>The full-image store of a file record area. An occurs-depending record's inner takes the whole image; every other record is
    /// <see cref="WriteGroupImage"/>'s, whose pointer and message-tag leaves decode the tokens the file carried.</summary>
    public EmitStmt WriteRecordAreaImage(Place record, EmitExpr image, string context = "whole-group image of") =>
        record is OdoGroupPlace o ? WriteRecordAreaImage(o.Inner, image, context) : WriteGroupImage(record, image, context, fromFile: true);

    /// <summary>The storage image of a place: the bytes an item occupies, one character per byte, each shape through the mechanism that defines its storage
    /// (CONVERT's ANY source, §2023:15.19.3 AR7, and every record-area image). A reference-modified slice is its characters (§2023:8.4.3.3.4 GR6), a national slice's as UTF-16BE pairs
    /// and a usage-bit slice's packed (GR5a gives it bit positions, and §2023:15.19.4 RV2 pads the last byte with zero bits). A group is its sending image
    /// (<see cref="SendingGroupImage"/>: an occurs-depending group's current extent, §2023:13.18.38.4 GR8), or under a one-way <paramref name="transfer"/> a variable-length group's
    /// current-extent image (<see cref="CurrentImage"/>, §2023:8.5.1.11.2). An elementary item is its characters serialized by its usage: a usage-bit item's boolean positions packed
    /// (<c>CobolBits.Pack</c>), a usage-national item's characters as UTF-16BE pairs (<c>NationalImage.Bytes</c>, docs/conformance D-N1), a numeric item held as its image that
    /// image, a native numeric item the bytes its byte form gives its carrier (<see cref="NumValue.ImageOfCarrier"/>: zoned digits, radix-2, BCD, the IEEE interchange forms). An item
    /// with no storage image (a pointer or an object reference) is the Tier-C island, a value that fails loud naming the item and <paramref name="context"/>.</summary>
    public EmitExpr StorageImage(Place p, bool transfer, string context = "raw-storage image (CONVERT ANY) of")
    {
        if (p is RefModPlace slice)
        {
            return slice.Inner.Item.OperandPic is { BytesPerPosition: > 1 } ? _b.Call(RuntimeRefs.NationalImage.Bytes, null, Read(p))
                : slice.Inner.Item.OperandPic is { Category: PicCategory.Boolean, Usage: Usage.Bit } ? _b.Call(RuntimeRefs.CobolBits.Pack_String, null, Read(p))
                : Read(p);
        }
        if (p.Item.IsGroup)
            return transfer && PlaceFacts.IsVarGroupOperand(p) ? CurrentImage(p, transfer: true, context) : SendingGroupImage(p, transfer, context);
        EmitExpr? characters = p.Item.Pic switch
        {
            { Category: PicCategory.National } => Read(p),
            { Category: PicCategory.Boolean, Usage: Usage.Bit } when p.Item.IsDynamicLength => _b.Call(RuntimeRefs.CobolBits.Pack_String, null, Read(p)),
            { Category: PicCategory.Boolean, Usage: Usage.Bit } pic => _b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null, Read(p), _b.Constant(Int, pic.Length)),
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.Boolean } => Read(p),
            // a numeric item held as its image already holds its storage bytes, whatever their byte form; this arm precedes the native one, so a windowed float is its window
            { Category: PicCategory.Numeric } when p.Item.StoreAsImage => Read(p),
            { HasImageByteForm: true } => NumValue.ImageOfCarrier(_b, Read(p), p.Item, Profile(p.Item)),
            // a pointer or an object reference has no storage image
            _ => null,
        };
        if (characters is null) return Loud(Text, ImagelessGroup.Reason(p.Item, context));
        return p.Item.Pic is { Usage: Usage.National } ? _b.Call(RuntimeRefs.NationalImage.Bytes, null, characters) : characters;
    }

    /// <summary>The bytes the elementary numeric item <paramref name="item"/> occupies, encoded from its read through its own profile: the
    /// <see cref="NumericImagePlace"/> arm (<c>NumericImage.FormatImage</c>, <c>NumValue.ImageOfCarrier</c>). A native floating-point carrier takes its IEEE lane
    /// (<c>NumericImage.FormatImageSingle</c> of the value cast to <c>float</c>, <c>NumericImage.FormatImageFloat</c>); every other read takes the <c>NumericImage.FormatImage</c>
    /// overload C# binds for its type, a <c>long</c> through <c>Int128</c>'s implicit widening (an argument is not a typed target) and an image-stored item's string as
    /// it is.</summary>
    private EmitExpr NumericImage(Place item)
    {
        var value = Read(item);
        // LINAGE-COUNTER is described by no entry, so no class declares a profile of it: its characters are its value's digits, zero-filled to the
        // digit count of the page size (§2023:8.4.3.14.4 GR1), as the register written without a modifier shows them.
        if (item is LinageCounterPlace)
            return _b.Call(RuntimeRefs.ZonedImage.FormatUnsignedDisplay, null, new NumNodes(_b).W(value), _b.Constant(Int, item.Item.Pic!.Digits));
        var profile = Profile(item.Item);
        if (item.Item is { Pic.IsFloat: true, StoreAsImage: false } floating)
            return floating.Pic!.IsSingle
                ? _b.Call(RuntimeRefs.NumericImage.FormatImageSingle, null, _b.Convert(value, new PrimitiveType(Primitive.Single), ConversionKind.Identity), profile)
                : _b.Call(RuntimeRefs.NumericImage.FormatImageFloat, null, value, profile);
        return value.Type switch
        {
            PrimitiveType { Kind: Primitive.String } => _b.Call(RuntimeRefs.NumericImage.FormatImage_String_RefNumProfile, null, value, profile),
            PrimitiveType { Kind: Primitive.Int64 } => _b.Call(RuntimeRefs.NumericImage.FormatImage_Int128_RefNumProfile, null,
                _b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64), profile),
            PrimitiveType { Kind: Primitive.Int128 } => _b.Call(RuntimeRefs.NumericImage.FormatImage_Int128_RefNumProfile, null, value, profile),
            PrimitiveType { Kind: Primitive.UInt64 } => _b.Call(RuntimeRefs.NumericImage.FormatImage_UInt64_RefNumProfile, null, value, profile),
            PrimitiveType { Kind: Primitive.UInt128 } => _b.Call(RuntimeRefs.NumericImage.FormatImage_UInt128_RefNumProfile, null, value, profile),
            // a partial function over the open EmitType: a numeric read of any other type (a decimal, a cell) has no image overload
            _ => throw Unbuilt($"the image of a numeric item read as a {EmitTypeText.Format(value.Type)}"),
        };
    }

    /// <summary>The value the elementary numeric item <paramref name="item"/> takes from the bytes <paramref name="image"/>: the
    /// <see cref="NumericImagePlace"/> arm. A native floating-point carrier is <see cref="FloatOfImage"/>'s IEEE decode; every other item is
    /// <c>NumericImage.StoreImage(image, profile, current)</c>, the overload of its read's own type, its current value being the overload's witness.</summary>
    private EmitExpr CarrierOfNumericImage(Place item, EmitExpr image)
    {
        if (item.Item is { Pic.IsFloat: true, StoreAsImage: false }) return FloatOfImage(image, item.Item);
        var current = Read(item);
        var store = current.Type switch
        {
            PrimitiveType { Kind: Primitive.String } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_String,
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_Int64,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_Int128,
            PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_UInt64,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.NumericImage.StoreImage_String_RefNumProfile_UInt128,
            // a partial function over the open EmitType: a numeric read of any other type (a decimal, a cell) has no image overload
            _ => throw Unbuilt($"the store of an image into a numeric item read as a {EmitTypeText.Format(current.Type)}"),
        };
        return _b.Call(store, null, image, Profile(item.Item), current);
    }

    /// <summary>The one IEEE decode of a floating-point item's native carrier from its storage image: <c>NumericImage.ParseImageSingle</c>
    /// or <c>ParseImageFloat</c> through the item's own profile on its binary32 or binary64 lane, cast to the carrier (conv.r4 or conv.r8, as C# emits for an identity
    /// cast). <c>NumValue.CarrierOfImage</c> and <see cref="CarrierOfNumericImage"/> ask it.</summary>
    internal EmitExpr FloatOfImage(EmitExpr image, DataItem item) =>
        _b.Convert(_b.Call(item.Pic!.IsSingle ? RuntimeRefs.NumericImage.ParseImageSingle : RuntimeRefs.NumericImage.ParseImageFloat, null, image, Profile(item)),
            CarrierTypes.Of(item.Carrier), ConversionKind.Identity);

    /// <summary>A call of the record struct's member <paramref name="member"/> on the place <paramref name="path"/> designates in direction <paramref name="dir"/>.</summary>
    private Call StructCall(AccessPath path, AccessDir dir, Func<ModuleType, MethodRef> member, params EmitExpr[] args)
    {
        var place = PathPlace(path, dir);
        if (place.Type is not ModuleType structType) throw new InvalidOperationException($"a group's path designates a {EmitTypeText.Format(place.Type)}, not a record struct");
        return _b.Call(member(structType), _b.AddressOf(place), [.. args]);
    }

    // ── positions ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>The <c>long</c> <paramref name="p"/> computes: <see cref="PositionOf"/>'s value converted from the runtime's <c>Occurrence</c> where it has that type (a debugging section's DEBUG-SUB-n, which the runtime takes as <c>long</c>s).</summary>
    public EmitExpr PositionAsLong(Position p) => ToLong(PositionOf(p));

    /// <summary>The tree of <paramref name="p"/>: a <c>long</c>, or an <see cref="Occurrence"/> where the position is a numeric item read through its profile or an integer past
    /// <c>long</c> (kept an occurrence so the diagnostic carries its exact value).</summary>
    public EmitExpr PositionOf(Position p) => p switch
    {
        PositionConstant c => LongConstant(c.Value),
        PositionWideConstant w => _b.Call(OccurrenceOfLiteral, null, _b.Constant(new PrimitiveType(Primitive.String), w.Value.ToString())),
        PositionIndexCell ix => _b.Load(IndexCellPlace(ix.Index)),
        PositionItemRead r => PositionOfItem(Value(Walk(r.Path, AccessDir.Sending)), r.Item, r.Form),
        PositionLocal l => LocalPosition(l),
        PositionLocalElement e => _b.Load(_b.ElementAt(_b.Load(VariableAt(e.Vector.Local)), _b.Constant(Int, e.Index))),
        PositionBinary b => Arithmetic(Operator(b.Op), PositionOf(b.Left), PositionOf(b.Right)),
        PositionNegate n => _b.Unary(UnaryOp.Negate, ToLong(PositionOf(n.Operand))),
        // A written parenthesis keeps the source's order of evaluation: the tree states the structure, and the printer parenthesizes where the structure needs it.
        PositionGroup g => PositionOf(g.Inner),
        PositionLiteralExpression e => PositionOf(e.Value),
        // a clause operand's subscript whose steps run each time its clause reads it: the call of the member that runs them (ClauseSubscriptMembers)
        PositionEvaluated e => EvaluatedPosition?.Invoke(e)
            ?? throw new UnbuiltPlaceException("a clause operand's evaluated subscript where no member can evaluate it"),
        // origin + Σ (index − 1) × stride, outermost level first: the one form of a computed address, each operation promoted as
        // C# promotes it (an int loop counter's term stays an int until it meets a long)
        PositionOffset o => o.Terms.Aggregate(PositionOf(o.Origin), (at, t) => Arithmetic(BinaryOp.Add, at, TermDisplacement(t))),
        // a pointer's displacement is its long offset into the cell storage it addresses (CobolPtr.OffsetOf)
        PositionPointerOffset ptr => _b.Call(RuntimeRefs.CobolPtr.OffsetOf, null, Pointer(ptr.PointerField)),
        // the component ordinal base is the runtime's int: it stays an int where it meets an int (Arithmetic), as C# promotes it
        PositionPointerDynBase ptr => _b.Call(RuntimeRefs.CobolPtr.DynBaseOf, null, Pointer(ptr.PointerField)),
    };

    /// <summary>The tree of <paramref name="p"/> as a <c>long</c>: an <see cref="Occurrence"/> position goes through its implicit conversion, as a numeric value reads it.</summary>
    public EmitExpr LongPositionOf(Position p) => ToLong(PositionOf(p));

    /// <summary>A subscript term's displacement, (index − 1) × stride, its one-based index tested where the term locates a table element by arithmetic against the range its bound carries (§2023:8.4.2.3.4 GR2,
    /// and for an occurs-depending level §2023:13.18.38.4 GR7's data-name-1 test): <c>CobolTable.Displacement</c>, the window's twin of the <c>CobolTable.At</c> a table step
    /// calls.</summary>
    private EmitExpr TermDisplacement(OffsetTerm t) => t.Bound switch
    {
        null => Arithmetic(BinaryOp.Multiply, Arithmetic(BinaryOp.Subtract, PositionOf(t.Index), LongConstant(1)), LongConstant(t.Stride)),
        { Odo: null } b => _b.Call(Displacement, null, ToOccurrence(PositionOf(t.Index)), LongConstant(b.Highest), LongConstant(t.Stride)),
        { Odo: { } odo } b => _b.Call(DisplacementOdo, null, ToOccurrence(PositionOf(t.Index)), LongConstant(b.Highest), LongConstant(t.Stride),
            ToOccurrence(CountRead(odo.Depending)), _b.Constant(Int, odo.MinOccurs), _b.Constant(Int, odo.MaxOccurs)),
    };

    /// <summary>The number of occurrences a table holds now, as a <c>long</c>. A fixed table's OCCURS integer; an occurs-depending
    /// table's extent, the DEPENDING ON item clamped to [integer-1, integer-2] (§2023:13.18.38.4 GR7, <c>CobolTable.OdoExtent</c> over a unit element); a dynamic-capacity table's
    /// current capacity (§2023:8.5.1.9.1, the table's <c>Capacity</c>); a report writer's DEPENDING level's repetition count (§2023:13.18.38.4 GR13, <c>CobolReport.DependingCount</c>).</summary>
    public EmitExpr OccurrenceCount(AllCount count) => count switch
    {
        AllCount.Fixed f => LongConstant(f.Occurs),
        AllCount.Odo o => _b.Convert(_b.Call(OdoExtent, null, ToOccurrence(CountRead(o.Depending)), _b.Constant(Int, o.MinOccurs), _b.Constant(Int, o.MaxOccurs),
            _b.Constant(Int, 0), _b.Constant(Int, 1)), Long, ConversionKind.NumericWiden),
        AllCount.Capacity cap => Capacity(Walk(cap.Register.Table, AccessDir.Sending)),
        AllCount.ReportDepending d => _b.Convert(ReportDependingCount(d), Long, ConversionKind.NumericWiden),
    };

    /// <summary>A report writer's DEPENDING level's repetition count as the <c>int</c> <c>CobolReport.DependingCount</c> answers (§2023:13.18.38.4 GR13: data-name-1 inside
    /// [integer-1, integer-2 - 1], else integer-2; never clamped, never EC-BOUND-ODO), the one reader the report section's presence tests and a table(ALL) argument share.</summary>
    public EmitExpr ReportDependingCount(AllCount.ReportDepending d) =>
        _b.Call(RuntimeRefs.CobolReport.DependingCount, null, _b.Call(Position32, null, WideOf(CountRead(d.Depending))), _b.Constant(Int, d.MinOccurs), _b.Constant(Int, d.MaxOccurs));

    private EmitExpr Capacity(Access table) => _b.Call(Instance(DynTableCapacity, (GenericInstance)StorageTypes.Of(table.Type)), Loaded(table));

    /// <summary>A compile-time position: an <c>int</c> constant widened where it fits (it prints as bare digits), else a <c>long</c> constant.</summary>
    private EmitExpr LongConstant(long value) => value is >= int.MinValue and <= int.MaxValue
        ? _b.Convert(_b.Constant(Int, (int)value), Long, ConversionKind.NumericWiden)
        : _b.Constant(Long, value);

    /// <summary>The <c>long</c> occurrence-number cell of an index-name (§2023:3.5: an index is its 1-based occurrence number), as a place: the field a position reads
    /// (<see cref="PositionIndexCell"/>) and a SET of the index-name stores into; the cell of an OO method's own table is a local of the method (<see cref="MethodIndexCell"/>).
    /// A reference that identifies no declaration is reported when it is bound, so none reaches the lowering.</summary>
    public EmitPlace IndexCellPlace(IndexDeclaration? index) =>
        index is null ? throw new InvalidOperationException("an index-name reference that identifies no declaration reached the lowering")
        : MethodIndexCell(index) ?? Member(index.Cell, Long);

    /// <summary>The member <paramref name="name"/> of the program class, of type <paramref name="type"/>, as a place: a static field on the class, an instance field on
    /// <c>this</c>, or the variable a by-reference bridge returns, as the class declares it.</summary>
    public EmitPlace MemberPlace(string name, EmitType type) => Member(name, type);

    private EmitExpr LocalPosition(PositionLocal l)
    {
        var local = l.Local is IdentifyingLocal identifying
            ? _b.Store(_b.LocalAt(Local(identifying.Into)), PositionOf(identifying.Fragment))
            : (EmitExpr)_b.Load(VariableAt(l.Local));
        if (!l.AsLong) return local;
        // a VALIDATE VARYING counter is an Int128 (§2023:13.18.64.4 GR1), which converts through its explicit operator, as the (long) cast calls it
        return local.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => local,
            PrimitiveType { Kind: Primitive.Int128 } => _b.Convert(local, Long, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
            _ => _b.Convert(local, Long, ConversionKind.NumericWiden),
        };
    }

    /// <summary>C#'s binary numeric promotion of two positions (ECMA-334 clause 12.4.7.3): two <c>int</c> operands (a component ordinal base, a leaf walk's loop counter, a constant) add as <c>int</c>, any other pair
    /// as <c>long</c>, as C#'s implicit conversions choose. A constant is written as a <c>long</c> (<see cref="LongConstant"/>), so it narrows back where the other operand is an <c>int</c>.</summary>
    private EmitExpr Arithmetic(BinaryOp op, EmitExpr left, EmitExpr right)
    {
        if (IntOf(left) is { } l && IntOf(right) is { } r) return _b.Binary(op, l, r);
        return _b.Binary(op, ToLong(left), ToLong(right));
    }

    private static bool IsInt(EmitExpr e) => EmitTypeText.Is(e.Type, Primitive.Int32);

    /// <summary>The <c>int</c> <paramref name="e"/> is: itself, or the <c>int</c> constant a <see cref="LongConstant"/> widened; else null.</summary>
    private static EmitExpr? IntOf(EmitExpr e) => IsInt(e) ? e
        : e is Conversion { Kind: ConversionKind.NumericWiden, Operand: Constant { Type: PrimitiveType { Kind: Primitive.Int32 } } constant } ? constant : null;

    private static BinaryOp Operator(PositionOperator op) => op switch
    {
        PositionOperator.Add => BinaryOp.Add,
        PositionOperator.Subtract => BinaryOp.Subtract,
        PositionOperator.Multiply => BinaryOp.Multiply,
        _ => throw new InvalidOperationException($"PlaceTree has no operator for {op}"),
    };

    /// <summary>The carrier kinds <c>CobolPosition&lt;TUse&gt;.Read(x, profile)</c> declares a parameter for (<see cref="PositionRead"/>'s arms): a numeric item admitted as a
    /// direct position read (<c>PositionBinder.HasDirectRead</c>) is read through its own carrier, so the set is exactly the overloads the runtime declares
    /// (<c>PositionCarrierOverloadDriftTests</c> holds both directions).</summary>
    internal static readonly System.Collections.Frozen.FrozenSet<CarrierKind> PositionReadCarriers = System.Collections.Frozen.FrozenSet.Create(
        CarrierKind.Int64, CarrierKind.String, CarrierKind.Int128, CarrierKind.UInt64, CarrierKind.UInt128);

    /// <summary>The carrier kinds <c>CobolPosition.Digits(x)</c> declares a parameter for (<see cref="PositionOfItem"/>'s digits arm): a NON-numeric position operand, which
    /// only <c>--permissive</c> admits (COBOL0844), held to the runtime overloads by the same drift test.</summary>
    internal static readonly System.Collections.Frozen.FrozenSet<CarrierKind> PositionDigitsCarriers = System.Collections.Frozen.FrozenSet.Create(CarrierKind.Int64, CarrierKind.String);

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

    /// <summary>A numeric item <paramref name="value"/> read as a position through its own profile (§2023:14.6.13.2 GR2), or by its digits.</summary>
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
        return _b.Call(read, null, value, Profile(item));
    }

    /// <summary>The numeric profile of <paramref name="item"/> (the static <c>NumProfile</c> field named <c>_P_n</c>), passed by <c>in</c> reference as every runtime
    /// member that takes a profile declares it, named by the program class that declares it: the unit's own, or for a GLOBAL item of a containing program
    /// (§2023:13.18.27.4 GR2) the container's. A profile no class of the unit's chain
    /// declares (an item outside the program's data) is refused (<see cref="UnbuiltPlaceException"/>).</summary>
    public EmitExpr Profile(DataItem item) => _b.AddressOf(ProfileField(item), EmitRefKind.In);

    /// <summary><see cref="Profile(DataItem)"/> stamped with <paramref name="family"/>: the profile a node built by another builder names (a seed's, <c>SeedNodes</c>; the shared
    /// numeric builder's, <c>NumericRenderer.UnitProfile</c>), standing in that builder's family.</summary>
    public EmitExpr Profile(DataItem item, EmitFamily family)
    {
        using (_b.Family(family))
            return Profile(item);
    }

    /// <summary>The numeric profile of <paramref name="item"/> as a value, for the runtime members that hold it by value: a SORT or MERGE key descriptor
    /// (<c>CobolSort.Key</c>, whose numeric key decodes through it) and the activation boundary's adoption and RETURNING delivery (<c>CobolArgAdapt</c>).</summary>
    public EmitExpr ProfileValue(DataItem item) => _b.Load(ProfileField(item));

    private EmitPlace ProfileField(DataItem item) => _profileOwner(item.ProfileName) is { } owner
        ? _b.FieldAt(null, new FieldRef(owner == _self.QualifiedName ? _self : new ModuleType(owner), item.ProfileName, NumProfileType, true))
        : throw Unbuilt($"the profile of {item.CobolName}, which no program class of the unit's containment chain declares");

    /// <summary><see cref="Profile(DataItem)"/> of <paramref name="item"/>, or false for a profile the class does not declare (<see cref="TryRead"/>).</summary>
    public bool TryProfile(DataItem item, [NotNullWhen(true)] out EmitExpr? profile)
    {
        try { profile = Profile(item); return true; }
        catch (UnbuiltPlaceException) { profile = null; return false; }
    }

    private EmitExpr ToOccurrence(EmitExpr e) =>
        EmitTypeText.Same(e.Type, OccurrenceType) ? e : _b.Convert(ToLong(e), OccurrenceType, ConversionKind.UserDefined, false, OccurrenceOfLong);

    /// <summary><paramref name="e"/>, a position or a count, as a <c>long</c>: an <see cref="Occurrence"/> through its implicit conversion and an <c>int</c> widened, as a <c>(long)</c>
    /// cast converts them; a <c>long</c> as it is.</summary>
    public EmitExpr LongOf(EmitExpr e) => ToLong(e);

    /// <summary><paramref name="e"/>, a position or a count, as the <c>Int128</c> <c>CobolNum.Position32</c> takes: an <see cref="Occurrence"/> through its own implicit conversion to
    /// <c>Int128</c>, any other through its <c>long</c> and <c>Int128</c>'s implicit conversion, as C# chooses the conversion of the argument.</summary>
    private EmitExpr WideOf(EmitExpr e) => EmitTypeText.Same(e.Type, OccurrenceType)
        ? _b.Convert(e, Wide, ConversionKind.UserDefined, false, WideOfOccurrence)
        : _b.Convert(ToLong(e), Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64);

    private EmitExpr ToLong(EmitExpr e) =>
        EmitTypeText.Same(e.Type, OccurrenceType) ? _b.Convert(e, Long, ConversionKind.UserDefined, false, LongOfOccurrence)
        : IsInt(e) ? _b.Convert(e, Long, ConversionKind.NumericWiden) : e;
}
