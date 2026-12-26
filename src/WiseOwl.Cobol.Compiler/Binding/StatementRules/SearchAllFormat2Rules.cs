// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>
/// ⛔ THE FORMAT-2 <c>SEARCH ALL</c> OPERAND MODEL and the seven syntax rules written over it (ISO §2023:14.9.37.3
/// SR7–SR13). The rules are not seven independent screens: every one of them reads one of exactly
/// TWO things — the OCCURS KEY phrase of identifier-1 <b>in its own order</b>, and the WHEN phrase decomposed into
/// its Format-2 operands — so the model is the one thing they share. The model
/// is built once here and each rule is a predicate over it, so the next Format-2 rule is a predicate rather than
/// another tree walk.
/// <list type="bullet">
///   <item>The KEY half is <see cref="OccursSpec.Keys"/> (phrase order — §2023:13.18.38.4 GR3 makes that the order of
///   significance) resolved through <see cref="OdoModel.NamedKeyItems"/>.</item>
///   <item>The WHEN half is the <c>condition</c> parse tree decomposed into conjuncts, each carrying a KEY side
///   and a SENDING side.</item>
/// </list>
/// <para>⛔ IT IS A COMPILE-TIME MODEL AND IT IS NOT PUT ON THE BOUND NODE. Nothing at run time would consume it:
/// §2023:14.9.37.4 GR9 leaves the search TECHNIQUE to the implementor ("A non serial type of search operation may take
/// place"), and this implementation's scan is serial, so a field on <c>BoundSearch</c> would be exactly the
/// write-only lookup (feedback_a_dead_lookup_is_also_unverified).</para>
/// <para>⛔ AND IT IS SCREENED AT BIND, NOT IN THE GRAMMAR. The <c>searchAllWhenClause</c> rule carries the
/// general <c>condition</c>, which is a SUPERSET of the closed operand shape Format 2 prints — the repo's
/// parse-wide / bind-narrow doctrine (stated in <c>CobolExpressions.g4</c> in those words). Screening here is what
/// lets the diagnostic quote the rule; an ANTLR rule tightened to the printed format could only report an
/// unexpected token. A WHEN whose shape is not Format 2 at all is reported through the EXISTING
/// <see cref="StatementPhraseRules.RejectStatementOperand"/> (COBOL1757 — "an operand a statement's own syntax
/// rules or general format do not admit"), never a fourth code; a PARENTHESIZED condition is refused the same way,
/// because the printed Format 2 has no parenthesis in its WHEN or AND phrase.</para>
/// <para>⛔ SR8 AND SR9 ARE RULES ABOUT THE SUBSCRIPT AS WRITTEN — "shall be subscripted by the first index-name
/// associated with identifier-1 … The index-name subscript shall not be followed by a '+' or a '–'" — which the
/// rendered C# index expression has already erased (an index-name and an integer item of the same value render
/// identically, and <c>IX + 1</c> folds into the arithmetic). They are therefore asked of the raw subscript token
/// segments, <see cref="SubscriptBinder.SubscriptSegments"/>.</para>
/// <para>No edition gate: Format 2 is a COBOL-85 construct and SR7–SR13 are unchanged text at 85, 2002, 2014 and
/// 2023, so all four editions get the same verdict (the negative goldens carry all four in their
/// <c>reject-at</c> headers).</para>
/// </summary>
/// <param name="refs">Reads the raw subscript segments SR8 and SR9 are about.</param>
/// <param name="conditions">Answers which level-88 a WHEN operand names (SR9, SR11), which is ISO §2023:8.4.2.2 Format 2's question
/// and is answered in one place, <see cref="ConditionBinder.ConditionOf"/>.</param>
internal readonly struct SearchAllFormat2Rules(DataBinder data, ReferenceResolver refs, StatementPhraseRules phrases,
                                              ConditionBinder conditions)
{
    /// <summary>Whether the edition in force states the two subscript sentences of Format 2 (§2002:14.8.34.2 SR6 and SR7): the
    /// index-name subscript "shall not be followed by a '+' or a '–'" and a condition-name "shall be subscripted by the first
    /// index-name"; §1985:VI.6.22.3 SR4 has neither. The edition edge is the one behaviour table's
    /// (<see cref="DialectBehavior.SearchAllKeySubscriptSentences"/>, VCR row 7.91).</summary>
    private bool SubscriptSentencesApply =>
        DialectBehaviors.IsActive(DialectBehavior.SearchAllKeySubscriptSentences, data.Edition.DialectLevel);

    /// <summary>Screen one <c>SEARCH ALL</c> against ISO §2023:14.9.37.3 SR7–SR13. Pure in the check-catalog sense:
    /// every verdict is reported to the ONE sink and the caller's bind is unaffected (a Format-2 violation is the
    /// SOURCE's error and §2023:4.2.2 ¶2 puts its indication at compile time — the statement still binds, so one
    /// compile reports every violation it can see rather than only the first).</summary>
    /// <param name="s">The statement.</param>
    /// <param name="table">identifier-1's resolved table item — the caller has already established that it is a
    /// table with an INDEXED phrase (§2023:14.9.37.3 SR2), which is what makes <c>IndexNames[0]</c> answerable.</param>
    /// <returns>true when the statement satisfies every rule this screens.</returns>
    public bool Check(Core.SearchAllStatementContext s, DataItem table)
    {
        // SR7 — "The OCCURS clause associated with identifier-1 shall contain the KEY phrase." Reported ALONE:
        // SR8–SR12 are all written about that phrase, so continuing would report every WHEN operand as "not a
        // key" for a table that declares no keys at all.
        var keys = table.OccursSpec?.Keys;
        if (keys is null || keys.Count == 0)
        {
            data.Edition.Error(DiagnosticCatalog.SearchAllTableNoKeyPhrase,
                $"SEARCH ALL '{table.DisplayName}': "
                + data.Edition.Edition.Cite("\"The description of identifier-1 in format 2 must also contain the KEY IS phrase in its OCCURS clause\"",
                        KeyPhraseRequired, y2002: KeyPhraseRequired, y2014: KeyPhraseRequired)
                + $" ({Rule("SR7")}). Declare ASCENDING/DESCENDING KEY on the OCCURS clause, or "
                + $"use the serial SEARCH (Format 1), whose WHEN admits any conditional expression ({Rule("SR6")}).");
            return false;
        }

        var keyItems = OdoModel.NamedKeyItems(table);
        string firstIndex = table.IndexNames[0];
        // SR11's accumulator: which KEY PHRASE POSITIONS the WHEN referenced. Format 2's general format prints ONE
        // WHEN phrase (its ellipsis sits on the AND bracket, not on the WHEN brace as Format 1's does), and the
        // grammar spells exactly that, so per-WHEN IS per-statement.
        // A WHEN with no condition context at all is an ERROR NODE: the parse has already failed and reported,
        // and every walk below would dereference it — `searchAllWhenClause : WHEN condition statementBlock` makes
        // the condition mandatory, so this is never a silent skip of a well-formed WHEN.
        if (s.searchAllWhenClause()?.condition() is not { } cond) return true;
        using var atCondition = data.Edition.At(cond);
        var referenced = new bool[keys.Count];
        var conjuncts = new List<Core.ComparisonExpressionContext>();
        if (!TryConjuncts(cond, conjuncts, out string? why))
            return phrases.RejectStatementOperand(
                $"SEARCH ALL '{table.DisplayName}' WHEN {WrittenSource.Of(cond)} — the Format-2 WHEN phrase "
                + "is `data-name-1 IS EQUAL TO {identifier-3 | literal-1 | arithmetic-expression-1}` or a "
                + $"bare condition-name, repeated with AND ({Format2}); this WHEN specifies "
                + $"{why}. The serial SEARCH (Format 1) is the form whose WHEN takes any conditional "
                + $"expression ({Rule("SR6")}).");
        bool ok = true;
        foreach (var ce in conjuncts)
            ok &= CheckConjunct(ce, table, keys, keyItems, firstIndex, referenced);
        ok &= CheckPrecedingKeys(table, keys, keyItems, referenced);
        return ok;
    }

    // ── The WHEN phrase decomposed (the model's second half) ─────────────────────────────────────────────────

    /// <summary>Decompose a WHEN's <c>condition</c> into the Format-2 conjuncts — the <c>WHEN …</c> operand and
    /// every repetition of the <c>AND …</c> phrase. False, with <paramref name="why"/> naming the construct, for
    /// any shape the printed Format 2 does not admit: OR, XOR, NOT, an abbreviated combined relation (§2023:8.8.4.12 —
    /// Format 2 writes data-name-2 out in full in every AND phrase), a boolean condition, or a PARENTHESIZED
    /// condition (the WHEN and AND braces of §2023:14.9.37.2 Format 2 print no parenthesis; only Format 1's condition-1
    /// "may be any conditional expression", §2023:14.9.37.3 SR6).</summary>
    private static bool TryConjuncts(Core.ConditionContext cond, List<Core.ComparisonExpressionContext> into,
                                     out string? why)
    {
        why = null;
        // Each leading tier's first element is tested for null, so an ERROR NODE (a tier with no children at all,
        // which only a failed parse produces) leaves the walk rather than throwing out of the binder. Every
        // connective's operand is a SUCCEEDING tier, so its presence is what names the connective.
        if (cond.logicalOrExpression() is not { } or || or.logicalXorExpression() is not { } xor) return true;
        if (or.succeedingXorExpression().Length > 0) { why = "an OR"; return false; }
        if (xor.logicalAndExpression() is not { } and) return true;
        if (xor.succeedingAndExpression().Length > 0) { why = "an XOR"; return false; }
        if (and.succeedingCondition().Any(s => s.abbreviatedRelation() is not null || s.negatedAbbreviatedRelation() is not null))
        {
            why = "an abbreviated combined relation (Format 2's AND phrase writes data-name-2 out in full)";
            return false;
        }
        // The leading condition, then every AND operand — the succeeding operands are ordinary conditions here.
        var operands = new[] { and.unaryLogicalExpression() }
            .Concat(and.succeedingCondition().Select(s => s.unaryLogicalExpression()));
        foreach (var u in operands)
        {
            if (u is null) { why = "a condition Format 2 does not print"; return false; }
            if (u.NOT() is not null) { why = "a NOT"; return false; }
            if (u.primaryCondition() is not { } p) { why = "a condition Format 2 does not print"; return false; }
            if (!TryPrimary(p, into, out why)) return false;
        }
        return true;
    }

    private static bool TryPrimary(Core.PrimaryConditionContext p, List<Core.ComparisonExpressionContext> into,
                                   out string? why)
    {
        why = null;
        // GROUPING-PAREN-ONLY: this is the `LPAREN condition RPAREN` ALTERNATIVE of the primaryCondition parse
        // rule, tested through its own context accessor — not a token-type match over a stream. A function
        // argument list's '(' (FNARG_LPAREN, ISO §2023:8.4.3.2.3 SR6) belongs to the separate functionCall rule and
        // can never be this node's paren, so there is no twin to consider here.
        // Format 2 prints no parenthesis in its WHEN or AND phrase (§2023:14.9.37.2; §1985:VI.6.22.2): refuse it.
        if (p.LPAREN() is not null && p.condition() is not null)
        { why = "a parenthesized condition"; return false; }
        if (p.booleanExpression().Length > 0 || p.booleanLiteral() is not null)
        { why = "a boolean condition"; return false; }
        if (p.comparisonExpression() is not { } ce) { why = "a condition Format 2 does not print"; return false; }
        into.Add(ce);
        return true;
    }

    // ── The seven rules, as predicates over the model ────────────────────────────────────────────────────────

    /// <summary>One conjunct — the <c>WHEN</c> operand or one <c>AND</c> repetition — against SR8/SR9 (the key
    /// side), SR10/SR13 (the sending side) and SR12 (both), marking SR11's accumulator on the way. The conjunct's
    /// SHAPE is screened first: Format 2 prints exactly two alternatives, a comparison for EQUALITY and a bare
    /// condition-name.</summary>
    private bool CheckConjunct(Core.ComparisonExpressionContext ce, DataItem table,
                               IReadOnlyList<OccursKey> keys, IReadOnlyList<DataItem?> keyItems,
                               string firstIndex, bool[] referenced)
    {
        using var atConjunct = data.Edition.At(ce);
        if (ShapeViolation(ce) is { } shape)
            return phrases.RejectStatementOperand(
                $"SEARCH ALL '{table.DisplayName}' WHEN {WrittenSource.Of(ce)} — the Format-2 WHEN phrase is "
                + "`data-name-1 IS EQUAL TO {identifier-3 | literal-1 | arithmetic-expression-1}` or a bare "
                + $"condition-name ({Format2}); this operand specifies {shape}. The serial SEARCH "
                + $"(Format 1) is the form whose WHEN takes any conditional expression ({Rule("SR6")}).");

        var ops = ce.comparisonOperand();
        if (ops.Length == 0) return true;   // an error node — every comparisonExpression alternative has one
        if (ops.Length < 2) return CheckConditionNameSide(ops[0], table, keys, keyItems, firstIndex, referenced);
        bool ok = CheckKeySide(ops[0], table, keys, keyItems, firstIndex, referenced);
        return CheckSendingSide(ops[1], table, keyItems, firstIndex) && ok;
    }

    /// <summary>The construct this conjunct specifies that Format 2 does not print, or null when the shape is one
    /// of the two the format admits. The relational-operator test is EQUALITY only: the format writes
    /// <c>IS EQUAL TO</c> / <c>IS =</c> and nothing else, so an ordering operator is a GENERAL-FORMAT violation
    /// rather than a syntax-rule one.</summary>
    private static string? ShapeViolation(Core.ComparisonExpressionContext ce)
    {
        if (ce.OMITTED() is not null) return "an omitted-argument condition";
        if (ce.classConditionName() is not null) return "a class condition";
        if (ce.POSITIVE() is not null || ce.NEGATIVE() is not null || ce.ZERO() is not null)
            return "a sign condition";
        if (ce.comparisonOperand().Length < 2) return null;         // the bare condition-name arm
        var op = ce.comparisonOperator();
        return IsEqualTo(op)
            ? null
            : $"the relational operator '{WrittenSource.Of(op, "?")}' where Format 2 prints IS EQUAL TO";
    }

    /// <summary>The "equal to" relational operator of ISO §2023:8.8.4.2.2, in any of its spellings — the ONE operator
    /// Format 2's general format prints (<c>IS EQUAL TO</c> and <c>IS =</c>). The relation is read by
    /// <see cref="RelationalOperators.Of"/>, the one fold of a written relational operator, which is
    /// total over the grammar's alternatives and throws on any other: a new operator alternative cannot silently
    /// become "equality" here.</summary>
    private static bool IsEqualTo(Core.ComparisonOperatorContext? op) =>
        op is not null && RelationalOperators.Of(op) == RelationalOperator.Equal;

    /// <summary>SR8 (with SR12's data-name arm) — data-name-1 / data-name-2: referenced in the KEY phrase, and
    /// subscripted by the first index-name of identifier-1 with no '+' or '–' after it.</summary>
    private bool CheckKeySide(Core.ComparisonOperandContext operand, DataItem table,
                              IReadOnlyList<OccursKey> keys, IReadOnlyList<DataItem?> keyItems,
                              string firstIndex, bool[] referenced)
    {
        using var atOperand = data.Edition.At(operand);
        if (SoleOperand.DataRef(operand.valueOperand()?.arithmeticExpression()) is not { } dref)
            return Key(table, $"the WHEN phrase's receiving operand '{WrittenSource.Of(operand)}' is not a data-name; "
                + data.Edition.Edition.Cite("each data-name-1, data-name-2 \"must be referenced in the KEY IS phrase in the OCCURS clause "
                        + "referenced by identifier-1\"",
                        WhenOperandKeyRule, y2002: WhenOperandKeyRule, y2014: WhenOperandKeyRule)
                + $" ({Rule("SR8")})");

        var item = refs.NamedItem(dref);
        int pos = KeyPositionOf(item, keyItems);
        // The next test asks EXISTENCE in the condition-name namespace — "is this spelling declared as a
        // condition-name at all", which chooses between two MESSAGES — and the base word is the right key for
        // that: a namespace is keyed by the name, and §2023:8.4.2.2 qualification decides only WHICH declaration.
        // (The SELECTION, where the qualifier is load-bearing, is CheckConditionNameSide's, through the one
        // §2023:8.4.2.2 Format-2 resolution.)
        // A CONDITION-NAME written on the receiving side of a comparison is a FORMAT verdict, not SR8's: Format 2
        // prints condition-name-1 as an alternative to the whole comparison, so `WHEN cond-name (IX) = 05` is a
        // shape the format does not print. Without this arm it drew SR8's "not referenced in the KEY phrase",
        // which sends a reader looking for a KEY phrase edit that would not help. A level-88 that a NEARER data item of
        // the spelling hides is not what the operand names (ISO §2023:8.4.6.2.1 GR3a): the
        // operand is that data item, and SR8 is its verdict.
        if (item is null
            && WrittenQualifiedName.Of(dref) is { } written   // a register names no condition-name
            && data.Symbols.DeclaresConditionName(written)
            && !data.Symbols.ConditionNameHiddenByNearerDataItem(written)
            && data.Symbols.Declared.ConditionNameHiddenByNearerNonDataName(written.Name, written.QualifierWords, data.ActiveScope) is null)
            return phrases.RejectStatementOperand(
                $"SEARCH ALL '{table.DisplayName}' WHEN {WrittenSource.Of(dref)} … — '{written.Name}' is a "
                + "condition-name, and Format 2 prints condition-name-1 as an ALTERNATIVE to the whole "
                + $"`data-name-1 IS EQUAL TO …` comparison, never as its receiving operand ({Format2}). "
                + $"Write `WHEN {WrittenSource.Of(dref)}` alone, or compare the key data-name itself.");
        if (pos < 0 && (NamesUnidentifiedKey(dref, keys, keyItems) || MayBeRefusedKey(item, table, keyItems)))
            return false;   // the OCCURS clause's own error, reported there
        if (pos < 0)
            return Key(table, $"'{WrittenSource.Of(dref)}' is not referenced in the KEY phrase of the OCCURS clause "
                + $"associated with '{table.DisplayName}' — "
                + data.Edition.Edition.Cite("each data-name-1, data-name-2 \"must be referenced in the KEY IS phrase in the OCCURS clause "
                        + "referenced by identifier-1\"",
                        WhenOperandKeyShort, y2002: WhenOperandKeyShort, y2014: WhenOperandKeyShort)
                + $" ({Rule("SR8")}). The KEY phrase declares {KeyList(keys)}.");
        referenced[pos] = true;

        // §2023:14.9.37.2 Format 2 prints data-name-1 / data-name-2, and §2023:8.4.3.3.3's NOTE says "where data-name-n is used
        // in a general format or syntax rule, then reference-modification is not permitted". The subscript is the
        // one suffix this operand MUST carry (SR8), so the shared data-name-n screen's reference-modifier arm is
        // asked on its own: `WHEN TK(IX)(1:2) = "AB"` otherwise resolved to the base item TK and ran a search on
        // the whole key. It does not disturb the SR11 accounting above (referenced[pos]).
        bool ok = DataNameOperands.ScreenReferenceModifier(dref, $"SEARCH ALL '{table.DisplayName}' WHEN key operand",
                                                     data.Edition);
        ok &= CheckKeySubscript(dref, item!, table, firstIndex, "SR8");
        // SR12 — "Data-name-1, data-name-2, identifier-3, or identifier-4 shall not specify a variable-length
        // group." The predicate is the ONE VariableLengthCompatibility module (§2023:8.5.1.12), never a second walk.
        if (VariableLengthCompatibility.IsVariableLength(item!))
            ok &= Key(table, $"'{WrittenSource.Of(dref)}' specifies a variable-length group; data-name-1 and data-name-2 "
                + $"\"shall not specify a variable-length group\" ({Rule("SR12")})");
        return ok;
    }

    /// <summary>SR9 — the bare condition-name arm: single-valued, its associated data-name in the KEY phrase, and
    /// the same subscript requirement SR8 states for a data-name.</summary>
    private bool CheckConditionNameSide(Core.ComparisonOperandContext operand, DataItem table,
                                        IReadOnlyList<OccursKey> keys, IReadOnlyList<DataItem?> keyItems,
                                        string firstIndex, bool[] referenced)
    {
        using var atOperand = data.Edition.At(operand);
        if (SoleOperand.DataRef(operand.valueOperand()?.arithmeticExpression()) is not { } dref)
        {
            // A condition-name in parentheses reads as a grouped arithmetic operand, and it is the parenthesis Format 2
            // does not print (§2023:14.9.37.2), so say that rather than that no condition-name was written.
            string written = WrittenSource.Of(operand);
            return phrases.RejectStatementOperand(
                $"SEARCH ALL '{table.DisplayName}' WHEN {written} — a WHEN phrase written without a "
                + "relational operator is Format 2's condition-name-1 alternative, and this operand is "
                + (written.StartsWith('(')
                    ? "a parenthesized operand, where Format 2 prints a bare condition-name"
                    : "not a condition-name")
                + $" ({Format2})");
        }

        // A counter register names no word (WrittenQualifiedName.Of), so `WHEN LINAGE-COUNTER OF F` is quoted as written.
        var reference = WrittenQualifiedName.Of(dref);
        string name = reference?.Name ?? WrittenSource.Of(dref);
        if (reference is not { } conditionName || !data.Symbols.DeclaresConditionName(conditionName))
            return phrases.RejectStatementOperand(
                $"SEARCH ALL '{table.DisplayName}' WHEN {WrittenSource.Of(operand)} — '{name}' is not a condition-name, and "
                + "a WHEN phrase written without a relational operator is Format 2's condition-name-1 alternative "
                + $"({Format2}). Write `data-name-1 IS EQUAL TO …` to compare a key.");

        // ⛔ WHICH level-88 THIS REFERENCE NAMES IS §2023:8.4.2.2 FORMAT 2's QUESTION, AND IT IS ANSWERED IN ONE PLACE.
        // Picking `conds.FirstOrDefault(c => IsWithin(c.Parent, table)) ?? conds[0]` would be
        // a base-word lookup with a tie broken by DECLARATION ORDER, the condition-name twin of the identifier-1
        // defect — the qualifier would be read by the condition BINDER and ignored by this SCREEN, and the two
        // would disagree about which key was referenced. For example, with `ASCENDING KEY IS K2 K1` and a condition-name
        // spelled the same on each, the legal `WHEN CN OF K2 (IX)` would be REJECTED under SR11 for "referencing K1
        // and not K2" (it references neither — it references K2), while with `ASCENDING KEY IS K1 K2` the SR11
        // violation in `WHEN CN OF K2 (IX)` would go unreported. One reference, one resolution.
        // A declared condition-name the written reference does not reach is the CONDITION binder's verdict, given once
        // per reference by its one wording: a misqualified condition-name, or — when a report entry or a
        // data item of a NEARER source element is the referenced item (ISO §2023:8.4.6.2.1 GR3a) — the report-item refusal or
        // the "names a data item, not a condition-name" verdict. For a report entry or a
        // misqualified name the bind's bare-operand analysis has already asked it; asking again here reports nothing
        // twice. For a nearer data item the bare operand is the data item's, so this call is the first
        // and only report. This screen does not word it a second time under its own code, which would call a name that a nearer
        // report entry hides a condition-name.
        if (conditions.ConditionOf(dref) is not { } cond)
        {
            _ = conditions.ReportMisqualifiedCondition(dref);
            return false;
        }
        bool ok = true;

        // SR9 first clause — "All referenced condition-names shall be defined as having only a single value."
        // A THRU range is one Values entry carrying a High; several VALUE operands are several entries.
        if (cond.Values.Count != 1 || cond.Values[0].High is not null)
            ok &= Key(table, $"the condition-name '{name}' is defined with "
                + (cond.Values.Count != 1 ? $"{cond.Values.Count} values" : "a THRU range")
                + "; all referenced condition-names "
                + data.Edition.Edition.Cite("\"must be defined as having only a single value\"", SingleValueRule,
                    y2002: SingleValueRule, y2014: SingleValueRule)
                + $" ({Rule("SR9")})");

        // SR9 third clause — "The data-name associated with each condition-name shall be specified in the KEY
        // phrase in the OCCURS clause associated with identifier-1."
        int pos = KeyPositionOf(cond.Parent, keyItems);
        if (pos < 0)
        {
            if (MayBeRefusedKey(cond.Parent, table, keyItems)) return false;
            Key(table, $"the condition-name '{name}' is defined on '{cond.Parent.DisplayName}', which is not "
                + $"specified in the KEY phrase of the OCCURS clause associated with '{table.DisplayName}' — "
                + data.Edition.Edition.Cite("\"The data-name associated with a condition-name must appear in the KEY IS phrase in the OCCURS "
                        + "clause referenced by identifier-1\"",
                        ConditionKeyRule, y2002: ConditionKeyRule, y2014: ConditionKeyRule)
                + $" ({Rule("SR9")}). The KEY phrase declares {KeyList(keys)}.");
            return false;
        }
        referenced[pos] = true;

        // §1985:VI.6.22.3 SR4 puts no subscript rule on a condition-name (only on data-name-1 / data-name-2); the
        // requirement that it be subscripted by the first index-name is §2002:14.8.34.2 SR7 and §2023:14.9.37.3 SR9.
        return (!SubscriptSentencesApply || CheckKeySubscript(dref, cond.Parent, table, firstIndex, "SR9")) && ok;
    }

    /// <summary>SR10 (with SR12's identifier arm and SR13) — identifier-3 / identifier-4, the identifiers inside
    /// arithmetic-expression-1 / -2, and literal-1 / literal-2.</summary>
    private bool CheckSendingSide(Core.ComparisonOperandContext operand, DataItem table,
                                  IReadOnlyList<DataItem?> keyItems, string firstIndex)
    {
        using var atOperand = data.Edition.At(operand);
        // literal-1 / literal-2 — SR13 is the only rule about them, and only the non-numeric formats have a
        // zero-length spelling (ISO §2023:3.178: "alphanumeric, boolean, or national literal that contains zero
        // characters"). A concatenation expression is zero-length exactly when its folded value is (§2023:8.8.3.3 GR2),
        // asked of the diagnostic-free fold so ConcatFolder's own reporting does not run a second time here.
        if (operand.valueOperand()?.nonNumericLiteral() is { } nn)
            return !IsZeroLengthLiteral(nn) || Sending(table,
                $"the sending operand {WrittenSource.Of(nn)} is a zero-length literal; "
                + data.Edition.Edition.Cite(
                    "a nonnumeric literal has \"1 through 160 characters in length\", so none is zero-length (§1985:IV.4.2.2.2.1)",
                    $"\"neither literal-1 nor literal-2 shall be zero-length literals\" ({Rule("SR13")})",
                    // §2002 prints no SEARCH rule about zero-length literals: its alphanumeric literal is longer than zero by the literal's own rule.
                    y2002: "an alphanumeric literal's length \"shall be greater than zero and less than or equal to 160 alphanumeric "
                        + $"character positions\" ({EditionInfo.Designated("§2002:8.3.1.2.1.2 SR1")})",
                    y2014: $"\"neither literal-1 nor literal-2 shall be zero-length literals\" ({Rule("SR13")})"));

        if (operand.valueOperand()?.arithmeticExpression() is not { } ae) return true;
        if (SoleOperand.DataRef(ae) is { } sole)
        {
            // ONE resolution for both rules on this operand — Probe is a full name resolution, not a field read.
            var item = refs.NamedItem(sole);
            bool ok = CheckSendingIdentifier(sole, item, table, keyItems, firstIndex,
                                             "identifier-3 and identifier-4");
            // SR12's identifier arm — only a SOLE identifier is identifier-3/-4; the identifiers INSIDE an
            // arithmetic expression are named by SR10 alone and SR12 does not reach them.
            if (item is { } si && VariableLengthCompatibility.IsVariableLength(si))
                ok &= Sending(table, $"'{WrittenSource.Of(sole)}' specifies a variable-length group; identifier-3 and "
                    + $"identifier-4 \"shall not specify a variable-length group\" ({Rule("SR12")})");
            return ok;
        }
        // arithmetic-expression-1 / -2: SR10 names "identifiers specified in" it, so EVERY data reference the
        // expression contains is screened, not only a top-level one.
        var found = new List<Core.DataReferenceContext>();
        CollectDataReferences(ae, found);
        bool all = true;
        foreach (var d in found)
            all &= CheckSendingIdentifier(d, refs.NamedItem(d), table, keyItems, firstIndex,
                                          "identifiers specified in arithmetic-expression-1 and -2");
        return all;
    }

    /// <summary>SR10's two prohibitions on one sending identifier: neither referenced in the KEY phrase, nor
    /// subscripted by the first index-name associated with identifier-1. <paramref name="item"/> is the
    /// reference already resolved by the caller, so one operand costs one resolution.</summary>
    private bool CheckSendingIdentifier(Core.DataReferenceContext dref, DataItem? item, DataItem table,
                                        IReadOnlyList<DataItem?> keyItems, string firstIndex, string role)
    {
        using var atOperand = data.Edition.At(dref);
        bool ok = true;
        if (KeyPositionOf(item, keyItems) >= 0)
            ok &= Sending(table, $"the sending operand '{WrittenSource.Of(dref)}' is referenced in the KEY phrase of the "
                + $"OCCURS clause associated with '{table.DisplayName}'; {role} {Sr10Words} ({Rule("SR10")})");
        if (table.Indexes.Count > 0 && refs.Subscripts.SubscriptNamesIndex(dref, table.Indexes[0]))
            ok &= Sending(table, $"the sending operand '{WrittenSource.Of(dref)}' is subscripted by '{firstIndex}', the "
                + $"first index-name associated with '{table.DisplayName}'; {role} {Sr10Words} ({Rule("SR10")}) — "
                + "the search varies that index, so such an operand moves with the probe instead of being compared "
                + "against it");
        return ok;
    }

    /// <summary>SR11 — "When a data-name in the KEY phrase … is referenced …, all preceding data-names in that
    /// KEY phrase or their associated condition-names shall also be referenced." The KEY phrase's own order IS
    /// its order of significance (§2023:13.18.38.4 GR3), which is why <see cref="OccursSpec.Keys"/> is ONE ordered
    /// list rather than a list per direction word.</summary>
    private bool CheckPrecedingKeys(DataItem table, IReadOnlyList<OccursKey> keys, IReadOnlyList<DataItem?> keyItems, bool[] referenced)
    {
        int last = -1;
        for (int i = keys.Count - 1; i >= 0; i--) if (referenced[i]) { last = i; break; }
        bool ok = true;
        for (int i = 0; i < last; i++)
            if (!referenced[i] && keyItems[i] is not null)   // a key that names no item was reported at the OCCURS clause
                ok &= Key(table, $"the WHEN phrase references the key '{keys[last].Written}' but not the more "
                    + $"significant key '{keys[i].Written}' that precedes it in the KEY phrase; when a key is referenced, "
                    + data.Edition.Edition.Cite("\"all preceding data-names in the KEY IS phrase in the OCCURS clause referenced by identifier-1 "
                            + "or their associated condition-names must also be referenced\"",
                            PrecedingKeysRule, y2002: PrecedingKeysRule, y2014: PrecedingKeysRule)
                    + $" ({Rule("SR11")}). The KEY phrase declares {KeyList(keys)}, in descending order of "
                    + $"significance ({KeyOrderRule}).");
        return ok;
    }

    /// <summary>Whether <paramref name="dref"/> writes the name of a KEY data-name that identifies no item (COBOL2353 or an ambiguous name, reported at the
    /// OCCURS clause): the KEY phrase does reference that name, so SR8's "not referenced in the KEY phrase" would be false.</summary>
    private static bool NamesUnidentifiedKey(Core.DataReferenceContext dref, IReadOnlyList<OccursKey> keys, IReadOnlyList<DataItem?> keyItems)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written) return false;
        for (int i = 0; i < keys.Count; i++)
            if (keyItems[i] is null && NameKeys.Key(keys[i].Operand.Name) == NameKeys.Key(written.Name)) return true;
        return false;
    }

    /// <summary>Whether <paramref name="item"/>, an item of the table, may be what a refused data-name of the KEY phrase was meant to name: the
    /// phrase has a data-name that identifies no item, reported at the OCCURS clause (COBOL2353), so which items are its keys is not known and
    /// "not referenced in the KEY phrase" is that error's consequence (kb/Work PB9126).</summary>
    private static bool MayBeRefusedKey(DataItem? item, DataItem table, IReadOnlyList<DataItem?> keyItems) =>
        item is not null && keyItems.Contains(null) && DataForests.IsWithinRegion(item, table);

    // ── Shared predicates over the model ─────────────────────────────────────────────────────────────────────

    /// <summary>The position of <paramref name="item"/> in the KEY phrase, or −1. IDENTITY against the resolved
    /// key items, never a name comparison: a key may be written qualified in the WHEN (<c>K OF E (IX)</c>) while
    /// the KEY phrase records only the base name (§2023:13.18.38.3 SR3 confines data-name-2 to the table).</summary>
    private static int KeyPositionOf(DataItem? item, IReadOnlyList<DataItem?> keyItems)
    {
        if (item is null) return -1;
        for (int i = 0; i < keyItems.Count; i++) if (ReferenceEquals(keyItems[i], item)) return i;
        return -1;
    }

    /// <summary>⛔ THE RULE OF THE EDITION IN FORCE for a syntax rule of SEARCH Format 2, named by its 2023 number.
    /// The 2023 text's SR6 to SR11 are SR4 to SR9 of
    /// §2002:14.8.34.2 and of §2014:14.9.34.2; its SR12 and SR13 begin in 2014 (§2014:14.9.34.2 SR10 and SR11), so at 85 and
    /// 2002 those two cite the edition where they begin. The 1985 text holds Format 2's rules in three: §1985:VI.6.22.3 SR1
    /// (the KEY IS phrase), SR3 (Format 1's any conditional expression) and SR4 (every rule on the WHEN phrase's operands,
    /// its unnumbered last paragraph included). Each locator was checked with <c>cite.py --check</c>. The citation comes back
    /// as a message prints it, through <see cref="EditionInfo.CiteRule"/> (ISO before a 2002, 2014 or 2023 rule, the bare
    /// 1985 one), as do <see cref="Format2"/> and <see cref="KeyOrderRule"/>: no message of this file designates
    /// a citation itself, so none can print one bare or doubly designated.</summary>
    private string Rule(string sr2023)
    {
        int n = int.Parse(sr2023.AsSpan(2), System.Globalization.CultureInfo.InvariantCulture);
        string y2014 = $"§2014:14.9.34.2 SR{n - 2}";
        return data.Edition.Edition.CiteRule(
            n switch { 6 => "§1985:VI.6.22.3 SR3", 7 => "§1985:VI.6.22.3 SR1", >= 12 => y2014, _ => "§1985:VI.6.22.3 SR4" },
            $"§2023:14.9.37.3 {sr2023}",
            y2002: n >= 12 ? y2014 : $"§2002:14.8.34.2 SR{n - 2}",
            y2014: y2014);
    }

    /// <summary>Format 2's general format in the edition in force.</summary>
    private string Format2 => data.Edition.Edition.CiteRule(
        "§1985:VI.6.22.2 Format 2", "§2023:14.9.37.2 Format 2", y2002: "§2002:14.8.34.1 Format 2", y2014: "§2014:14.9.34.1 Format 2");

    /// <summary>The rule that makes a KEY phrase's order its order of significance, in the edition in force.</summary>
    private string KeyOrderRule => data.Edition.Edition.CiteRule(
        "§1985:VI.5.8.4 GR4", "§2023:13.18.38.4 GR3", y2002: "§2002:13.16.36.3 GR3", y2014: "§2014:13.18.38.3 GR3");

    /// <summary>SR10's words (§1985:VI.6.22.3 SR4's at 85).</summary>
    private string Sr10Words => data.Edition.Edition.Cite(
        "\"must not be referenced in the KEY IS phrase in the OCCURS clause referenced by identifier-1 or be subscripted "
        + "by the first index-name associated with identifier-1\"",
        Sr10Later, y2002: Sr10Later, y2014: Sr10Later);

    /// <summary>The words of SR10, which §2002:14.8.34.2 SR8, §2014:14.9.34.2 SR8 and §2023:14.9.37.3 SR10 print alike.</summary>
    private const string Sr10Later = "\"shall be neither referenced in the KEY phrase of the OCCURS clause associated with identifier-1 nor "
        + "subscripted by the first index-name associated with identifier-1\"";

    /// <summary>The words of SR7 (§2002:14.8.34.2 SR5, §2014:14.9.34.2 SR5, §2023:14.9.37.3 SR7), alike in the three editions.</summary>
    private const string KeyPhraseRequired = "the OCCURS clause associated with identifier-1 shall contain the KEY phrase";

    /// <summary>The words of SR8 (§2002:14.8.34.2 SR6, §2014:14.9.34.2 SR6, §2023:14.9.37.3 SR8), alike in the three editions.</summary>
    private const string WhenOperandKeyRule = "data-name-1 and all repetitions of data-name-2 \"shall be … referenced in the KEY phrase in "
        + "the OCCURS clause associated with identifier-1\"";

    /// <summary>The short quotation of SR8, from the same sentence as <see cref="WhenOperandKeyRule"/>.</summary>
    private const string WhenOperandKeyShort = "data-name-1 and all repetitions of data-name-2 \"shall be referenced in the KEY phrase\"";

    /// <summary>The words of SR9's first sentence (§2002:14.8.34.2 SR7, §2014:14.9.34.2 SR7, §2023:14.9.37.3 SR9).</summary>
    private const string SingleValueRule = "\"shall be defined as having only a single value\"";

    /// <summary>The words of SR9's third sentence, alike in the three editions.</summary>
    private const string ConditionKeyRule = "\"the data-name associated with each condition-name shall be specified in the KEY phrase\"";

    /// <summary>The words of SR11 (§2002:14.8.34.2 SR9, §2014:14.9.34.2 SR9, §2023:14.9.37.3 SR11), alike in the three editions.</summary>
    private const string PrecedingKeysRule = "\"all preceding data-names in that KEY phrase or their associated condition-names shall also "
        + "be referenced\"";

    /// <summary>SR8's and SR9's shared subscript requirement, asked of the subscript AS WRITTEN: the position that
    /// selects identifier-1's occurrence shall be the first index-name associated with identifier-1, and "the
    /// index-name subscript shall not be followed by a '+' or a '–'".</summary>
    private bool CheckKeySubscript(Core.DataReferenceContext dref, DataItem item, DataItem table,
                                   string firstIndex, string rule)
    {
        int pos = OdoModel.SubscriptPositionOf(item, table);
        var segs = refs.Subscripts.SubscriptSegments(dref);
        List<IToken> toks = pos >= 0 && segs is not null && pos < segs.Count ? segs[pos].Tokens : [];
        if (toks.Count == 0)
            return Key(table, $"'{WrittenSource.Of(dref)}' is not subscripted by '{firstIndex}': it \"shall be "
                + "subscripted by the first index-name associated with identifier-1 along with any subscripts "
                + $"required to uniquely identify the data item\" ({Rule(rule)})");
        // The index-name may be written QUALIFIED (§2023:8.4.2.2.2 Format 3; §2023:8.4.2.2.3 SR6), and must be when another
        // table declares the same spelling (SR1) — so the qualifiers are consumed here and the reference is judged
        // by the DECLARATION it resolves to, never by its spelling alone.
        var reference = WrittenQualifiedName.Of(toks, 0, WrittenListReader.IsNameToken, out int last);
        int next = last + 1;
        // identifier-1 is a registered item, so its INDEXED BY names are declarations (DataItem.Indexes, one per IndexNames entry).
        var first = table.Indexes[0];
        if (!WrittenListReader.IsNameToken(toks[0])
            || !IndexNames.SpellsIndexName(toks[0], first)
            || (refs.Names.ResolveIndexName(reference, toks[0]) is { Outcome: IndexRefOutcome.Resolved } ix
                && !ReferenceEquals(ix.Decl, first)))
            return Key(table, $"'{WrittenSource.Of(dref)}' selects identifier-1's occurrence with '{Written(toks)}' where "
                + $"the first index-name associated with '{table.DisplayName}' — '{firstIndex}' — is required "
                + $"({Rule(rule)})");
        if (toks.Count == next) return true;
        toks = [toks[0], .. toks.Skip(next)];
        bool relative = toks[1].Type is Core.PLUS or Core.MINUS or Core.SIGNED_INTEGERLIT or Core.SIGNED_DECIMALLIT;
        // §1985:VI.6.22.3 SR4 asks only that the key be "subscripted by the first index-name ... along with other
        // subscripts as required": K (IX + 1) is, and the "shall not be followed by a '+' or a '–'" sentence arrives
        // with §2002:14.8.34.2 SR6.
        if (relative && !SubscriptSentencesApply) return true;
        return relative
            ? Key(table, $"'{WrittenSource.Of(dref)}' writes '{Written(toks)}': \"the index-name subscript shall not be "
                + $"followed by a '+' or a '–'\" ({Rule(rule)})")
            : Key(table, $"'{WrittenSource.Of(dref)}' selects identifier-1's occurrence with '{Written(toks)}' where the "
                + $"first index-name '{firstIndex}' alone is required ({Rule(rule)})");
    }

    /// <summary>ISO §2023:3.178 asked of a <c>nonNumericLiteral</c>: a figurative constant is never zero-length
    /// (§2023:8.3.3.6.4 GR3b) — "when a figurative constant is other than ALL literal-1, the length of the string is
    /// one character" — and the ALL form's literal-1 cannot be zero-length either, §2023:8.3.3.6.3 SR2), a
    /// concatenation expression is zero-length exactly when its value is (§2023:8.8.3.3 GR2 — asked of the diagnostic-free
    /// <see cref="ConcatFolder.Peek"/>, so a constant-name operand counts by the literal it stands for), and each plain format answers <see cref="CobolLiteral.IsZeroLength"/>.</summary>
    private bool IsZeroLengthLiteral(Core.NonNumericLiteralContext nn)
    {
        if (nn.figurativeConstant() is not null) return false;
        if (nn.concatenationExpression() is { } cat) return ConcatFolder.Peek(cat, data.LiteralEnv).Value.Length == 0;
        return CobolLiteral.IsZeroLength(nn.GetText());
    }

    // ── Parse-tree readers ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Every <c>dataReference</c> in the subtree — SR10's "identifiers specified in
    /// arithmetic-expression-1". A reference nested in a FUNCTION argument list is not reached: such a list is
    /// captured in SUBSCRIPT lexer mode as a flat token group, so it carries no <c>dataReference</c> node at all
    /// (the same boundary every other bind-time identifier walk has).</summary>
    private static void CollectDataReferences(IParseTree node, List<Core.DataReferenceContext> into)
    {
        if (node is Core.DataReferenceContext d) { into.Add(d); return; }
        for (int i = 0; i < node.ChildCount; i++) CollectDataReferences(node.GetChild(i), into);
    }

    private static string Written(List<IToken> toks) => string.Concat(toks.Select(t => t.Text));

    private static string KeyList(IReadOnlyList<OccursKey> keys) =>
        string.Join(", ", keys.Select(k => $"{(k.Descending ? "DESCENDING" : "ASCENDING")} {k.Written}"));

    // ── The two sinks (each returns false, so a call site reads as a verdict) ────────────────────────────────

    private bool Key(DataItem table, string message)
    {
        data.Edition.Error(DiagnosticCatalog.SearchAllWhenKeyOperand, $"SEARCH ALL '{table.DisplayName}': {message}");
        return false;
    }

    private bool Sending(DataItem table, string message)
    {
        data.Edition.Error(DiagnosticCatalog.SearchAllWhenSendingOperand,
            $"SEARCH ALL '{table.DisplayName}': {message}");
        return false;
    }
}
