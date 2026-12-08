// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE PUBLISHED RECORD STRUCT (DESIGN-external-repository §4.3, the host-type table's group rows; kb/Work PB2099): the
/// .NET type a host entry presents for a GROUP formal or RETURNING item, rendered from the formal's DESCRIPTION. One
/// property per named subordinate in its host type (<see cref="HostSurface.TypeOf"/>), a nested record struct per
/// subordinate group, an array for OCCURS; a REDEFINES subordinate is not a member (the record is the first description;
/// its other views are the image's), and FILLER is no member either.
/// <para>⛔ <b>THE GEOMETRY IS THE STORAGE LAYOUT'S, NEVER RE-DERIVED.</b> Every member's place in the record image is
/// <see cref="BitLayout.ChildStarts"/>, the one §2023:8.5.1.6.3 placement walk — in BITS, so a USAGE BIT member that shares a
/// byte is placed exactly as the program places it, and a REDEFINES view starts at its target — which is also the walk
/// the binder's class offsets (a group FORMAL is an area, read through windows) and the record-struct image codec (a
/// RETURNING group is a record struct) are laid out by; an occurrence's stride is <see cref="BitLayout.StrideBits"/>, the
/// one subscript stride. A group formal has no internal record struct whose member walk the published struct could
/// share, so it is rendered here, from the description, over that geometry (DESIGN-external-repository §4.3).</para>
/// <para>⛔ <b>ITS DOOR RULES ARE THE ENTRY'S.</b> Composing the image lands every member through <c>HostLanding</c> exactly
/// as an elementary formal is landed (loss refused with the member named, null refused, an array of the wrong length
/// refused); decoding runs the one validity rule (<c>HostLanding.TryDecode</c>, the class test NUMERIC) on every numeric
/// member, and a record any member of which fails it is not decoded at all. Positions no member covers — FILLER, the tail
/// of a REDEFINES view longer than the first description — keep the content <c>FromImage</c> (or the entry's write-back)
/// read, so an image round-trips; a record the host constructs holds spaces there (the content of a group MOVE SPACES).</para>
/// </summary>
/// <param name="b">The host entry's builder: the record is a <see cref="TypeDecl"/> nested in the entry class (kb/Work PB6912).</param>
/// <param name="hostClass">The entry class the records nest in, and whose static fields hold the members' profiles.</param>
/// <param name="profileOf">The entry class's static <c>NumProfile</c> field of a numeric member (the entry owns the
/// fields, so the elementary formals and the record members share one declaration list).</param>
internal sealed class PublishedRecordEmitter(EmitBuilder b, string hostClass, Func<DataItem, string> profileOf)
{
    /// <summary>Whether a host entry publishes a record for <paramref name="group"/>. A fixed group always: an OCCURS
    /// DEPENDING ON table is held (its storage is the maximum allocation, ISO §2023:8.5.1.8, the image the CALL lane's text
    /// crossing carries), and so is a pointer or object reference (its managed slot, <see cref="HoldsSlots"/>). A
    /// VARIABLE-LENGTH group (<see cref="HoldsComponents"/>) whenever the CALL lane carries it — its current extent
    /// composes (<see cref="DataItem.CurrentExtentTransferImageCapable"/>: the current-extent member law with a reference
    /// leaf a fixed placeholder; for a group holding no reference it is the §2023:8.5.1.12 carrier's own
    /// <see cref="DataItem.CurrentExtentImageCapable"/>) — as the CALL lane's variable-length carrier (<c>CobolVarGroup</c>, <see cref="EmitVar"/>)
    /// or, when it also holds a pointer or object reference, as the CALL lane's cell AREA holding the references and the
    /// components together (<see cref="EmitArea"/>).
    /// <para>⛔ <b>THERE IS NO GR13 RESTRICTION LEFT</b> (kb/Work PB3273; ISO §2023:14.2.3 GR13) obliges the implementor to STATE
    /// restrictions, not to have one): a group holding BOTH a variable-length component and a pointer or object-reference
    /// member once published no entry, because the COBOL boundary had no crossing form for it (kb/Work PB3139 gave it one:
    /// <c>ActivationCrossing.LeafCarried</c>, <c>StorageCell.CopyArea</c>) and this emitter composed no such area. The record now
    /// builds the area itself — the description's own fresh cell (<c>DataEmitter.FreshArea</c>, so the tables it holds are
    /// the description's), the variable-length carrier distributed into it (<c>StorageCell.StoreVarGroupAt</c>), each
    /// reference in its managed slot (<c>__PutSlots</c>, a dynamic-capacity table's element cells included) — and reads it
    /// back by the same walk (<c>__TryGetArea</c>). <c>HostEntryShapeDriftTests</c> pins the entry.</para></summary>
    internal static bool Renders(DataItem group) =>
        group.IsGroup && DataItem.DescendantsOf(group).Where(Occupies).All(d => !d.IsAnyLength)
        && (!HoldsComponents(group) || group.CurrentExtentTransferImageCapable);

    /// <summary>Whether <paramref name="item"/> is or holds a §2023:8.5.1.12 VARIABLE-LENGTH COMPONENT — a dynamic-length
    /// elementary item or a dynamic-capacity table (<see cref="CellComponents"/>, the data model's one enumeration of
    /// them) — so a group of it crosses as the CALL lane's variable-length carrier, never as its image alone.</summary>
    internal static bool HoldsComponents(DataItem item) => CellComponents.PerOccurrence(item) > 0;

    /// <summary>The components of one occurrence of the record of <paramref name="group"/>, in ordinal order: the
    /// carrier's <c>Dynamic</c> list of a SCOPE (the published record, or one element of a dynamic-capacity table,
    /// whose element is a scope of its own), placed by the description's layout (<see cref="CellComponents.InLayout"/>:
    /// a RETURNING item has no storage class whose offsets <see cref="CellComponents.Of"/> could read).</summary>
    private static List<(DataItem Item, int At)> ComponentsOf(DataItem group) =>
        CellComponents.InLayout(group).Select(p => (p.Item, p.At)).ToList();

    /// <summary>The ordinal of <paramref name="member"/>'s first component within its group <paramref name="group"/>'s
    /// components: those of the storage children before it, each times its occurrences — the order
    /// <see cref="CellComponents.Of"/> numbers them in.</summary>
    private static int OrdinalWithin(DataItem group, DataItem member) =>
        RecordLayout.ItemSize(group.StorageChildren.TakeWhile(c => !ReferenceEquals(c, member))
            .Aggregate(0L, (sum, c) => RecordLayout.Plus(sum, RecordLayout.Times(CellComponents.PerOccurrence(c), c))));

    /// <summary>The minimum capacity of a dynamic-capacity table, integer-4 of its FROM phrase ("If integer-4 is absent,
    /// a value of zero is assumed for it", ISO §2023:13.18.38.4 GR16).</summary>
    private static int MinimumCapacity(DataItem table) => table.OccursSpec?.InitialCap ?? 0;

    /// <summary>Whether <paramref name="item"/> is or holds a member whose value rides a managed slot of its area rather
    /// than its bytes — a pointer or object reference (<see cref="SlotWindow.CarriedBySlot"/>, the data model's one
    /// test) — so a group of it crosses as the CALL lane's cell area (<c>__Area</c>), never as its image alone.</summary>
    internal static bool HoldsSlots(DataItem item) =>
        SlotWindow.CarriedBySlot(item) || DataItem.DescendantsOf(item).Any(SlotWindow.CarriedBySlot);

    /// <summary>The DEPENDING ON item of an OCCURS DEPENDING ON member <paramref name="table"/> whose count the record
    /// <paramref name="root"/> itself holds — data-name-1 inside the record, which §2023:13.18.38.3 SR20 places before the
    /// table — or null: a fixed table, or one whose data-name-1 is outside the record, whose property then holds the
    /// table's whole area, every occurrence the storage has (§2023:8.5.1.8; the image the boundary carries).</summary>
    private static DataItem? DependingInRecord(DataItem root, DataItem table) =>
        table.OccursSpec is { DependingOperand: not null, Depending: { } dep } && RelativeBits(root, dep) >= 0 ? dep : null;

    /// <summary>The bit offset of <paramref name="item"/> from the start of its ancestor <paramref name="ancestor"/>
    /// (0 for the ancestor itself), summed along the parent chain over the one placement walk
    /// (<see cref="BitLayout.StartBitWithin"/>); -1 when <paramref name="item"/> is not under it. Asked only of a
    /// DEPENDING ON item and of a group holding an OCCURS DEPENDING ON table, neither of which lies in a table
    /// (§2023:13.18.38.3 2) and 1) b)), so each is one place.</summary>
    private static int RelativeBits(DataItem ancestor, DataItem item)
    {
        int bits = 0;
        for (DataItem? d = item; d is not null; d = d.Parent)
        {
            if (ReferenceEquals(d, ancestor)) return bits;
            int at = d.Parent is null ? -1 : BitLayout.StartBitWithin(d.Parent, d);
            if (at < 0) return -1;
            bits += at;
        }
        return -1;
    }

    /// <summary>An entry that occupies storage of the record: a group or elementary item, never a condition-name or a
    /// RENAMES entry.</summary>
    private static bool Occupies(DataItem d) => d.Level is not (66 or 88) && (d.IsGroup || d.IsElementary);

    /// <summary>The record's members: its named, non-redefining subordinates, in source order.</summary>
    private static IEnumerable<DataItem> MembersOf(DataItem group) =>
        group.StorageChildren.Where(c => Occupies(c) && c.CobolName is not null);

    /// <summary>The width of the record's image in characters, one per byte of its storage.</summary>
    internal static int Width(DataItem group) => group.ByteWidth;

    /// <summary>One member as the struct presents it. <paramref name="Depending"/> is the DEPENDING ON item of an OCCURS
    /// DEPENDING ON table whose count the record holds (<see cref="DependingInRecord"/>): the array then has that many
    /// entries; every other fixed table's array has its <see cref="DataItem.Occurs"/> (the maximum, for a DEPENDING ON
    /// item outside the record), and a dynamic-capacity table's array has its current capacity.
    /// <paramref name="Ordinal"/> is its first component's ordinal within its record's components
    /// (<see cref="OrdinalWithin"/>).</summary>
    private sealed record Member(DataItem Item, string Name, HostType Type, ModuleType? Record, DataItem? Depending, int Ordinal)
    {
        public int Occurs => RecordLayout.DeclaredOccurrences(Item);
        public int Minimum => Depending is null ? Occurs : Item.OccursSpec!.Min;
        /// <summary>One value's type: the nested record's, or the host type's (<see cref="HostTreeType"/>).</summary>
        public EmitType Element => Record ?? HostTreeType(Type, Item).Type;
        /// <summary>An object reference, held as possibly null (its initial state is NULL, §2023:13.18.63.4 GR4).</summary>
        public bool Nullable => Record is null && HostTreeType(Type, Item).NullableReference;
        public bool IsTable => Occurs > 0 || Item.IsDynamicTable;
        /// <summary>The property's type: an array of the element (annotated possibly null for object references) for a table.</summary>
        public EmitType PropertyType => IsTable ? new ArrayType(Nullable ? new NullableType(Element) : Element) : Element;
        /// <summary>The element type an occurrence array is created and required with.</summary>
        public EmitType ArrayElement => Element;
        /// <summary>A dynamic-length item or a dynamic-capacity table: a component of the carrier, with no image.</summary>
        public bool IsComponent => CellComponents.IsComponent(Item);
        /// <summary>Is or holds a component (<see cref="HoldsComponents"/>).</summary>
        public bool Holds => HoldsComponents(Item);
    }

    // ── the record as emit-tree nodes (kb/Work PB6912 step 3: a TypeDecl record struct, nested in the host entry class) ─────────────────────────────────────

    private static readonly PrimitiveType Str = new(Primitive.String), Int = new(Primitive.Int32), Long = new(Primitive.Int64), Bool = new(Primitive.Boolean),
        Char = new(Primitive.Char), VoidT = new(Primitive.Void), Int128T = new(Primitive.Int128), UInt128T = new(Primitive.UInt128);
    private static readonly ArrayType CharArray = new(Char), StrArray = new(Str);
    private static readonly EmitType Cell = RuntimeRefs.Types.StorageCell, VarGroup = RuntimeRefs.Types.CobolVarGroup, Profile = RuntimeRefs.Types.NumProfile;
    /// <summary><c>CobolVarGroup[]?[]</c>: a carrier's element carriers, one array per component, null for a component that is no table of variable-length elements.</summary>
    private static readonly ArrayType ElementCarriers = new(new NullableType(new ArrayType(RuntimeRefs.Types.CobolVarGroup)));
    private static readonly EmitType FormatError = RuntimeRefs.Types.FormatException;
    private static readonly ByRefType FormatErrorRef = new(RuntimeRefs.Types.FormatException, EmitRefKind.Ref);
    private static readonly EmitType CellFactory = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.StorageCell]);
    private static readonly EmitType CellSpan = new GenericInstance(RuntimeRefs.Types.Span_1, [RuntimeRefs.Types.StorageCell]);
    private static readonly RuntimeType ArrayClass = new(new TypeRef("System.Runtime", "System", "Array", 0));
    /// <summary><c>Array.Length</c>, the property a pattern <c>{ Length: n }</c> over an array names.</summary>
    private static readonly PropertyRef ArrayLengthProperty = new(ArrayClass, "Length", Int, new MethodRef(ArrayClass, "get_Length", [], Int, false, 0, MethodRole.Getter, [], false), null, false);

    /// <summary>⛔ THE MEMBERS ONE PUBLISHED RECORD DECLARES, BY IDENTITY: the record emitter declares them and the host entry's <c>Call</c> calls them, so the two name one
    /// signature (rule B1 holds a call to the declaration).</summary>
    internal sealed record RecordMethods(ModuleType Self)
    {
        public CtorRef New => new(Self, []);
        public MethodRef Land => new(Self, "__Land", [Str, Str], Str, false, 0, MethodRole.Ordinary, [new ParameterDefault(1, "__path", "")], false);
        public MethodRef Put => new(Self, "__Put", [CharArray, Int, Str, Str], VoidT, false, 0);
        public MethodRef PutSlots(bool variable) => new(Self, "__PutSlots", variable ? [Cell, Int, Int] : [Cell, Int], VoidT, false, 0);
        public MethodRef TryGet => new(Self, "__TryGet", [Str, Cell, Int, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
        public MethodRef TryGetCarrier => new(Self, "__TryGet", [VarGroup, Cell, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
        public MethodRef TryGetDyn => new(Self, "__TryGetDyn", [VarGroup, Cell, Int, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Ref)], Bool, true, 0);
        public MethodRef PutDyn => new(Self, "__PutDyn", [StrArray, ElementCarriers, Int, Str, Str], VoidT, false, 0);
        public MethodRef Var => new(Self, "__Var", [Str, Str], VarGroup, false, 0, MethodRole.Ordinary, [new ParameterDefault(1, "__path", "")], false);
        public MethodRef Area(bool variable) => new(Self, "__Area", variable ? [Str, CellFactory] : [Str], Cell, false, 0);
        public MethodRef TryGetArea => new(Self, "__TryGetArea", [Cell, Str, FormatErrorRef, new ByRefType(Self, EmitRefKind.Out)], Bool, true, 0);
        public MethodRef Getter(string property, EmitType type) => new(Self, "get_" + property, [], type, false, 0, MethodRole.Getter, [], false);
        public MethodRef Setter(string property, EmitType type) => new(Self, "set_" + property, [type], VoidT, false, 0, MethodRole.Setter, [], false);
        public FieldRef Image => new(Self, "__image", Str, false);
        public FieldRef Carrier => new(Self, "__var", VarGroup, false);
    }

    /// <summary>The tree type a host value of <paramref name="type"/> has, and whether it is a reference annotated possibly null (an object reference, whose NULL is its
    /// initial state, §2023:13.18.63.4 GR4): the host-type table of DESIGN-external-repository §4.3, by the binder's <see cref="HostSurface"/>. A group's is its published record's,
    /// which its caller names.</summary>
    internal static (EmitType Type, bool NullableReference) HostTreeType(HostType type, DataItem description) => type.Kind switch
    {
        HostTypeKind.Index => (Long, false),
        HostTypeKind.Text => (Str, false),
        HostTypeKind.Integer => (type.CsType switch { "UInt128" => UInt128T, "Int128" => Int128T, _ => Long }, false),
        HostTypeKind.Decimal => (new PrimitiveType(Primitive.Decimal), false),
        HostTypeKind.Dec => (RuntimeRefs.Types.CobolDec, false),
        HostTypeKind.Float or HostTypeKind.Pointer or HostTypeKind.ObjectReference or HostTypeKind.MessageTag =>
            (CarrierTypes.Of(description.Pic!.Carrier), description.Pic!.Carrier.Kind is CarrierKind.ObjectReference),
        _ => throw new InvalidOperationException($"PublishedRecordEmitter: '{description.CobolName}' ({type.Kind}) has no host tree type here"),   // partial function: the host type kinds a published record holds
    };

    /// <summary>One method's parameters, read by name: a body reads a parameter as the <see cref="ParamPlace"/> of its index and declared type.</summary>
    private sealed class Parameters(EmitBuilder b, ImmutableArray<ParameterDecl> declared)
    {
        public ImmutableArray<ParameterDecl> Declared => declared;
        public ParamPlace At(string name)
        {
            for (int i = 0; i < declared.Length; i++)
                if (declared[i].Name == name) return b.ParamAt(i, name, declared[i].Type);
            throw new InvalidOperationException($"PublishedRecordEmitter: the method declares no parameter '{name}'");
        }
        public EmitExpr this[string name] => b.Load(At(name));
    }

    private ParameterDecl Param(string name, EmitType type, Nullability nullability = Nullability.Oblivious, Constant? @default = null, EmitRefKind kind = EmitRefKind.None) =>
        b.Stamp(new ParameterDecl(name, type, nullability, @default, RefKind: kind));

    private Constant I(int value) => b.Constant(Int, value);
    private Constant S(string value) => b.Constant(Str, value);
    private Constant Flag(bool value) => b.Constant(Bool, value);
    private EmitExpr Add(EmitExpr left, EmitExpr right) => b.Binary(BinaryOp.Add, left, right);
    private EmitExpr Times(EmitExpr left, EmitExpr right) => b.Binary(BinaryOp.Multiply, left, right);
    private EmitExpr Bytes(EmitExpr bits) => b.Binary(BinaryOp.Divide, bits, I(8));
    private EmitExpr Ld(Local local) => b.Load(b.LocalAt(local));
    private EmitExpr This(ModuleType self) => b.Load(b.ThisAt(self));
    private EmitExpr Get(RecordMethods r, Member m, EmitExpr receiver) => b.Call(r.Getter(m.Name, m.PropertyType), receiver);
    private EmitStmt Set(RecordMethods r, Member m, EmitExpr receiver, EmitExpr value) => b.Do(b.Call(r.Setter(m.Name, m.PropertyType), receiver, value));
    private EmitStmt Assign(Local local, EmitExpr value) => b.Do(b.Store(b.LocalAt(local), value));

    /// <summary><c>"[" + i + "]"</c> after a member's path: the parts of an occurrence's name (an <c>int</c> in a string concatenation is its <c>ToString()</c>).</summary>
    private EmitExpr[] Each(EmitExpr[] path, Local i) => [.. path, S("["), b.Call(RuntimeRefs.Int32.ToString_, b.AddressOf(b.LocalAt(i))), S("]")];
    private EmitExpr Dot(EmitExpr[] path) => b.Concat([.. path, S(".")]);
    private EmitExpr Name(EmitExpr[] path) => b.Concat([.. path]);

    /// <summary><c>for (int __i = 0; __i &lt; bound; __i++) body</c>, with a fresh loop variable.</summary>
    private For Loop(Func<Local, EmitExpr> bound, Func<Local, EmitStmt[]> body)
    {
        var i = b.NewLocal("__i", Int);
        return b.For(b.LocalDecl(i, I(0)), b.Binary(BinaryOp.Less, Ld(i), bound(i)), b.Store(b.LocalAt(i), Add(Ld(i), I(1))), b.Block([.. body(i)]));
    }

    /// <summary>A numeric member's profile as the <c>in</c> argument of a runtime call: the entry class's static field (<see cref="profileOf"/>).</summary>
    private EmitExpr ProfileOf(DataItem leaf) =>
        b.AddressOf(b.FieldAt(null, new FieldRef(new ModuleType(hostClass), profileOf(leaf), Profile, true)), EmitRefKind.In);

    /// <summary>The published record of <paramref name="group"/>, named <paramref name="name"/>, as a record struct nested in the host entry class.</summary>
    internal TypeDecl Emit(DataItem group, string name)
    {
        using var family = b.Family(EmitFamily.Repository);
        return Emit(group, group, $"{hostClass}.{name}", name);
    }

    /// <summary>The record struct of <paramref name="group"/>, a subordinate (or the whole) of the published record <paramref name="root"/>, whose DEPENDING ON items it places.</summary>
    private TypeDecl Emit(DataItem root, DataItem group, string qualified, string name)
    {
        var scope = CsNameScope.RecordStruct();
        // a member never spells its enclosing type (CS0542); the host entry class needs no reservation: the printer roots a nested type's static access at the module namespace (PB6919)
        scope.Reserve([name]);
        var members = new List<Member>();
        foreach (var m in MembersOf(group))
        {
            string word = DataItem.Sanitize(m.CobolName!);
            string prop = CsNames.Allocate(word, scope);
            HostType type = HostSurface.TypeOf(m);
            string? record = type.Kind is HostTypeKind.Group ? CsNames.Allocate($"{word}_Record", scope) : null;
            members.Add(new Member(m, prop, type, record is null ? null : new ModuleType($"{qualified}.{record}"), DependingInRecord(root, m), OrdinalWithin(group, m)));
        }
        var self = new ModuleType(qualified);
        var r = new RecordMethods(self);
        // A record whose storage holds variable-length components (ISO §2023:8.5.1.12): they have no image, so the record presents them as members and composes the CALL
        // lane's carrier of them (EmitVar).
        var components = ComponentsOf(group);
        bool variable = components.Count > 0;
        // A DEPENDING ON item this struct presents, with the fewest occurrences of the table it counts: the constructor gives it that count, so `new R()` is a whole record
        // whose table has its minimum number of entries.
        var counts = new Dictionary<DataItem, int>(ReferenceEqualityComparer.Instance);
        foreach (var t in DataItem.DescendantsOf(root))
            if (DependingInRecord(root, t) is { } dep)
                counts[dep] = Math.Max(counts.GetValueOrDefault(dep), t.OccursSpec!.Min);
        int width = Width(group);
        var decl = ImmutableArray.CreateBuilder<EmitMember>();
        // the image FromImage read: the positions no member covers (FILLER, a REDEFINES view's tail)
        decl.Add(b.Stamp(new FieldDecl("__image", Str, Nullability.Nullable, false, false, Visibility.Private, [])));
        bool scopeRoot = variable && (ReferenceEquals(group, root) || group.IsDynamicTable);
        // the carrier the write-back read: the components no member presents (FILLER)
        if (scopeRoot) decl.Add(b.Stamp(new FieldDecl("__var", VarGroup, Nullability.Nullable, false, false, Visibility.Private, [])));
        // A record whose text members are empty (spaces in the image), whose numbers are zero and whose tables have their declared occurrences.
        decl.Add(b.Stamp(new ConstructorDecl([], Visibility.Public, b.Block([.. members.SelectMany(m => Initial(r, self, m, counts))]))));
        foreach (var m in members)   // a COBOL member, named by the allocator
            decl.Add(b.Stamp(new AutoPropertyDecl(m.Name, m.PropertyType, m.Nullable && !m.IsTable ? Nullability.Nullable : Nullability.Oblivious, false, Visibility.Public)));
        // A variable-length record has no storage image to publish: its dynamic-length items "may be located elsewhere" (ISO §2023:8.5.1.10.3) and its dynamic-capacity
        // tables' items "are not required to be contiguous" (§2023:8.5.1.9.1).
        if (!variable)
        {
            // The record's image: every member landed exactly, or refused with an ArgumentException naming it.
            decl.Add(b.Stamp(new MethodDecl("AsImage", [], Str, Nullability.Oblivious, false, Visibility.Public,
                b.Block(b.Return(b.Call(r.Land, This(self), S(name), S("")))), []) { IsReadOnly = true }));
            // The record an image holds, every numeric member decoded by the class test NUMERIC, or a FormatException naming the first that fails it.
            var image = new Parameters(b, [Param("image", Str)]);
            var bad = b.NewLocal("__bad", FormatError);
            var result = b.NewLocal("__r", self);
            decl.Add(b.Stamp(new MethodDecl("FromImage", image.Declared, self, Nullability.Oblivious, true, Visibility.Public, b.Block(
                b.LocalDecl(bad, b.Constant(FormatError, null)),
                b.LocalDecl(result),
                b.Do(b.Call(r.TryGet, null, b.Call(RuntimeRefs.HostLanding.RequireImage, null, image["image"], I(width), S(name)), b.Constant(Cell, null), I(0), S(""),
                    b.AddressOf(b.LocalAt(bad)), b.AddressOf(b.LocalAt(result), EmitRefKind.Out))),
                b.Return(b.Conditional(b.IsNull(Ld(bad)), Ld(result), b.ThrowExpr(Ld(bad), self)))), [])));
        }
        decl.Add(LandMethod(r, self, group, width));
        if (variable)
            foreach (var method in EmitVar(r, self, group, members, components, scopeRoot, width))
                decl.Add(method);
        var put = new Parameters(b, [Param("__b", CharArray), Param("__at", Int), Param("__parameter", Str), Param("__path", Str)]);
        decl.Add(b.Stamp(new MethodDecl("__Put", put.Declared, VoidT, Nullability.Oblivious, false, Visibility.Internal,
            b.Block([.. members.SelectMany(m => PutMember(r, self, root, group, m, put))]), []) { IsReadOnly = true }));
        if (HoldsSlots(group))
        {
            // A record whose pointer or object-reference members ride managed slots (§2023:4.3's last table row): its storage is the CALL lane's cell area (kb/Work
            // PB2087): the image, each reference in its slot and, for a variable-length record, its components in the cell's component slots (kb/Work PB3273).
            if (ReferenceEquals(group, root))
                foreach (var method in EmitArea(r, self, group, variable, width))
                    decl.Add(method);
            var slots = new Parameters(b, variable ? [Param("__c", Cell), Param("__at", Int), Param("__dyn", Int)] : [Param("__c", Cell), Param("__at", Int)]);
            decl.Add(b.Stamp(new MethodDecl("__PutSlots", slots.Declared, VoidT, Nullability.Oblivious, false, Visibility.Internal,
                b.Block([.. members.Where(m => HoldsSlots(m.Item)).Select(m => PutSlots(r, self, group, m, slots))]), []) { IsReadOnly = true }));
        }
        decl.Add(TryGetMethod(r, self, root, group, members, width));
        foreach (var m in members.Where(m => m.Record is not null))
            decl.Add(Emit(root, m.Item, m.Record!.QualifiedName, m.Record.QualifiedName[(m.Record.QualifiedName.LastIndexOf('.') + 1)..]));
        return b.Stamp(new TypeDecl(name, TypeDeclKind.RecordStruct, Visibility.Public, [], decl.ToImmutable(), []));
    }

    /// <summary><c>__Land(string __parameter, string __path = "")</c>: the image the record was read from (or a host-constructed record's blank image), every member landed
    /// into it.</summary>
    private MethodDecl LandMethod(RecordMethods r, ModuleType self, DataItem group, int width)
    {
        var p = new Parameters(b, [Param("__parameter", Str), Param("__path", Str, @default: S(""))]);
        var buffer = b.NewLocal("__b", CharArray);
        return b.Stamp(new MethodDecl("__Land", p.Declared, Str, Nullability.Oblivious, false, Visibility.Internal, b.Block(
            b.LocalDecl(buffer, b.Call(RuntimeRefs.String.ToCharArray, b.Coalesce(b.Load(b.FieldAt(This(self), r.Image)), BlankImage(group, width)))),
            b.Do(b.Call(r.Put, This(self), Ld(buffer), I(0), p["__parameter"], p["__path"])),
            b.Return(b.New(RuntimeRefs.String.New_CharArray, Ld(buffer)))), []) { IsReadOnly = true });
    }

    /// <summary><c>__TryGet(string __s, StorageCell? __c, int __at, string __name, ref FormatException? __bad, out R __r)</c>: the record an image holds.</summary>
    private MethodDecl TryGetMethod(RecordMethods r, ModuleType self, DataItem root, DataItem group, List<Member> members, int width)
    {
        var p = new Parameters(b, [Param("__s", Str), Param("__c", Cell, Nullability.Nullable), Param("__at", Int), Param("__name", Str),
            Param("__bad", FormatError, Nullability.Nullable, kind: EmitRefKind.Ref), Param("__r", self, kind: EmitRefKind.Out)]);
        var ok = b.NewLocal("__ok", Bool);
        var body = new List<EmitStmt> { b.Do(b.Store(p.At("__r"), b.New(r.New))) };
        // The image is kept by every record that publishes AsImage or FromImage, nested ones included (each struct emits both, and __Land reads it): the positions no member
        // covers (FILLER) keep the content read, whatever the usage (a USAGE BIT group keeps its FILLER bits, kb/Work PB6270, PB6371). A BIT group is placed in bits
        // (ISO §2023:8.5.1.6.3), so it may start mid-byte: its image is its own bit window read from the parent's image and packed from bit zero, ceil(bits / 8)
        // characters whose trailing bits are zero.
        int bits = BitLayout.WidthBits(group);
        body.Add(b.Do(b.Store(b.FieldAt(b.AddressOf(p.At("__r")), r.Image), BitLayout.IsBitItem(group)
            ? b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null, b.Call(RuntimeRefs.CobolBits.ReadWindow, null, p["__s"], p["__at"], I(bits)), I(bits))
            : b.Call(RuntimeRefs.String.Substring, p["__s"], Bytes(p["__at"]), I(width)))));
        body.Add(b.LocalDecl(ok, Flag(true)));
        foreach (var m in members) body.AddRange(GetMember(r, root, group, m, p, ok));
        body.Add(b.Return(Ld(ok)));
        return b.Stamp(new MethodDecl("__TryGet", p.Declared, Bool, Nullability.Oblivious, true, Visibility.Internal, b.Block([.. body]), []));
    }

    /// <summary>⛔ THE CELL AREA OF A PUBLISHED RECORD HOLDING REFERENCES (DESIGN-external-repository §4.3's last host-type row; kb/Work PB2087, PB3273): the storage the CALL
    /// lane passes a group whose pointers and object references ride managed slots, and the one the activated program's formal is laid over (ISO §2023:14.2.3 GR8): "operates
    /// as if the formal parameter occupies the same storage area as the argument"). <c>__Area</c> builds it and <c>__TryGetArea</c> reads it back, at the published ROOT only.
    /// <para>A record with no variable-length component is the landed image with each reference in its slot (<c>__PutSlots</c>). A VARIABLE-LENGTH record also holds its
    /// components in the cell's component slots (<c>StorageCell.DynAt</c> / <c>DynTableAt</c>, numbered from zero in the scope), and these are composed, never re-derived: the
    /// cell starts as the DESCRIPTION'S fresh cell (<c>__fresh</c>, the factory <c>DataEmitter.FreshArea</c> states for the formal — its dynamic-capacity tables present at
    /// their FROM capacity with the element recipe a later statement creates occurrences from, §2023:8.5.1.9.5), the record's carrier (<c>__Var</c>, the one landing of
    /// every component) is distributed into it (<c>StorageCell.StoreVarGroupAt</c>, the store a formal's copy-in makes), and the references are set on top
    /// (<c>__PutSlots</c>), a dynamic-capacity table's element cells included, because a reference is no part of the carrier. Reading is the inverse walk: the cell's
    /// carrier (<c>StorageCell.VarGroupAt</c>) decoded as the carrier-only record decodes it, with each reference read from its slot (<c>__TryGet</c>'s <c>__c</c>).</para></summary>
    private IEnumerable<MethodDecl> EmitArea(RecordMethods r, ModuleType self, DataItem group, bool variable, int width)
    {
        var cell = b.NewLocal("__c", Cell);
        var get = new Parameters(b, [Param("__c", Cell), Param("__name", Str), Param("__bad", FormatError, Nullability.Nullable, kind: EmitRefKind.Ref),
            Param("__r", self, kind: EmitRefKind.Out)]);
        EmitExpr[] Back(EmitExpr source) => [source, get["__c"]];
        EmitExpr[] Tail() => [get["__name"], b.AddressOf(get.At("__bad")), b.AddressOf(get.At("__r"), EmitRefKind.Out)];
        if (!variable)
        {
            var area = new Parameters(b, [Param("__parameter", Str)]);
            yield return b.Stamp(new MethodDecl("__Area", area.Declared, Cell, Nullability.Oblivious, false, Visibility.Internal, b.Block(
                b.LocalDecl(cell, b.ObjectInit(b.New(RuntimeRefs.StorageCell.New), b.FieldInit(RuntimeRefs.StorageCell.Ref,
                    b.Call(r.Land, This(self), area["__parameter"], S(""))))),
                b.Do(b.Call(r.PutSlots(false), This(self), Ld(cell), I(0))),
                b.Return(Ld(cell))), []) { IsReadOnly = true });
            yield return b.Stamp(new MethodDecl("__TryGetArea", get.Declared, Bool, Nullability.Oblivious, true, Visibility.Internal, b.Block(
                b.Return(b.Call(r.TryGet, null, [.. Back(b.Load(b.FieldAt(get["__c"], RuntimeRefs.StorageCell.Ref))), I(0), .. Tail()]))), []));
            yield break;
        }
        var shape = CellComponents.ShapeOf(group, CellComponents.InLayout)!;
        var fresh = new Parameters(b, [Param("__parameter", Str), Param("__fresh", CellFactory)]);
        yield return b.Stamp(new MethodDecl("__Area", fresh.Declared, Cell, Nullability.Oblivious, false, Visibility.Internal, b.Block(
            b.LocalDecl(cell, b.Call(RuntimeRefs.Func_1.Invoke.On(Cell), fresh["__fresh"])),
            b.Do(b.Call(RuntimeRefs.StorageCell.StoreVarGroupAt, Ld(cell), I(0), I(width), I(0), Span(shape.DynFixedAt), Span(shape.DynMax), Span(shape.DynLayout),
                Span(shape.DynTable), b.Default(RuntimeRefs.Types.OdoTail), I(0), b.Call(r.Var, This(self), fresh["__parameter"], S("")), Shapes(shape.Elems),
                Flag(false))),
            b.Do(b.Call(r.PutSlots(true), This(self), Ld(cell), I(0), I(0))),
            b.Return(Ld(cell))), []) { IsReadOnly = true });
        yield return b.Stamp(new MethodDecl("__TryGetArea", get.Declared, Bool, Nullability.Oblivious, true, Visibility.Internal, b.Block(
            b.Return(b.Call(r.TryGetCarrier, null, [.. Back(b.Call(RuntimeRefs.StorageCell.VarGroupAt, get["__c"], I(0), I(width), I(0), Span(shape.DynFixedAt),
                Span(shape.DynTable), b.Default(RuntimeRefs.Types.OdoTail), I(0), Shapes(shape.Elems), Flag(false))), .. Tail()]))), []));
    }

    /// <summary>A layout argument, the read-only span of the integers (constant data: no allocation at the call).</summary>
    private EmitExpr Span(IEnumerable<int> values) => b.SpanInit(Int, [.. values.Select(v => (EmitExpr)I(v))]);

    /// <summary>The element shapes of a table of variable-length elements (<c>CellGroupShape?[]</c>), or null when no component has one.</summary>
    private EmitExpr Shapes(IReadOnlyList<CellGroupShape?>? shapes) =>
        shapes is null || shapes.All(s => s is null) ? b.Constant(new ArrayType(RuntimeRefs.Types.CellGroupShape), null)
        : b.ArrayInit(RuntimeRefs.Types.CellGroupShape, [.. shapes.Select(Shape)]);

    private EmitExpr Shape(CellGroupShape? s) => s is null ? b.Constant(RuntimeRefs.Types.CellGroupShape, null)
        : b.New(RuntimeRefs.CellGroupShape.New, I(s.Width), Ints(s.DynFixedAt), Ints(s.DynTable), Ints(s.DynMax), Ints(s.DynLayout), Shapes(s.Elems));

    /// <summary>An <c>int[]</c> of constants: a collection expression <c>[]</c> of none is <c>Array.Empty&lt;int&gt;()</c>, as C# compiles it.</summary>
    private EmitExpr Ints(int[] values) => values.Length == 0
        ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Int]), null)
        : b.ArrayInit(Int, [.. values.Select(v => (EmitExpr)I(v))]);

    /// <summary>The image of a record the host constructed, before its members are landed: spaces, the content a group MOVE SPACES leaves — as national spaces in a
    /// national group, and zero bits in a bit group.</summary>
    private EmitExpr BlankImage(DataItem group, int width) => group.GroupUsage switch
    {
        GroupUsage.Bit => b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(Char, '\0'), I(width)),
        GroupUsage.National => b.Call(RuntimeRefs.NationalImage.Bytes, null, b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(Char, ' '), I(width / RuntimeApi.BytesPerNational))),
        _ => b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(Char, ' '), I(width)),
    };

    /// <summary>One member's initial value in the parameterless constructor; <paramref name="counts"/> gives each DEPENDING ON item the record holds the count its table
    /// starts with (its fewest occurrences), and that table as many entries.</summary>
    private IEnumerable<EmitStmt> Initial(RecordMethods r, ModuleType self, Member m, IReadOnlyDictionary<DataItem, int> counts)
    {
        bool text = m.Type.Kind is HostTypeKind.Text;
        var me = This(self);
        if (m.IsTable)
        {
            // A dynamic-capacity table starts at its minimum capacity (ISO §2023:14.6.2.3.2 6)).
            int n = m.Item.IsDynamicTable ? MinimumCapacity(m.Item) : m.Depending is { } dep ? counts[dep] : m.Occurs;
            yield return Set(r, m, me, b.NewArray(m.ArrayElement, I(n)));
            if (text) yield return b.Do(b.Call(new MethodInstance(RuntimeRefs.Array.Fill, [Str]), null, Get(r, m, me), S("")));
            if (m.Record is { } record)
                yield return Loop(_ => I(n), i => [b.Do(b.Store(b.ElementAt(Get(r, m, me), Ld(i)), b.New(new CtorRef(record, []))))]);
        }
        else if (counts.TryGetValue(m.Item, out int count) && count > 0 && m.Type.Kind is HostTypeKind.Integer)
            yield return Set(r, m, me, m.Element switch
            {
                PrimitiveType { Kind: Primitive.Int64 } => b.Constant(Long, (long)count),
                var wide => b.Convert(I(count), wide, ConversionKind.UserDefined, false,
                    new MethodRef(wide, EmitTypeText.Is(wide, Primitive.Int128) ? "op_Implicit" : "op_Explicit", [Int], wide, true, 0, MethodRole.Operator, [], false)),
            });
        else if (text) yield return Set(r, m, me, S(""));
        else if (m.Record is { } record) yield return Set(r, m, me, b.New(new CtorRef(record, [])));
    }

    /// <summary>The member's bit position in the image, relative to the record's own (<paramref name="group"/>'s) start at <c>__at</c>: the one placement walk
    /// (<see cref="BitLayout.ChildStarts"/>), and for an occurrence the one subscript stride.</summary>
    private EmitExpr Position(DataItem group, Member m, EmitExpr at, Local? occurrence)
    {
        int rel = BitLayout.StartBitWithin(group, m.Item);
        if (rel < 0)   // only a REDEFINES chain can be unplaced, and a redefiner is never a member (MembersOf)
            throw new InvalidOperationException(
                $"PublishedRecordEmitter: the member '{m.Item.CobolName}' has no place in '{group.CobolName}'");
        var start = Add(at, I(rel));
        return occurrence is null ? start : Add(start, Times(Ld(occurrence), I(BitLayout.StrideBits(m.Item))));
    }

    /// <summary>The character image of a DEPENDING ON item the record holds, read from the landing's buffer (<paramref name="buffer"/>, a <c>char[]</c>) or the decode's
    /// image (a <c>string</c>) at its place relative to the start of <paramref name="group"/>'s struct (<c>__at</c>).</summary>
    private EmitExpr DependingImage(DataItem root, DataItem group, DataItem dep, EmitExpr source, EmitExpr at, bool buffer)
    {
        var bytes = Bytes(Add(at, I(RelativeBits(root, dep) - RelativeBits(root, group))));
        return Characters(dep, buffer
            ? b.New(RuntimeRefs.String.New_CharArray_Int32_Int32, source, bytes, I(dep.ByteWidth))
            : b.Call(RuntimeRefs.String.Substring, source, bytes, I(dep.ByteWidth)));
    }

    /// <summary>An elementary item's characters as its host decode reads them from <paramref name="storage"/>, the item's own storage characters: a national item's
    /// character positions (its UTF-16BE pairs), every other item's storage.</summary>
    private EmitExpr Characters(DataItem leaf, EmitExpr storage) =>
        NationalWindow.PositionsOf(leaf) is { } positions ? b.Call(RuntimeRefs.NationalImage.ReadWindow, null, storage, I(0), I(positions)) : storage;

    /// <summary>⛔ THE CARRIER OF A VARIABLE-LENGTH RECORD (ISO §2023:8.5.1.12; DESIGN-external-repository §4.3): a group with dynamic-length items or dynamic-capacity tables
    /// crosses as the CALL lane's carrier of its description (<c>CobolVarGroup</c>, kb/Work PB204), never as an image, because those components have none: "all
    /// dynamic-length elementary items are considered to be of zero length" in its byte accounting (§2023:8.5.1.12.3). The record composes the carrier in the description's
    /// own shape, so the activated program's formal takes it as a COBOL argument of the same description (<c>CobolArgAdapt.VarGroup</c>): its FIXED RUN is the landed image
    /// with each table's reservation cut out (<c>CobolVarGroup.RunOf</c>, the one fixed-run rule a cell-backed group's carrier is built by too), and its components, in the
    /// order <see cref="CellComponents"/> numbers them, are each dynamic-length item's landed content (<c>HostLanding.LandVariable</c>, up to its maximum size) and each
    /// dynamic-capacity table's occurrences — their images concatenated, or, for a table whose elements are themselves variable-length groups, the occurrences' own
    /// carriers (<c>CobolVarGroup.Elements</c>, kb/Work PB2496). A table's array is its current capacity (<c>HostLanding.RequireCapacity</c>). A SCOPE root — the
    /// published record, or one element of a dynamic-capacity table, whose element is a scope of its own — has <c>__Var</c> and the carrier's <c>__TryGet</c>; every
    /// record that holds components has <c>__PutDyn</c> and <c>__TryGetDyn</c> over its sub-range of its scope's components.</summary>
    private IEnumerable<MethodDecl> EmitVar(RecordMethods r, ModuleType self, DataItem group, List<Member> members, List<(DataItem Item, int At)> components,
        bool scopeRoot, int width)
    {
        var put = new Parameters(b, [Param("__d", StrArray), Param("__e", ElementCarriers, Nullability.Nullable), Param("__dyn", Int), Param("__parameter", Str),
            Param("__path", Str)]);
        yield return b.Stamp(new MethodDecl("__PutDyn", put.Declared, VoidT, Nullability.Oblivious, false, Visibility.Internal,
            b.Block([.. members.Where(m => m.Holds).SelectMany(m => PutDyn(r, self, m, put))]), []) { IsReadOnly = true });
        var get = new Parameters(b, [Param("__v", VarGroup), Param("__c", Cell, Nullability.Nullable), Param("__dyn", Int), Param("__name", Str),
            Param("__bad", FormatError, Nullability.Nullable, kind: EmitRefKind.Ref), Param("__r", self, kind: EmitRefKind.Ref)]);
        var ok = b.NewLocal("__ok", Bool);
        yield return b.Stamp(new MethodDecl("__TryGetDyn", get.Declared, Bool, Nullability.Oblivious, true, Visibility.Internal,
            b.Block([b.LocalDecl(ok, Flag(true)), .. members.Where(m => m.Holds).SelectMany(m => GetDyn(r, m, get, ok)), b.Return(Ld(ok))]), []));
        if (!scopeRoot) yield break;
        int n = components.Count;
        var at = components.Select(c => c.At).ToList();
        var tables = components.Select(c => c.Item.IsDynamicTable ? c.Item.ByteWidth : 0).ToList();
        bool nested = components.Any(c => c.Item.IsDynamicTable && ComponentsOf(c.Item).Count > 0);
        // The record as the CALL lane's variable-length carrier: every member landed exactly, or refused with an ArgumentException naming it.
        var v = new Parameters(b, [Param("__parameter", Str), Param("__path", Str, @default: S(""))]);
        var d = b.NewLocal("__d", StrArray);
        var wd = b.NewLocal("__wd", StrArray);
        var e = b.NewLocal("__e", ElementCarriers);
        var we = b.NewLocal("__we", ElementCarriers);
        var run = b.NewLocal("__run", Str);
        var carrier = b.Load(b.FieldAt(This(self), r.Carrier));
        EmitPattern Count() => b.PropertyPattern(b.Subpattern(ArrayLengthProperty, b.ConstantPattern(I(n))));
        // the components no member presents (FILLER) keep what the write-back read, as the image's positions do
        yield return b.Stamp(new MethodDecl("__Var", v.Declared, VarGroup, Nullability.Oblivious, false, Visibility.Internal, b.Block(
            b.LocalDecl(d),
            b.If(b.IsPattern(b.NullConditionalGet(carrier, RuntimeRefs.CobolVarGroup.get_Dynamic), Count(), wd),
                b.Block(Assign(d, b.Convert(b.Call(RuntimeRefs.Array.Clone, ArrayValue(Ld(wd))), StrArray, ConversionKind.Reference))),
                b.Block(Assign(d, b.NewArray(Str, I(n))), b.Do(b.Call(new MethodInstance(RuntimeRefs.Array.Fill, [Str]), null, Ld(d), S(""))))),
            b.LocalDecl(e, b.Conditional(b.IsPattern(b.NullConditionalGet(b.Load(b.FieldAt(This(self), r.Carrier)), RuntimeRefs.CobolVarGroup.get_Elements), Count(), we),
                b.Convert(b.Call(RuntimeRefs.Array.Clone, ArrayValue(Ld(we))), ElementCarriers, ConversionKind.Reference),
                nested ? b.NewArray(ElementCarriers.Element, I(n)) : b.Constant(ElementCarriers, null))),
            b.LocalDecl(run, b.Call(RuntimeRefs.CobolVarGroup.RunOf, null, b.Call(r.Land, This(self), v["__parameter"], v["__path"]), Span(at), Span(tables))),
            b.Do(b.Call(r.PutDyn, This(self), Ld(d), Ld(e), I(0), v["__parameter"], v["__path"])),
            b.Return(b.New(RuntimeRefs.CobolVarGroup.New, Ld(run), Ld(d), Ld(e), b.Constant(RuntimeRefs.CobolVarGroup.New.ParameterTypes[3], null)))), []) { IsReadOnly = true });
        // The record a carrier holds, every numeric member decoded by the class test NUMERIC; false, with the first refusal in __bad, when one fails it. __c is the cell the
        // carrier was read from when the record holds references (they are no part of a carrier), else null.
        var from = new Parameters(b, [Param("__v", VarGroup), Param("__c", Cell, Nullability.Nullable), Param("__name", Str),
            Param("__bad", FormatError, Nullability.Nullable, kind: EmitRefKind.Ref), Param("__r", self, kind: EmitRefKind.Out)]);
        var fromOk = b.NewLocal("__ok", Bool);
        yield return b.Stamp(new MethodDecl("__TryGet", from.Declared, Bool, Nullability.Oblivious, true, Visibility.Internal, b.Block(
            b.LocalDecl(fromOk, b.Call(r.TryGet, null, b.Call(RuntimeRefs.CobolVarGroup.WindowOf, null, b.Call(RuntimeRefs.CobolVarGroup.get_Fixed, from["__v"]),
                BlankImage(group, width), Span(at), Span(tables)), from["__c"], I(0), from["__name"], b.AddressOf(from.At("__bad")), b.AddressOf(from.At("__r"), EmitRefKind.Out))),
            b.Do(b.Store(b.FieldAt(b.AddressOf(from.At("__r")), r.Carrier), from["__v"])),
            b.Return(b.Logical(LogicalOp.AndAlso, b.Call(r.TryGetDyn, null, from["__v"], from["__c"], I(0), from["__name"], b.AddressOf(from.At("__bad")),
                b.AddressOf(from.At("__r"))), Ld(fromOk)))), []));
    }

    /// <summary>An array as the receiver of a member <c>System.Array</c> declares (<c>Clone</c>): the reference conversion to it, which C# leaves implicit.</summary>
    private EmitExpr ArrayValue(EmitExpr array) => b.Convert(array, ArrayClass, ConversionKind.Reference);

    /// <summary>One member's components into the carrier's lists (<c>__d</c>, and <c>__e</c> for a table of variable-length elements) at its ordinals from <c>__dyn</c>.</summary>
    private IEnumerable<EmitStmt> PutDyn(RecordMethods r, ModuleType self, Member m, Parameters p)
    {
        EmitExpr[] path = [p["__path"], S(m.Name)];
        var at = Add(p["__dyn"], I(m.Ordinal));
        var me = This(self);
        if (m.Item is { IsElementary: true, IsDynamicLength: true })
        {
            // The carrier's component is the item's IMAGE (GroupImageCodec.CurrentMemberImage): a NATIONAL item's landed text rides it as its UTF-16BE bytes, the form
            // its cell's slot holds (kb/Work PB3441).
            EmitExpr landed = b.Call(RuntimeRefs.HostLanding.LandVariable, null, Get(r, m, me), I(m.Item.DynMaxSize), Flag(m.Item.Pic!.Category is PicCategory.Boolean),
                p["__parameter"], Name(path));
            yield return b.Do(b.Store(b.ElementAt(p["__d"], at), m.Item.ImageUnit > 1 ? b.Call(RuntimeRefs.NationalImage.Bytes, null, landed) : landed));
            yield break;
        }
        if (m.Item.IsDynamicTable)
        {
            var a = b.NewLocal("__a", new ArrayType(m.ArrayElement));
            var block = new List<EmitStmt> { b.LocalDecl(a, b.Call(new MethodInstance(RuntimeRefs.HostLanding.RequireCapacity, [m.ArrayElement]), null, Get(r, m, me),
                I(MinimumCapacity(m.Item)), p["__parameter"], Name(path))) };
            if (m.Record is { } record && ComponentsOf(m.Item).Count > 0)
            {
                var o = b.NewLocal("__o", new ArrayType(VarGroup));
                block.Add(b.LocalDecl(o, b.NewArray(VarGroup, b.ArrayLength(Ld(a)))));
                block.Add(Loop(_ => b.ArrayLength(Ld(a)), i => [b.Do(b.Store(b.ElementAt(Ld(o), Ld(i)),
                    b.Call(new RecordMethods(record).Var, b.AddressOf(b.ElementAt(Ld(a), Ld(i))), p["__parameter"], Dot(Each(path, i)))))]));
                block.Add(b.Do(b.Store(b.ElementAt(p["__e"], at), Ld(o))));
                block.Add(b.Do(b.Store(b.ElementAt(p["__d"], Add(p["__dyn"], I(m.Ordinal))), S(""))));
                yield return b.Block([.. block]);
                yield break;
            }
            int elementWidth = m.Item.ByteWidth;
            var s = b.NewLocal("__s", RuntimeRefs.Types.StringBuilder);
            block.Add(b.LocalDecl(s, b.New(RuntimeRefs.StringBuilder.New, Times(b.ArrayLength(Ld(a)), I(elementWidth)))));
            if (m.Record is { } element)
                block.Add(Loop(_ => b.ArrayLength(Ld(a)), i => [b.Do(b.Call(RuntimeRefs.StringBuilder.Append_String, Ld(s),
                    b.Call(new RecordMethods(element).Land, b.AddressOf(b.ElementAt(Ld(a), Ld(i))), p["__parameter"], Dot(Each(path, i)))))]));
            // A table of references: an occurrence's image is its reserved positions (the value rides the element cell's slot, __PutSlots).
            else if (SlotWindow.CarriedBySlot(m.Item))
                block.Add(b.Do(b.Call(RuntimeRefs.StringBuilder.Append_Char_Int32, Ld(s), b.Constant(Char, ' '), Times(b.ArrayLength(Ld(a)), I(elementWidth)))));
            else
                block.Add(Loop(_ => b.ArrayLength(Ld(a)), i =>
                {
                    var buffer = b.NewLocal("__b", CharArray);
                    return [b.LocalDecl(buffer, b.NewArray(Char, I(elementWidth))),
                        PutLeaf(m.Item, m.Type, b.Load(b.ElementAt(Ld(a), Ld(i))), I(0), Name(Each(path, i)), Ld(buffer), p["__parameter"]),
                        b.Do(b.Call(RuntimeRefs.StringBuilder.Append_CharArray, Ld(s), Ld(buffer)))];
                }));
            block.Add(b.Do(b.Store(b.ElementAt(p["__d"], Add(p["__dyn"], I(m.Ordinal))), b.Call(RuntimeRefs.StringBuilder.ToString_, Ld(s)))));
            yield return b.Block([.. block]);
            yield break;
        }
        // A group, or a fixed table of groups, that holds components: each record's own, at its ordinals (one occurrence's components times the occurrence number past
        // the first).
        var nested = new RecordMethods(m.Record!);
        yield return m.Occurs == 0
            ? b.Do(b.Call(nested.PutDyn, Get(r, m, me), p["__d"], p["__e"], at, p["__parameter"], Dot(path)))
            : Loop(_ => b.ArrayLength(Get(r, m, me)), i => [b.Do(b.Call(nested.PutDyn, b.AddressOf(b.ElementAt(Get(r, m, me), Ld(i))), p["__d"], p["__e"],
                Add(Add(p["__dyn"], I(m.Ordinal)), Times(Ld(i), I(CellComponents.PerOccurrence(m.Item)))), p["__parameter"], Dot(Each(path, i))))]);
    }

    /// <summary>One member's components decoded from the carrier <c>__v</c> at its ordinals from <c>__dyn</c>: a dynamic-length item its content, a dynamic-capacity table
    /// one entry per occurrence it carries (§2023:14.6.9.2 recreates a receiving table at the sender's capacity), each decoded as a member of the element's description.</summary>
    private IEnumerable<EmitStmt> GetDyn(RecordMethods r, Member m, Parameters p, Local ok)
    {
        EmitExpr[] name = [p["__name"], S(m.Name)];
        EmitExpr At() => Add(p["__dyn"], I(m.Ordinal));
        var result = b.AddressOf(p.At("__r"));
        if (m.Item is { IsElementary: true, IsDynamicLength: true })
        {
            // …and the component read back is that image: decoded to the national text the host record presents.
            EmitExpr carried = b.Call(RuntimeRefs.CobolVarGroup.Dyn, p["__v"], At());
            yield return Set(r, m, result, m.Item.ImageUnit > 1 ? b.Call(RuntimeRefs.NationalImage.FromStorage, null, carried) : carried);
            yield break;
        }
        if (m.Item.IsDynamicTable)
        {
            bool nested = m.Record is not null && ComponentsOf(m.Item).Count > 0;
            var o = b.NewLocal("__o", nested ? new ArrayType(VarGroup) : StrArray);
            var block = new List<EmitStmt>
            {
                b.LocalDecl(o, nested
                    ? b.Call(RuntimeRefs.CobolVarGroup.ElementCarriersAt, p["__v"], At())
                    : b.Call(RuntimeRefs.CobolVarGroup.Occurrences, null, b.Call(RuntimeRefs.CobolVarGroup.Dyn, p["__v"], At()), I(m.Item.ByteWidth))),
                Set(r, m, result, b.NewArray(m.ArrayElement, b.ArrayLength(Ld(o)))),
            };
            // An element holding references is read from its ELEMENT CELL (a scope of its own): the carrier holds no reference (kb/Work PB3273).
            bool cells = HoldsSlots(m.Item);
            Local? ec = null;
            if (cells)
            {
                ec = b.NewLocal("__ec", CellSpan);
                block.Add(b.LocalDecl(ec, b.Call(RuntimeRefs.CobolDynTable_1.get_CurrentOccurrences.On(Cell),
                    b.Call(RuntimeRefs.StorageCell.DynTableAt, p["__c"], At(), I(MinimumCapacity(m.Item)), I(m.Item.ByteWidth)))));
            }
            EmitExpr CellOf(Local i) => ec is null ? b.Constant(Cell, null) : b.Load(b.DerefAt(b.Call(RuntimeRefs.Span_1.get_Item.On(Cell), b.AddressOf(b.LocalAt(ec)), Ld(i))));
            EmitStmt Into(Local i, EmitExpr value) => b.Do(b.Store(b.ElementAt(Get(r, m, result), Ld(i)), value));
            block.Add(Loop(_ => b.ArrayLength(Ld(o)), i =>
            {
                if (m.Record is { } record)
                {
                    var element = new RecordMethods(record);
                    var g = b.NewLocal("__g", record);
                    EmitExpr[] head = nested ? [b.Load(b.ElementAt(Ld(o), Ld(i))), CellOf(i)] : [b.Load(b.ElementAt(Ld(o), Ld(i))), CellOf(i), I(0)];
                    return [b.Block(b.LocalDecl(g), b.If(b.Call(nested ? element.TryGetCarrier : element.TryGet, null,
                        [.. head, Dot(Each(name, i)), b.AddressOf(p.At("__bad")), b.AddressOf(b.LocalAt(g), EmitRefKind.Out)]),
                        b.Block(Into(i, Ld(g))), b.Block(Assign(ok, Flag(false)))))];
                }
                var s = b.NewLocal("__s", Str);
                return [b.Block([b.LocalDecl(s, b.Load(b.ElementAt(Ld(o), Ld(i)))),
                    .. GetLeaf(m.Item, m.Type, v => Into(i, v), I(0), Name(Each(name, i)), CellOf(i), Ld(s), p.At("__bad"), ok)])];
            }));
            yield return b.Block([.. block]);
            yield break;
        }
        var inner = new RecordMethods(m.Record!);
        if (m.Occurs == 0)
        {
            var g = b.NewLocal("__g", m.Record!);
            yield return b.Block(
                b.LocalDecl(g, Get(r, m, result)),
                b.If(b.Unary(UnaryOp.Not, b.Call(inner.TryGetDyn, null, p["__v"], p["__c"], At(), Dot(name), b.AddressOf(p.At("__bad")), b.AddressOf(b.LocalAt(g)))),
                    b.Block(Assign(ok, Flag(false)))),
                Set(r, m, result, Ld(g)));
            yield break;
        }
        var t = b.NewLocal($"__t{m.Ordinal}", m.PropertyType);
        yield return b.If(b.IsPattern(Get(r, m, result), b.PropertyPattern(), t), b.Block(Loop(_ => b.ArrayLength(Ld(t)), i =>
            [b.If(b.Unary(UnaryOp.Not, b.Call(inner.TryGetDyn, null, p["__v"], p["__c"], Add(At(), Times(Ld(i), I(CellComponents.PerOccurrence(m.Item)))),
                Dot(Each(name, i)), b.AddressOf(p.At("__bad")), b.AddressOf(b.ElementAt(Ld(t), Ld(i))))), b.Block(Assign(ok, Flag(false))))])));
    }

    /// <summary>A member's references into the cell area <c>__c</c> (<c>__PutSlots</c>): a pointer or object-reference member into its managed slot
    /// (<c>CobolPtr.SlotWrite</c>, the store every description of the area reads through), a data pointer's .NET null as the NULL address, as for an elementary formal; a
    /// nested record's through its own. The image walk (<c>__Put</c>) has already required every table to have its occurrences.</summary>
    private EmitStmt PutSlots(RecordMethods r, ModuleType self, DataItem group, Member m, Parameters p)
    {
        var me = This(self);
        EmitStmt Value(EmitExpr value, EmitExpr cell, EmitExpr at)
        {
            var carrier = CarrierTypes.Of(m.Item.Pic!.Carrier);
            return b.Do(b.Call(new MethodInstance(RuntimeRefs.CobolPtr.SlotWrite, [carrier]), null, cell, Bytes(at),
                m.Item.Pic!.Category is PicCategory.Pointer ? b.Coalesce(value, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null))) : value));
        }
        if (m.Item.IsDynamicTable)
        {
            // A dynamic-capacity table whose elements hold references: each ELEMENT CELL is a scope of its own (its slots are numbered and offset from zero), and holds the
            // element's references. The table is the one the carrier's store formed (__Area), at the array's length.
            var t = b.NewLocal("__t", CellSpan);
            EmitExpr ElementCell(Local i) => b.Load(b.DerefAt(b.Call(RuntimeRefs.Span_1.get_Item.On(Cell), b.AddressOf(b.LocalAt(t)), Ld(i))));
            return b.Block(
                b.LocalDecl(t, b.Call(RuntimeRefs.CobolDynTable_1.get_CurrentOccurrences.On(Cell),
                    b.Call(RuntimeRefs.StorageCell.DynTableAt, p["__c"], Add(p["__dyn"], I(m.Ordinal)), I(MinimumCapacity(m.Item)), I(m.Item.ByteWidth)))),
                Loop(_ => b.ArrayLength(Get(r, m, me)), i => [m.Record is { } record
                    // the element's own scope: numbered from zero
                    ? b.Do(b.Call(new RecordMethods(record).PutSlots(ComponentsOf(m.Item).Count > 0), b.AddressOf(b.ElementAt(Get(r, m, me), Ld(i))),
                        ComponentsOf(m.Item).Count > 0 ? [ElementCell(i), I(0), I(0)] : [ElementCell(i), I(0)]))
                    : Value(b.Load(b.ElementAt(Get(r, m, me), Ld(i))), ElementCell(i), I(0))]));
        }
        // A nested record's components are numbered within the same scope, past this member's ordinal (one occurrence's worth per occurrence of a fixed table), exactly
        // as the carrier numbers them (__PutDyn).
        EmitStmt Put(EmitExpr receiver, EmitExpr value, EmitExpr at, Func<EmitExpr, EmitExpr> dyn) => m.Record is { } record
            ? b.Do(b.Call(new RecordMethods(record).PutSlots(HoldsComponents(m.Item)), receiver,
                HoldsComponents(m.Item) ? [p["__c"], at, dyn(Add(p["__dyn"], I(m.Ordinal)))] : [p["__c"], at]))
            : Value(value, p["__c"], at);
        return m.Occurs == 0
            ? Put(Get(r, m, me), Get(r, m, me), Position(group, m, p["__at"], null), d => d)
            : Loop(_ => b.ArrayLength(Get(r, m, me)), i => [Put(b.AddressOf(b.ElementAt(Get(r, m, me), Ld(i))), b.Load(b.ElementAt(Get(r, m, me), Ld(i))),
                Position(group, m, p["__at"], i), d => Add(d, Times(Ld(i), I(CellComponents.PerOccurrence(m.Item)))))]);
    }

    /// <summary>One member landed into the image buffer <c>__b</c> (<c>__Put</c>).</summary>
    private IEnumerable<EmitStmt> PutMember(RecordMethods r, ModuleType self, DataItem root, DataItem group, Member m, Parameters p)
    {
        if (m.IsComponent) yield break;   // a component has no image: it lands in the carrier (EmitVar)
        // A reference has no image: it lands in its slot (__PutSlots), and a table of them is held to its occurrences here.
        bool slot = SlotWindow.CarriedBySlot(m.Item);
        if (slot && m.Occurs == 0) yield break;
        EmitExpr[] path = [p["__path"], S(m.Name)];
        var me = This(self);
        if (m.Occurs == 0)
        {
            yield return m.Record is { } record
                ? b.Do(b.Call(new RecordMethods(record).Put, Get(r, m, me), p["__b"], Position(group, m, p["__at"], null), p["__parameter"], Dot(path)))
                : PutLeaf(m.Item, m.Type, Get(r, m, me), Position(group, m, p["__at"], null), Name(path), p["__b"], p["__parameter"]);
            yield break;
        }
        // A table's array has its occurrences: the DEPENDING ON item's landed value for a count the record holds (ISO §2023:13.18.38.4 GR7), the declared count otherwise.
        EmitExpr count = m.Depending is { } dep
            ? b.Convert(b.Call(RuntimeRefs.HostLanding.LandedOccurrences, null, DependingImage(root, group, dep, p["__b"], p["__at"], buffer: true), ProfileOf(dep),
                I(m.Minimum), I(m.Occurs), p["__parameter"], Name(path), S(dep.CobolName!)), Long, ConversionKind.NumericWiden)
            : b.Constant(Long, (long)m.Occurs);
        var require = b.Call(new MethodInstance(RuntimeRefs.HostLanding.RequireOccurrences, [m.ArrayElement]), null, Get(r, m, me), count, I(m.Minimum), I(m.Occurs),
            p["__parameter"], Name(path));
        if (slot)
        {
            yield return b.Block(b.Do(require));
            yield break;
        }
        var a = b.NewLocal("__a", new ArrayType(m.ArrayElement));
        yield return b.Block(
            b.LocalDecl(a, require),
            Loop(_ => b.ArrayLength(Ld(a)), i => [m.Record is { } element
                ? b.Do(b.Call(new RecordMethods(element).Put, b.AddressOf(b.ElementAt(Ld(a), Ld(i))), p["__b"], Position(group, m, p["__at"], i), p["__parameter"],
                    Dot(Each(path, i))))
                : PutLeaf(m.Item, m.Type, b.Load(b.ElementAt(Ld(a), Ld(i))), Position(group, m, p["__at"], i), Name(Each(path, i)), p["__b"], p["__parameter"])]));
    }

    /// <summary>One elementary member's landing into the image buffer <paramref name="buffer"/> at bit position <paramref name="at"/>: the landing an elementary formal of its
    /// description gets (<c>HostLanding</c>), written in the member's storage form — a numeric item's record image under its profile, a national item's UTF-16BE bytes, a bit
    /// item's boolean positions spliced into a shared byte.</summary>
    private EmitStmt PutLeaf(DataItem leaf, HostType type, EmitExpr value, EmitExpr at, EmitExpr member, EmitExpr buffer, EmitExpr parameter)
    {
        PicInfo pic = leaf.Pic!;
        EmitStmt Copy(EmitExpr chars) => b.Do(b.Call(RuntimeRefs.String.CopyTo, NationalWindow.PositionsOf(leaf) is not null ? b.Call(RuntimeRefs.NationalImage.Bytes, null, chars) : chars,
            b.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan, [Char]), null, buffer, Bytes(at))));
        switch (type.Kind)
        {
            case HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec:
                return Copy(HostEntryEmitter.FormatImage(b, HostEntryEmitter.Unsigned16(b, pic, HostEntryEmitter.Land(b, value, ProfileOf(leaf), parameter, member)), ProfileOf(leaf)));
            case HostTypeKind.Index:
                return Copy(b.Call(RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile, null, SeedNodes.ToInt128(b, value), ProfileOf(leaf)));
            case HostTypeKind.Float:
                // (float)(value): an explicit cast to float rounds to binary32 even from a float (C# emits conv.r4 for it, ECMA-335 III.3.27), as the image codec's store does
                return Copy(pic.IsSingle
                    ? b.Call(RuntimeRefs.CobolNum.FormatImageSingle, null, b.Convert(value, new PrimitiveType(Primitive.Single),
                        EmitTypeText.Is(value.Type, Primitive.Single) ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked), ProfileOf(leaf))
                    : b.Call(RuntimeRefs.CobolNum.FormatImageFloat, null, value, ProfileOf(leaf)));
            case HostTypeKind.Text when BitLayout.IsBitLeaf(leaf):
                return b.Do(b.Call(RuntimeRefs.CobolBits.WriteWindowInto, null, buffer, at,
                    b.Call(RuntimeRefs.HostLanding.LandText, null, value, I(pic.Length), Flag(false), Flag(true), parameter, member)));
            case HostTypeKind.Text:
                return Copy(b.Call(RuntimeRefs.HostLanding.LandText, null, value, I(NationalWindow.PositionsOf(leaf) ?? leaf.ByteWidth), Flag(leaf.Justified),
                    Flag(pic.Category is PicCategory.Boolean), parameter, member));
            default:
                throw new InvalidOperationException(
                    $"PublishedRecordEmitter: the member '{leaf.CobolName}' ({type.Kind}) has no image (Renders admits none)");
        }
    }

    /// <summary>One member decoded from the image <c>__s</c> (<c>__TryGet</c>).</summary>
    private IEnumerable<EmitStmt> GetMember(RecordMethods r, DataItem root, DataItem group, Member m, Parameters p, Local ok)
    {
        if (m.IsComponent) yield break;   // a component has no image: it is decoded from the carrier (EmitVar)
        EmitExpr[] name = [p["__name"], S(m.Name)];
        var result = b.AddressOf(p.At("__r"));
        if (m.Occurs == 0)
        {
            foreach (var s in Decode(m, v => Set(r, m, result, v), Position(group, m, p["__at"], null), name, p, ok)) yield return s;
            yield break;
        }
        EmitStmt[] Occurrence(Local i) => [.. Decode(m, v => b.Do(b.Store(b.ElementAt(Get(r, m, result), Ld(i)), v)), Position(group, m, p["__at"], i), Each(name, i), p, ok)];
        if (m.Depending is not { } dep)
        {
            yield return Loop(_ => I(m.Occurs), Occurrence);
            yield break;
        }
        // The table's current occurrences are the DEPENDING ON item's content, decoded by the validity rule and within the table's bounds (ISO §2023:13.18.38.4 GR7); the
        // occurrences past them are undefined there and are not decoded.
        var n = b.NewLocal("__n", Int);
        yield return b.Block(
            b.LocalDecl(n),
            b.If(b.Call(RuntimeRefs.HostLanding.TryOccurrences, null, DependingImage(root, group, dep, p["__s"], p["__at"], buffer: false), ProfileOf(dep), I(m.Minimum),
                    I(m.Occurs), Name(name), S(dep.CobolName!), b.AddressOf(p.At("__bad")), b.AddressOf(b.LocalAt(n), EmitRefKind.Out)),
                b.Block(Set(r, m, result, b.NewArray(m.ArrayElement, Ld(n))), Loop(_ => Ld(n), Occurrence)),
                b.Block(Assign(ok, Flag(false)))));
    }

    /// <summary>A member's decode into <paramref name="assign"/>: a nested record by its own <c>__TryGet</c>, an elementary member by <see cref="GetLeaf"/>.</summary>
    private IEnumerable<EmitStmt> Decode(Member m, Func<EmitExpr, EmitStmt> assign, EmitExpr at, EmitExpr[] name, Parameters p, Local ok)
    {
        if (m.Record is { } record)
        {
            var g = b.NewLocal("__g", record);
            yield return b.Block(b.LocalDecl(g),
                b.If(b.Call(new RecordMethods(record).TryGet, null, p["__s"], p["__c"], at, Dot(name), b.AddressOf(p.At("__bad")), b.AddressOf(b.LocalAt(g), EmitRefKind.Out)),
                    b.Block(assign(Ld(g))), b.Block(Assign(ok, Flag(false)))));
            yield break;
        }
        foreach (var s in GetLeaf(m.Item, m.Type, assign, at, Name(name), p["__c"], p["__s"], p.At("__bad"), ok)) yield return s;
    }

    /// <summary>One elementary member decoded from the image <paramref name="image"/> at bit position <paramref name="at"/>: a numeric item by the one validity rule (a failure
    /// clears <c>__ok</c>), every other item as its storage holds it. <paramref name="cell"/> holds a pointer or object reference: the record's scope, or an element cell of a
    /// dynamic-capacity table of references (kb/Work PB3273).</summary>
    private IEnumerable<EmitStmt> GetLeaf(DataItem leaf, HostType type, Func<EmitExpr, EmitStmt> assign, EmitExpr at, EmitExpr name, EmitExpr cell, EmitExpr image,
        EmitPlace bad, Local ok)
    {
        PicInfo pic = leaf.Pic!;
        // A pointer or object reference is its managed slot's value (CobolPtr.SlotRead, the read every description of the area makes); an image alone (FromImage) holds no
        // reference, so the member keeps its null state.
        if (SlotWindow.CarriedBySlot(leaf))
        {
            var carrier = CarrierTypes.Of(pic.Carrier);
            yield return assign(b.Conditional(b.IsNull(cell), SeedNodes.DefaultOf(b, pic, pic.Carrier),
                b.Call(new MethodInstance(RuntimeRefs.CobolPtr.SlotRead, [carrier]), null, cell, Bytes(at), SeedNodes.DefaultOf(b, pic, pic.Carrier))));
            yield break;
        }
        var chars = Characters(leaf, b.Call(RuntimeRefs.String.Substring, image, Bytes(at), I(leaf.ByteWidth)));
        switch (type.Kind)
        {
            case HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec:
                yield return HostEntryEmitter.NumericDecode(b, type, pic, chars, ProfileOf(leaf), () => name, assign, bad, Assign(ok, Flag(false)));
                break;
            // An INDEX data item is of class index, of which no class condition may be asked ("Identifier-1 shall not reference a data item of class index", ISO
            // §2023:8.8.4.4.3 SR1), so the validity rule does not apply: its eight bytes are the value the program stored, and the codec decodes them as the record struct's
            // GroupImageCodec does.
            case HostTypeKind.Index:
                yield return assign(SeedNodes.FromInt128(b, b.Call(RuntimeRefs.CobolNum.ParseImage, null, chars, ProfileOf(leaf)), Long));
                break;
            // The image codec's own decode (the record struct's GroupImageCodec decodes a float leaf the same way): the record's bytes are the host's, not a windowed leaf a
            // statement reads, so NumericRenderer.WindowedNum is not the reader here. A floating-point member's host type is its own carrier (§2023:4.3's table), so the
            // decode is the codec's, exactly as an elementary floating-point formal's write-back takes its cell's value.
            case HostTypeKind.Float:
                // the carrier's explicit cast, which rounds the decoded value to the carrier's precision (conv.r4 or conv.r8, as C# emits for an identity cast of a float)
                yield return assign(b.Convert(b.Call(pic.IsSingle ? RuntimeRefs.CobolNum.ParseImageSingle : RuntimeRefs.CobolNum.ParseImageFloat, null, chars, ProfileOf(leaf)),
                    CarrierTypes.Of(pic.Carrier), ConversionKind.Identity));
                break;
            case HostTypeKind.Text when BitLayout.IsBitLeaf(leaf):
                yield return assign(b.Call(RuntimeRefs.CobolBits.ReadWindow, null, image, at, I(pic.Length)));
                break;
            case HostTypeKind.Text:
                yield return assign(chars);
                break;
            default:
                throw new InvalidOperationException(
                    $"PublishedRecordEmitter: the member '{leaf.CobolName}' ({type.Kind}) has no image (Renders admits none)");
        }
    }
}
