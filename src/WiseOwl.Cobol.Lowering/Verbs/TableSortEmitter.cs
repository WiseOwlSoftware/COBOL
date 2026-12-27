// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>SORT Format 2, the in-place table sort (ISO §2023:14.9.40.4 GR18-GR24), as emit-tree nodes.</summary>
internal sealed class TableSortEmitter(EmitContext ctx, PlaceTable places, SortKeyEmitter sortKeys)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    private EmitBuilder B => ctx.RequiredTree("an input-output statement").Builder;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("a table SORT is emitted where no unit tree is open");

    /// <summary>SORT Format 2: the in-place table sort (ISO §2023:14.9.40.4 GR18-GR24): a stable typed-comparer sort over
    /// the table's current occurrences, the sorted elements placed back in data-name-2 (GR24). Stability preserves
    /// the pre-sort relative order of equal keys (GR3c DUPLICATES IN ORDER; without the phrase the order is
    /// undefined, GR4, stable is conformant). Numeric keys compare by value (GR19 → the relation-condition rules,
    /// §2023:8.8.4.2, never collated); character keys compare under the §2023:14.9.40.4 GR5-resolved sequence.
    /// <para>The key comparison is one (<see cref="KeyComparer"/>) and the storage form is the only thing that
    /// differs: a table with its own element array sorts that array
    /// (<see cref="ArrayTableSort"/>); a table inside a REDEFINES class, a shared record area or a BASED /
    /// EXTERNAL record has no array, so its element ORDER is sorted and the element images are then placed back
    /// through the class's windows (<see cref="SharedAreaTableSort"/>). Both read their operands through the
    /// rules a relation condition applies (GR19), so SORT and `IF a &gt; b` agree about the same two operands.</para>
    /// <para>The comparer reads the statement's collation carriers, locals of its scope, and the slot gather's nested selections read the element number of the selection around them.</para></summary>
    public ImmutableArray<EmitStmt> EmitTableSort(BoundTableSort ts)
    {
        var b = B;
        using var family = b.Family(EmitFamily.SortAndMerge);
        int id = ctx.Names.Ordinal(NameSequence.Sort);
        var scope = new List<EmitStmt>();
        // The GR5 carriers are materialized before the comparer lambda (a local declared inside it would be
        // rebuilt on every comparison) and only for the classes this statement's keys actually use. `carriers`
        // is scoped to this statement: two keys of one class share the one carrier, and the next statement's
        // carriers are named off its own `id`, so nothing crosses the boundary.
        var carriers = new Dictionary<CollatingClass, Local>();
        var weights = ts.Keys.Select(k => TableWeights(ts.Collating, CollatingSelection.Of(k.Key.OperandPic), id, carriers, scope)).ToList();
        switch (ts.Storage)
        {
            case TableSortStorage.TypedArray typed: ArrayTableSort(ts, typed, id, weights, scope); break;
            case TableSortStorage.SharedArea shared: SharedAreaTableSort(ts, shared, id, weights, scope); break;
            default: throw new InvalidOperationException($"unknown table-sort storage {ts.Storage.GetType().Name}");
        }
        return [.. scope];
    }

    /// <summary>The table's own typed element array, sorted in place (GR18, GR24).</summary>
    private void ArrayTableSort(BoundTableSort ts, TableSortStorage.TypedArray typed, int id, List<Func<EmitExpr>?> weights, List<EmitStmt> scope)
    {
        var b = B;
        var tree = Tree.Places;
        // The element's storage type is final only after the post-bind whole-group analysis (StoreAsImage):
        // read it now, at emit time, never at bind time.
        var element = ts.Table.ElementTreeType();
        // The whole-table path, an index for each enclosing table (§2023:8.4.2.3.3 SR5e); the sort writes the table, so an
        // enclosing dynamic-capacity level is reached through its receiving accessor.
        var tableValue = tree.PathValue(typed.Array, AccessDir.Receiving);
        var table = b.NewLocal(NameStems.TableArray.At(id), tableValue.Type);
        scope.Add(b.Commented(b.LocalDecl(table, tableValue), "SORT table (ISO §2023:14.9.40.4 GR18/GR24, Format 2 — in place)"));
        // Through CobolTable.SortInPlace, never a bare Enumerable.OrderBy: the framework's array sort re-throws a
        // comparer's exception as InvalidOperationException, which would hide a key comparison's fatal COBOL
        // exception condition from the statement guard.
        // GR20, only the current occurrences are sorted and placed back (GR24): an OCCURS DEPENDING table's
        // data-name-1 count (clamped, EC-BOUND-ODO outside, §2023:13.18.38.4 GR7), a dynamic-capacity table's current
        // capacity, a fixed table's whole array.
        var span = new GenericInstance(RuntimeRefs.Types.Span_1, [element]);
        EmitExpr Occurrences() => ts.Count is AllCount.Capacity
            ? b.Call(RuntimeRefs.CobolDynTable_1.get_CurrentOccurrences.On(element), b.Load(b.LocalAt(table)))
            : b.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan_TArray_Int32_Int32, [element]), null, b.Load(b.LocalAt(table)), b.Constant(Int, 0), Int32Count(ts.Count));
        if (typed.KeyWindowOuter is { } outer)
        {
            // A key with no stored field on the element struct (a REDEFINES view): every key is read
            // through its window at an element NUMBER, the numbers are sorted by the one key comparison, and the
            // elements are then placed back by that permutation (GR24), every element is copied out before the first is
            // written back, so no placing disturbs an element still to be read. The windows read the live array, which
            // the sort leaves untouched until the numbers are final.
            var oc = b.NewLocal(NameStems.TableOccurrences.At(id), span);
            var ix = b.NewLocal(NameStems.TableOrder.At(id), new ArrayType(Int));
            var cp = b.NewLocal(NameStems.TableCopy.At(id), new ArrayType(element));
            scope.Add(b.LocalDecl(oc, Occurrences()));
            scope.Add(b.LocalDecl(ix, b.NewArray(Int, b.Call(RuntimeRefs.Span_1.get_Length.On(element), b.AddressOf(b.LocalAt(oc))))));
            scope.Add(ElementLoop(id, () => b.ArrayLength(b.Load(b.LocalAt(ix))), at => b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(ix)), b.Load(b.LocalAt(at))), b.Load(b.LocalAt(at))))));
            var compare = KeyComparer(ts, weights, Int, (key, v) => tree.Read(
                places.Window(key.Key, [.. outer, .. key.PositionsAt(CSharpLocal.OneBased(v.Name))])
                ?? throw new InvalidOperationException($"SORT table '{ts.Table.CobolName}': no window for '{key.Key.CobolName}' — the binder checked it")),
                shared: true);
            var tc = b.NewLocal(NameStems.TableComparer.At(id), compare.DelegateType);
            scope.Add(b.LocalDecl(tc, compare));
            scope.Add(b.Commented(SortInPlace(Int, b.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan_TArray, [Int]), null, b.Load(b.LocalAt(ix))), tc),
                "GR19 — the element order; stable (GR3c)"));
            scope.Add(b.LocalDecl(cp, b.Call(RuntimeRefs.Span_1.ToArray.On(element), b.AddressOf(b.LocalAt(oc)))));
            scope.Add(b.Commented(ElementLoop(id, () => b.ArrayLength(b.Load(b.LocalAt(ix))), at => b.Do(b.Store(
                    b.DerefAt(b.Call(RuntimeRefs.Span_1.get_Item.On(element), b.AddressOf(b.LocalAt(oc)), b.Load(b.LocalAt(at)))),
                    b.Load(b.ElementAt(b.Load(b.LocalAt(cp)), b.Load(b.ElementAt(b.Load(b.LocalAt(ix)), b.Load(b.LocalAt(at))))))))),
                "GR24 — placed back in data-name-2"));
            return;
        }
        var comparer = KeyComparer(ts, weights, element,
            (key, v) => key.MemberChain is not { } chain
                ? throw new InvalidOperationException($"table-sort key '{key.Key.CobolName}' has no member chain in a member-chain sort")
                : chain.Aggregate(b.Load(b.LocalAt(v)), (access, member) => b.Load(b.FieldAt(access,
                    new FieldRef(access.Type as ModuleType ?? throw new InvalidOperationException($"table-sort key member '{member.CobolName}' is read from a {EmitTypeText.Format(access.Type)}, not a record struct"),
                        member.ClrName, member.FieldTreeType(), false)))),
            shared: false);
        var sortComparer = b.NewLocal(NameStems.TableComparer.At(id), comparer.DelegateType);
        scope.Add(b.LocalDecl(sortComparer, comparer));
        scope.Add(b.Commented(SortInPlace(element, Occurrences(), sortComparer), "GR24 — placed back in data-name-2"));
    }

    /// <summary>A table whose storage is a shared byte area: there is no element array, so the
    /// statement sorts the element NUMBERS by the same key comparison (each key read through its own window at the
    /// occurrence the number names) and then places the elements back in that order (GR24). Every element's image
    /// is read before the first is written, so the placing back cannot disturb an element still to be read; a write
    /// through one view is visible through every other view of the class because it is the class's one backing
    /// (§2023:13.18.44.4 GR1). Each element moves whole: everything its description holds (GR24 places the elements):
    /// its bytes in the member's own coding, and every managed pointer slot at every occurrence of an inner OCCURS.</summary>
    private void SharedAreaTableSort(BoundTableSort ts, TableSortStorage.SharedArea shared, int id, List<Func<EmitExpr>?> weights, List<EmitStmt> scope)
    {
        var b = B;
        var tree = Tree.Places;
        // One window per element or key: the item at a 1-based occurrence, an index expression for each enclosing
        // table and then the element's own, through the one place builder, so the offset law is the class's.
        Place At(DataItem item, Position occurrence, params IEnumerable<Position> inner) =>
            places.Window(item, [.. shared.OuterIndexExprs, occurrence, .. inner])
                ?? throw new InvalidOperationException(
                    $"SORT table '{ts.Table.CobolName}': no window for '{item.CobolName}' — the binder checked it");
        var n = b.NewLocal(NameStems.TableCount.At(id), Int);
        var ix = b.NewLocal(NameStems.TableOrder.At(id), new ArrayType(Int));
        EmitExpr N() => b.Load(b.LocalAt(n));
        scope.Add(b.Commented(b.LocalDecl(n, Int32Count(ts.Count)),
            "SORT table over a shared-storage area (ISO §2023:14.9.40.4 GR18/GR20/GR24, Format 2; §2023:13.18.44.4 GR1)"));
        scope.Add(b.LocalDecl(ix, b.NewArray(Int, N())));
        scope.Add(ElementLoop(id, N, at => b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(ix)), b.Load(b.LocalAt(at))), b.Load(b.LocalAt(at))))));
        var compare = KeyComparer(ts, weights, Int, (key, v) => tree.Read(At(key.Key, CSharpLocal.OneBased(v.Name), key.PositionsAt(CSharpLocal.OneBased(v.Name)).Skip(1))), shared: true);
        var tc = b.NewLocal(NameStems.TableComparer.At(id), compare.DelegateType);
        scope.Add(b.LocalDecl(tc, compare));
        scope.Add(b.Commented(SortInPlace(Int, b.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan_TArray, [Int]), null, b.Load(b.LocalAt(ix))), tc),
            "GR19 — the element order; stable (GR3c)"));
        // An element holding a variable-length component moves as its component carrier, not as an image.
        // In a cell-backed class (EXTERNAL) a dynamic-length item or a dynamic-capacity table inside
        // the element lives in the cell's component slots (VarGroupWindow), and the element's contiguous image
        // (§2023:8.5.1.11.2) cannot be cut back into components unambiguously: two dynamic-length items run together, and
        // a dynamic-capacity table beside one takes whatever the take step leaves it. The carrier holds every component apart, so the element
        // placed back (GR24) is the element that was read: at its maximum extent (the whole element, as an activation
        // boundary carries it) and stored as the same storage (no receiving description truncates it).
        bool carried = At(ts.Table, new PositionConstant(1)).Undecorated is RedefViewPlace { Coding: VarGroupWindow };
        EmitExpr ReadElement(Place p) => carried ? tree.CellVarGroupCarrier(p) : tree.Read(p);
        EmitStmt WriteElement(Place p, EmitExpr value) => carried ? tree.WriteCellVarGroupStorage(p, value) : tree.Write(p, value);
        EmitType image = carried ? RuntimeRefs.Types.CobolVarGroup : Str;
        var images = b.NewLocal(NameStems.TableImages.At(id), new ArrayType(image));
        scope.Add(b.LocalDecl(images, b.NewArray(image, N())));
        scope.Add(ElementLoop(id, N, at => Bound(at, () =>
            b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(images)), b.Load(b.LocalAt(at))), ReadElement(At(ts.Table, CSharpLocal.OneBased(at.Name))))))));
        // An element's pointer-class members ride the area's managed slots, not its bytes (DOC-A.1-210):
        // the image holds only their reserved placeholder positions, so each such member's value is read with
        // its element before the first write and written back by the same permutation after the images, which
        // would otherwise leave every pointer behind at its old occurrence.
        // A member under an inner OCCURS (a pointer TABLE in the element) has one slot per inner
        // occurrence: its values are gathered per element as nested arrays, one level per inner OCCURS
        // (SlotWindow.InnerLevelsOf, the binder's own question) (a fixed level at its every occurrence, a
        // dynamic-capacity level at the source element's current capacity) and written back by nested loops bounded by
        // the gathered arrays themselves: the element written above gave each destination element its source's
        // capacities, so every gathered slot has its occurrence again. A member with no inner OCCURS emits exactly the
        // one-level form.
        var slotMembers = SlotWindow.MembersOf(ts.Table).ToList();
        var slots = new List<Local>();
        for (int j = 0; j < slotMembers.Count; j++)
        {
            var member = slotMembers[j];
            var levels = SlotWindow.InnerLevelsOf(member, ts.Table);
            var k = b.NewLocal("__k", Int);
            var element = CSharpLocal.OneBased(k.Name);
            int slot = j;
            EmitExpr Gather(int depth, List<Position> inner)
            {
                if (depth == levels.Count) return tree.Read(At(member, element, inner));
                var q = b.NewLocal(NameStems.TableSlotOccurrence.At(id, slot, depth), Int);
                var count = LevelCount(levels[depth], element, inner);
                return Selected(b.Call(RuntimeRefs.Enumerable.Range, null, b.Constant(Int, 0), count), q,
                    () => Gather(depth + 1, [.. inner, CSharpLocal.OneBased(q.Name)]));
            }
            var gathered = Selected(b.Call(RuntimeRefs.Enumerable.Range, null, b.Constant(Int, 0), N()), k, () => Gather(0, []));
            var sv = b.NewLocal(NameStems.TableSlot.At(id, j), gathered.Type);
            scope.Add(b.LocalDecl(sv, gathered));
            slots.Add(sv);
        }
        scope.Add(b.Commented(ElementLoop(id, N, at => Bound(at, () => WriteElement(At(ts.Table, CSharpLocal.OneBased(at.Name)),
                b.Load(b.ElementAt(b.Load(b.LocalAt(images)), b.Load(b.ElementAt(b.Load(b.LocalAt(ix)), b.Load(b.LocalAt(at))))))))),
            "GR24 — placed back in data-name-2"));
        for (int j = 0; j < slotMembers.Count; j++)
        {
            var member = slotMembers[j];
            int depthCount = SlotWindow.InnerLevelsOf(member, ts.Table).Count;
            var sv = slots[j];
            int slot = j;
            scope.Add(b.Commented(ElementLoop(id, N, at =>
            {
                // the gathered values of the element placed here: sv[ix[at]], then one index per inner level, each loop bounded by the array it walks
                return Bound(at, () => PlaceBack(0, () => b.Load(b.ElementAt(b.Load(b.LocalAt(sv)), b.Load(b.ElementAt(b.Load(b.LocalAt(ix)), b.Load(b.LocalAt(at)))))), []));
                EmitStmt PlaceBack(int depth, Func<EmitExpr> from, List<Position> inner)
                {
                    if (depth == depthCount) return tree.Write(At(member, CSharpLocal.OneBased(at.Name), inner), from());
                    var q = b.NewLocal(NameStems.TableSlotOccurrence.At(id, slot, depth), Int);
                    return b.For([b.LocalDecl(q, b.Constant(Int, 0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(q)), b.ArrayLength(from())), b.PostIncrement(q),
                        b.Block(Bound(q, () => PlaceBack(depth + 1, () => b.Load(b.ElementAt(from(), b.Load(b.LocalAt(q)))), [.. inner, CSharpLocal.OneBased(q.Name)]))));
                }
            }), "GR24 — the element's managed slots travel with its image"));
        }

        // How many occurrences of the inner level one element holds, at the element and the inner occurrences that
        // enclose the level: a fixed (or OCCURS DEPENDING) level's every allocated occurrence (the element's whole
        // storage moves) and a dynamic-capacity level's current capacity (§2023:8.5.1.9), which the binder checked it can
        // address.
        EmitExpr LevelCount(DataItem level, Position element, List<Position> inner) =>
            level.Occurs is { } fixedCount ? b.Constant(Int, checked((int)fixedCount))
            : Int32Count(places.CurrentOccurrenceCount(level, [.. shared.OuterIndexExprs, element, .. inner])
                ?? throw new InvalidOperationException(
                    $"SORT table '{ts.Table.CobolName}': no current capacity for '{level.CobolName}' — the binder checked it"));
    }

    /// <summary><c>for (int __e{id} = 0; __e{id} &lt; bound; __e{id}++) body</c>: the statement's element loop, its counter a fresh local each loop.</summary>
    private For ElementLoop(int id, Func<EmitExpr> bound, Func<Local, EmitStmt> body)
    {
        var b = B;
        var at = b.NewLocal(NameStems.TableElement.At(id), Int);
        return b.For([b.LocalDecl(at, b.Constant(Int, 0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(at)), bound()), b.PostIncrement(at), b.Block(body(at)));
    }

    /// <summary>Runs <paramref name="build"/> with the place tree reading the C# local named by <paramref name="local"/> from that local. The local is a
    /// zero-based counter; a window addresses its one-based occurrence through <c>CSharpLocal.OneBased</c>.</summary>
    private T Bound<T>(Local local, Func<T> build)
    {
        using (Tree.Places.Bind(new CSharpLocal(local.Name), B.LocalAt(local))) return build();
    }

    /// <summary><c>Enumerable.ToArray(Enumerable.Select(source, parameter =&gt; value))</c>: the values <paramref name="value"/> builds for each element number of
    /// <paramref name="source"/>, read as <paramref name="parameter"/>; a selection nested in it reads that parameter too.</summary>
    private EmitExpr Selected(EmitExpr source, Local parameter, Func<EmitExpr> value)
    {
        var b = B;
        var body = Bound(parameter, value);
        var func = new GenericInstance(RuntimeRefs.Types.Func_2, [Int, body.Type]);
        var lambda = Closures.Lambda(b, [parameter], [b.Return(body)], func, isStatic: false);
        var selected = b.Call(new MethodInstance(RuntimeRefs.Enumerable.Select, [Int, body.Type]), null, source, lambda);
        return b.Call(new MethodInstance(RuntimeRefs.Enumerable.ToArray, [body.Type]), null, selected);
    }

    /// <summary><c>CobolTable.SortInPlace(occurrences, comparer)</c> over elements of <paramref name="element"/>.</summary>
    private EmitStmt SortInPlace(EmitType element, EmitExpr occurrences, Local comparer) =>
        B.Do(B.Call(new MethodInstance(RuntimeRefs.CobolTable.SortInPlace, [element]), null, occurrences, B.Load(B.LocalAt(comparer))));

    /// <summary>A table's current occurrence count as the <c>int</c> a span or an array length takes. <see cref="PlaceTree.OccurrenceCount"/> returns a
    /// <c>long</c>: where it only widens an <c>int</c> count (a fixed table's OCCURS integer, an occurs-depending extent), the widening is dropped and the
    /// <c>int</c> is read; otherwise the <c>long</c> is narrowed.</summary>
    private EmitExpr Int32Count(AllCount count) => Tree.Places.OccurrenceCount(count) switch
    {
        Conversion { Kind: ConversionKind.NumericWiden, Operand: { Type: PrimitiveType { Kind: Primitive.Int32 } } narrow } => narrow,
        var wide => B.Convert(wide, Int, ConversionKind.NumericNarrowUnchecked),
    };

    /// <summary>The table sort's key comparer, <c>(__a, __b) =&gt; { … }</c> over two elements of <paramref name="element"/>: one compare per key in significance order
    /// (GR2), DESCENDING inverting the per-key result (GR19a/b), equal on every key returning 0 so the stable sort keeps the pre-sort order (GR19c, GR3c).
    /// <paramref name="operand"/> builds a key's value over one of the two element variables: a member of an element struct for an array table, a window read for a
    /// shared-area table or a REDEFINES-view key (an element number).</summary>
    private Lambda KeyComparer(BoundTableSort ts, List<Func<EmitExpr>?> weights, EmitType element, Func<BoundTableSortKey, Local, EmitExpr> operand, bool shared)
    {
        var b = B;
        var left = b.NewLocal("__a", element);
        var right = b.NewLocal("__b", element);
        var c = b.NewLocal("__c", Int);
        var body = new List<EmitStmt> { b.LocalDecl(c) };
        for (int i = 0; i < ts.Keys.Count; i++)
        {
            var key = ts.Keys[i];
            // GR2: key significance = statement order; GR19a/b: DESCENDING inverts the per-key result.
            var compare = Bound(left, () => Bound(right, () => TableCompare(key, operand(key, left), operand(key, right), weights[i], shared)));
            body.Add(b.Do(b.Store(b.LocalAt(c), compare)));
            EmitExpr result = key.Descending ? b.Unary(UnaryOp.Negate, b.Load(b.LocalAt(c))) : b.Load(b.LocalAt(c));
            body.Add(b.If(b.Binary(BinaryOp.NotEqual, b.Load(b.LocalAt(c)), b.Constant(Int, 0)), b.Block(b.Return(result))));
        }
        body.Add(b.Commented(b.Return(b.Constant(Int, 0)), "GR19c — equal on every key; the stable sort keeps the pre-sort order (GR3c)"));
        return Closures.Lambda(b, [left, right], [.. body], new GenericInstance(RuntimeRefs.Types.Comparison_1, [element]), isStatic: false);
    }

    /// <summary>One table-sort key's <c>int</c> comparison over the key's two operands <paramref name="pa"/> and <paramref name="pb"/> (a member of an element struct, or,
    /// when <paramref name="shared"/>, the value a window read yields), dispatched on the key's class (ISO §2023:14.9.40 GR19 → the relation-condition rules):
    /// numeric keys compare by VALUE (§2023:8.8.4.2.4, never through a collating sequence; an image-stored leaf decodes via its profile), national keys compare their
    /// national character positions under the GR5 national sequence (§2023:8.8.4.2.9), and alphanumeric/ordinary-group keys compare as characters under the GR5
    /// alphanumeric sequence (§2023:8.8.4.2.7); a boolean key does not exist, §2023:14.9.40.3 SR14 c) refuses it. <paramref name="weights"/> already carries that choice.</summary>
    private EmitExpr TableCompare(BoundTableSortKey key, EmitExpr pa, EmitExpr pb, Func<EmitExpr>? weights, bool shared)
    {
        var b = B;
        DataItem k = key.Key;
        // No key is of class boolean (§2023:14.9.40.3 SR14c): "Key data items shall not be of class boolean, object, or
        // pointer", and SortKeyAdmission refuses it at bind (an elementary bit item and a BIT GROUP alike, §2023:13.18.29.4
        // GR1b makes the group a boolean operand). This method carries no boolean comparison arm (§2023:8.8.4.2.8's
        // boolean-zero extension): it would answer a key no program may name.
        if (k.OperandPic is { Category: PicCategory.Boolean })
            throw new InvalidOperationException(
                $"table-sort key '{k.CobolName}' is of class boolean; SortKeyAdmission refuses it before emission (ISO §2023:14.9.40.3 SR14c)");
        // A GROUP-USAGE group is an elementary operand (§2023:13.18.29.4 GR2b) and must not take the
        // AsImage() arm below: a national group's operand value is its m national positions, the generated AsNat(), never AsImage()'s 2m UTF-16BE bytes.
        // Reading it through AsImage() would compare a national group against the alphanumeric weights of its byte
        // pairs. (The bit group, the other group-usage group, is a boolean operand and refused above.)
        if (k.IsAsIfElementary)
            return StrCompare(shared ? pa : StructText(pa, RecordStructMembers.AsNat), shared ? pb : StructText(pb, RecordStructMembers.AsNat), weights);
        // OccurrenceImageCapable, not the stricter whole-group character image: §2023:14.9.40.4 GR19 makes a key comparison identical to a relation condition (key data
        // items are "compared according to the rules for comparison of operands in a relation condition") and an alphanumeric group operand (the GROUP-USAGE
        // groups took the arm above) is treated as an elementary alphanumeric item (§2023:8.8.4.2.1 GR13), compared over its representation, which the relation
        // condition reads through AsImage() on the same gate; the stricter predicate would make SORT and `IF a > b` disagree about the same two operands.
        // The question is of ONE occurrence: a key is one table element or a member of one (§2023:14.9.40.3 SR14a, SR14e), so when the element itself is
        // the key (§2023:14.9.40.4 GR23, or `KEY T` naming the table) the table's own OCCURS DYNAMIC says nothing about it.
        // A group with a dynamic member or a pointer/object-class leaf has no image, and SortKeyAdmission refuses both as keys.
        // Not a bug, and deliberate: a big-endian two's-complement image is not order-preserving across zero, so a group key holding a NEGATIVE binary leaf
        // orders by its bytes and not by its value. That is what the standard prescribes (GR19 defers to the relation-condition rules, which treat an
        // alphanumeric group as an elementary alphanumeric item) and what the same group compared with IF does. A program wanting value order names the
        // elementary numeric item as the key, which takes the by-value arm below.
        if (k.IsGroup)
            return shared || k.OccurrenceImageCapable   // a shared-area window read is the group's byte image
                ? StrCompare(shared ? pa : StructText(pa, RecordStructMembers.AsImage), shared ? pb : StructText(pb, RecordStructMembers.AsImage), weights)
                : throw ImagelessGroup.Unbound(k, "table SORT key");
        return k.Pic switch
        {
            // A windowed numeric key decodes through the one windowed reader (NumericRenderer.WindowedNode), never a lane spelled here: an unsigned
            // 16-byte binary key at or above 2^127 decodes onto its unsigned lane, and a windowed COMP-1/COMP-2 key onto its binary64 value rather than its
            // IEEE-byte string. Both operands are the same item, so the scales agree and the decoded values compare directly: GR19's "rules for comparison of
            // operands in a relation condition" are §2023:8.8.4.2.4's algebraic value for a numeric key. SendingRef.Normal: a key comparison REFERENCES the
            // content of both operands, so §2023:14.6.13.2 GR2 and GR3 apply to a windowed key exactly as to an arithmetic operand.
            { Category: PicCategory.Numeric } pic when k.StoreAsImage =>
                CompareTo(NumericRenderer.WindowedNode(pa, k, pic, SendingRef.Normal, WindowedRead.Arithmetic, ctx.RequiredTree("a table SORT key").Places.Profile(k)).Node,
                    NumericRenderer.WindowedNode(pb, k, pic, SendingRef.Normal, WindowedRead.Arithmetic, ctx.RequiredTree("a table SORT key").Places.Profile(k)).Node),
            // A standard floating-point key's NaN or infinity is EC-DATA-NOT-FINITE when it is compared (§2023:14.6.13.2 GR3), as in an IF.
            { Category: PicCategory.Numeric } pic when SendingRef.Normal.FloatChecked(pic) =>
                CompareTo(new NumNodes(b).FloatSending(pa), new NumNodes(b).FloatSending(pb)),
            { Category: PicCategory.Numeric } => CompareTo(pa, pb),   // by value; COMP-1/2 in IEEE value order
            _ => StrCompare(pa, pb, weights),
        };
    }

    /// <summary>A record struct's text member (<c>AsNat()</c>, <c>AsImage()</c>) of the element member <paramref name="value"/>.</summary>
    private EmitExpr StructText(EmitExpr value, Func<ModuleType, MethodRef> member) =>
        B.Call(member(value.Type as ModuleType ?? throw new InvalidOperationException($"a table-sort group key is a {EmitTypeText.Format(value.Type)}, not a record struct")), value);

    /// <summary>The three-way character comparison, <c>CobolString.Compare</c>: under <paramref name="weights"/>' collation, or the native order with the space pad.</summary>
    private EmitExpr StrCompare(EmitExpr a, EmitExpr b, Func<EmitExpr>? weights) => weights is null
        ? B.Call(RuntimeRefs.CobolString.Compare_String_String_Char, null, a, b, B.Omitted(RuntimeRefs.CobolString.Compare_String_String_Char, 2))
        : B.Call(RuntimeRefs.CobolString.Compare_String_String_CobolCollation, null, a, b, weights());

    /// <summary><c>a.CompareTo(b)</c> of two values of one numeric carrier: the carrier's own total order (an integer's value order, IEEE value order for a
    /// floating-point carrier).</summary>
    private EmitExpr CompareTo(EmitExpr a, EmitExpr b)
    {
        MethodRef compareTo = a.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.Int64.CompareTo,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.Int128.CompareTo,
            PrimitiveType { Kind: Primitive.UInt64 } => RuntimeRefs.UInt64.CompareTo,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.UInt128.CompareTo,
            PrimitiveType { Kind: Primitive.Double } => RuntimeRefs.Double.CompareTo,
            PrimitiveType { Kind: Primitive.Single } => RuntimeRefs.Single.CompareTo,
            PrimitiveType { Kind: Primitive.Decimal } => RuntimeRefs.Decimal.CompareTo,
            var other => throw new InvalidOperationException($"a numeric table-sort key of carrier {EmitTypeText.Format(other)} has no value comparison"),
        };
        return B.Call(compareTo, B.AddressOf(B.ValueAt(a), EmitRefKind.In), b);
    }

    /// <summary>The collation a table-sort key comparison takes, chosen by the key's class (ISO §2023:14.9.40.4 GR5 through the one classifier): the alphanumeric
    /// sequence for an alphabetic/alphanumeric or ordinary group key, the national one for a key of class national, and none for the classes GR5 names no sequence for:
    /// a numeric key never reaches a character comparison and a boolean key compares by value (§2023:8.8.4.2.8, "regardless of their usage"), which is why an alphabet
    /// reordering '0' and '1' must not touch it. A statement alphabet that is not the program's sequence is materialized once per statement into a local carrier (two keys
    /// of one class share it) placed in <paramref name="scope"/>.</summary>
    private Func<EmitExpr>? TableWeights(SortCollation c, CollatingClass cls, int id, Dictionary<CollatingClass, Local> carriers, List<EmitStmt> scope)
    {
        var (def, national, program, name, why) = cls switch
        {
            CollatingClass.Alphanumeric => (c.Alphanumeric, false, ctx.Data.Configuration.Collating, NameStems.TableWeights.At(id), "statement COLLATING SEQUENCE (GR5a)"),
            CollatingClass.National => (c.National, true, ctx.Data.Configuration.NationalCollating, NameStems.TableNationalWeights.At(id), "statement COLLATING SEQUENCE FOR NATIONAL (GR5a)"),
            _ => (null, false, null, "", ""),
        };
        if (def is null) return null;
        var b = B;
        if (ReferenceEquals(def, program)) return () => sortKeys.Weights(def, national)!;
        if (!carriers.TryGetValue(cls, out var carrier))
        {
            carriers[cls] = carrier = b.NewLocal(name, RuntimeRefs.Types.CobolCollation);
            scope.Add(b.Commented(b.LocalDecl(carrier, sortKeys.Weights(def, national)), why));
        }
        return () => b.Load(b.LocalAt(carrier));
    }
}
