// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>⛔ THE INITIALIZER OF A RECORD-STRUCT FIELD, asked where the field is written (kb/Work PB6279): a table's
/// occurrence runs, a group's composed members (or the slices of its §2023:13.18.63.4 GR5 area,
/// <see cref="GroupValueSlicer.AreaInit"/>), a leaf's VALUE through the one recipe (<see cref="ValueInitializer"/>), a
/// Tier-B backing's initial image (<see cref="ImageInitializer.AreaImage"/>) and a stored implicit filler's zero positions.
/// It reads the declaration-only layout (<see cref="PhysicalModel"/>) and sits ABOVE both initializers, so every dependency
/// is a constructor parameter and nothing is wired back after construction: the layout used to carry each field's
/// initializer text, which made it depend on the initializers that walk it (a four-type cycle of set-once <c>null!</c>
/// properties) and keyed its memo on every context an initializer varies with. Built by <see cref="DataEmitter"/>.</summary>
internal sealed class FieldInitializer(EmitContext ctx, PhysicalModel phys, ValueInitializer vals, ImageInitializer images, GroupValueSlicer slicer)
{
    /// <summary>The C# initializer for a field: an array literal for an OCCURS table (every element initialized so
    /// none is left at <c>default</c>), a composed object-initializer for a group, else the elementary VALUE.
    /// <para><paramref name="outer"/> is the OCCURRENCE CONTEXT — the subscripts of every OCCURS level already
    /// entered on the way down from the record root, most inclusive first. It is empty for a level-01/77 field and
    /// grows by one at each OCCURS entry, so at any leaf it is exactly the tuple §2023:13.18.63.3 SR20 keys a Format 2
    /// (table) VALUE by, and <see cref="DataItem.ValueAt"/> can answer "what initializes THIS occurrence" without
    /// the caller knowing which entry in the chain wrote the clause (kb/Work PB505). Threading it is what lets a
    /// table VALUE live on an entry SUBORDINATE to the OCCURS (SR18) and span several dimensions (GR12's
    /// odometer); before it, both were refused.</para></summary>
    /// <param name="recipe">The rule this seed is composed by (<see cref="SeedRecipe"/>) — the initial state
    /// everywhere except inside the INITIALIZED seed of a dynamic-capacity table's new elements.</param>
    public string FieldInit(DataItem item, Subscripts outer = default, SeedRecipe recipe = SeedRecipe.InitialState)
    {
        recipe = ValueInitializer.RecipeFor(item, recipe);
        // A DYNAMIC-capacity table (§2023:13.18.38 Format 4, D9): an out-of-line CobolDynTable seeded per occurrence with
        // the SAME one-occurrence initializer the fixed path repeats (heed DEVLOG 643 — seed EVERY occurrence). Opens
        // at FROM (min), raised to the §2023:13.18.63.4 GR16 initial capacity when a table VALUE applies; TO is the
        // expected capacity.
        // ⛔ TWO SEEDS WHEN INITIALIZED IS WRITTEN (kb/Work PB1267). The occurrences the table OPENS with belong to
        // the initial state (this call's own recipe); an element a STATEMENT creates later belongs to §2023:8.5.1.9.5 —
        // "any elementary items not referenced as receiving operands in a statement that creates new elements in
        // that table are first initialized as though they had been the subject of a statement of the form
        // INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT" — so it takes the SeedRecipe.Initialize
        // composition. The two differ on a VALUE-less numeric-edited leaf (edited ZERO vs the background), under an
        // OPTIONS INITIALIZE fill, and under a group-level VALUE; where they compose the same text the second seed
        // is omitted (null), so the common table carries one lambda. Without INITIALIZED "the content of any
        // unreferenced locations in the new table element and the content of the other new occurrences are
        // undefined", and the initial-state seed is a conforming choice for it (docs/CONFORMANCE.md DOC-A.1-61).
        if (item.IsDynamicTable)
            return ValueInitializer.DynTableNew(item, item.EmitElementType(), (o, r) => ElementInit(item, outer.With(o), r), recipe,
                valuesSeedInitialState: true, outer);
        // ⛔ A FIXED TABLE IS BUILT AT RUN TIME FROM ITS OCCURRENCE RUNS (kb/Work PB1722): one element composed per
        // run period (TableValueRuns — one uniform run when no table VALUE is in the subtree), never one array-literal
        // element per occurrence. The literal grew with the element count whether or not a VALUE was written: a
        // 1000 x 1000 table emitted 20 MB of C# and took 35 s and 1.9 GB to compile.
        if (item.Occurs is { } n)
            return OccurrenceRunEmit.Array(item.EmitElementType(), n, TableValueRuns.Of(item, outer, n),
                o => ElementInit(item, outer.With(o), recipe), outer.Count);
        return ElementInit(item, outer, recipe);
    }

    /// <summary>ONE table element / one non-table field at <paramref name="subs"/>: a group composes its members
    /// (or takes its own §2023:13.18.63.4 GR5 area VALUE), an elementary item takes the literal its VALUE clause gives
    /// this occurrence.</summary>
    private string ElementInit(DataItem item, Subscripts subs, SeedRecipe recipe) =>
        item.IsGroup ? ComposedInit(item, subs, recipe)
        : StringSeed.TryBuild(ctx, vals, item, item.ValueAt(subs), recipe, subs, out var seed) ? EmitHole.Text(seed)   // a node in the field's text (kb/Work PB6882, decision 1)
        : NumericSeed.TryBuild(ctx, vals, item, item.ValueAt(subs), recipe, subs, out var number) ? EmitHole.Text(number)
        : FloatSeed.TryBuild(ctx, vals, item, item.ValueAt(subs), recipe, subs, out var real) ? EmitHole.Text(real)
        : vals.InitializerFor(item, subs, recipe);

    /// <param name="subs">The OCCURRENCE CONTEXT — the subscripts of every OCCURS level entered on the way down
    /// from the record root (see <see cref="FieldInit"/>). It selects WHICH occurrence's
    /// group-level VALUE this composition deposits (§2023:13.18.63.4 GR12–GR15 through <see cref="DataItem.ValueAt"/>)
    /// and travels on to the members, whose own table VALUEs are keyed by the same tuple.</param>
    /// <param name="recipe">Under <see cref="SeedRecipe.Initialize"/> a group-level VALUE is not applied: §2023:14.9.20.4
    /// GR5 c) 1. b qualifies only "a data-item format VALUE clause … specified in the data description entry of the
    /// elementary data item", so the members compose one by one (kb/Work PB1267).</param>
    public string ComposedInit(DataItem group, Subscripts subs = default, SeedRecipe recipe = SeedRecipe.InitialState) =>
        slicer.AreaInit(group, subs, recipe)
        ?? $"new {group.StructName} {{ {string.Join(", ", phys.PhysicalChildrenOf(group).Select(f => $"{f.Name} = {InitOf(f, subs, recipe)}"))} }}";

    /// <summary>The initializer of one physical field at the occurrence context <paramref name="subs"/> (the owner's; see
    /// <see cref="FieldInit"/>) under <paramref name="recipe"/>: a stored implicit filler's zero positions (§2023:8.5.1.6.3,
    /// §2023:13.18.63's boolean initial state — as text proportional to the DESCRIPTION, so a pad run of a
    /// hundred-million-occurrence table is a repeat, never a literal, kb/Work PB1722), a Tier-B class backing's initial image
    /// at the class width (the canonical's VALUE seeds it, §2023:13.18.44.3 SR9), or the item's own field initializer.</summary>
    public string InitOf(PhysicalModel.Physical f, Subscripts subs = default, SeedRecipe recipe = SeedRecipe.InitialState) =>
        f.Source switch
        {
            null => f.FillerBits <= 64 ? EmitText.CsLiteral(new string('0', f.FillerBits))
                : RuntimeApi.StrRepeat(EmitText.CsLiteral("0"), $"{f.FillerBits}"),
            { Class: { Tier: RedefinesTier.StringCanonical } cls } c => images.AreaImage(c, cls.Width, subs: subs, recipe: recipe),
            var c => FieldInit(c, subs, recipe),
        };
}
