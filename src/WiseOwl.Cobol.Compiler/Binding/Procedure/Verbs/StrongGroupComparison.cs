// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>⛔ ISO §2023:8.8.4.2.12 — THE COMPARISON OF TWO STRONGLY-TYPED GROUP ITEMS, lowered at bind to the comparisons
/// of their elementary items:
/// <para>"When two strongly-typed group items are compared, each elementary item of the first operand is compared
/// with the corresponding elementary item of the second operand, in accordance with the rules for comparison of
/// elementary items and in the order in which the elementary items are specified in the strongly-typed group items.
/// This comparison proceeds until a pair of elementary items is unequal or the final pair of elementary items is
/// compared. The operand that contains the elementary item that is greater than the corresponding elementary item
/// is determined to be the greater operand. Two strongly-typed group operands are determined to be equal if all
/// pairs of corresponding elementary items are equal."</para>
/// <para>⛔ WHY A LOWERING AND NOT AN IMAGE. The relation is not emitted as ONE whole-group character-image
/// comparison, which is element order only when every leaf's character image happens to order like its value: a
/// FLOAT leaf's image orders by its sign/exponent characters (<c>-5 &lt; 3</c> would answer GE), a SIGNED DISPLAY leaf's
/// overpunch does not order algebraically (it would need staging as COBOL0899), a pointer leaf has no image at all
/// (the run unit would abort), and a collating sequence with equal weights makes image-unequal leaves element-equal.
/// Each elementary pair is instead a <see cref="BoundRelational"/> over the two leaves' own places, so every leaf
/// kind compares by the SAME rule an explicit relation between those two items uses (§2023:8.8.4.2.4 numeric,
/// §2023:8.8.4.2.7/.9 alphanumeric/national under the collating sequence, §2023:8.8.4.2.8 boolean, §2023:8.8.4.2.16 pointer) —
/// the NEXT leaf kind is automatic, because there is nothing here that knows about kinds.</para>
/// <para>The lexicographic order is composed from each pair's strict relation and its equality:
/// <c>A &lt; B ⟺ a₁ &lt; b₁ ∨ (a₁ = b₁ ∧ (a₂ &lt; b₂ ∨ (a₂ = b₂ ∧ …)))</c>, terminating in FALSE for a strict
/// operator and TRUE for <c>&lt;=</c> / <c>&gt;=</c> ("equal if all pairs … are equal") — built in halves
/// (<see cref="Before"/>) so its nesting is logarithmic in the number of elementary items. Written that way — rather
/// than as "not greater" — the relation stays exact for an UNORDERED pair (a NaN float leaf under native
/// arithmetic, §2023:8.8.4.2.4): neither less, nor equal, so every ordering over it is false, as the pair's own
/// relation says. Evaluation is short-circuit, so no pair after the first unequal one is read ("proceeds until a
/// pair of elementary items is unequal") and none of its checks can fire.</para></summary>
internal sealed class StrongGroupComparison(BinderContext ctx)
{
    /// <summary>One thing the walk of an operand reaches, in declaration order: an elementary item or a dynamic-capacity table, with the run-time
    /// condition under which it exists (it lies in an occurrence of an occurs-depending table beyond its minimum) or null when it always does.</summary>
    private closed record Element(BoundCondition? Present);

    /// <summary>An elementary item.</summary>
    private sealed record Leaf(Place Place, BoundCondition? Present) : Element(Present);

    /// <summary>A dynamic-capacity table: what one occurrence of it holds, at the occurrence number <paramref name="Var"/>, and its current capacity.</summary>
    private sealed record Table(MethodLocal Var, AllCount Count, List<Element> Occurrence, BoundCondition? Present) : Element(Present);

    /// <summary>One corresponding pair. Null on one side is a part of an element that only the larger of two tables has, which is compared with spaces
    /// (§2023:14.6.9.3).</summary>
    private readonly record struct ElementPair(Element? Left, Element? Right)
    {
        /// <summary>The condition under which the pair takes part. It is the same for both operands (<see cref="WalkTable"/>).</summary>
        public BoundCondition? Present => (Left ?? Right)!.Present;
    }

    /// <summary>The first <see cref="StatementLocalRole.TableComparisonOccurrence"/> ordinal of the next relation.</summary>
    private int _nextTable;

    /// <summary>The relation <paramref name="left"/> <paramref name="op"/> <paramref name="right"/> between two
    /// strongly-typed groups of the same type, as the condition over their elementary items — or null, with
    /// <paramref name="unbuilt"/> naming the member this implementation cannot yet reach.</summary>
    public BoundCondition? Lower(Place left, Place right, RelationalOperator op, out string? unbuilt)
    {
        unbuilt = null;
        if (PlaceCursor.Over(left) is not { } lc || PlaceCursor.Over(right) is not { } rc)
        {
            unbuilt = $"the storage form of '{left.Item.DisplayNameOrMember}'";
            return null;
        }
        var ll = new List<Element>();
        var rl = new List<Element>();
        // The two walks number the tables they reach alike, so corresponding tables share one occurrence counter.
        int leftTables = _nextTable, rightTables = _nextTable;
        if (!Walk(lc, lc, present: null, ll, ref leftTables, ref unbuilt) || !Walk(rc, rc, present: null, rl, ref rightTables, ref unbuilt)) return null;
        _nextTable = Math.Max(leftTables, rightTables);
        // "the CORRESPONDING elementary item": §2023:8.5.3.1 makes two type declarations equivalent when "for each
        // elementary item in one type declaration there is a corresponding elementary item in the other type
        // declaration, starting at the same relative byte or bit position" — a correspondence of ELEMENTARY items by
        // position, not of the declarations' group structure (two equivalent declarations in different source
        // elements may group their leaves differently). Declaration order is position order once REDEFINES entries
        // are set aside, so the two leaf lists pair by index.
        if (!SameElements(ll, rl))
        {
            unbuilt = $"the elementary items of '{left.Item.DisplayNameOrMember}' (the operands' elementary items do not correspond)";
            return null;
        }
        var pairs = Pairs(ll, rl);
        return op switch
        {
            RelationalOperator.Equal => AllEqual(pairs),
            RelationalOperator.NotEqual => new BoundNot(AllEqual(pairs)),
            RelationalOperator.Less or RelationalOperator.LessOrEqual => Lexicographic(pairs, RelationalOperator.Less, allEqualAnswer: op == RelationalOperator.LessOrEqual),
            RelationalOperator.Greater or RelationalOperator.GreaterOrEqual => Lexicographic(pairs, RelationalOperator.Greater, allEqualAnswer: op == RelationalOperator.GreaterOrEqual),
            _ => throw new InvalidOperationException($"relation operator '{op}' is not one §2023:8.8.4.2 defines"),
        };
    }

    /// <summary>Collect the elementary items beneath <paramref name="cur"/> in declaration order ("in the order in
    /// which the elementary items are specified"), each with the condition under which it takes part.</summary>
    private bool Walk(PlaceCursor cur, PlaceCursor root, BoundCondition? present, List<Element> leaves, ref int tables, ref string? unbuilt)
    {
        foreach (var child in ComparedChildren(cur.Item))
        {
            if (cur.Child(child) is not { } ccur)
            {
                unbuilt = $"the member '{child.DisplayName}' (a REDEFINES storage tier)";
                return false;
            }
            bool ok = child.IsDynamicTable ? WalkDynamicTable(child, ccur, root, present, leaves, ref tables, ref unbuilt)
                : child.IsTable ? WalkTable(child, ccur, root, present, leaves, ref tables, ref unbuilt)
                : child.IsGroup ? Walk(ccur, root, present, leaves, ref tables, ref unbuilt)
                : Add(leaves, ccur.ToPlace(), present);
            if (!ok) return false;
        }
        return true;
    }

    private static bool Add(List<Element> leaves, Place leaf, BoundCondition? present)
    {
        leaves.Add(new Leaf(leaf, present));
        return true;
    }

    /// <summary>The dynamic-capacity table <paramref name="table"/>. Its capacity is a run-time value of each operand (§2023:8.5.1.9), so its occurrences
    /// are not written out: the elements of one occurrence are reached at the occurrence number the comparison counts.</summary>
    private bool WalkDynamicTable(DataItem table, PlaceCursor cur, PlaceCursor root, BoundCondition? present, List<Element> leaves, ref int tables,
        ref string? unbuilt)
    {
        var occurrence = new StatementLocal(StatementLocalRole.TableComparisonOccurrence, tables++);
        if (OccurrenceCounts.Current(table, cur.StoragePath, ctx.Refs.Places) is not { } count
            || cur.DynamicElement(new PositionLocal(occurrence)) is not { } element)
        {
            unbuilt = $"the dynamic-capacity table '{table.DisplayName}' (a storage form its occurrences are not reached in)";
            return false;
        }
        var parts = new List<Element>();
        if (table.IsGroup ? !Walk(element, root, present: null, parts, ref tables, ref unbuilt) : !Add(parts, element.ToPlace(), present: null)) return false;
        leaves.Add(new Table(occurrence, count, parts, present));
        return true;
    }

    /// <summary>Every occurrence of the table <paramref name="table"/>, in order — each one's elementary items are
    /// "the elementary items … specified" in the group, one occurrence after another.
    /// <para>⚠ AN OCCURS-DEPENDING TABLE'S OCCURRENCES BEYOND ITS MINIMUM EXIST ONLY UP TO THE DEPENDING VALUE:
    /// §2023:13.18.38.4 GR8 makes a strongly-typed group with such a table an occurs-depending group item, of which "only
    /// that part of the table area that is specified by the value of the data item referenced by data-name-1 at the
    /// start of the operation will be used" (a) outside the group, b) inside it and sending — a comparison operand
    /// is never receiving). ONE count answers for BOTH operands: data-name-1 outside the group is one item for every
    /// group of the type; inside it, §2023:13.18.38.3 SR20 places it BEFORE the table ("shall not occupy a byte position
    /// within the range of the first byte position defined by the data description entry containing the OCCURS
    /// clause and the last byte position defined by the record description entry") and SR22 lets nothing but the
    /// table's own subordinates follow the table — so the two counts were already compared, as elementary items, and
    /// found equal before the first occurrence is reached. The occurrence is therefore present in both or in
    /// neither, and "neither" ends the comparison (nothing follows the table).</para></summary>
    private bool WalkTable(DataItem table, PlaceCursor cur, PlaceCursor root, BoundCondition? present, List<Element> leaves, ref int tables,
        ref string? unbuilt)
    {
        int max = table.Occurs ?? table.OccursSpec?.Max ?? 0, always = max;
        Place? count = null;
        if (table.OccursSpec is { Depending: { } dep } odo)
        {
            always = odo.Min;
            count = CountPlace(odo, dep, root);
            if (count is null)
            {
                unbuilt = $"the OCCURS DEPENDING ON object of '{table.DisplayName}'";
                return false;
            }
        }
        for (int k = 1; k <= max; k++)
        {
            BoundCondition? here = present;
            if (k > always)
            {
                // ISO §2023:13.18.38.4 GR8 — occurrence k takes part iff data-name-1 ≥ k.
                var exists = new BoundRelational(new BoundFieldOperand(count!), RelationalOperator.GreaterOrEqual, new BoundNumericLiteral(k.ToString()));
                here = present is null ? exists : new BoundLogical(LogicalOperator.And, [present, exists]);
            }
            PlaceCursor occurrence = cur.Indexed(new PositionConstant(k));
            bool ok = table.IsGroup ? Walk(occurrence, root, here, leaves, ref tables, ref unbuilt)
                : Add(leaves, occurrence.ToPlace(), here);
            if (!ok) return false;
        }
        return true;
    }

    /// <summary>The place of data-name-1 as the operand rooted at <paramref name="root"/> holds it: an item inside
    /// the group is reached through the group's own cursor (so a subscripted group's subscripts stay on the path);
    /// one outside it is the item itself, and so is a COBOL-2002 object written with subscripts, whose literals select every
    /// table level it lies under (<see cref="PlaceBuilder.ResolveDepending"/>). Null when the item sits under an OCCURS within
    /// the group.</summary>
    private Place? CountPlace(OccursSpec odo, DataItem dep, PlaceCursor root)
    {
        if (odo.DependingOccurrence.Arity > 0 || !OdoModel.IsWithin(dep, root.Item)) return ctx.Refs.Places.ResolveDepending(odo);
        var chain = new List<DataItem>();
        for (DataItem? n = dep; n is not null && !ReferenceEquals(n, root.Item); n = n.Parent) chain.Add(n);
        chain.Reverse();
        PlaceCursor? cur = root;
        foreach (var step in chain)
        {
            if (step.IsTable || cur is null) return null;
            cur = cur.Child(step);
        }
        return cur?.ToPlace();
    }

    /// <summary>The subordinate entries that are elementary items or groups of STORAGE, in declaration order.
    /// Condition-names and level-66 entries describe no storage of their own. ⚠ DETERMINATION: an entry with a
    /// REDEFINES clause (and its subordinates) is not a separate elementary item of the comparison — it describes
    /// the storage of the entry it redefines, which is already compared at that entry's position (the same
    /// exclusion §2023:8.5.1.12.1 makes for group compatibility, "any subordinate data items that specify the
    /// REDEFINES clause … are ignored", and §2023:14.9.20.4 GR5a.3 for INITIALIZE).</summary>
    private static List<DataItem> ComparedChildren(DataItem group) =>
        [.. group.StorageChildren.Where(c => (c.IsGroup || c.IsElementary) && c.Renames is null)];

    /// <summary>Do the two operands' elements correspond one to one: an elementary item to an elementary item, a table to a table whose occurrences
    /// correspond?</summary>
    private static bool SameElements(List<Element> left, List<Element> right) =>
        left.Count == right.Count && left.Zip(right).All(p => (p.First, p.Second) switch
        {
            (Table l, Table r) => SameElements(l.Occurrence, r.Occurrence),
            (Leaf, Leaf) => true,
            _ => false,
        });

    /// <summary>The corresponding pairs of two lists whose elements correspond.</summary>
    private static List<ElementPair> Pairs(List<Element> left, List<Element> right) => [.. left.Zip(right, (l, r) => new ElementPair(l, r))];

    /// <summary>"Two strongly-typed group operands are determined to be equal if all pairs of corresponding
    /// elementary items are equal." A pair that is absent from both operands is not a pair.</summary>
    private static BoundCondition AllEqual(List<ElementPair> pairs) => AllEqual(pairs, 0, pairs.Count);

    /// <summary>Every pair in [<paramref name="from"/>, <paramref name="to"/>) equal — ONE flat conjunction.</summary>
    private static BoundCondition AllEqual(List<ElementPair> pairs, int from, int to) =>
        new BoundLogical(LogicalOperator.And, [.. pairs.Skip(from).Take(to - from).Select(p => Guarded(p, Relation(p, RelationalOperator.Equal), whenAbsent: true))]);

    /// <summary>The lexicographic order over <paramref name="pairs"/> with the strict per-pair operator
    /// <paramref name="strict"/> (see the type's summary); <paramref name="allEqualAnswer"/> is the relation's
    /// answer when every pair is equal — true for <c>&lt;=</c> / <c>&gt;=</c> (<c>strict ∨ all-equal</c>), false for
    /// <c>&lt;</c> / <c>&gt;</c>.</summary>
    private static BoundCondition Lexicographic(List<ElementPair> pairs, RelationalOperator strict, bool allEqualAnswer)
    {
        if (pairs.Count == 0) return Constant(allEqualAnswer);
        BoundCondition before = Before(pairs, 0, pairs.Count, strict);
        return allEqualAnswer ? new BoundLogical(LogicalOperator.Or, [before, AllEqual(pairs)]) : before;
    }

    /// <summary>"The first unequal pair in [<paramref name="from"/>, <paramref name="to"/>) is ordered by
    /// <paramref name="strict"/>" — false when every pair there is equal.
    /// <para>⛔ SPLIT IN HALVES, NOT CHAINED PAIR BY PAIR. The chain <c>a₁ &lt; b₁ ∨ (a₁ = b₁ ∧ (a₂ &lt; b₂ ∨ …))</c>
    /// nests one level per elementary item, and a strong group's OCCURS table makes that count arbitrary: at 1000
    /// leaves the recursion over the nested condition overflows the COMPILER's stack.
    /// The halves are the same order — <c>before(L ++ R) = before(L) ∨ (equal(L) ∧ before(R))</c> — and
    /// nest only log₂ n deep; <c>equal(L)</c> is one flat conjunction. Evaluation stays short-circuit: the right half
    /// is read only when the left half is wholly equal ("proceeds until a pair of elementary items is
    /// unequal").</para></summary>
    private static BoundCondition Before(List<ElementPair> pairs, int from, int to, RelationalOperator strict)
    {
        if (to - from == 1)
        {
            var p = pairs[from];
            // An absent occurrence is neither ordered nor — below — unequal: the comparison has ended equal there,
            // and every later pair is absent with it (WalkTable).
            return Guarded(p, Relation(p, strict), whenAbsent: false);
        }
        int mid = from + (to - from) / 2;
        return new BoundLogical(LogicalOperator.Or, [Before(pairs, from, mid, strict),
            new BoundLogical(LogicalOperator.And, [AllEqual(pairs, from, mid), Before(pairs, mid, to, strict)])]);
    }

    /// <summary><paramref name="step"/> when the pair is present; <paramref name="whenAbsent"/> otherwise.</summary>
    private static BoundCondition Guarded(ElementPair p, BoundCondition step, bool whenAbsent) =>
        p.Present is not { } present ? step
        : whenAbsent ? new BoundLogical(LogicalOperator.Or, [new BoundNot(present), step])
        : new BoundLogical(LogicalOperator.And, [present, step]);

    /// <summary>The comparison of one corresponding pair. Two elementary items are compared "in accordance with the rules for comparison of elementary
    /// items": the relation between them, rendered by the same rules as any relation written between them. Two tables are compared by
    /// §2023:14.6.9.3 (<see cref="TableRelation"/>), and what only the larger table has is compared with spaces.</summary>
    private static BoundCondition Relation(ElementPair p, RelationalOperator op) => p switch
    {
        { Left: Leaf l, Right: Leaf r } => new BoundRelational(new BoundFieldOperand(l.Place), op, new BoundFieldOperand(r.Place)),
        { Left: Leaf l } => WithSpaces(l.Place, op, spacesFirst: false),
        { Right: Leaf r } => WithSpaces(r.Place, op, spacesFirst: true),
        _ => TableRelation((Table?)p.Left, (Table?)p.Right, op),
    };

    /// <summary>⛔ ISO §2023:14.6.9.3 over two corresponding dynamic-capacity tables: correspondingly numbered elements first, then "each successive
    /// remaining element of the larger table with spaces". A capacity is never compared, so tables that differ only in elements equal to spaces are equal.
    /// <para>§2023:8.8.4.2.12 speaks of the elementary items that correspond and says nothing of an element the other table does not have. The table rule
    /// is the one the standard states for it, and it reaches this pair because two groups of one type are compatible groups (§2023:8.5.1.12.1), whose
    /// corresponding tables §2023:14.6.9.3 compares "subordinate to the comparison of two compatible groups".</para>
    /// <para>One side is null when the table lies in an element that only the larger of two enclosing tables has: every element of it is then compared
    /// with spaces.</para></summary>
    private static BoundTableComparison TableRelation(Table? left, Table? right, RelationalOperator op)
    {
        TableComparisonStep Step(List<ElementPair> pairs) =>
            new(op == RelationalOperator.Equal ? null : Before(pairs, 0, pairs.Count, op), AllEqual(pairs));
        return new BoundTableComparison((left ?? right)!.Var, left?.Count, right?.Count,
            Both: left is null || right is null ? null : Step(Pairs(left.Occurrence, right.Occurrence)),
            LeftOnly: left is null ? null : Step([.. left.Occurrence.Select(e => new ElementPair(e, null))]),
            RightOnly: right is null ? null : Step([.. right.Occurrence.Select(e => new ElementPair(null, e))]));
    }

    /// <summary>An elementary item of a remaining element compared with spaces (§2023:14.6.9.3), the figurative constant SPACE standing for the element the
    /// other table does not have. ⚠ DETERMINATION D-STRONG-TABLE-SPACES: an item whose comparison with SPACE the standard defines (§2023:8.8.4.2.1: class
    /// alphabetic, alphanumeric or national, and by §2023:8.8.4.2.5 a numeric integer of usage display or national) is compared by that rule. Any other item
    /// holds a value that is not spaces, so it is not equal to them, and where the pair is ordered (never for class boolean, message-tag, object or
    /// pointer, §2023:8.8.4.2.3 SR4) the item is the greater.</summary>
    private static BoundCondition WithSpaces(Place item, RelationalOperator op, bool spacesFirst)
    {
        BoundOperand field = new BoundFieldOperand(item), spaces = new BoundFigurative('S');
        if (IntrinsicArgumentRules.ClassOfItem(item.Item) is CobolClass.Boolean or CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer
            || RelationComparability.Breach(field, spaces) is not null)
            return Constant(op == (spacesFirst ? RelationalOperator.Less : RelationalOperator.Greater));
        return spacesFirst ? new BoundRelational(spaces, op, field) : new BoundRelational(field, op, spaces);
    }

    /// <summary>A constant condition — an empty conjunction is TRUE (the EVALUATE ANY convention of
    /// <see cref="BoundLogical"/>), its negation FALSE.</summary>
    private static BoundCondition Constant(bool value) =>
        value ? new BoundLogical(LogicalOperator.And, []) : new BoundNot(new BoundLogical(LogicalOperator.And, []));
}
