// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using DialectBehavior = WiseOwl.Cobol.Runtime.DialectBehavior;
using DialectBehaviors = WiseOwl.Cobol.Runtime.DialectBehaviors;

/// <summary>The operand rules of the relation condition (§2023:8.8.4.2) and of the sign condition.</summary>
internal sealed class RelationConditionRules(EditionContext edition)
{
    /// <summary>⛔ ISO §2023:8.8.4.2.1 — "A relation condition shall contain at least one reference to an operand that is not
    /// a literal" (the clause's closing unnumbered sentence; <c>cite.py</c> stamps it "13)"). A figurative
    /// constant is a literal (§2023:8.3.3.6 is a clause of §2023:8.3.3 Literals, and a symbolic-character is "a user-defined
    /// figurative constant", §2023:8.3.2.2.29), and so is a constant-name, whose effect "is as if literal-1 … were written
    /// where constant-name-1 is written" (§2023:13.10.4 GR1). So `IF 1 = 1`, `IF "A" = SPACE`, `IF ZERO = ZERO` and
    /// `PERFORM UNTIL 1 = 2` each compare two literals.
    /// <para>The rule is about a relation CONDITION, so it is asked where one is written
    /// (<c>RelationConditionBinder.WrittenRelational</c>: IF, PERFORM UNTIL, SEARCH WHEN, a boolean relation, an abbreviated
    /// relation's inserted subject, and an EVALUATE partial-expression, which §2023:14.9.13.3 SR8 treats "as though it were
    /// specified as condition-2"). It is NOT asked at <see cref="CheckRelationalOperands"/>, whose EVALUATE callers pair
    /// a selection subject with a selection object: §2023:14.9.13.3 SR10's Table 15 is the rule for which pairs are
    /// permitted, and it already refuses a literal object against a literal subject while permitting a range-expression
    /// against one.</para>
    /// <para>"A literal" is what the source WROTE: a function-identifier folded at bind time (a LENGTH fold) is a
    /// <see cref="BoundNumericLiteral"/> with <see cref="BoundNumericLiteral.FunctionValue"/> set and references a
    /// function, and an arithmetic expression of literals (<c>IF 1 + 1 = 2</c>) is an expression; neither is a
    /// literal. The severity is a WARNING at every edition (§2023:4.2.2: "This warning mechanism shall indicate violations
    /// of such rules"; docs/CONFORMANCE.md D-RELLITERAL follows GnuCOBOL, which warns), and the relation keeps the
    /// value it always had.</para>
    /// <para>⛔ BELOW COBOL-2002 THE REQUIREMENT IS THE 1985 ONE: §1985:VI.6.3.1.1 says "The relation
    /// condition must contain at least one reference to a variable", and an arithmetic expression of literals
    /// (<c>IF 2 * 2 = 4</c>) references no variable, so it is as much outside the text as <c>IF 1 = 2</c>. The edition
    /// asks <see cref="HasNoVariableReference"/> of both operands, warns COBOL7609 at its own citation (never the
    /// 2023 sentence, whose wording is the 2002 change to "an operand that is not a literal"), and the severity and the
    /// evaluation as written are D-RELLITERAL's, extended to the 1985 text.</para></summary>
    public void CheckRelationHasNonLiteralOperand(BoundOperand subject, BoundOperand obj)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.RelationOperandNotALiteral, edition.DialectLevel))
        {
            if (HasNoVariableReference(subject) && HasNoVariableReference(obj))
                edition.Warning(DiagnosticCatalog.RelationNoVariableReference,
                    "this relation condition references no variable — each operand is a literal, a figurative constant or an "
                    + "arithmetic expression of literals — and §1985:VI.6.3.1.1 requires that \"The relation condition must "
                    + "contain at least one reference to a variable\"; compare a data item; the relation is evaluated as written");
            return;
        }
        if (!IsWrittenLiteral(subject) || !IsWrittenLiteral(obj)) return;
        edition.Warning(DiagnosticCatalog.RelationOperandsAllLiteral,
            "both operands of this relation condition are literals (a figurative constant, a symbolic-character and a "
            + $"constant-name are literals: {edition.Edition.CiteFrom2002("§2002:8.3.1.2.5", "§2023:8.3.3.6", y2014: "§2014:8.3.1.2.5")}, "
            + $"{edition.Edition.CiteFrom2002("§2002:8.3.1.1.1.28", "§2023:8.3.2.2.29", y2014: "§2014:8.3.1.1.1.28")}, "
            + $"{edition.Edition.CiteFrom2002("§2002:13.9.3 GR1", "§2023:13.10.4 GR1", y2014: "§2014:13.10.3 GR1")}), and {EditionInfo.Designated(RelationOperandRuleCite)} requires that \"A "
            + "relation condition shall contain at least one reference to an operand that is not a literal\" — compare "
            + "a data item; the relation is evaluated as written");
    }

    /// <summary>The citation of the "at least one reference to an operand that is not a literal" sentence in the edition
    /// compiled (2002 onward; below it <see cref="CheckRelationHasNonLiteralOperand"/> asks the 1985 sentence): §2002:8.8.4.1.1,
    /// §2014:8.8.4.1.1 and §2023:8.8.4.2.1, each --checked.</summary>
    private string RelationOperandRuleCite
    {
        get
        {
            const string y2002 = "§2002:8.8.4.1.1";
            return edition.Edition.Cite(y2002, "§2023:8.8.4.2.1", y2002, "§2014:8.8.4.1.1");
        }
    }

    /// <summary>⛔ THE ONE READING OF §1985:VI.6.3.1.5 — "Arithmetic-expression-1 must contain at least one reference to a
    /// variable" — for the sign condition <c>arithmetic-expression-1 IS [NOT] POSITIVE | NEGATIVE | ZERO</c> as written:
    /// a warning COBOL7610, below COBOL-2002 only, because the 2002 and 2023 texts of the sign condition
    /// state no such sentence. An EVALUATE selection subject spliced into a sign condition (§2023:14.9.13.3 SR5) is the
    /// EVALUATE's, not asked here (see <see cref="CheckRelationHasNonLiteralOperand"/>).</summary>
    public void CheckSignConditionHasVariable(BoundExpr expr)
    {
        using var atOperand = edition.On(expr);
        if (DialectBehaviors.IsActive(DialectBehavior.RelationOperandNotALiteral, edition.DialectLevel) || !IsLiteralOnly(expr)) return;
        edition.Warning(DiagnosticCatalog.SignConditionNoVariableReference,
            "the arithmetic expression of this sign condition references no variable, and §1985:VI.6.3.1.5 requires that "
            + "\"Arithmetic-expression-1 must contain at least one reference to a variable\"; test a data item; the condition "
            + "is evaluated as written");
    }

    /// <summary>A relation operand that references no variable (§1985:VI.6.3.1.1): a literal as the source wrote it, or
    /// an arithmetic expression whose every leaf is one. A folded function value is a function's result, so it is not.</summary>
    private static bool HasNoVariableReference(BoundOperand o) =>
        IsWrittenLiteral(o) || o is BoundComputedOperand { FunctionValue: false } c && IsLiteralOnly(c.Expr);

    private static bool IsLiteralOnly(BoundExpr e) => e switch
    {
        BoundNumLiteral { FunctionValue: false } => true,
        BoundBinary b => IsLiteralOnly(b.Left) && IsLiteralOnly(b.Right),
        BoundNegate n => IsLiteralOnly(n.Operand),
        BoundPower p => IsLiteralOnly(p.Base) && IsLiteralOnly(p.Exp),
        _ => false,
    };

    /// <summary>A bound operand that is a literal as the source wrote it (see
    /// <see cref="CheckRelationHasNonLiteralOperand"/>): every literal and figurative shape the operand binder
    /// produces, a B-op-free boolean literal included, and never a bind-time-folded function value.</summary>
    private static bool IsWrittenLiteral(BoundOperand o) =>
        o is BoundStringLiteral or BoundAllLiteral or BoundFigurative or BoundNumericLiteral { FunctionValue: false }
            or BoundBoolOperand { Expr: BoundBoolLiteral };

    /// <summary>The edition-invariant SR checks that ride the ONE <c>BoundRelational</c> checkpoint — reached
    /// by every relation (IF, EVALUATE pairings/ranges, PERFORM UNTIL, SEARCH WHEN, sole-operand conditions).
    /// A PURE emission check (no verdict — the caller always builds the node; the checks are side-effect
    /// diagnostics): class-boolean comparability (§2023:8.8.4.2.2 Format 2 — boolean operands compare only with a
    /// boolean or the figurative ZERO, equality only — COBOL5995, written nowhere else), and the strongly-typed-group rules
    /// (§2023:8.8.4.2.3 SR1: same type both sides — COBOL1533; SR4: a strong group with a boolean/object/pointer
    /// leaf is equality-only — COBOL1535 <c>strong-compare-ordering</c>), and the
    /// §2023:8.8.4.2.2 FORMAT 3 band (<see cref="CheckFormat3Relation"/>) — "a relation condition involving operands
    /// of class message-tag, object, or pointer is a message-tag-object-or-pointer-reference relation
    /// condition" (§2023:8.8.4.2.1), whose general format admits ONLY <c>IS [NOT] EQUAL TO</c> / <c>=</c> /
    /// <c>&lt;&gt;</c> and whose SR5 requires both operands to be of one of those three classes AND of the same
    /// CATEGORY (COBOL0868 for a relation naming class object, COBOL0869 otherwise).
    /// <para>⛔ THAT BAND IS WRITTEN HERE, NOT IN <c>RelationConditionBinder.BindComparison</c>'s relation arm: that arm is
    /// one caller of this checkpoint, not the checkpoint, so it would screen `IF P &gt;= Q` and say
    /// nothing about the SAME pair under EVALUATE, SEARCH WHEN, PERFORM UNTIL or an abbreviated relation.
    /// Measured: `EVALUATE WS-P WHEN WS-Q THRU WS-R` compiled clean and ordered raw addresses, and
    /// `EVALUATE WS-P WHEN WS-X` reached the BACKEND and failed as a raw C# CS1503. §2023:14.9.13.3 SR7a makes an
    /// EVALUATE pair's objects "valid operands for comparison … in accordance with 8.8.4.2", so every §2023:8.8.4.2
    /// rule is owed to it; the two-arm shape is fixed by moving the rule to the arm both sides share, never by
    /// copying it. It was also written TWICE there, once per class, which is why the two copies disagreed about
    /// the same category (only the object copy screened its operands' identity at all).</para></summary>
    public void CheckRelationalOperands(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        CheckFormat3Relation(left, op, right);
        // ISO §2023:8.3.3.6.3 SR3 — a multi-character ALL literal shall not be ASSOCIATED with a numeric or
        // numeric-edited item, and §2023:8.3.3.6.4 GR2's NOTE 1 names "compared with it" as an association. Asked of
        // the ONE predicate the MOVE edition pass asks (FigurativeAssociation), in either
        // operand order; this checkpoint is every relation's (IF / EVALUATE / PERFORM UNTIL / SEARCH WHEN).
        CheckFigurativeAssociation(left, right);
        CheckFigurativeAssociation(right, left);
        // ⛔ The class of an operand is asked of the ONE classifier (IntrinsicResultType.OperandCategory — total
        // over literals, fields, ref-mod views, groups, ALL literals, boolean expressions and COMPUTED operands),
        // never re-derived here: a local switch would have no arm for a
        // BoundComputedOperand wrapping a BOOLEAN-result intrinsic, so `IF FUNCTION BOOLEAN-OF-INTEGER(544, 6) =
        // B"100000"` — exactly the §2023:8.8.4.2.8 boolean comparison — would be rejected as a class mix, while the mirror
        // against an ALPHANUMERIC literal (illegal) would be accepted and evaluated. §2023:15.13.1 makes the function's type
        // boolean; §2023:15.2 GR2 its class and category; the classifier already knew.
        static bool IsBoolOperand(BoundOperand o) => IntrinsicResultType.OperandCategory(o) is PicCategory.Boolean;
        bool lb = IsBoolOperand(left), rb = IsBoolOperand(right);
        if (lb || rb)
        {
            // Asked of the §2023:8.5.2.1 Table-2 lattice's CANDIDATE set: an operand is boolean-compatible
            // when class boolean is among the classes it may present — ZERO is "one or more of the boolean character
            // '0'" (§2023:8.3.3.6.4 GR4), SPACE / QUOTE / HIGH-VALUE / LOW-VALUE are character values only (GR5–GR8), an
            // index data item is class index. The set is EMPTY only for "not statically decidable" (a recovery
            // profile, an operand whose binding already failed), which fails OPEN: the rule rejects
            // what it NAMES, never what the compiler could not classify. (A category reader
            // answers null for EVERY figurative and every PICTURE-less item, so `IF B1 = SPACE` and a boolean
            // against an index data item would pass as "undecidable".)
            static bool BoolCompatible(BoundOperand o) =>
                IntrinsicArgumentRules.CandidateClasses(o) is var set
                && (set.Length == 0 || Array.IndexOf(set, CobolClass.Boolean) >= 0);
            if (!(BoolCompatible(left) && BoolCompatible(right)))
                edition.Error(DiagnosticCatalog.BooleanRelationForm, "a boolean operand may be compared only with another "
                    + $"boolean operand or the figurative constant ZERO ({edition.Edition.CiteRuleFrom2002("§2002:8.8.4.1.1.1", "§2023:8.8.4.2.2", y2014: "§2014:8.8.4.1.1.1")}; "
                    + $"{edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR2/SR3", "§2023:8.8.4.2.3 SR2/SR3", y2014: "§2014:8.8.4.1.1.2 SR2/SR3")} exclude class boolean from the general relation)");
            else if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual))
                edition.Error(DiagnosticCatalog.BooleanRelationForm, "boolean operands compare for equality only — an ordering "
                    + $"relation is not defined for class boolean ({edition.Edition.CiteRuleFrom2002("§2002:8.8.4.1.1.1 Format 2", "§2023:8.8.4.2.2 Format 2", y2014: "§2014:8.8.4.1.1.1 Format 2")})");
        }
        // §2023:8.8.4.2.3 SR1 (data-model D17): if either operand is a strongly-typed group, both shall be of the same
        // type (§2023:8.5.3.3). This is the ONE relation checkpoint, so it also covers EVALUATE pairings/ranges,
        // PERFORM UNTIL, and SEARCH WHEN. ⛔ The other operand shall be a strongly-typed group TOO: comparisons are
        // defined for "Two strongly-typed operands of the same type" (§2023:8.8.4.2.1 GR12; §2002:8.8.4.1.1 SR11), and
        // below COBOL-2023 a weakly-typed group can be of a strong group's type (§2002:8.5.3 p6 has no STRONG conjunct)
        // while it is an alphanumeric group, whose comparison with a strongly-typed one no entry of that list defines.
        DataItem? sl = left is BoundFieldOperand fl ? fl.Place.Item : null;
        DataItem? sr = right is BoundFieldOperand fr ? fr.Place.Item : null;
        if ((sl is { } && StrongTypeModel.IsStrongGroup(sl)) || (sr is { } && StrongTypeModel.IsStrongGroup(sr)))
        {
            if (sl is null || sr is null || !StrongTypeModel.IsStrongGroup(sl) || !StrongTypeModel.IsStrongGroup(sr)
                || !StrongTypeModel.SameType(sl, sr, edition.Edition))
                edition.Error(DiagnosticCatalog.StrongCompareMismatch, "a strongly-typed group may be compared only with a "
                    + "strongly-typed group of the same type (ISO " + edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR1", "§2023:8.8.4.2.3 SR1", y2014: "§2014:8.8.4.1.1.2 SR1") + " / " + edition.Edition.CiteFrom2002("§2002:8.5.3.2", "§2023:8.5.3.3", y2014: "§2014:8.5.3.2") + ")");
            // §2023:8.8.4.2.3 SR4: "Strongly-typed group items that contain elementary items of class boolean,
            // message-tag, object, or pointer, may be compared only for equality or inequality" — an ordering
            // relation on such a group is a syntax error. Every other same-type ordering is LEGAL and is compared
            // element by element (§2023:8.8.4.2.12 — RelationConditionBinder.CheckedRelational lowers it).
            else if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual) && (ContainsNonOrderableLeaf(sl) || ContainsNonOrderableLeaf(sr)))
                edition.Error(DiagnosticCatalog.StrongCompareOrdering, "a strongly-typed group containing a "
                    + edition.Edition.Choose("boolean, pointer, or object-reference", "boolean, message-tag, object, or pointer",
                        y2002: "boolean, pointer, or object-reference", y2014: "boolean, pointer, or object-reference") + " element may be compared only for equality or inequality "
                    + "(ISO " + edition.Edition.CiteFrom2002("§2002:8.8.4.1.1.2 SR4", "§2023:8.8.4.2.3 SR4", y2014: "§2014:8.8.4.1.1.2 SR4") + " — no ordering relation is defined for such a group)");
        }
        // ISO §2023:8.5.1.12.1: a variable-length group "may not undergo a comparison … unless the other
        // operand is a compatible group" — asked of the ONE pair classifier the relation's construction also asks,
        // and of the ONE §2023:8.5.1.12.1 reader the MOVE asks (VariableLengthCompatibility.PairRefusal). A strongly-typed
        // pair is not asked: §2023:8.8.4.2.12 compares it element by element (SR1 above already required one type).
        else if (RelationPair.Classify(left, right, edition.Edition) is RelationPairShape.VariableLengthGroup)
        {
            using var atOther = edition.On(MoveTable16.OperandItem(left) is { } first && VariableLengthCompatibility.IsVariableLength(first) ? right : left);
            if (VariableLengthCompatibility.PairRefusal(MoveTable16.OperandItem(left), MoveTable16.OperandItem(right), "first", "second",
                    "may be compared only with a compatible GROUP", edition.Edition) is { } why)
                edition.Error(DiagnosticCatalog.VariableLengthGroupComparison, why);
        }
        // Every other pair is a GENERAL relation (or a boolean / Format 3 one, which the table answers "not mine"):
        // §2023:8.8.4.2.1's closed "Comparisons are defined for the following:" list, asked of the ONE table.
        else CheckGeneralRelationComparability(left, right);
    }

    /// <summary>⛔ §2023:8.8.4.2.1's "Comparisons are defined for the following:" over the general relation, asked of the
    /// ONE table (<see cref="RelationComparability"/>) at the ONE relation checkpoint — so IF,
    /// EVALUATE subject/object pairs and ranges, PERFORM UNTIL, SEARCH WHEN and abbreviated relations inherit it.
    /// <list type="bullet">
    /// <item>§2023:8.8.4.2.13's index pairs are an unconditional error: "Relation tests may be made only between" its
    /// three pairs, and a pair outside them has no comparison to fall back on — an index-name against an
    /// alphanumeric operand is refused at compile time, never an aborted run unit ("computed expression in a string context").</item>
    /// <item>§2023:8.8.4.2.5's numeric operand of item 6 is an error with the leniency dialect-gated — the DA6
    /// disposition (<c>IntrinsicArgumentRules</c>' remarks): §2023:4.2.2's "This warning mechanism shall indicate
    /// violations of such rules" obliges the flag, and the character comparison of the value's text that
    /// --permissive keeps is what the compiler has always evaluated for the pair.</item>
    /// </list></summary>
    private void CheckGeneralRelationComparability(BoundOperand left, BoundOperand right)
    {
        switch (RelationComparability.Breach(left, right))
        {
            case RelationComparabilityBreach.IndexPair:
                edition.Error(DiagnosticCatalog.RelationIndexPair, "an index-name or index data item is compared "
                    + "with an operand " + edition.Edition.CiteRule("§1985:VI.6.3.1.1.3", "§2023:8.8.4.2.13", "§2002:8.8.4.1.1.10", "§2014:8.8.4.1.1.10")
                    + " does not pair it with — \"Relation tests may be made only "
                    + "between\" two index-names, an index-name and a numeric data item or numeric literal, or an index "
                    + "data item and an index-name or another index data item");
                break;
            case RelationComparabilityBreach.NumericAgainstCharacter when edition.Permissive:
                edition.Warning(DiagnosticCatalog.RelationNumericNotInteger, "a numeric operand that is not an "
                    + "integer literal or an integer numeric data item of usage display or national is compared with a "
                    + $"character operand ({edition.Edition.CiteRule("§1985:VI.6.3.1.1.2", "§2023:8.8.4.2.5", y2002: "§2002:8.8.4.1.1.4", y2014: "§2014:8.8.4.1.1.4")}) — accepted under --permissive as the character comparison of "
                    + "its value's text");
                break;
            case RelationComparabilityBreach.NumericAgainstCharacter:
                edition.Error(DiagnosticCatalog.RelationNumericNotInteger, "a numeric operand compared with an operand of class "
                    + edition.Edition.Choose("alphanumeric or alphabetic", "alphanumeric, alphabetic or national") + " shall be "
                    // At COBOL-85 the words are the rule's own (quoted beside its citation below), never 2023's in quotation marks.
                    + edition.Edition.Cite("an integer literal or an integer numeric data item of usage display",
                        NumericIntegerAgainstCharacterWords, y2002: NumericIntegerAgainstCharacterWords, y2014: NumericIntegerAgainstCharacterWords)
                    + " ("
                    + edition.Edition.Cite(
                        "§1985:VI.6.3.1.1.2: \"If one of the operands is specified as numeric, it must be an integer data item or an integer literal\", "
                        + "and \"Numeric and nonnumeric operands may be compared only when their usage is the same\") — a non-integer, "
                        + $"COMPUTATIONAL{edition.Edition.Choose("", ", packed or floating-point")} operand has no defined comparison with it",
                        "ISO §2023:8.8.4.2.5; §2023:8.8.4.2.1 GR6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2023:15.2 states no usage for the item such a function returns) has no defined comparison with it",
                        "ISO §2002:8.8.4.1.1.4; §2002:8.8.4.1.1 SR6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2002:15.1 states no usage for the item such a function returns) has no defined comparison with it",
                        "ISO §2014:8.8.4.1.1.4; §2014:8.8.4.1.1 item 6 is the only such pair the standard defines) — a non-integer, "
                        + "COMPUTATIONAL, packed, floating-point, arithmetic-expression or numeric, integer or index function-identifier "
                        + "operand (§2014:15.2 states no usage for the item such a function returns) has no defined comparison with it"));
                break;
        }
    }

    /// <summary>The words of §2023:8.8.4.2.5, which §2002:8.8.4.1.1.4 and §2014:8.8.4.1.1.4 print alike.</summary>
    private const string NumericIntegerAgainstCharacterWords = "\"an integer literal or an integer numeric data item of usage display or national\"";

    /// <summary>§2023:8.3.3.6.3 SR3 over one side of a relation: <paramref name="figurative"/> compared with the DATA
    /// ITEM <paramref name="other"/> names — an elementary item's own category (a reference-modified view is
    /// operated upon as alphanumeric, §2023:8.4.3.3.4 GR2, and a group is never numeric, §2023:8.5.2.1, so neither is SR3's).</summary>
    private void CheckFigurativeAssociation(BoundOperand figurative, BoundOperand other)
    {
        if (!FigurativeAssociation.IsMultiCharacterAll(figurative)
            || other is not BoundFieldOperand { Place: var place } || place is RefModPlace || place.Item.IsGroup) return;
        FigurativeAssociation.GateSr3(edition.Edition, edition.Sink, figurative, place.Item.Pic?.Category,
            $"a comparison of ALL \"{((BoundAllLiteral)figurative).Literal}\" with {place.Item.DisplayName}");
    }

    /// <summary>⛔ THE ONE §2023:8.8.4.2.2 FORMAT 3 SCREEN — the "message-tag-object-or-pointer-reference relation
    /// condition" ISO §2023:8.8.4.2.1 names: "a relation condition involving operands of class message-tag, object,
    /// or pointer is a message-tag-object-or-pointer-reference relation condition". Two rules, over one pair:
    /// <list type="number">
    /// <item>the Format 3 general format prints only <c>IS [NOT] EQUAL TO</c> / <c>IS [NOT] =</c> / <c>IS
    /// &lt;&gt;</c> — no ordering operator is written in it at all, so an ordering relation on such an operand
    /// is a format violation;</item>
    /// <item>§2023:8.8.4.2.3 SR5 — "Identifier-3 and identifier-4 shall reference data items of class message-tag,
    /// object, or pointer, and shall be of the same category", which §2023:8.8.4.2.1 GR11 states a second way for
    /// the pointer class ("Two operands of class pointer where each operand is of the same category").</item>
    /// </list>
    /// <para>⛔ ONE SCREEN OVER ALL THREE CLASSES, because the standard writes ONE format and ONE syntax rule
    /// over all three. Separate object and pointer blocks would leave a hole at every
    /// difference between them: message-tag would have no half of its own, and neither would ask SR5's "same CATEGORY", so a
    /// data-pointer compared to a program-pointer — two categories §2023:8.8.4.2.1 GR11 keeps apart — would be accepted. The
    /// pointer test is not <c>Pic?.Category == PicCategory.Pointer</c>, which is one of the THREE categories Table 2 gathers into
    /// class pointer: a program-pointer or function-pointer operand would answer "not a pointer" and leave the
    /// whole band silent.</para>
    /// <para>The figurative NULL rides on either side and in either class: §2023:8.4.3.10.1 makes it "a predefined
    /// address of class pointer or a predefined content of class message-tag", §2023:8.4.3.9 makes the object
    /// spelling "class object and category object reference", and §2023:8.4.3.10.3 SR1a admits it "in a
    /// pointer-or-object-reference relation condition" by name. It has no category of its own, so it is exempt
    /// from SR5's same-category test as well.</para></summary>
    private void CheckFormat3Relation(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        // ⛔ CLASS IS ASKED OF THE ONE ISO §2023:8.5.2.1 TABLE-2 LATTICE (IntrinsicArgumentRules), never of a local
        // `Pic?.Category == …` test. That local test is what the two old copies used, and it is one of the
        // THREE categories Table 2 gathers into class pointer — so a PROGRAM-POINTER or FUNCTION-POINTER
        // operand answered "not a pointer" and the whole band stayed silent on it. The lattice also folds a
        // bit / national GROUP onto its §2023:13.18.29.4 as-if picture and reports an INDEX item as class index
        // rather than its storage category, neither of which raw `Pic` could see.
        static bool IsFormat3(CobolClass? c) => c is CobolClass.MessageTag or CobolClass.Object or CobolClass.Pointer;
        static bool IsNull(BoundOperand o) => o is BoundPredefinedNull;
        // NULL's class opposite `other`: the other side's Format-3 class, class pointer opposite any other decidable
        // operand, and "undecidable" (abstain) opposite an operand whose binding already failed.
        static CobolClass? NullReading(BoundOperand o, BoundOperand other) =>
            !IsNull(o) ? IntrinsicArgumentRules.ClassOf(o)
            : IntrinsicArgumentRules.CandidateClasses(other) switch
            {
                [] => null,
                [var oc] when IsFormat3(oc) => oc,
                _ => CobolClass.Pointer,
            };
        // ⚠ NULL HAS NO CLASS OF ITS OWN IN A RELATION. §2023:8.4.3.10.3 SR1 selects its reading from "the
        // associated data item's class" (a) pointer, b) message-tag) and §2023:8.4.3.9 gives the object spelling
        // class object, so in a relation it takes the OTHER operand's class. The lattice reports it as class
        // POINTER — the right answer for every class-CLOSED operand slot it is asked about, and the wrong one
        // here, where `IF an-object-reference = NULL` is the relation §2023:8.4.3.10.3 SR1a admits by name.
        // ⛔ …BUT ONLY OPPOSITE A FORMAT-3 OPERAND. Taking the other side's class UNCONDITIONALLY
        // gave NULL class alphanumeric opposite an alphanumeric item and class numeric opposite a numeric one, so
        // `IF X = NULL` / `IF N = NULL` made neither side Format 3, left the band silent, and ran NULL as LOW-VALUE.
        // §2023:8.4.3.10.3 SR1a admits NULL only "in a pointer-or-object-reference relation condition"; opposite
        // anything else it keeps the class the lattice gives it — pointer — and SR5 below refuses the pair.
        // NULL opposite NULL: §2023:8.4.3.10.3 SR1 — "This item may be used only in the following cases, depending upon
        // the associated data item's class" — and neither operand is a data item for NULL to be associated with, so
        // no case applies; it is the ONE SR1 refusal, COBOL2576. The pair must stop here: no
        // renderer reads NULL, because every admitted slot compares it against the class of its other operand.
        if (IsNull(left) && IsNull(right))
        {
            PredefinedNullRule.Report(edition, "a relation comparing NULL with NULL, which has no data-item operand "
                + "for NULL to be associated with (SR1 admits it only \"depending upon the associated data item's "
                + $"class\") — compare {edition.Edition.Choose("a pointer or object-reference", "a pointer, object-reference or message-tag", y2002: "a pointer or object-reference", y2014: "a pointer or object-reference")} data item with NULL —");
            return;
        }
        var lc = NullReading(left, right);
        var rc = NullReading(right, left);
        if (!IsFormat3(lc) && !IsFormat3(rc)) return;   // a general-relation or boolean condition — not this band
        // COBOL0868 is the object-reference band, COBOL0869 the pointer/address one (whose descriptor
        // names object references and message tags too); a relation that mentions class object reports under 0868.
        bool obj = lc is CobolClass.Object || rc is CobolClass.Object;
        string code = obj ? DiagnosticCatalog.ObjectRelationShape.Code : DiagnosticCatalog.PointerOperandShape.Code;
        string band = obj ? "an object-reference"
            : lc is CobolClass.MessageTag || rc is CobolClass.MessageTag ? "a message-tag" : "a data-pointer";
        if (op is not (RelationalOperator.Equal or RelationalOperator.NotEqual))
        {
            edition.Error(code, $"{band} relation admits only [NOT] EQUAL / '=' / '<>' — "
                + edition.Edition.CiteRule("§2023:8.8.4.2.2 Format 3", "§2023:8.8.4.2.2 Format 3", y2002: "§2002:8.8.4.1.1.1 Format 3", y2014: "§2014:8.8.4.1.1.1 Format 3")
                + edition.Edition.Choose(" (message-tag-object-or-pointer-reference)", " (message-tag-object-or-pointer-reference)",
                    y2002: " (pointer-or-object-reference)", y2014: " (pointer-or-object-reference)")
                + " prints no ordering operator, and no ordering is defined for a reference or an address");
            return;   // ONE diagnostic per written relation: the operand rule below is about the same pair
        }
        // §2023:8.8.4.2.3 SR5's two halves, asked of the pair. An operand whose class is not statically decidable
        // (an already-reported error node, a figurative whose class the context picks) abstains rather than
        // drawing a second diagnostic about something the binder has already spoken about.
        // ⛔ A FIGURATIVE CONSTANT IS DECIDED, NOT UNDECIDABLE: its class set (§2023:8.3.3.6.4) holds
        // no Format 3 class, and identifier-3 / identifier-4 are data items, with NULL the one predefined operand
        // (§2023:8.4.3.10.3 SR1), so `IF T = SPACE` against a message tag, pointer or object is the SR5 violation. ClassOf
        // answers null for its plural set, so the figurative is decided here and not by its class.
        static bool Decided(BoundOperand o, CobolClass? c) => c is not null || o is BoundFigurative or BoundAllLiteral;
        if (!IsFormat3(lc) || !IsFormat3(rc))
        {
            if (Decided(left, lc) && Decided(right, rc))
                edition.Error(code, $"both operands of {band} relation shall be of class "
                    + edition.Edition.Choose("message-tag, object or pointer", "message-tag, object or pointer", y2002: "pointer or object", y2014: "pointer or object")
                    + " — a data item of one of those classes, or the predefined NULL "
                    + $"({edition.Edition.CiteRuleByChain("§2023:8.8.4.2.3 SR5", y2002: "§2002:8.8.4.1.1.2 SR5", y2014: "§2014:8.8.4.1.1.2 SR5")}; "
                    + edition.Edition.CiteByChain("§2023:8.4.3.10.3 SR1", y2002: "§2002:8.4.2.10.2 SR1", y2014: "§2014:8.4.2.10.2 SR1") + ")");
            return;
        }
        // "… and shall be of the same category" — the three pointer CATEGORIES are ONE class (Table 2) but SR5
        // keeps them apart, and §2023:8.8.4.2.1 GR11 says the same in the comparison-defined list ("Two operands
        // of class pointer where each operand is of the same category"). NULL is exempt: it is a predefined
        // address, not an identifier-3/identifier-4, and has no category of its own.
        if (IsNull(left) || IsNull(right)) return;
        if (lc != rc || (IntrinsicResultType.OperandCategory(left) is { } lcat
                         && IntrinsicResultType.OperandCategory(right) is { } rcat && lcat != rcat))
            edition.Error(code, $"the two operands of {band} relation are not of the same category "
                + $"({edition.Edition.CiteRuleByChain("§2023:8.8.4.2.3 SR5", y2002: "§2002:8.8.4.1.1.2 SR5", y2014: "§2014:8.8.4.1.1.2 SR5")} — \"Identifier-3 and identifier-4 shall reference data items of class "
                + edition.Edition.Choose("message-tag, object, or pointer, and shall be of the same category", "message-tag, object, or pointer, and shall be of the same category",
                    y2002: "pointer or object, and both shall be of the same category", y2014: "pointer or object, and both shall be of the same category")
                + $"\"; {edition.Edition.Cite("§2023:8.8.4.2.1 GR11", "§2023:8.8.4.2.1 GR11", y2002: "§2002:8.8.4.1.1 SR10", y2014: "§2014:8.8.4.1.1 item 10")} "
                + "defines the pointer comparison only \"where each operand is of the same category\")");
    }

    /// <summary>True when a group (or elementary) item has any elementary item of a CLASS §2023:8.8.4.2.3 SR4 names —
    /// boolean, message-tag, object or pointer — which makes a strongly-typed group comparable only for equality.
    /// ⛔ THE CLASS IS ASKED OF THE ONE §2023:8.5.2.1 TABLE-2 LATTICE (<see cref="IntrinsicArgumentRules.ClassOfItem"/>),
    /// never of a local category list: a list naming only the CATEGORIES
    /// boolean, object-reference and data-pointer would miss PROGRAM-POINTER and FUNCTION-POINTER, the other
    /// two categories Table 2 gathers into class pointer, and `IF T1 &gt; T2` over a strong group with a
    /// program-pointer leaf would compile clean. Class message-tag is a lattice member.</summary>
    private static bool ContainsNonOrderableLeaf(DataItem item)
    {
        if (item.IsElementary)
            return IntrinsicArgumentRules.ClassOfItem(item) is CobolClass.Boolean or CobolClass.MessageTag
                or CobolClass.Object or CobolClass.Pointer;
        foreach (var c in item.Children)
            if (ContainsNonOrderableLeaf(c)) return true;
        return false;
    }
}
