// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Renders the membership tests: the condition-name condition over its conditional variable's VALUE entries (ISO
/// §2023:8.8.4.5) and the through-range test an EVALUATE WHEN range and a level-88 VALUE THRU range share, numeric,
/// floating-point and character alike, with the collating sequence a range compares under. One of the two parts
/// <see cref="ConditionRenderer"/> composes (DESIGN-architecture-review §8.3, kb/Work PB2330); the visitor dispatch stays there.
/// </summary>
internal sealed class MembershipRenderer(NumericRenderer num, EmitContext ctx, ConditionRenderer cond)
{

    /// <summary>One end of a character-comparison range, or a level-88 VALUE: the C# expression, and whether it
    /// is a figurative SEED (one fill character, or literal-1 of <c>ALL literal-1</c>) that the runtime sizes to
    /// the tested operand's own character-position count (ISO §2023:8.3.3.6.4 GR2) rather than a value of its own.</summary>
    internal readonly record struct MembershipOperand(string Text, bool IsFigSeed);

    /// <summary>⛔ THE ONE RENDERING OF AN ALPHANUMERIC / NATIONAL / BOOLEAN THROUGH-RANGE TEST — the EVALUATE
    /// WHEN range (<see cref="Visit(BoundRangeMembership)"/>) and the level-88 VALUE … THRU range
    /// (<see cref="RenderStringMembershipTest"/>) are the same §2023:14.7.8 test, and §2023:8.8.4.5.3 GR2 compares a
    /// condition-name value by the relation-condition rules, so the two may not size a figurative end, or raise
    /// §2023:14.7.8 GR2's EC-RANGE-INVALID, by two different spellings (kb/Work PB1477: the 88 folded a figurative end to
    /// the variable's DECLARED width while the EVALUATE range sized it at run time).
    /// <para><paramref name="checkInvalid"/> selects <c>ThruMember</c> / <c>ThruMemberFig</c>, which add exactly
    /// the §2023:14.7.8 GR2 EC-set; unchecked, the test is the inclusive bound pair the relation lowering produces
    /// (§2023:14.9.13.4 GR4a.5) — emitting the carrier with checking off would set a nonfatal EC no >>TURN asked
    /// for. <paramref name="weights"/> is the trailing pad / collation fragment.</para></summary>
    internal static string RenderStringRange(string read, MembershipOperand lo, MembershipOperand hi, bool checkInvalid,
        string weights)
    {
        if (checkInvalid)
            return lo.IsFigSeed || hi.IsFigSeed
                ? RuntimeApi.ThruMemberFig(read, lo.Text, hi.Text, lo.IsFigSeed, hi.IsFigSeed, weights)
                : RuntimeApi.ThruMember(read, lo.Text, hi.Text, weights);
        string loCmp = lo.IsFigSeed ? RuntimeApi.StrCompareFig(read, lo.Text, figIsLeft: false, weights)
                                    : RuntimeApi.StrCompare(read, lo.Text, weights),
               hiCmp = hi.IsFigSeed ? RuntimeApi.StrCompareFig(read, hi.Text, figIsLeft: false, weights)
                                    : RuntimeApi.StrCompare(read, hi.Text, weights);
        return $"({loCmp} >= 0 && {hiCmp} <= 0)";
    }

    internal string RenderCondition88(BoundCondition88 c)
    {
        // ⛔ ONE CLASSIFICATION OF THE CONDITIONAL VARIABLE, computed HERE and shared by its IMAGE and by its
        // comparison rules (kb/Work PB728). ISO §2023:8.8.4.5.3 GR2 — "The rules for comparing a conditional variable
        // with a condition-name value are the same as those specified for relation conditions" — so the variable
        // is classified by exactly the reader every relation surface uses, ConditionRenderer.StringCategoryOf over the OPERAND
        // picture (§2023:13.18.29.4 GR1b/GR2b). The two halves USED TO DISAGREE: the operand text came from this
        // reader (a national group rendered `.AsNat()`) while the collating sequence came from the parent's raw
        // PICTURE category, which is null for every group — so the national image was weighed on the ALPHANUMERIC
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
        // the variable is rendered as a comparison operand exactly as a relation condition renders it — an alphanumeric
        // GROUP is treated as an elementary alphanumeric data item (§2023:8.8.4.1), i.e. its character IMAGE, not the raw
        // struct.
        // ⛔ A NUMERIC VALUE SET IS A SET OF RELATIONS, rendered by the ONE numeric comparison (kb/Work PB6265): the variable is a
        // BoundFieldOperand, so it takes the ONE numeric read path (NumericRenderer.FieldNum — a whole-group-aliased / Tier-B-view
        // leaf is string-STORED (StoreAsImage) and must decode via ParseDisplay, never compare its raw image to an unscaled long,
        // diagnosis B3) and the test never reads the field raw. An unsigned 16-byte COMP-5 variable (UInt128) beside a wide VALUE
        // (Int128) takes the same CompareU arm `IF U = literal` takes, and the float, SDIDI and scaled arms apply with no second
        // copy of them here.
        string? read = isString ? OperandText.AsString(subject, num) : null;
        var tests = c.Condition.Values.Select(v => RenderMembershipTest(subject, read, c.Parent.Item, cat, isString, v.Low, v.High,
            c.CheckRangeInvalid, c.Condition.Collation)).ToList();
        // ⛔ TOTAL OVER AN EMPTY VALUE SET (kb/Work PB501). §2023:13.16.2 formats 3 and 4 both print the value-clause
        // UNBRACKETED, so an entry with no values is nonconforming source and `LevelNumberPass` refuses it by
        // name (COBOL1747) — this renderer is never reached for one in a compilation that gets as far as
        // codegen. But a bind-time recovery can still leave the list empty (an operand that was not a literal
        // position binds nothing, kb/Work PB732), and `string.Join` over an empty sequence rendered the
        // TWO-CHARACTER C# fragment `()`, so the generated source read `if (())` and the user was shown
        // `error CS1525: Invalid expression term ')'` against a .g.cs path instead of a COBOL diagnostic.
        // §2023:13.16.4 GR3 makes a condition-name "the value, values, or range of values associated with the
        // condition-name", so a condition-name associated with NO value can only be false — that is the one
        // total answer, and it keeps an already-failed compile from failing a SECOND time in the backend.
        return tests.Count == 0 ? "false" : "(" + string.Join(" || ", tests) + ")";
    }

    /// <summary>The trailing collation argument for a THROUGH range, when its clause named one with
    /// <c>IN alphabet-name-1</c> (ISO §2023:14.7.8 GR2 — "the collating sequence used for range evaluation is the
    /// collating sequence defined by that alphabet"): the alphabet's carrier, or nothing when it is an identity
    /// sequence, whose ordering IS the native one. ⛔ It DISPLACES the categories' own answer, PROGRAM COLLATING
    /// SEQUENCE included — that default is precisely what §2023:14.7.8 GR2's no-phrase arm gives and what the phrase is for.
    /// The ONE reader, shared by the EVALUATE range and the level-88 VALUE range, because §2023:14.7.8's first sentence
    /// governs both clauses at once.</summary>
    internal string RangeCollateArg(RangeCollationId? collation, PicCategory? left, PicCategory? right) => collation is { } id
        ? ctx.RangeCollations.FieldOf(id) is { } f ? ", " + f : ""
        : ctx.CollateArgFor(left, right);

    /// <summary>One VALUE-set membership test, by the conditional variable's class: a string variable's compares by the
    /// character-comparison rules (<see cref="RenderStringMembershipTest"/>), a numeric one's by the numeric relation
    /// (<see cref="RenderNumericMembershipTest"/>) — ISO §2023:8.8.4.5.3 GR2.</summary>
    private string RenderMembershipTest(BoundFieldOperand subject, string? read, DataItem parent, PicCategory? cat, bool isString,
        string low, string? high, bool checkRangeInvalid, RangeCollationId? collation) =>
        isString
            ? RenderStringMembershipTest(read ?? throw new InvalidOperationException("a string VALUE test was given no operand image (RenderCondition88 reads one)"),
                parent, cat, low, high, checkRangeInvalid, collation)
            : RenderNumericMembershipTest(subject, low, high);

    /// <summary>One STRING (alphanumeric, national, boolean) VALUE-set membership test: equality for a singleton, an inclusive bound test for a THRU range.
    /// When <paramref name="checkRangeInvalid"/> and the range is alphanumeric/national (§2023:14.7.8 GR2), the range
    /// test routes through <c>CobolString.ThruMember</c> which sets the nonfatal EC-RANGE-INVALID for an inverted
    /// range (lo collating after hi) and treats it as empty.</summary>
    private string RenderStringMembershipTest(string read, DataItem parent, PicCategory? cat, string low,
        string? high, bool checkRangeInvalid = false, RangeCollationId? collation = null)
    {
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
        // ⛔ `cat` ARRIVES from RenderCondition88's ONE classification — it is NOT re-derived here, and in
        // particular never from the parent's raw PICTURE, which is null for every group: that read handed a
        // GROUP-USAGE NATIONAL 88 the ALPHANUMERIC weight table while its operand text was already
        // `.AsNat()`, and lost a bit group's boolean-zero pad (kb/Work PB728 / PB741).
        string collate = ctx.CollateArgFor(cat, cat);
        // ⛔ THE `IN alphabet-name-1` PHRASE GOVERNS THE RANGES ONLY, and the split is the clause boundary,
        // not a convenience: §2023:14.7.8 is the THROUGH phrase's specification and its GR2 names "the collating
        // sequence used for RANGE evaluation", while a SINGLETON value is compared by §2023:8.8.4.5.3 GR2's plain
        // relation-condition rules, whose sequence is §2023:8.8.4.2.7's PROGRAM COLLATING SEQUENCE. Handing the
        // alphabet to the equality tests as well would have made `88 X VALUE "A", "M" THRU "Z" IN AL` weigh
        // its singleton on a sequence no rule puts there.
        string rangeCollate = RangeCollateArg(collation, cat, cat);
        string pad = cat is PicCategory.Boolean ? ", pad: '0'" : "";
        // ⛔ A FIGURATIVE VALUE IS A SEED, SIZED BY THE RUNTIME AGAINST THE OPERAND AS READ — exactly as the
        // relation condition sizes it (kb/Work PB1477). §2023:8.8.4.5.3 GR2 makes this comparison the relation
        // condition's, and §2023:8.3.3.6.4 GR2 repeats a figurative to "the number of character positions in the
        // associated data item": the conditional variable AS IT IS COMPARED, i.e. at its CURRENT extent
        // (§2023:13.18.38.4 GR8a) — an occurs-depending group item referenced as an operand uses "only that part
        // of the table area that is specified by the value of the data item referenced by data-name-1"). A
        // compile-time fold to the variable's declared width sized `88 GV-ALLX VALUE ALL "X"` on a group
        // holding an OCCURS DEPENDING ON table to the MAXIMUM extent while `read` is the current one, so the
        // 88 answered FALSE where `IF GV = ALL "X"` answered TRUE. The seed and the sizing are now the ones
        // the relation (ConditionRenderer.RenderFigurativeRelational) and the EVALUATE range (ConditionRenderer.Visit(BoundRangeMembership)) use.
        var lo = StringMembershipOperand(low, parent, cat);
        if (high is null)
            return lo.IsFigSeed
                ? $"{RuntimeApi.StrCompareFig(read, lo.Text, figIsLeft: false, pad + collate)} == 0"
                : $"{RuntimeApi.StrCompare(read, lo.Text, pad + collate)} == 0";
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
        // RenderNumericMembershipTest builds, never reaching this method.
        // ⛔ THE ONE §2023:14.7.8 GR1/GR2 predicate, the same call the EVALUATE range's EC gate and
        // TryResolveRangeAlphabet's SR3 screen make (kb/Work PB401) — never a locally spelled-out class test.
        bool checkedRange = checkRangeInvalid
            && CollatingSelection.IsCollatedThroughRange(CollatingSelection.ForComparison(cat, cat));
        return RenderStringRange(read, lo, hi, checkedRange, pad + rangeCollate);
    }

    /// <summary>One NUMERIC VALUE-set entry as the relation pair it is (ISO §2023:8.8.4.5.3 GR2 — "The rules for comparing a
    /// conditional variable with a condition-name value are the same as those specified for relation conditions"): equality
    /// for a singleton, <c>subject &gt;= low AND subject &lt;= high</c> for a THRU range, each relation rendered by
    /// <see cref="RenderNumericRelational"/>. A figurative ZERO value is the numeric value 0 (§2023:8.3.3.6.4 GR4), the same
    /// operand <c>IF X = ZERO</c> binds (kb/Work PB6265).</summary>
    private string RenderNumericMembershipTest(BoundFieldOperand subject, string low, string? high)
    {
        static BoundOperand Value(string raw) =>
            FigurativeConstants.Classify(raw).Kind is 'Z' ? new BoundFigurative('Z') : new BoundNumericLiteral(raw.Trim().TrimStart('+'));
        if (high is null) return cond.RenderNumericRelational(new BoundRelational(subject, RelationalOperator.Equal, Value(low)));
        return $"({cond.RenderNumericRelational(new BoundRelational(subject, RelationalOperator.GreaterOrEqual, Value(low)))} && {cond.RenderNumericRelational(new BoundRelational(subject, RelationalOperator.LessOrEqual, Value(high)))})";
    }

    /// <summary>A string level-88 VALUE operand as a C# EXPRESSION, in the order the VALUE recipe reads it:
    /// <list type="bullet">
    /// <item>a format-2 (LOCALE) conditional variable's numeric VALUE composes its edited image AT RUNTIME under
    /// the locale then current (§2023:13.18.40.5 GR11 — no compile-time image exists; the ONE producer,
    /// <see cref="RuntimeApi.LocaleEditCompose"/>; comparing raw literal text is precisely the PB97 defect shape);</item>
    /// <item>a NUMERIC-EDITED conditional variable's numeric literal (or figurative ZERO at >= 2023) is its EDITED
    /// image — ISO §2023:13.18.63.3 SR6 converts a numeric-edited item's numeric VALUE literals "according to the rules
    /// for the MOVE statement", and §2023:8.8.4.5.3 GR2 then compares by the relation-condition rules (kb/Work PB97);</item>
    /// <item>a figurative <c>ALL "literal"</c> or a bare figurative WORD (QUOTE / SPACE / HIGH-VALUE / LOW-VALUE /
    /// ZERO) is a SEED (<see cref="MembershipOperand.IsFigSeed"/>) that the runtime sizes to the conditional variable
    /// AS READ (§2023:8.3.3.6.4 GR2 — kb/Work PB1477; NC250A IF--TEST-26/27);</item>
    /// <item>else the decoded literal.</item>
    /// </list></summary>
    internal MembershipOperand StringMembershipOperand(string raw, DataItem parent, PicCategory? cat)
    {
        if (parent.OperandPic is { LocaleEdit: not null } lpic
            && !raw.StartsWith('"') && !raw.StartsWith('\'')
            && ValueClauseImage.TryParseNumeric(raw, out var uv, out int sc))
            return new(RuntimeApi.LocaleEditCompose(lpic, uv, sc, parent.BlankWhenZero), IsFigSeed: false);
        if (parent.OperandPic is { Category: PicCategory.NumericEdited } npic
            && ValueClauseImage.EditedImageOfNumericValue(ctx.Data.DialectLevel,
                    parent, npic, raw) is { } edited)
            return new(EmitText.CsLiteral(edited), IsFigSeed: false);
        // ⛔ THE ONE §2023:8.3.3.6.2 OPERAND CLASSIFIER (kb/Work PB461). §2023:14.9.39.4 GR6 stores this same operand
        // "according to the rules for the VALUE clause" and §2023:8.8.4.5.3 GR3 makes the test true exactly when the
        // stored value equals it, so the TEST is required to read the text the way the STORE and the VALUE
        // initializer do. This site's private strip fired only before a SPACE, and the parse tree glues the two
        // words — so `88 B-ALLSP VALUE ALL SPACES` arrived as "ALLSPACES", never stripped, and was compared as
        // the ten characters A-L-L-S-P-A-C-E-S against an item this compiler had correctly filled with spaces.
        // The fill is category-aware here as it is at the store (§2023:8.3.3.6.4 GR6/GR7 — a national or boolean
        // anchor reads its OWN sequence, never the alphanumeric PCS); `cat` is RenderCondition88's ONE
        // classification of the variable, so a bit / national GROUP's as-if category (§2023:13.18.29.4 GR1b/GR2b)
        // chooses the fill (kb/Work PB728). No width is computed here: the SEED is sized by the runtime against
        // the variable's own character-position count as read — boolean positions, national positions, or an
        // ODO group's CURRENT extent — which is the one quantity GR2 names (kb/Work PB1477).
        var op = FigurativeConstants.Classify(raw);
        return op.AllLiteral is { } lit ? new(EmitText.CsLiteral(CobolLiteral.Decode(lit)), IsFigSeed: true)
            : op.Kind is { } k ? new(FigurativeLiterals.FillText(k, ctx.Data.Configuration.Collating, cat, ctx.Data.Configuration.NationalCollating), IsFigSeed: true)
            : new(EmitText.CsLiteral(CobolLiteral.Decode(raw)), IsFigSeed: false);
    }
}
