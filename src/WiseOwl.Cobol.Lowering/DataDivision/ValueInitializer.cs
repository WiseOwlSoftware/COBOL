// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>Which rule a data-division seed is composed by. The same composition, one element,
/// its members in order, the VALUE recipe at each leaf, serves two occasions the standard words differently:
/// <list type="bullet">
/// <item><see cref="InitialState"/>, §2023:14.6.2.3.2's initial state: the OPTIONS-paragraph background first
/// (action 1), then every VALUE clause, a group-level VALUE included (§2023:13.18.63.4 GR5).</item>
/// <item><see cref="Initialize"/>, every occurrence of a dynamic-capacity table whose OCCURS carries INITIALIZED: one a statement
/// creates (§2023:8.5.1.9.5, "as though they had been the subject of a statement of the form INITIALIZE … WITH FILLER ALL TO
/// VALUE THEN TO DEFAULT") and one the table opens with, because the initial state sets the capacity and "If the INITIALIZED
/// keyword is present in the OCCURS clause, all the occurrences, if any, of the table are then initialized" (§2023:14.6.2.3.2
/// GRL2.6, §2014:14.6.2.1.2.1 GRL2.5), and the whole content of a CONSTANT RECORD, §2023:13.18.15.4 GR1 (
/// chosen once at the root by <see cref="ValueInitializer.RecipeFor"/>). §2023:14.9.20.4 GR5c.1 b qualifies a leaf by "a data-item format VALUE clause … in the
/// data description entry of the ELEMENTARY data item" (so a group-level VALUE is not an INITIALIZE sender), GR6
/// a) 3. makes that leaf's sender "a literal that, when moved to the receiving-operand with a MOVE statement,
/// produces the same result as the initial value of the data item as produced by the application of the VALUE
/// clause" (so a VALUE-bearing leaf composes exactly as it does in the initial state), and GR6 c)'s table gives
/// every other leaf its category's figurative constant, moved to it, edited ZEROES for a numeric-edited item and edited
/// SPACES for an alphanumeric-edited or national-edited one, where the initial state has the background.</item>
/// </list></summary>
internal enum SeedRecipe
{
    /// <summary>§2023:14.6.2.3.2: the background, then every VALUE clause.</summary>
    InitialState,
    /// <summary>§2023:8.5.1.9.5: INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT.</summary>
    Initialize,
}

/// <summary>The §2023:13.18.63 VALUE recipe of the DATA DIVISION: an elementary item's VALUE / figurative /
/// COBOL default in its carrier (<see cref="ElementaryValueSeed"/>), the no-VALUE background, and the one construction of a
/// dynamic-capacity table. A field's initializer (an OCCURS table's runs, a group's composed members) is
/// <see cref="FieldInitializer"/>'s, which asks this recipe for every leaf. Built by
/// <see cref="DataEmitter"/>.</summary>
internal sealed class ValueInitializer(EmitContext ctx)
{
    /// <summary>The storage of a function result's temporary, <c>FunctionResult.Carrier(profile)</c>, which holds zero (<see cref="FormalCarrier.Result"/>).</summary>
    public EmitExpr ResultCarrier(DataItem item)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.InterProgramCommunication);
        return b.Call(RuntimeRefs.FunctionResult.Carrier, null, ctx.RequiredTree("a function result's profile").Places.Profile(item, b.Current));
    }

    /// <summary>The storage of an ANY LENGTH RETURNING item, a detached record that holds <paramref name="content"/> (<see cref="FormalCarrier.Own"/>).</summary>
    public static EmitExpr OwnRecord(EmitExpr content)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(content.Type), null, content);
    }

    /// <summary>The §2023:14.6.2.3.2 action-1 background: shared with <see cref="ImageInitializer"/>
    /// so the native-field arm and the Tier-B image arm cannot answer "what fills a VALUE-less item" differently.
    /// One instance per emitter so its section-root sets are built once.</summary>
    public InitialStateBackground Background { get; } = new(ctx);

    /// <summary>The one choice of SEED recipe for a root: asked at the two roots every seed
    /// enters through, <see cref="FieldInitializer.FieldInit"/> (the record-struct lane) and <see cref="ImageInitializer.ImageInitOf"/>
    /// (the image lane), so the lanes cannot answer it differently. A record described with CONSTANT RECORD has
    /// the content "as though the clause had been omitted and the record had been the subject of an INITIALIZE
    /// statement that is specified with" the FILLER phrase, the VALUE phrase with ALL and the DEFAULT phrase
    /// (§2023:13.18.15.4 GR1): i.e. <see cref="SeedRecipe.Initialize"/>, not the initial state: a VALUE-less numeric-
    /// edited item takes the edited ZERO of §2023:14.9.20.4 GR6c), no OPTIONS INITIALIZE background reaches it (the
    /// INITIALIZE overwrites it), and a group-level VALUE is no sender (GR5 c) 1. b). The flag lives on the
    /// level-01 root (<see cref="DataItem.IsConstantRecord"/>) and a root is where every seed starts, so the
    /// choice is made once here and rides the <paramref name="requested"/> recipe down the subtree.</summary>
    internal static SeedRecipe RecipeFor(DataItem root, SeedRecipe requested) =>
        root.IsConstantRecord ? SeedRecipe.Initialize : requested;

    /// <summary>The one construction of a dynamic-capacity table, from the table's own OCCURS clause,
    /// for both storage lanes: a record struct's typed
    /// <c>CobolDynTable&lt;T&gt;</c> (<see cref="FieldInitializer.FieldInit"/>) and a cell-backed area's table of element cells
    /// (<c>ImageInitializer.CellDynSeeds</c>). <paramref name="elementAt"/> composes occurrence
    /// <c>o</c>'s element under a recipe. The table opens at FROM (min), raised to the §2023:13.18.63.4 GR16 initial capacity when
    /// a table VALUE seeds the initial state (<paramref name="valuesSeedInitialState"/> false only for a plain external
    /// record, §2023:13.18.63.4 GR4a, "If more than one VALUE clause applies, the maximum value thus calculated becomes
    /// the initial capacity"); TO is the expected capacity.
    /// <para>One SEED makes every occurrence, whether the table opens with it or a statement creates it. With the INITIALIZED phrase
    /// both are initialized (<see cref="SeedRecipe.Initialize"/>: §2023:14.6.2.3.2 GRL2.6 and §2023:8.5.1.9.5), each by "the literal in
    /// the VALUE clause that corresponds to the occurrence being initialized" (§2023:14.9.20.4 GR6a.3). Without it the opening
    /// occurrences take the caller's <paramref name="recipe"/>, and a created one, whose content is undefined, takes the
    /// same.</para></summary>
    /// <param name="item">The table's own entry, which has the OCCURS clause.</param>
    /// <param name="elementType">The tree type of one element: the typed element of a record struct's table, or <c>StorageCell</c> for a cell-backed area's.</param>
    /// <param name="elementAt">Composes the element of a 1-based occurrence under a recipe.</param>
    /// <param name="recipe">The recipe of the table's enclosing record, which the INITIALIZED phrase replaces.</param>
    /// <param name="valuesSeedInitialState">Whether a table VALUE raises the capacity the table opens with.</param>
    /// <param name="outer">The occurrence context above the table (one subscript per enclosing OCCURS level), from
    /// which <see cref="TableValueRuns.Of"/> reads the runs the per-occurrence seed switch is built over.</param>
    internal static EmitExpr DynTableNew(DataItem item, EmitType elementType, Func<int, SeedRecipe, EmitExpr> elementAt,
                                         SeedRecipe recipe, bool valuesSeedInitialState, Subscripts outer)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        var s = item.OccursSpec!;
        int min = s.InitialCap ?? 0;
        if (s.Initialized) recipe = SeedRecipe.Initialize;
        var nullableInt = new GenericInstance(RuntimeRefs.Types.Nullable_1, [SeedNodes.IntType]);
        EmitExpr expected = s.ExpectedMax is int e
            ? b.New(RuntimeRefs.Nullable_1.New.On(SeedNodes.IntType), SeedNodes.Int(b, e))
            : b.Constant(nullableInt, null);
        // The phrase itself travels too: §2023:8.5.1.9.5 defines the element a statement creates only where it is written, and a
        // BY REFERENCE formal's view past the capacity shows such an element (CobolDynTable.CreatedAs).
        var initialized = b.Constant(SeedNodes.BoolType, s.Initialized);
        if (!item.ContainsTableValue || !(valuesSeedInitialState || s.Initialized))
        {
            EmitExpr seed = OccurrenceRunEmit.Lambda(b, new GenericInstance(RuntimeRefs.Types.Func_1, [elementType]), [], elementAt(1, recipe));
            return b.New(RuntimeRefs.CobolDynTable_1.New_Func_T_Int32_Nullable_Int32_Boolean.On(elementType), seed, SeedNodes.Int(b, min), expected, initialized);
        }
        int cap = valuesSeedInitialState ? Math.Max(min, item.TableValueInitialCapacity ?? min) : min;
        // A created occurrence is keyed past the opening capacity too, up to the last one a phrase names (TableValueRuns.Reach).
        var runs = TableValueRuns.Of(item, outer, s.Initialized ? Math.Max(cap, TableValueRuns.Reach(item, outer.Count)) : cap);
        EmitExpr seedAt = OccurrenceSwitch(b, elementType, runs, o => elementAt(o, recipe));
        return b.New(RuntimeRefs.CobolDynTable_1.New_Func_Int32_T_Int32_Nullable_Int32_Boolean_Int32.On(elementType), seedAt, SeedNodes.Int(b, min), expected, initialized, SeedNodes.Int(b, cap));
    }

    /// <summary>The one per-occurrence seed switch: <paramref name="elementAt"/>
    /// composes the element of occurrence <c>o</c>, the record-struct lane's typed element, or a cell-backed area's
    /// element cell (<c>ImageInitializer.CellDynSeeds</c>), once per run period over the table's opening capacity
    /// (<paramref name="runs"/>), and <see cref="OccurrenceRunEmit.Switch"/> writes one arm per run.
    /// Occurrence 0 identifies no table element (§2023:13.18.63.3 SR20 admits none below 1), so it is the tuple that
    /// deliberately matches no FROM..TO range: the element as it stands with no table VALUE keyed to it, which every
    /// occurrence outside the runs takes.</summary>
    private static EmitExpr OccurrenceSwitch(EmitBuilder b, EmitType elementType, IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt) =>
        OccurrenceRunEmit.Switch(b, elementType, runs, elementAt, elementAt(0));

    /// <summary>The initializer node of an elementary item, from its VALUE clause or the COBOL default.</summary>
    public EmitExpr InitializerFor(DataItem item, Subscripts subs = default, SeedRecipe recipe = SeedRecipe.InitialState)
        // The one reader for "what initializes this item at this occurrence": DataItem.ValueAt: the Format-1
        // VALUE (the same for every occurrence, §2023:13.18.63.4 GR9) or the Format-2 literal keyed to this subscript
        // tuple (GR12-GR15). The image lane asks the same property, so the two cannot disagree.
        => InitializerFrom(item, item.ValueAt(subs), recipe);

    /// <summary>The one NO-VALUE SEED, both lanes, both recipes: what
    /// a VALUE-less elementary item starts as, or null for the caller's own category baseline (spaces / zero /
    /// boolean zeros / null, which is the result of moving §2023:14.9.20.4 GR6c's figurative constant to an item no editing applies to).
    /// <see cref="SeedRecipe.InitialState"/> asks the §2023:14.6.2.3.2 background; <see cref="SeedRecipe.Initialize"/>
    /// never does (an INITIALIZE sends GR6 c)'s constant, not the OPTIONS fill) and answers the edited categories, whose
    /// receiving item edits the constant of the implicit MOVE (GR4): "Figurative constant ZEROES" to a numeric-edited item is the
    /// edited image of zero (BLANK WHEN ZERO included), "Figurative constant alphanumeric SPACES" / "national SPACES" to an
    /// alphanumeric-edited or national-edited one is the spaces with the picture's insertion characters
    /// (<c>PIC XX/XX</c>: <c>"  /  "</c>). Both are the compile-time compose of <see cref="ValueClauseImage"/>, except a
    /// format-2 (LOCALE) item's, which the locale of the run composes.</summary>
    public EmitExpr? NoValueSeed(EmitBuilder b, DataItem item, PicInfo pic, SeedRecipe recipe)
    {
        if (recipe is SeedRecipe.InitialState) return Background.Seed(b, item, pic);
        if (pic.IsCharacterEdited) return SeedNodes.Text(b, ValueClauseImage.EditedImageOfSpaces(pic));
        if (pic.Category is not PicCategory.NumericEdited) return null;
        if (pic.LocaleEdit is not null) return SeedNodes.LocaleEdit(b, pic, Int128.Zero, 0, item.BlankWhenZero);
        // A figurative ZERO moved to a numeric-edited item is the numeric value zero (§2023:14.9.25.4), at every
        // edition, hence the literal "0" at the 2023 level, where the VALUE rule treats the two identically.
        return ValueClauseImage.EditedImageOfNumericValue(2023, item, pic, "0") is { } z ? SeedNodes.Text(b, z) : null;
    }

    /// <summary>The one §2023:13.18.63 VALUE recipe, with the operand handed in rather than read off the item:
    /// the arm the REPORT SECTION needs. A format-4 VALUE operand lives on the report field
    /// model, not on the synthetic printable item, and a multi-operand clause gives a different operand to each
    /// repetition (§2023:13.18.63.4 GR23), so there is no single <see cref="DataItem.ValueAt"/> to ask; everything
    /// after that lookup (alignment, figuratives, ALL, the numeric-edited compose, the image encodings) is the
    /// same rule and is therefore the same code.
    /// <para>That identity is the point, not a convenience. §2023:13.18.63.4 GR21 imports GR7 into format 4 ("Each
    /// literal is aligned in the associated data item in accordance with 14.6.8 … except that initialization is
    /// not affected by a JUSTIFIED clause and no editing takes place") and GR8 (BLANK WHEN ZERO has no effect
    /// when the literal is alphanumeric or national), and §2023:13.18.63.3 SR34 imports SR11 ("Editing characters in
    /// a picture character-string for an alphanumeric-edited or national-edited data item do not cause editing
    /// of the initial value"). The report emitter does not push a VALUE operand through the SOURCE clause's
    /// implicit MOVE (§2023:13.18.53.4 GR1), which applies exactly the three transforms those rules exclude:
    /// `PIC XXBXX VALUE "AB CD"` would print `AB  C`, `PIC X(5) JUSTIFIED VALUE "AB"` would print `   AB`, and
    /// `PIC ZZZ9 BLANK WHEN ZERO VALUE "0000"` would print spaces, each while the identical working-storage entry,
    /// through this method, is right.</para></summary>
    public EmitExpr InitializerFrom(DataItem item, string? effRaw, SeedRecipe recipe = SeedRecipe.InitialState)
    {
        // The one category/width reader (DataItem.OperandPic), never raw `Pic`, which is null for every
        // group. An elementary item reads identically (OperandPic IS Pic there), and the two group shapes the
        // standard admits as VALUE-clause receivers arrive described rather than crashing: a bit / national group
        // through its §2023:13.18.29.4 GR1b/GR2b as-if PICTURE 1(m) / N(m), an ordinary group through the VALUE
        // clause's own rule for that subject, §2023:13.18.63.3 SR4. §2023:14.9.39.4 GR6 places a
        // level-88 literal in the conditional variable "according to the rules for the VALUE clause" and names a
        // group conditional variable explicitly, so the group arms are this recipe's business and not a second
        // copy of it in the SET emitter.
        var pic = item.OperandPic ?? AsIfAlphanumericGroup(item);
        var b = new EmitBuilder();
        using var family = b.Family(SeedNodes.FamilyOf(pic));

        // A DYNAMIC LENGTH item (ISO §2023:8.5.1.10 / §2023:13.18.19): the field is a native string. §2023:8.6.4, a VALUE clause
        // defines the initial length (MOVE-like, §2023:13.18.63.4 GR7; stored truncated on the right to the LIMIT, no
        // padding); absent a VALUE the initial length is zero (§2023:8.6.4 second sentence, never a fixed-width fill).
        // A figurative VALUE other than `ALL literal` has length one (§2023:8.3.3.6.4 GR3b, FigurativeInitializer fills
        // pic.Length = 1 for the single-symbol X/N picture), so it initializes to a single fill character, not "".
        if (item.HeldInPlace) return b.Default(InPlaceText.Examined);
        if (item.IsDynamicLength)
        {
            // §2023:13.4.4 GR1: "A data-item format or table format VALUE clause specified in the file
            // section is ignored except in the execution of the INITIALIZE statement", and "the initial length of a
            // dynamic-length elementary item is zero". §2023:8.6.4 is the general rule, and the file section overrides it,
            // an INITIALIZE ... TO VALUE reaches its own recipe, not this initial-state reader.
            if (effRaw is not { } dv || item.IsInFileSectionRecord) return SeedNodes.Text(b, "");
            if (FigurativeInitializer(b, dv, pic) is { } figFill) return figFill;
            // `ALL literal-1` is the literal once: no fixed-length item sizes the string, so its length is literal-1's
            // (§2023:8.3.3.6.4 GR3c, §2014:8.3.1.2.5.3 GR2d; docs/conformance D-FIGURATIVE-UNSPECIFIED-LENGTH).
            string content = CobolLiteral.Decode(FigurativeConstants.Classify(dv).AllLiteral ?? dv);
            return b.Call(RuntimeRefs.CobolDynString.Store, null, SeedNodes.Text(b, content), SeedNodes.Int(b, item.DynMaxSize));
        }

        // The NO-VALUE branch: §2023:14.6.2.3.2 action 1, the background. `SeedNodes.DefaultOf` is the
        // no-clause baseline and stays exactly that; when the OPTIONS paragraph wrote an INITIALIZE clause whose
        // section list selects this item, the background is the specified-fill-character instead. Action 1
        // precedes action 2 (the VALUE seed) and this is the only place that ordering has to appear, because a
        // field initializer is one expression. One choke point, shared with the Tier-B image arm, see
        // InitialStateBackground. A numeric leaf stored as its character image (whole-group-aliased / Tier-B) starts at
        // the zero encoding of its own pinned byte form (a windowed float member its IEEE zero).
        if (effRaw is not { } raw)
            return NoValueSeed(b, item, pic, recipe)
                ?? (!item.StoreAsImage ? SeedNodes.DefaultOf(b, pic.InitialState)
                    : pic.IsFloat ? SeedNodes.FormatImageFloat(ctx, b, SeedNodes.FloatLiteral(b, "0", pic.IsSingle), item, pic.IsSingle)
                    : SeedNodes.FormatImage(ctx, b, b.Constant(SeedNodes.LongType, 0L), item));

        return ElementaryValueSeed(b, item, pic, raw, numericAsImage: item.StoreAsImage) ?? SeedNodes.DefaultOf(b, pic.InitialState);
    }

    /// <summary>The one §2023:13.18.63 VALUE recipe per category: the initial content an item with the VALUE
    /// <paramref name="raw"/> starts as, in its VALUE carrier's units, for both storage lanes, the record-struct field
    /// (<see cref="InitializerFrom"/>) and the byte-addressed image (<c>ImageInitializer.CarrierInitOfOne</c>, which applies
    /// only its storage transform on top: a USAGE BIT item's positions packed, a national leaf's characters as byte pairs).
    /// One dispatch serves both lanes: two dispatches, in two orders with two arm sets, would let a fix land in one lane
    /// while the other stays wrong.
    /// Null for a category with no VALUE rule of its own here (the caller's baseline).
    /// <para>The one storage fact the recipe needs is how a NUMERIC item holds a number (<paramref name="numericAsImage"/>):
    /// a native carrier takes the literal (a figurative its category baseline), an image-stored one the BYTES of its
    /// pinned byte form (zoned digits for DISPLAY, radix-2 / BCD for BINARY / PACKED, the IEEE window of a float, V59; a
    /// figurative the zero encoding), so the width is the item's StorageWidth by construction.</para></summary>
    internal EmitExpr? ElementaryValueSeed(EmitBuilder b, DataItem item, PicInfo pic, string raw, bool numericAsImage)
    {
        if (pic.Category is PicCategory.Numeric)
        {
            // CCVS leniency: an ALPHANUMERIC literal VALUE on a NUMERIC item is read AS the numeric literal ISO
            // §2023:13.18.63.3 SR2 asked for (the 85 corpus writes `PIC 999 VALUE "000"`, NC107A's DATA-P; DataBinder's
            // ValidateValueCategory diagnoses it, COBOL1657, and rewrites it to the number under --permissive), the
            // number, encoded as this item stores numbers.
            if (raw.StartsWith('"') && !pic.IsFloat)
            {
                var literal = new NumNodes(b).IntLiteral(EmitText.UnscaledDigitsAtScale(CobolLiteral.Decode(raw), pic.Scale), out _);
                return numericAsImage ? SeedNodes.FormatImage(ctx, b, literal, item) : SeedNodes.AsCarrier(b, literal, pic);
            }
            var figurative = FigurativeInitializer(b, raw, pic);
            if (numericAsImage)
                return pic.IsFloat
                    // A quoted literal never reaches a float here (DataBinder refuses or rewrites it, COBOL1657); the image
                    // lane's zero for it is kept rather than a literal C# cannot compile.
                    ? SeedNodes.FormatImageFloat(ctx, b, SeedNodes.FloatLiteral(b, figurative is null && !raw.StartsWith('"') ? raw : "0", pic.IsSingle), item, pic.IsSingle)
                    // VALUE -0 IS A NEGATIVE ZERO: the item is initialized to the literal's value and sign ("operational signs, which are associated with … signed
                    // numeric literals", §2023:8.5.1.5; §2023:13.18.63.3 SR3 asks a signed item of a signed literal), which StorageFormPass gave an image to hold.
                    : figurative is null && SendersSignStore.IsSignHolder(item) && SendersSignStore.IsNegativeZero(raw) ? SeedNodes.NegativeZeroImage(ctx, b, item)
                    : SeedNodes.FormatImage(ctx, b, figurative is null ? new NumNodes(b).IntLiteral(EmitText.UnscaledDigitsAtScale(raw, pic.Scale), out _) : b.Constant(SeedNodes.LongType, 0L), item);
            if (figurative is not null) return figurative;
            if (pic.IsFloat)
                return raw.StartsWith('"')
                    ? throw new InvalidOperationException($"a quoted VALUE on the floating-point item '{item.CobolName ?? "FILLER"}' reached the initializer (DataBinder refuses or rewrites it, COBOL1657)")
                    : SeedNodes.FloatLiteral(b, raw, pic.IsSingle);
            return SeedNodes.AsCarrier(b, new NumNodes(b).IntLiteral(EmitText.UnscaledDigitsAtScale(raw, pic.Scale), out _), pic);
        }

        // A NUMERIC-EDITED item's NUMERIC VALUE is one question with one answer, asked BEFORE the
        // figurative arm, which would otherwise zero-fill a ZERO the 2023 edition treats as the literal zero.
        if (NumericEditedValueSeed(b, item, pic, raw) is { } editedSeed) return editedSeed;

        // A BOOLEAN item's VALUE is one question with one answer: its declared boolean positions, the
        // carrier; whether those positions are packed is the image lane's storage transform, never the recipe's.
        if (pic.Category is PicCategory.Boolean) return BooleanCarrierOf(b, raw, pic);

        // Figurative constants (ZERO / SPACE / HIGH-VALUE / LOW-VALUE / QUOTE / NULL) fill the item to its width.
        if (FigurativeInitializer(b, raw, pic) is { } fig) return fig;

        // ALL "literal" (§2023:8.3.3.6.2 Format 6, where ALL is REQUIRED): the literal repeated to the item width
        // (ISO §2023:8.3.3.6.4 GR2; §2023:8.3.3.6.3 SR3 forbids a multi-character literal-1 on a numeric item). Read through
        // the one operand classifier, so this arm and the SET store see the same spellings.
        if (AllLiteralValue(b, raw, pic) is { } allFill) return allFill;

        // A numeric-edited item's NUMERIC VALUE was composed above (NumericEditedValueSeed); an alphanumeric
        // literal stores verbatim (§2023:13.18.63.3 SR7 / NOTE 3: the programmer supplies the edited form).
        // National VALUE stores like alphanumeric on the char substrate (§2023:13.18.63.3 SR5, the N"…" literal,
        // whose prefix CobolLiteral.Decode strips).
        return pic.Category is PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National
            ? SeedNodes.StrStore(b, SeedNodes.Text(b, CobolLiteral.Decode(raw)), pic.Length)
            : null;
    }

    /// <summary>The initial image of a numeric-edited item whose VALUE is NUMERIC: the one seed both storage lanes
    /// ask (the record-struct lane, <see cref="InitializerFrom"/>, and the Tier-B / EXTERNAL / BASED / OO-cell image
    /// lane, <c>ImageInitializer.CarrierInitOfOne</c>). Null when the VALUE is not a numeric one
    /// for this item, so the caller falls to its own alphanumeric / figurative arms.
    /// <para>A FORMAT-2 (LOCALE) item's numeric VALUE has no compile-time image (§2023:13.18.40.5 GR11 and
    /// §2023:14.6.6 GR6 make the locale the one current AT THE TIME of editing) so its seed is a runtime
    /// <c>CobolLocaleEdit</c> call (the one producer, <see cref="SeedNodes.LocaleEdit"/>); the
    /// figurative ZERO counts as the literal zero from 2023 on. A quoted literal falls through to the verbatim store
    /// (§2023:13.18.63.3 SR7: the programmer supplies the edited form). Every other numeric-edited item takes the
    /// compile-time image of <see cref="ValueClauseImage.EditedImageOfNumericValue"/> (§2023:13.18.63.3 SR6; below 2023 a figurative
    /// ZERO is the zero-fill the caller keeps).</para></summary>
    internal EmitExpr? NumericEditedValueSeed(EmitBuilder b, DataItem item, PicInfo pic, string raw)
    {
        if (pic.LocaleEdit is not null)
        {
            bool zero = FigurativeKind(raw) == 'Z';
            return !raw.StartsWith('"') && !raw.StartsWith('\'')
                && ValueClauseImage.TryParseNumeric(zero ? "0" : raw, out var luv, out int lsc)
                && (!zero || DialectBehaviors.IsActive(DialectBehavior.NumericEditedValueZeroIsEdited, ctx.Data.DialectLevel))
                ? SeedNodes.LocaleEdit(b, pic, luv, lsc, item.BlankWhenZero)
                : null;
        }
        return NumericEditedImage(item, pic, raw) is { } editedImage ? SeedNodes.Text(b, editedImage) : null;
    }

    /// <summary>The compile-time edited image of a non-locale numeric-edited item's NUMERIC VALUE (§2023:13.18.63.3 SR6), or null.</summary>
    internal string? NumericEditedImage(DataItem item, PicInfo pic, string raw) =>
        pic.Category is PicCategory.NumericEdited ? ValueClauseImage.EditedImageOfNumericValue(ctx.Data.DialectLevel, item, pic, raw) : null;

    /// <summary>An ordinary (alphanumeric) group's as-if elementary description, taken from the VALUE clause's
    /// own rule for that subject, ISO §2023:13.18.63.3 SR4: "If the item is of category alphabetic, alphanumeric,
    /// or alphanumeric-edited literals in the VALUE clause shall be alphanumeric literals. … Alphanumeric
    /// literals in the VALUE clause of an alphanumeric group item shall not exceed the size of the group item."
    /// That one sentence gives both halves this needs: the literal's category is alphanumeric, and the bound is
    /// the size of the GROUP item, which is <see cref="DataItemLayout.extension(DataItem).ImageWidth"/>.
    /// <para>Not §2023:8.8.4.2.1. That clause does say an alphanumeric group item is "treated as an elementary
    /// alphanumeric data item", but its sentence opens "For comparison": it is the comparison rule, and a
    /// VALUE store is not a comparison.</para>
    /// <para>The bit / national group case is not here: those carry a real as-if PICTURE (§2023:13.18.29.4 GR1b/GR2b)
    /// that <see cref="DataItem.OperandPic"/> already answers, and duplicating it would be a second width
    /// rule.</para></summary>
    private static PicInfo AsIfAlphanumericGroup(DataItem item) =>
        new(PicCategory.Alphanumeric, Usage.Display, item.ImageWidth, Digits: 0, Scale: 0, Signed: false);

    /// <summary>The one initial BOOLEAN carrier of an elementary boolean item with a VALUE clause: its
    /// <c>pic.Length</c> boolean positions, in the same three arms the standard writes them in, for every lane
    /// that needs them (the record-struct field, the §2023:8.5.1.6.3 bit-run carrier, and the character-image seed).
    /// <list type="bullet">
    /// <item>A figurative constant fills the positions: ISO §2023:8.3.3.6.4 GR4 makes the zero format "one or more of
    /// the boolean character '0'", and GR2 repeats the string "until the size of the resultant string is greater
    /// than or equal to the number of character positions in the associated data item".</item>
    /// <item>A Format-6 <c>ALL literal-1</c> (§2023:8.3.3.6.2, where ALL is REQUIRED) is the literal repeated to the
    /// item's positions by that same GR2, in every lane, so <c>VALUE ALL B"1"</c> is all ones
    /// through a REDEFINES alias as well as without one.</item>
    /// <item>A plain boolean literal zero-pads on the right (§2023:13.18.63.3 SR10; §2023:14.6.8.6).</item>
    /// </list>
    /// The USAGE is not this method's business: whether those positions are then PACKED is
    /// <c>ImageInitializer.BooleanImageOf</c>'s single decision.</summary>
    public EmitExpr BooleanCarrierOf(EmitBuilder b, string raw, PicInfo pic) =>
        FigurativeInitializer(b, raw, pic)
        ?? AllLiteralValue(b, raw, pic)
        ?? SeedNodes.BoolStore(b, SeedNodes.Text(b, CobolLiteral.Decode(raw)), pic.Length);

    /// <summary>The characters of a non-numeric item's <c>ALL literal</c> VALUE repeated to its width, or null when <paramref name="raw"/> is none: the one reader of a Format-6
    /// <c>ALL literal-1</c> VALUE (ISO §2023:8.3.3.6.2 Format 6, where ALL is REQUIRED; §2023:8.3.3.6.4 GR2: the literal repeated to the associated item's size), or null when the item is
    /// numeric (§2023:8.3.3.6.3 SR3 forbids a multi-character literal-1 there; a digit-only ALL on a numeric
    /// item is the numeric recipe's). It is asked by this initializer, by the boolean carrier AND by
    /// <c>ImageInitializer</c>'s character-image seed: the third asker is needed because a record that is the base of
    /// a REDEFINES (a Tier-B image-backed record) would otherwise seed `PIC X(6) VALUE ALL "."` with the parse text
    /// `ALL"."` instead of six periods (the image seed is a second copy of this recipe).</summary>
    internal static EmitExpr? AllLiteralValue(EmitBuilder b, string raw, PicInfo pic) =>
        pic.Category is not PicCategory.Numeric && FigurativeConstants.Classify(raw).AllLiteral is { } allLit
            ? LongText.Repeated(b, CobolLiteral.Decode(allLit), pic.Length)
            : null;

    /// <summary>If <paramref name="raw"/> is a figurative constant, its initializer given the receiver's category
    /// and width; otherwise null (ISO §2023:8.3.3.6; native HIGH/low = U+FFFF/U+0000): a number's zero, else the fill repeated to the width.</summary>
    public EmitExpr? FigurativeInitializer(EmitBuilder b, string raw, PicInfo pic)
    {
        if (FigurativeFill(raw, pic) is not { } fill) return null;
        return pic.Category is PicCategory.Numeric ? SeedNodes.NumericZero(b, pic.Carrier) : SeedNodes.FillRun(b, fill, pic.Length);
    }

    /// <summary>The fill character of a figurative VALUE (null when <paramref name="raw"/> is not one), by the CLASS of the item's picture: the one fill rule.</summary>
    internal char? FigurativeFill(string raw, PicInfo pic) =>
        FigurativeKind(raw) is { } k
            ? FigurativeConstants.FillChar(k, ctx.Data.Configuration.CollatingSequence,
                ItemClass.CharacterContext(ItemClass.ClassOfPic(pic)), ctx.Data.Configuration.NationalCollating)
            : null;

    /// <summary>The figurative KIND of a VALUE text, Formats 1-5, where the word <c>ALL</c> is OPTIONAL
    /// (ISO §2023:8.3.3.6.2), or null when it is not one of those (a Format-6 <c>ALL literal-1</c> is the literal
    /// path below). The one detector shared by <see cref="FigurativeInitializer"/>, the numeric-edited
    /// figurative-ZERO branch, and the §2023:13.18.63.4 GR5 group-area rule
    /// (<see cref="GroupArea.Of(DataItem, AlphabetDef?, AlphabetDef?, Subscripts)"/>, internal for that third rider); it reads the
    /// operand through <see cref="FigurativeConstants.Classify"/>, the one classifier the SET store and the
    /// condition test read it through as well.</summary>
    internal static char? FigurativeKind(string raw) => FigurativeConstants.Classify(raw).Kind;
}
