// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// ⛔ THE LEAF VECTOR OF A STRONGLY-TYPED GROUP, AS NODES (kb/Work PB7251; DESIGN-emit-tree.md section 4). §2023:14.8.2.2 makes the two sides of an activation crossing and of a
/// same-type MOVE "of the same type", and the vector (<c>object?[]</c>, one entry a member) is the neutral carrier between their storage forms. A record struct answers it through its
/// generated <c>AsLeaves()</c> and takes it back through <c>WithLeaves</c> (<see cref="RecordStructMembers"/>). A group in a storage cell (a parameter that "operates as if the
/// formal parameter occupies the same storage area as the argument", §2023:14.6.4) is a class whose members are windows over the cell's image and its managed slots, so its vector is
/// composed member by member through <see cref="PlaceCursor"/>, the one walk from a resolved group place down to its subordinates, in the order and the carrier forms the record
/// struct's <c>AsLeaves()</c> boxes its physical fields (<c>RecordStructEmitter.LeafMembers</c>): a nested group as its own vector, a fixed table as an array of its occurrences (a
/// table of groups as an array of their vectors), a dynamic-capacity table as its current occurrences, an elementary item as its field value, and after the members the implicit
/// fillers of a bit group (§2023:8.5.1.6.3), one string of boolean positions an entry.
/// </summary>
internal sealed partial class PlaceTree
{
    private static readonly EmitType NullableObject = new NullableType(new PrimitiveType(Primitive.Object));
    private static readonly ArrayType LeafVector = new(NullableObject);
    private static readonly IReadOnlyDictionary<string, TypeDecl> NoDeclaredTypes = new Dictionary<string, TypeDecl>();

    /// <summary>The leaf vector of the strongly-typed group <paramref name="group"/>: a record struct's <c>AsLeaves()</c>, a group in a storage cell composed member by member.</summary>
    public EmitExpr GroupLeaves(Place group) => Leaves(group, slotsFromPositions: false);

    /// <summary>The <see cref="GroupLeaves"/> vector of a group whose storage IMAGE was just written, with each pointer or message-tag leaf the value its positions now hold (the
    /// token decode of DOC-A.1-212 and DOC-A.1-216): a RECEIVE's area, whose tags it then resolves against the message's slots (<c>AsyncMessaging.Resolved</c>). A record struct's
    /// <c>FromImage</c> already decoded them, so its <c>AsLeaves()</c> is the vector; a storage cell keeps a slot leaf's value in its managed slot beside the bytes, which an image
    /// written through the group's byte window does not reach, so the leaf is decoded from its positions instead.</summary>
    public EmitExpr ImagedGroupLeaves(Place group) => Leaves(group, slotsFromPositions: true);

    private EmitExpr Leaves(Place group, bool slotsFromPositions) => PlaceCursor.Over(group) is ViewCursor view
        ? CellLeaves(view, 0, slotsFromPositions)
        : group switch
        {
            MemberPlace m => StructCall(m.Path, AccessDir.Sending, RecordStructMembers.AsLeaves),
            DynTablePlace d => StructCall(d.Path, AccessDir.Sending, RecordStructMembers.AsLeaves),
            OdoGroupPlace o => Leaves(o.Inner, slotsFromPositions),
            _ => throw new InvalidOperationException($"the leaf vector of a {group.GetType().Name}, which no strongly-typed group is (ActivationCrossing.LeafCarried)"),
        };

    /// <summary>The inverse of <see cref="GroupLeaves"/>: the record struct with every field made from <paramref name="leaves"/> by its generated <c>WithLeaves</c> (which recreates a
    /// dynamic-capacity table in the receiver's own description), stored through <see cref="Write"/>; for a group in a storage cell, each member stored through its own window (the
    /// inverse walk of <see cref="CellLeaves"/>).</summary>
    public EmitStmt WriteGroupLeaves(Place group, EmitExpr leaves) => PlaceCursor.Over(group) is ViewCursor view
        ? _b.Block([.. CellLeavesStore(view, leaves, 0)])
        : group switch
        {
            MemberPlace m => Write(group, StructCall(m.Path, AccessDir.Sending, RecordStructMembers.WithLeaves, leaves)),
            // the element is received into, and its record struct is remade from the leaves: both references are receiving ones (§2023:8.5.1.9.3)
            DynTablePlace d => AfterValue(d, leaves, held => _b.Do(_b.Store(PathPlace(d.Path, AccessDir.Receiving), StructCall(d.Path, AccessDir.Receiving, RecordStructMembers.WithLeaves, held)))),
            OdoGroupPlace o => WriteGroupLeaves(o.Inner, leaves),
            _ => throw new InvalidOperationException($"the leaf vector stored into a {group.GetType().Name}, which no strongly-typed group is (ActivationCrossing.LeafCarried)"),
        };

    /// <summary>The members of a leaf-carried group in the order its record struct declares them: every subordinate group and elementary item (a condition-name or a RENAMES entry
    /// occupies no storage), exactly the <c>PhysicalModel</c> field walk. No REDEFINES can collapse two of them into one field: §2023:13.18.44.3 SR14 bars data-name-2 from being
    /// "an item subordinate to a strongly-typed group item", and only a strongly-typed group is leaf-carried.</summary>
    private static IEnumerable<DataItem> LeafFieldsOf(DataItem group) => group.Children.Where(c => c.IsGroup || c.IsElementary);

    /// <summary>The leaf vector of the cell-backed group at <paramref name="cur"/> (<see cref="GroupLeaves"/>). <paramref name="depth"/> keeps the occurrence variables of nested
    /// tables apart; <paramref name="slotsFromPositions"/> reads a token-carrying slot leaf from its positions (<see cref="ImagedGroupLeaves"/>).</summary>
    private EmitExpr CellLeaves(PlaceCursor cur, int depth, bool slotsFromPositions)
    {
        EmitExpr Leaf(Place p) => slotsFromPositions && p is RedefViewPlace { Coding: SlotWindow } v && SlotWindow.CarriesTokenImage(v.ViewItem)
            ? SlotFromImage(v)
            : WholeLeaf(p, LeafCarrierRead(p));
        var parts = new List<EmitExpr>();
        foreach (var c in LeafFieldsOf(cur.Item))
        {
            var at = cur.Child(c) ?? throw new InvalidOperationException($"no cursor reaches '{c.CobolName}' (kb/Work PB2087)");
            string k = $"__lk{depth}";
            if (c.IsDynamicTable)
            {
                // a dynamic-capacity table: its CURRENT occurrences, each in its element's form
                var element = at.DynamicElement(CSharpLocal.Position(k)) ?? throw new InvalidOperationException($"no element cursor reaches '{c.CobolName}' (kb/Work PB3139)");
                var table = CellTable(at);
                var count = _b.Convert(_b.Call(Instance(DynTableCapacity, (GenericInstance)table.Type), table), Int, ConversionKind.NumericNarrowUnchecked);
                parts.Add(Occurrences(k, count, NullableObject,
                    () => c.IsGroup ? Boxed(CellLeaves(element, depth + 1, slotsFromPositions)) : Boxed(As(Leaf(element.ToPlace()), VectorType(c)))));
            }
            else if (c.Occurs is int n)
            {
                parts.Add(c.IsGroup
                    ? Occurrences(k, _b.Constant(Int, n), NullableObject, () => Boxed(CellLeaves(at.Indexed(CSharpLocal.Position(k)), depth + 1, slotsFromPositions)))
                    : Occurrences(k, _b.Constant(Int, n), VectorType(c), () => As(Leaf(at.Indexed(CSharpLocal.Position(k)).ToPlace()), VectorType(c))));
            }
            else parts.Add(c.IsGroup ? CellLeaves(at, depth + 1, slotsFromPositions) : Boxed(Leaf(at.ToPlace())));
        }
        // the implicit filler after the members (§2023:8.5.1.6.3): one string of boolean positions per entry, the record struct's `__bf` field, a table's pad as every gap back to back
        foreach (var filler in BitLayout.WindowFillersOf(cur.Item))
        {
            if (filler.Gaps == 0) { parts.Add(Boxed(Read(FillerGap(cur, filler, null).ToPlace()))); continue; }
            string k = $"__lk{depth}";
            var gaps = _b.Call(new MethodInstance(RuntimeRefs.Enumerable.Select, [Int, Text]), null, _b.Call(RuntimeRefs.Enumerable.Range, null, _b.Constant(Int, 1), _b.Constant(Int, filler.Gaps)),
                IndexLambda(k, Text, () => Read(FillerGap(cur, filler, CSharpLocal.Position(k)).ToPlace())));
            parts.Add(Boxed(_b.Call(RuntimeRefs.String.Concat_IEnumerable_String, null, gaps)));
        }
        return _b.ArrayInit(NullableObject, [.. parts.Select(Element)]);
    }

    /// <summary><c>Enumerable.ToArray(Enumerable.Select(Enumerable.Range(1, count), k =&gt; value))</c>: occurrences 1 to <paramref name="count"/> of a table, each built by
    /// <paramref name="value"/> over the occurrence variable <paramref name="k"/>, as an array of <paramref name="element"/>.</summary>
    private EmitExpr Occurrences(string k, EmitExpr count, EmitType element, Func<EmitExpr> value) =>
        _b.Call(new MethodInstance(RuntimeRefs.Enumerable.ToArray, [element]), null,
            _b.Call(new MethodInstance(RuntimeRefs.Enumerable.Select, [Int, element]), null, _b.Call(RuntimeRefs.Enumerable.Range, null, _b.Constant(Int, 1), count),
                IndexLambda(k, element, value)));

    /// <summary>The lambda <c>k =&gt; value</c> of <c>Func&lt;int, T&gt;</c>, its occurrence variable bound (<see cref="Bind"/>) while <paramref name="value"/> is built, so every
    /// position that names it reads it. A table nested in a table reads the enclosing lambda's occurrence variable from inside its own lambda, which
    /// <see cref="Closures.Lambda"/> captures.</summary>
    private Lambda IndexLambda(string k, EmitType result, Func<EmitExpr> value)
    {
        var occurrence = _b.NewLocal(k, Int);
        EmitExpr body;
        using (Bind(new CSharpLocal(k), _b.LocalAt(occurrence))) body = value();
        return Closures.Lambda(_b, [occurrence], [_b.Return(body)], new GenericInstance(RuntimeRefs.Types.Func_2, [Int, result]), isStatic: false);
    }

    /// <summary>The statements that store the leaf vector <paramref name="leaves"/> into the cell-backed group at <paramref name="cur"/>, the exact inverse of
    /// <see cref="CellLeaves"/>, member by member.</summary>
    private ImmutableArray<EmitStmt> CellLeavesStore(PlaceCursor cur, EmitExpr leaves, int depth)
    {
        var vector = _b.NewLocal($"__lv{depth}", LeafVector);
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        statements.Add(_b.LocalDecl(vector, _b.Convert(leaves, LeafVector, ConversionKind.Reference)));
        int i = 0;
        EmitExpr Slot(int index) => _b.Load(_b.ElementAt(_b.Load(_b.LocalAt(vector)), _b.Constant(Int, index)));
        foreach (var c in LeafFieldsOf(cur.Item))
        {
            var at = cur.Child(c) ?? throw new InvalidOperationException($"no cursor reaches '{c.CobolName}' (kb/Work PB2087)");
            var slot = Slot(i++);
            if (c.IsDynamicTable)
            {
                // §2023:14.6.9.2: the receiving table is recreated with the sender's occurrences, each element cell the recreation seeds taking one occurrence's vector through
                // the same walk
                statements.Add(Recreate(at, c, slot, depth));
            }
            else if (c.Occurs is int n)
            {
                var occurrence = _b.NewLocal($"__lk{depth}", Int);
                Declare(new CSharpLocal(occurrence.Name), occurrence);
                var k = _b.Load(_b.LocalAt(occurrence));
                var index = _b.Binary(BinaryOp.Subtract, k, _b.Constant(Int, 1));
                var indexed = at.Indexed(CSharpLocal.Position(occurrence.Name));
                var body = c.IsGroup
                    ? CellLeavesStore(indexed, _b.Load(_b.ElementAt(_b.Convert(slot, LeafVector, ConversionKind.Reference), index)), depth + 1)
                    : [LeafCarrierWrite(indexed.ToPlace(), _b.Load(_b.ElementAt(_b.Convert(slot, new ArrayType(VectorType(c)), ConversionKind.Reference), index)))];
                statements.Add(_b.For([_b.LocalDecl(occurrence, _b.Constant(Int, 1))], _b.Binary(BinaryOp.LessOrEqual, k, _b.Constant(Int, n)), _b.PostIncrement(occurrence),
                    _b.Block(body)));
            }
            else statements.Add(c.IsGroup ? _b.Block(CellLeavesStore(at, slot, depth + 1)) : LeafCarrierWrite(at.ToPlace(), Unboxed(slot, VectorType(c))));
        }
        // the inverse of the filler entries CellLeaves appends: a table's pad takes its gaps from the entry in turn
        foreach (var filler in BitLayout.WindowFillersOf(cur.Item))
        {
            var slot = _b.Convert(Slot(i++), Text, ConversionKind.Reference);
            if (filler.Gaps == 0) { statements.Add(Write(FillerGap(cur, filler, null).ToPlace(), slot)); continue; }
            int bits = filler.Item.Pic!.Length;
            var occurrence = _b.NewLocal($"__lk{depth}", Int);
            Declare(new CSharpLocal(occurrence.Name), occurrence);
            var k = _b.Load(_b.LocalAt(occurrence));
            var from = _b.Binary(BinaryOp.Multiply, _b.Binary(BinaryOp.Subtract, k, _b.Constant(Int, 1)), _b.Constant(Int, bits));
            statements.Add(_b.For([_b.LocalDecl(occurrence, _b.Constant(Int, 1))], _b.Binary(BinaryOp.LessOrEqual, k, _b.Constant(Int, filler.Gaps)), _b.PostIncrement(occurrence),
                _b.Block(Write(FillerGap(cur, filler, CSharpLocal.Position(occurrence.Name)).ToPlace(), _b.Call(RuntimeRefs.String.Substring_Int32_Int32, slot, from, _b.Constant(Int, bits))))));
        }
        return statements.ToImmutable();
    }

    /// <summary>The recreation of the cell-backed dynamic-capacity table member <paramref name="c"/> at <paramref name="at"/> from the vector entry <paramref name="slot"/>:
    /// <c>CobolDynTable.Recreate(parts, null, (e, part) =&gt; { if (part is not null) { store } return e; })</c>, each element cell the recreation seeds taking one occurrence
    /// through <see cref="CellLeavesStore"/> (a group) or its window's store.</summary>
    private EmitStmt Recreate(PlaceCursor at, DataItem c, EmitExpr slot, int depth)
    {
        var table = CellTable(at);
        var tableType = (GenericInstance)table.Type;
        var cellType = tableType.Args[0];
        // the part is an object? of the delegate; its parameter states the object (a nullable annotation is the parameter's, never its type's, D10)
        var cell = _b.NewLocal($"__le{depth}", cellType);
        var part = _b.NewLocal($"__lp{depth}", new PrimitiveType(Primitive.Object));
        var partValue = _b.Load(_b.LocalAt(part));
        ImmutableArray<EmitStmt> store;
        using (Bind(new CSharpLocal(cell.Name), _b.LocalAt(cell)))
        {
            var element = ViewCursor.AtElementCell(c, new CSharpLocal(cell.Name));
            store = c.IsGroup ? CellLeavesStore(element, partValue, depth + 1) : [LeafCarrierWrite(element.ToPlace(), Unboxed(partValue, VectorType(c)))];
        }
        var lambda = Closures.Lambda(_b, [cell, part], [_b.If(_b.IsNull(partValue, negated: true), _b.Block(store), null), _b.Return(_b.Load(_b.LocalAt(cell)))],
            new GenericInstance(RuntimeRefs.Types.Func_3, [cellType, NullableObject, cellType]), isStatic: false);
        return _b.Do(_b.Call(new MethodInstance(Instance(RuntimeRefs.CobolDynTable_1.Recreate, tableType), [NullableObject]), table,
            // the entry cast to the vector it is, then viewed as the parameter's IReadOnlyList<object?> (an array's reference conversion, no run-time test)
            _b.Convert(_b.Convert(slot, LeafVector, ConversionKind.Reference), new GenericInstance(RuntimeRefs.Types.IReadOnlyList_1, [NullableObject]), ConversionKind.Reference),
            _b.Constant(NullableObject, null), lambda));
    }

    /// <summary>The cursor at the implicit filler <paramref name="filler"/> of the cell-backed group at <paramref name="cur"/>: at gap <paramref name="gap"/> (1-based) of a table's
    /// pad, null for a run's tail (<see cref="WindowFiller"/>).</summary>
    private static PlaceCursor FillerGap(PlaceCursor cur, WindowFiller filler, Position? gap)
    {
        var at = gap is null ? cur : cur.Child(filler.Subject)?.Indexed(gap);
        return at?.Child(filler.Item) ?? throw new InvalidOperationException($"no cursor reaches the implicit filler of '{cur.Item.CobolName}' (kb/Work PB3598)");
    }

    /// <summary>The <c>CobolDynTable</c> of the cell-backed dynamic-capacity table member at <paramref name="at"/> (its <see cref="PlaceCursor.StoragePath"/>).</summary>
    private EmitExpr CellTable(PlaceCursor at) =>
        Value(Walk(at.StoragePath ?? throw new InvalidOperationException($"no table path reaches '{at.Item.CobolName}' (kb/Work PB3139)"), AccessDir.Sending));

    /// <summary>The characters <paramref name="leaf"/> of the item at <paramref name="p"/> at the item's own number of positions, which a window has unless a subscript can select no
    /// occurrence: the twin of the record struct's own leaf (<c>RecordStructEmitter.WholeLeaf</c>), a number and a boolean item being whole as <see cref="Read"/> gives them.</summary>
    private EmitExpr WholeLeaf(Place p, EmitExpr leaf) =>
        EmitTypeText.Is(leaf.Type, Primitive.String) && CanSelectNone(p)
            && p.Item is { IsDynamicLength: false, Pic: { Category: not (PicCategory.Numeric or PicCategory.Boolean) } pic }
            ? _b.Call(RuntimeRefs.CobolString.Store, null, leaf, _b.Constant(Int, p.Item.ByteWidth / Math.Max(1, pic.BytesPerPosition)), _b.Constant(Bool, false),
                _b.Constant(new PrimitiveType(Primitive.Char), ' '))
            : leaf;

    /// <summary>An elementary member's value in its RECORD-STRUCT carrier form. A window over the cell's bytes reads a native fixed-point or floating-point member as its storage
    /// image, so it is decoded to the native carrier through the one crossing decode (<see cref="NumValue.CarrierOfImage"/>); every other member's window already reads its field's
    /// form (characters, a boolean string, a managed slot).</summary>
    private EmitExpr LeafCarrierRead(Place p) => IsNativeImageWindow(p) ? NumValue.CarrierOfImage(_b, Read(p), p.Item, Profile(p.Item)) : Read(p);

    /// <summary>The inverse of <see cref="LeafCarrierRead"/>: a record-struct carrier value stored into the member.</summary>
    private EmitStmt LeafCarrierWrite(Place p, EmitExpr value) => IsNativeImageWindow(p) ? WriteCarrier(p, value) : Write(p, value);

    /// <summary>True for an identity-coded cell window over a member that a leaf vector carries as a native number: a numeric item with an image byte form whose record-struct
    /// field is that number (the <c>PhysicalModel</c> numeric-leaf test, not string-stored), and one that is in a record struct whatever this record holds
    /// (<see cref="NativeInEveryStruct"/>).</summary>
    private static bool IsNativeImageWindow(Place p) =>
        p is RedefViewPlace { Coding: null } && p.Item is { Pic.HasImageByteForm: true } && (!p.Item.StoreAsImage || NativeInEveryStruct(p.Item));

    /// <summary>A floating-point or index item: the storage form pass gives it its image only as a member of a class that is held as characters, so of two groups of one type the
    /// record struct has the number and the storage cell its image.</summary>
    private static bool NativeInEveryStruct(DataItem item) => item.Pic is { IsFloat: true } or { Usage: Usage.Index };

    /// <summary>The type a leaf vector carries the elementary member <paramref name="item"/> in: its record-struct field's, whichever of the two forms this record has.</summary>
    private static EmitType VectorType(DataItem item) =>
        item.StoreAsImage && NativeInEveryStruct(item) ? CarrierTypes.Of(item.Pic!.Carrier) : item.ElementTreeType();

    /// <summary>A token-carrying slot leaf decoded from the eight positions its window holds (DOC-A.1-212, DOC-A.1-216): a message tag by <c>MessageTagImage.TagOf</c>, a pointer by
    /// <c>PointerImage</c>'s decode of its kind.</summary>
    private EmitExpr SlotFromImage(RedefViewPlace v)
    {
        var image = _b.Call(Window, null, Value(Walk(v.Backing, AccessDir.Sending)), WindowStart(v), _b.Constant(Int, v.Width));
        return v.ViewItem.Pic!.Category switch
        {
            PicCategory.MessageTag => _b.Call(RuntimeRefs.MessageTagImage.TagOf, null, image),
            PicCategory.Pointer => _b.Call(RuntimeRefs.PointerImage.DataPointerOf, null, image),
            PicCategory.ProgramPointer => _b.Call(RuntimeRefs.PointerImage.ProgramPointerOf, null, image),
            PicCategory.FunctionPointer => _b.Call(RuntimeRefs.PointerImage.FunctionPointerOf, null, image),
            _ => throw new InvalidOperationException($"'{v.ViewItem.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
        };
    }

    /// <summary><paramref name="value"/> as <paramref name="type"/>, the cast the text writes before boxing a leaf: itself when it is of that type, an implicit reference conversion
    /// to the nullable form of a reference type; any other pair is a defect of the leaf's read.</summary>
    private EmitExpr As(EmitExpr value, EmitType type) => value.Type == type ? value
        : type is NullableType { Inner: var inner } && inner == value.Type ? _b.Convert(value, type, ConversionKind.Reference, isImplicit: true)
        : throw new InvalidOperationException($"a leaf read as {EmitTypeText.Format(value.Type)} where its record-struct field is {EmitTypeText.Format(type)}");

    /// <summary>The vector entry <paramref name="slot"/> as the elementary field type <paramref name="type"/>: unboxed when a value type, cast when a reference.</summary>
    private EmitExpr Unboxed(EmitExpr slot, EmitType type) =>
        _b.Convert(slot, type, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, type) ? ConversionKind.Unbox : ConversionKind.Reference);

    /// <summary><paramref name="value"/> as <c>(object?)</c>: boxed when a value, a reference conversion when a reference.</summary>
    private EmitExpr Boxed(EmitExpr value) =>
        _b.Convert(value, NullableObject, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, value.Type) ? ConversionKind.Box : ConversionKind.Reference);

    /// <summary>A part of the vector as its <c>object?</c> element: itself when already of that type, else the implicit reference conversion of an array.</summary>
    private EmitExpr Element(EmitExpr part) => part.Type == NullableObject ? part : _b.Convert(part, NullableObject, ConversionKind.Reference, isImplicit: true);
}
