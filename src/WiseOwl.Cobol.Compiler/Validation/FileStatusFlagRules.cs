// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// FLAG-14 e I-O-STATUS-04 / f I-O-STATUS-07 (ISO §2023:7.3.15.4 GR4 e/f): "A reference to a data item specified in a FILE
/// STATUS clause that tests for '04' / '07' shall be flagged." A reference tests for a status value in every place the
/// language lets a condition compare, so the population of tests is the population of relations and condition-names,
/// wherever §2023:8.8.4 and §2023:14.9.13 let them be written:
/// <list type="bullet">
/// <item>a relation `FS = "04"` (either operand order, any relational operator), the leading simple condition of a
/// condition;</item>
/// <item>a succeeding simple condition whose subject is elided: the abbreviated combined relation
/// `FS = "00" OR "04"` / `FS = "00" OR = "04"` (§2023:8.8.4.12.4 GR1 inserts the last preceding stated subject, so the elided
/// object is a test of the FILE STATUS item exactly as the written one is);</item>
/// <item>a level-88 condition-name defined on the FILE STATUS item whose VALUE is the status;</item>
/// <item>an EVALUATE selection-subject / selection-object pair, whichever of the two the item is (`EVALUATE FS WHEN "04"`,
/// `EVALUATE "04" WHEN FS`: §2023:14.9.13.4 GR4a.6 makes the pair one relation), its partial expression
/// `WHEN = "04"` (§2023:14.9.13.3 SR5/SR8: the object is "treated as though" preceded by the subject), and a bare
/// condition-name as either (`EVALUATE TRUE WHEN FS-AVAIL`, `EVALUATE FS-AVAIL WHEN TRUE`).</item>
/// </list>
/// A range (an 88 with a THRU, <c>WHEN "04" THRU "07"</c>) tests for each of its two bounds, which it holds whatever collating sequence
/// orders it. A status between the bounds (<c>WHEN "00" THRU "09"</c>) is deliberately not flagged: whether the range contains
/// it depends on that sequence, and the range does not name it.
/// <para>A reference is resolved, never matched by spelling. "A data item specified in a FILE STATUS
/// clause" is a data item, not a word: the operand is the data item or the level-88 condition-name the binder resolved
/// it to in its own name scope (qualifiers honoured; <see cref="ResolvedOperands"/>), and is the
/// reference exactly when that item is (reference identity) some visible file's FILE STATUS item, or the
/// condition-name's conditional variable is. A same-named item of another program, or of another group, is not.</para>
/// <para>The value tested for is the value of the literal the operand stands for, as the relation's own binder read it
/// (<see cref="ResolvedOperands.LiteralOf"/>): <c>"0'4"</c> is three characters, <c>X"3034"</c> is <c>04</c>, a constant-name is its
/// literal, and the integer literal 04 is compared as its digits (§2023:8.8.4.2.5), which <c>4</c> is not.</para>
/// </summary>
internal sealed class FileStatusFlagRules(FlagContext flags)
{
    /// <summary>Whether any file of the current element or its containers names a FILE STATUS item (the cheap guard before a
    /// condition is scanned; a level-88 can only hang on such an item).</summary>
    private bool FileStatusReferencesPossible =>
        flags.Procedure?.Files.FilesOfContainingChain.Any(f => f.FileStatusItem is not null) == true;

    /// <summary>Whether <paramref name="item"/> is the data item some file of the current element or a containing program
    /// specified in its FILE STATUS clause (the data item itself: reference identity, never its name). A container's
    /// FD need not be GLOBAL for its status item to be referenced from a contained program (the item's own GLOBAL
    /// clause makes it visible), so every file of the chain counts (<see cref="FileNames.FilesOfContainingChain"/>);
    /// a method's are its FACTORY or OBJECT half's.</summary>
    private bool IsFileStatusItem(DataItem item) =>
        flags.Procedure?.Files.FilesOfContainingChain.Any(f => ReferenceEquals(f.FileStatusItem, item)) == true;

    /// <summary>A condition (an IF / PERFORM UNTIL / SEARCH / EVALUATE WHEN condition and each parenthesised
    /// sub-condition) is the one host of relations and condition-names; scan its tiers in source order.</summary>
    public void CheckCondition(CobolParserCore.ConditionContext ctx)
    {
        if (FileStatusReferencesPossible)
            ScanConditionTree(ctx.logicalOrExpression());
    }

    /// <summary>EVALUATE's selection subjects and objects (§2023:14.9.13): each WHEN phrase's objects are paired with the
    /// subjects by position (§2023:14.9.13.3 SR2, one object per subject, joined by ALSO). A value object is compared
    /// with its subject; a partial expression is a condition with the subject elided, whose relations read the subject the
    /// binder spliced in (§2023:14.9.13.3 SR8); a condition object is an ordinary condition (<see cref="CheckCondition"/>).</summary>
    public void CheckEvaluate(CobolParserCore.EvaluateStatementContext ctx)
    {
        if (!FileStatusReferencesPossible) return;
        var subjects = ctx.evaluateSubject();
        foreach (var subject in subjects)
            FileStatusConditionName(subject.valueOperand(), subject);                  // EVALUATE FS-AVAIL WHEN TRUE
        foreach (var clause in ctx.evaluateWhenClause())
            foreach (var phrase in clause.evaluateWhenPhrase())
            {
                var objects = phrase.evaluateWhenItem();
                for (int i = 0; i < objects.Length; i++)
                    ScanEvaluateObject(i < subjects.Length ? subjects[i].valueOperand() : null, objects[i]);
            }
    }

    private void ScanEvaluateObject(CobolParserCore.ValueOperandContext? subject,
        CobolParserCore.EvaluateWhenItemContext selectionObject)
    {
        if (selectionObject.valueOperand() is { } value)
        {
            FileStatusRelation(subject, value, selectionObject);                       // EVALUATE FS WHEN "04"
            FileStatusRelation(value, subject, selectionObject);                       // EVALUATE "04" WHEN FS
            FileStatusConditionName(value, selectionObject);                           // EVALUATE TRUE WHEN FS-AVAIL
        }
        else if (selectionObject.valueRange() is { } range)
            foreach (var bound in range.valueOperand())
                FileStatusRelation(subject, bound, selectionObject);                   // EVALUATE FS WHEN "04" THRU "07"
        else if (selectionObject.partialExpression() is { } partial)
            ScanConditionTree(partial);                                                // WHEN = "04"
    }

    /// <summary>Walk the tiers of one condition (or partial expression) in source order, reading each simple condition. A
    /// relation whose subject is omitted reads the subject the condition binder inserted before its object
    /// (<see cref="ResolvedOperands.InsertedSubjectOf"/>: §2023:8.8.4.12.4 GR1's abbreviation, §2023:14.9.13.3 SR8's splice),
    /// so the abbreviation is carried once, by the binder. A parenthesised condition is not entered: it is a
    /// <c>ConditionContext</c> of its own and <see cref="CheckCondition"/> reaches it.</summary>
    private void ScanConditionTree(IParseTree node)
    {
        switch (node)
        {
            case CobolParserCore.ConditionContext:
                return;
            case CobolParserCore.ComparisonExpressionContext comparison:
                ScanComparison(comparison);
                return;
            case CobolParserCore.AbbreviatedRelationContext abbreviated:
                var obj = abbreviated.comparisonOperand().valueOperand();
                FileStatusRelation(flags.Resolved.InsertedSubjectOf(obj), obj, abbreviated);
                return;
        }
        for (int i = 0; i < node.ChildCount; i++)
            ScanConditionTree(node.GetChild(i));
    }

    private void ScanComparison(CobolParserCore.ComparisonExpressionContext comparison)
    {
        var operands = comparison.comparisonOperand();
        if (comparison.comparisonOperator() is not null && operands.Length == 2)
        {
            // A relation: one side the FILE-STATUS item, the other the literal '04' / '07' (either order).
            var left = operands[0].valueOperand();
            var right = operands[1].valueOperand();
            FileStatusRelation(left, right, comparison);
            FileStatusRelation(right, left, comparison);
        }
        else if (comparison.comparisonOperator() is null && comparison.classConditionName() is null
                 && comparison.POSITIVE() is null && comparison.NEGATIVE() is null && comparison.ZERO() is null
                 && comparison.OMITTED() is null && operands.Length == 1)
        {
            // A bare operand: the object of an abbreviated relation whose subject the binder inserted (`FS = "00" OR "04"`),
            // or a level-88 condition-name on a FILE-STATUS item whose VALUE is '04' / '07'.
            var operand = operands[0].valueOperand();
            FileStatusRelation(flags.Resolved.InsertedSubjectOf(operand), operand, comparison);
            FileStatusConditionName(operand, comparison);
        }
    }

    /// <summary>Flag the relation when <paramref name="subject"/> is a bare reference to a FILE-STATUS item and
    /// <paramref name="value"/> stands for the literal '04' (I-O-STATUS-04) or '07' (I-O-STATUS-07).</summary>
    private void FileStatusRelation(CobolParserCore.ValueOperandContext? subject,
        CobolParserCore.ValueOperandContext? value, ParserRuleContext site)
    {
        if (BareItem(subject) is not { } item || !IsFileStatusItem(item)) return;
        switch (value is null ? null : StatusTested(flags.Resolved.LiteralOf(value)))
        {
            case "04": flags.FlagAt(site, FlagOption.Flag14IoStatus04, "a relation testing a FILE STATUS item for '04'"); break;
            case "07": flags.FlagAt(site, FlagOption.Flag14IoStatus07, "a relation testing a FILE STATUS item for '07'"); break;
        }
    }

    /// <summary>Flag a reference to a level-88 condition-name whose conditional variable is a FILE-STATUS item and one
    /// of whose VALUEs is '04' / '07', alone or as a bound of a range: "a reference … that tests for" the status.</summary>
    private void FileStatusConditionName(CobolParserCore.ValueOperandContext? operand, ParserRuleContext site)
    {
        if (BareCondition(operand) is not { } condition || !IsFileStatusItem(condition.Parent)) return;
        bool tests04 = false, tests07 = false;
        foreach (var (low, high) in condition.Values)
            foreach (string? bound in new[] { low, high })
                switch (bound is null ? null : StatusTested(bound))
                {
                    case "04": tests04 = true; break;
                    case "07": tests07 = true; break;
                }
        if (tests04)
            flags.FlagAt(site, FlagOption.Flag14IoStatus04, "a reference to a FILE STATUS condition-name that tests for '04'");
        if (tests07)
            flags.FlagAt(site, FlagOption.Flag14IoStatus07, "a reference to a FILE STATUS condition-name that tests for '07'");
    }

    /// <summary>The data item a sole data reference operand resolved to (the canonical
    /// <see cref="SoleOperand.DataRef"/> unwrap, non-null only when the arithmetic operand is a lone
    /// reference, not an expression), else null. Qualifiers are honoured (<c>FS OF G1</c>); subscripts and a
    /// reference modifier select within the described item and do not change it.</summary>
    private DataItem? BareItem(CobolParserCore.ValueOperandContext? operand)
        => SoleReference(operand) is { } dref ? flags.Resolved.ItemOf(dref) : null;

    /// <summary>The level-88 condition-name a sole data reference operand names, as the condition binder resolved it
    /// (<c>ConditionBinder.ConditionOf</c>), else null; an ambiguous reference, which the binder refused, names none.</summary>
    private Condition88? BareCondition(CobolParserCore.ValueOperandContext? operand)
        => SoleReference(operand) is { } dref ? flags.Resolved.ConditionOf(dref) : null;

    private static CobolParserCore.DataReferenceContext? SoleReference(CobolParserCore.ValueOperandContext? operand)
        => operand?.arithmeticExpression() is { } arithmetic ? SoleOperand.DataRef(arithmetic) : null;

    /// <summary>The two characters a relation of a FILE STATUS item with <paramref name="literal"/> compares it with, or null when it
    /// compares it with no two such characters: a character literal's value, an unsigned integer literal's digits as written
    /// (§2023:8.8.4.2.5), and an ALL literal's repeated to the item's length (§2023:8.3.3.6.4 GR2).</summary>
    private static string? StatusTested(BoundOperand? literal) => literal switch
    {
        BoundStringLiteral { Category: PicCategory.Alphanumeric or PicCategory.National } text => text.Value,
        BoundNumericLiteral number => number.Text,
        BoundAllLiteral { Category: PicCategory.Alphanumeric or PicCategory.National } all => StatusFilledWith(all.Literal),
        _ => null,
    };

    /// <summary>The same characters of a level-88's literal, from its text.</summary>
    private static string? StatusTested(string raw)
        => CobolLiteral.AllLiteralText(raw) is { } repeated ? StatusFilledWith(repeated)
        : CobolLiteral.ClassOf(raw) is LiteralClass.Alphanumeric or LiteralClass.National ? CobolLiteral.Decode(raw) : null;

    private static string? StatusFilledWith(string repeated) => repeated.Length == 0 ? null : (repeated + repeated)[..2];
}
