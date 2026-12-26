// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Builds the membership tests as emit-tree nodes (family ConditionNames, the relations inside them the Conditions'): the condition-name condition over its conditional variable's VALUE entries (ISO
/// §2023:8.8.4.5) and the through-range test an EVALUATE WHEN range and a level-88 VALUE THRU range share, numeric,
/// floating-point and character alike, with the collating sequence a range compares under. One of the two parts
/// <see cref="ConditionRenderer"/> composes (DESIGN-architecture-review §8.3); the visitor dispatch stays there.
/// </summary>
internal sealed class MembershipRenderer(NumericRenderer num, EmitContext ctx, ConditionRenderer cond)
{
    private static ConditionNodes K => ConditionNodes.Shared;

    /// <summary>One end of a character-comparison range, or a level-88 VALUE: the expression, and whether it
    /// is a figurative SEED (one fill character, or literal-1 of <c>ALL literal-1</c>) that the runtime sizes to
    /// the tested operand's own character-position count (ISO §2023:8.3.3.6.4 GR2) rather than a value of its own.</summary>
    internal readonly record struct MembershipOperand(EmitExpr Value, bool IsFigSeed);

    /// <summary>⛔ THE ONE RENDERING OF AN ALPHANUMERIC / NATIONAL / BOOLEAN THROUGH-RANGE TEST — the EVALUATE
    /// WHEN range (<c>ConditionRenderer.Visit(BoundRangeMembership)</c>) and the level-88 VALUE … THRU range
    /// (<see cref="StringMembershipTest"/>) are the same §2023:14.7.8 test, and §2023:8.8.4.5.3 GR2 compares a
    /// condition-name value by the relation-condition rules, so the two may not size a figurative end, or raise
    /// §2023:14.7.8 GR2's EC-RANGE-INVALID, by two different spellings (the 88 must not fold a figurative end to
    /// the variable's DECLARED width while the EVALUATE range sizes it at run time).
    /// <para><paramref name="checkInvalid"/> selects <c>ThruMember</c> / <c>ThruMemberFig</c>, which add exactly
    /// the §2023:14.7.8 GR2 EC-set; unchecked, the test is the inclusive bound pair the relation lowering produces
    /// (§2023:14.9.13.4 GR4a.5) — emitting the carrier with checking off would set a nonfatal EC no >>TURN asked
    /// for. <paramref name="weights"/> is the pad or collation.</para></summary>
    internal static EmitExpr StringRange(EmitExpr read, MembershipOperand lo, MembershipOperand hi, bool checkInvalid, Weights weights,
        Func<EmitExpr, EmitExpr>? atHigh = null)
    {
        var k = K;
        using var scope = k.B.Family(EmitFamily.ConditionNames);
        if (checkInvalid)
            return lo.IsFigSeed || hi.IsFigSeed
                ? k.ThruMemberFig(read, lo.Value, hi.Value, lo.IsFigSeed, hi.IsFigSeed, weights)
                : k.ThruMember(read, lo.Value, hi.Value, weights);
        EmitExpr Bound(MembershipOperand end) => end.IsFigSeed ? k.CompareFig(read, end.Value, false, weights) : k.Compare(read, end.Value, weights);
        EmitExpr high = k.B.Binary(BinaryOp.LessOrEqual, Bound(hi), k.I(0));
        return k.B.Logical(LogicalOp.AndAlso, k.B.Binary(BinaryOp.GreaterOrEqual, Bound(lo), k.I(0)), atHigh?.Invoke(high) ?? high);
    }

    /// <summary>The §2023:8.8.4.5 condition-name condition: true when the conditional variable holds any of the condition-name's VALUEs.</summary>
    internal EmitExpr Condition88(BoundCondition88 c)
    {
        var k = K;
        using var scope = k.B.Family(EmitFamily.ConditionNames);
        // ⛔ ONE CLASSIFICATION OF THE CONDITIONAL VARIABLE, computed HERE and shared by its IMAGE and by its
        // comparison rules. ISO §2023:8.8.4.5.3 GR2 — "The rules for comparing a conditional variable
        // with a condition-name value are the same as those specified for relation conditions" — so the variable
        // is classified by exactly the reader every relation surface uses, ConditionRenderer.StringCategoryOf over the OPERAND
        // picture (§2023:13.18.29.4 GR1b/GR2b). The operand image and the collating sequence must come from
        // this one reader: taking the collating sequence from the parent's raw
        // PICTURE category, which is null for every group, would weigh a national group's image on the ALPHANUMERIC
        // table. Deriving it once and PASSING it down is why a future arm cannot re-derive a second answer.
        var subject = new BoundFieldOperand(c.Parent);
        var cat = ConditionRenderer.StringCategoryOf(subject);
        // ISO §2023:8.8.4.2.1: an ALPHANUMERIC group item is compared as an elementary alphanumeric data item. It has
        // no PICTURE and no as-if PICTURE, so `cat` is null for it and CollatingSelection.ForComparison(null,
        // null) is the documented alphanumeric branch — the IsGroup disjunct here is only about taking the
        // character IMAGE rather than the record struct.
        bool isString = c.Parent.Item.IsGroup || cat is PicCategory.Alphanumeric
            or PicCategory.NumericEdited or PicCategory.National or PicCategory.Boolean;
        // ISO §2023:8.8.4.5.3 GR2: a condition-name test compares the conditional variable by the RELATION-CONDITION rules, so
        // the variable is read as a comparison operand exactly as a relation condition reads it — an alphanumeric
        // GROUP is treated as an elementary alphanumeric data item (§2023:8.8.4.1), i.e. its character IMAGE, not the raw
        // struct.
        // ⛔ A NUMERIC VALUE SET IS A SET OF RELATIONS, built by the ONE numeric comparison: the variable is a
        // BoundFieldOperand, so it takes the ONE numeric read path (NumericRenderer.FieldNum — a whole-group-aliased / Tier-B-view
        // leaf is string-STORED (StoreAsImage) and must decode via ParseDisplay, never compare its raw image to an unscaled long,
        // diagnosis B3) and the test never reads the field raw. An unsigned 16-byte COMP-5 variable (UInt128) beside a wide VALUE
        // (Int128) takes the same CompareU arm `IF U = literal` takes, and the float, SDIDI and scaled arms apply with no second
        // copy of them here.
        EmitExpr? read = isString ? new OperandCharacters(num).AsString(subject) : null;
        var tests = c.Condition.Values.Select(v => MembershipTest(subject, read, c.Parent.Item, cat, isString, v.Low, v.High,
            c.CheckRangeInvalid, c.Condition.Collation)).ToList();
        // ⛔ TOTAL OVER AN EMPTY VALUE SET. §2023:13.16.2 formats 3 and 4 both print the value-clause
        // UNBRACKETED, so an entry with no values is nonconforming source and `LevelNumberPass` refuses it by
        // name (COBOL1747) — this is never reached for one in a compilation that gets as far as
        // codegen. But a bind-time recovery can still leave the list empty (an operand that was not a literal
        // position binds nothing), and an empty disjunction has no expression to build.
        // §2023:13.16.4 GR3 makes a condition-name "the value, values, or range of values associated with the
        // condition-name", so a condition-name associated with NO value can only be false — that is the one
        // total answer, and it keeps an already-failed compile from failing a SECOND time in the backend.
        return tests.Count == 0 ? k.Flag(false) : k.B.Chain(LogicalOp.OrElse, tests);
    }

    /// <summary>The collating weights for a THROUGH range, when its clause named one with
    /// <c>IN alphabet-name-1</c> (ISO §2023:14.7.8 GR2 — "the collating sequence used for range evaluation is the
    /// collating sequence defined by that alphabet"): the alphabet's carrier, or the native sequence when it is an identity
    /// sequence, whose ordering IS the native one. ⛔ It DISPLACES the categories' own answer, PROGRAM COLLATING
    /// SEQUENCE included — that default is precisely what §2023:14.7.8 GR2's no-phrase arm gives and what the phrase is for.
    /// The ONE reader, shared by the EVALUATE range and the level-88 VALUE range, because §2023:14.7.8's first sentence
    /// governs both clauses at once.</summary>
    internal Weights RangeWeights(RangeCollationId? collation, PicCategory? left, PicCategory? right)
    {
        if (collation is not { } id) return cond.WeightsFor(left, right);
        if (ctx.RangeCollations.FieldOf(id) is not { } carrier) return Weights.Native;
        var b = K.B;
        var owner = new ModuleType(carrier.Owner ?? ctx.UnitType ?? throw new InvalidOperationException("a range collation is named outside every unit"));
        return new Weights(b.Load(b.FieldAt(null, new FieldRef(owner, carrier.Field, RuntimeRefs.Types.CobolCollation, true))));
    }

    /// <summary>One VALUE-set membership test, by the conditional variable's class: a string variable's compares by the
    /// character-comparison rules (<see cref="StringMembershipTest"/>), a numeric one's by the numeric relation
    /// (<see cref="NumericMembershipTest"/>) — ISO §2023:8.8.4.5.3 GR2.</summary>
    private EmitExpr MembershipTest(BoundFieldOperand subject, EmitExpr? read, DataItem parent, PicCategory? cat, bool isString,
        string low, string? high, bool checkRangeInvalid, RangeCollationId? collation) =>
        isString
            ? StringMembershipTest(read ?? throw new InvalidOperationException("a string VALUE test was given no operand image (Condition88 reads one)"),
                parent, cat, low, high, checkRangeInvalid, collation)
            : NumericMembershipTest(subject, low, high);

    /// <summary>One STRING (alphanumeric, national, boolean) VALUE-set membership test: equality for a singleton, an inclusive bound test for a THRU range.
    /// When <paramref name="checkRangeInvalid"/> and the range is alphanumeric/national (§2023:14.7.8 GR2), the range
    /// test routes through <c>CobolString.ThruMember</c> which sets the nonfatal EC-RANGE-INVALID for an inverted
    /// range (lo collating after hi) and treats it as empty.</summary>
    private EmitExpr StringMembershipTest(EmitExpr read, DataItem parent, PicCategory? cat, string low,
        string? high, bool checkRangeInvalid = false, RangeCollationId? collation = null)
    {
        var k = K;
        // A level-88 VALUE compares against the conditional variable, so a figurative ALL "literal" is repeated to
        // the variable's width (ISO §2023:8.3.3.6.4 GR2); a plain literal is decoded as-is. A BOOLEAN conditional
        // variable compares by value with boolean-zero extension and never the alphanumeric PCS (§2023:8.8.4.2.8);
        // a NATIONAL one orders under the NATIONAL sequence (§2023:8.8.4.2.9 — the D-N3 ordinal identity, or
        // __COLLATE_NAT under a non-native ALPHABET … FOR NATIONAL; never the alphanumeric PCS weights).
        // §2023:8.8.4.5.3 GR2 — "The rules for comparing a conditional variable with a condition-name value are
        // the same as those specified for relation conditions" — so the collating sequence comes from the ONE
        // comparison-class rule. A level-88 VALUE literal is always of the conditional variable's OWN
        // category (§2023:13.18.63.3 SR2 numeric ⇒ numeric literals, SR4 alphabetic/alphanumeric/alphanumeric-
        // edited ⇒ alphanumeric, SR5 national/national-edited ⇒ national, SR10 boolean ⇒ boolean), so the
        // pair is the variable's category twice — this is a case where one category legitimately answers
        // for both, and it is stated rather than assumed.
        // ⛔ `cat` ARRIVES from Condition88's ONE classification — it is NOT re-derived here, and in
        // particular never from the parent's raw PICTURE, which is null for every group: that read handed a
        // GROUP-USAGE NATIONAL 88 the ALPHANUMERIC weight table while its operand was already
        // national, and lost a bit group's boolean-zero pad.
        Weights collate = cond.WeightsFor(cat, cat);
        // ⛔ THE `IN alphabet-name-1` PHRASE GOVERNS THE RANGES ONLY, and the split is the clause boundary,
        // not a convenience: §2023:14.7.8 is the THROUGH phrase's specification and its GR2 names "the collating
        // sequence used for RANGE evaluation", while a SINGLETON value is compared by §2023:8.8.4.5.3 GR2's plain
        // relation-condition rules, whose sequence is §2023:8.8.4.2.7's PROGRAM COLLATING SEQUENCE. Handing the
        // alphabet to the equality tests as well would have made `88 X VALUE "A", "M" THRU "Z" IN AL` weigh
        // its singleton on a sequence no rule puts there.
        Weights rangeCollate = RangeWeights(collation, cat, cat);
        // ⛔ A FIGURATIVE VALUE IS A SEED, SIZED BY THE RUNTIME AGAINST THE OPERAND AS READ — exactly as the
        // relation condition sizes it. §2023:8.8.4.5.3 GR2 makes this comparison the relation
        // condition's, and §2023:8.3.3.6.4 GR2 repeats a figurative to "the number of character positions in the
        // associated data item": the conditional variable AS IT IS COMPARED, i.e. at its CURRENT extent
        // (§2023:13.18.38.4 GR8a) — an occurs-depending group item referenced as an operand uses "only that part
        // of the table area that is specified by the value of the data item referenced by data-name-1"). A
        // compile-time fold to the variable's declared width sized `88 GV-ALLX VALUE ALL "X"` on a group
        // holding an OCCURS DEPENDING ON table to the MAXIMUM extent while `read` is the current one, so the
        // 88 answered FALSE where `IF GV = ALL "X"` answered TRUE. The seed and the sizing are now the ones
        // the relation (ConditionRenderer.FigurativeRelational) and the EVALUATE range (ConditionRenderer.Visit(BoundRangeMembership)) use.
        var lo = StringMembershipOperand(low, parent, cat);
        if (high is null)
            return k.Against0(RelationalOperator.Equal, lo.IsFigSeed ? k.CompareFig(read, lo.Value, false, collate) : k.Compare(read, lo.Value, collate));
        var hi = StringMembershipOperand(high, parent, cat);
        // §2023:14.7.8 GR2: an alphanumeric/national THRU range under checking routes through ThruMember (sets the
        // nonfatal EC-RANGE-INVALID for an inverted range, then treats it as empty — the empty behaviour is
        // otherwise emergent from the inclusive test). Boolean/other categories keep the inline form.
        // The class that governs the COMPARISON, not the raw category — the same pair rule the collate
        // argument above asks (§2023:8.8.4.5.3 GR2; the pair is the variable's category twice, as stated there).
        // ForComparison(null, null) is the ALPHANUMERIC branch (an ordinary group item, ISO §2023:8.8.4.2.1), so
        // an alphanumeric GROUP's 88 range now reaches §2023:14.7.8 GR2's exception exactly as its elementary
        // twin does. A boolean range keeps the inline form (§2023:14.7.8 GR1 sets no
        // exception; a boolean subject may not carry THROUGH at all, §2023:13.18.63.3 SR29), and a numeric range is the relation pair
        // NumericMembershipTest builds, never reaching this method.
        // ⛔ THE ONE §2023:14.7.8 GR1/GR2 predicate, the same call the EVALUATE range's EC gate and
        // TryResolveRangeAlphabet's SR3 screen make — never a locally spelled-out class test.
        bool checkedRange = checkRangeInvalid
            && CollatingSelection.IsCollatedThroughRange(CollatingSelection.ForComparison(cat, cat));
        // A boolean range pads with boolean zero and is never collated; the IN phrase's carrier is the range's weights otherwise.
        return StringRange(read, lo, hi, checkedRange, cat is PicCategory.Boolean ? Weights.Boolean : rangeCollate);
    }

    /// <summary>One NUMERIC VALUE-set entry as the relation pair it is (ISO §2023:8.8.4.5.3 GR2 — "The rules for comparing a
    /// conditional variable with a condition-name value are the same as those specified for relation conditions"): equality
    /// for a singleton, <c>subject &gt;= low AND subject &lt;= high</c> for a THRU range, each relation built by
    /// <see cref="ConditionRenderer.NumericRelationalNode"/>. A figurative ZERO value is the numeric value 0 (§2023:8.3.3.6.4 GR4), the same
    /// operand <c>IF X = ZERO</c> binds.</summary>
    private EmitExpr NumericMembershipTest(BoundFieldOperand subject, string low, string? high)
    {
        static BoundOperand Value(string raw) =>
            FigurativeConstants.Classify(raw).Kind is 'Z' ? new BoundFigurative('Z') : new BoundNumericLiteral(raw.Trim().TrimStart('+'));
        if (high is null) return cond.NumericRelationalNode(new BoundRelational(subject, RelationalOperator.Equal, Value(low)));
        return K.B.Logical(LogicalOp.AndAlso, cond.NumericRelationalNode(new BoundRelational(subject, RelationalOperator.GreaterOrEqual, Value(low))),
            cond.NumericRelationalNode(new BoundRelational(subject, RelationalOperator.LessOrEqual, Value(high))));
    }

    /// <summary>A string level-88 VALUE operand as an EXPRESSION, in the order the VALUE recipe reads it:
    /// <list type="bullet">
    /// <item>a format-2 (LOCALE) conditional variable's numeric VALUE composes its edited image AT RUNTIME under
    /// the locale then current (§2023:13.18.40.5 GR11 — no compile-time image exists; comparing raw literal text is the wrong shape);</item>
    /// <item>a NUMERIC-EDITED conditional variable's numeric literal (or figurative ZERO at >= 2023) is its EDITED
    /// image — ISO §2023:13.18.63.3 SR6 converts a numeric-edited item's numeric VALUE literals "according to the rules
    /// for the MOVE statement", and §2023:8.8.4.5.3 GR2 then compares by the relation-condition rules;</item>
    /// <item>a figurative <c>ALL "literal"</c> or a bare figurative WORD (QUOTE / SPACE / HIGH-VALUE / LOW-VALUE /
    /// ZERO) is a SEED (<see cref="MembershipOperand.IsFigSeed"/>) that the runtime sizes to the conditional variable
    /// AS READ (§2023:8.3.3.6.4 GR2; NC250A IF--TEST-26/27);</item>
    /// <item>else the decoded literal.</item>
    /// </list></summary>
    internal MembershipOperand StringMembershipOperand(string raw, DataItem parent, PicCategory? cat)
    {
        var k = K;
        if (parent.OperandPic is { LocaleEdit: not null } lpic
            && !raw.StartsWith('"') && !raw.StartsWith('\'')
            && ValueClauseImage.TryParseNumeric(raw, out var uv, out int sc))
            return new(SeedNodes.LocaleEdit(K.B, lpic, uv, sc, parent.BlankWhenZero), IsFigSeed: false);
        if (parent.OperandPic is { Category: PicCategory.NumericEdited } npic
            && ValueClauseImage.EditedImageOfNumericValue(ctx.Data.DialectLevel,
                    parent, npic, raw) is { } edited)
            return new(k.S(edited), IsFigSeed: false);
        // ⛔ THE ONE §2023:8.3.3.6.2 OPERAND CLASSIFIER. §2023:14.9.39.4 GR6 stores this same operand
        // "according to the rules for the VALUE clause" and §2023:8.8.4.5.3 GR3 makes the test true exactly when the
        // stored value equals it, so the TEST is required to read the text the way the STORE and the VALUE
        // initializer do. This site's private strip fired only before a SPACE, and the parse tree glues the two
        // words — so `88 B-ALLSP VALUE ALL SPACES` arrived as "ALLSPACES", never stripped, and was compared as
        // the ten characters A-L-L-S-P-A-C-E-S against an item this compiler had correctly filled with spaces.
        // The fill is category-aware here as it is at the store (§2023:8.3.3.6.4 GR6/GR7 — a national or boolean
        // anchor reads its OWN sequence, never the alphanumeric PCS); `cat` is Condition88's ONE
        // classification of the variable, so a bit / national GROUP's as-if category (§2023:13.18.29.4 GR1b/GR2b)
        // chooses the fill. No width is computed here: the SEED is sized by the runtime against
        // the variable's own character-position count as read — boolean positions, national positions, or an
        // ODO group's CURRENT extent — which is the one quantity GR2 names.
        var op = FigurativeConstants.Classify(raw);
        return op.AllLiteral is { } lit ? new(k.S(CobolLiteral.Decode(lit)), IsFigSeed: true)
            : op.Kind is { } kind ? new(k.S(FigurativeConstants.FillChar(kind, ctx.Data.Configuration.CollatingSequence, cat, ctx.Data.Configuration.NationalCollating).ToString()), IsFigSeed: true)
            : new(k.S(CobolLiteral.Decode(raw)), IsFigSeed: false);
    }
}
