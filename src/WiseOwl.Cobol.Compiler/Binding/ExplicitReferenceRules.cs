// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>Where a statement may name an elementary index data item, data-pointer or program-pointer
/// (<see cref="ExplicitReferenceLists"/>). "An explicit reference in a procedure division statement occurs when the name of the
/// item is written in that procedure division statement" (§2023:8.4.5), so the question is asked of the written name and its
/// place in the statement, once, at the statement funnel (<c>StatementBinder.BindStatement</c>), for every reference the
/// statement identified. No verb binder asks it, and a verb or a phrase added later is refused until it is listed here.
/// A group that holds such items is referenced by its own name and is none of them.</summary>
internal static class ExplicitReferenceRules
{
    /// <summary>Which list governs an item.</summary>
    private enum Listed { Index, DataPointer, ProgramPointer }

    /// <summary>Report every reference <paramref name="statement"/> itself writes (a nested statement is asked at its own
    /// bind) to a listed item at a place its list does not name. Asked after the statement bound without an error, so an
    /// operand that a rule of the statement already refused is reported once.</summary>
    public static void Screen(Core.StatementContext statement, DataBinder data)
    {
        ResolvedOperands operands = data.State.ResolvedOperands;
        EditionContext edition = data.Edition;
        var pending = new Stack<ParserRuleContext>();
        pending.Push(statement);
        while (pending.TryPop(out var node))
        {
            // The completeness check (EditionContext.UnrecordedReferences): a reference whose name a data item of the scope bears and
            // the bind recorded as nothing would be passed over in silence here.
            if (edition.UnrecordedReferences is not null && node is Core.DataReferenceContext written && !operands.Records(written)
                && WrittenQualifiedName.Of(written) is { } name && data.Symbols.IdentifyDataName(name, report: false).Count > 0)
            {
                using var _ = edition.At(written);
                edition.UnrecordedReferences.Add($"{edition.SourceFile}({edition.Cursor.Line},{edition.Cursor.Column}): "
                    + $"'{WrittenSource.Of(written)}' in {Verb(statement)}");
            }
            if (node is Core.DataReferenceContext dref && operands.ItemOf(dref) is { } item && ListOf(item) is { } list
                // Below the introduction of the pointer usages the gate's report is the whole answer.
                && (list == Listed.Index || !edition.GateRefuses(Constructs.UsagePointer2002))
                && Refusal(statement, dref, list, operands, edition.Edition) is { } where)
            {
                using var _ = edition.At(dref);
                var info = edition.Edition;
                edition.Error(DiagnosticArms.IndexDataItemContext.MayNotReferenced.For(list == Listed.Index ? DiagnosticCatalog.IndexDataItemContext : DiagnosticCatalog.StatementOperandRule),
                    WrittenSource.Of(dref), where, list switch
                    {
                        Listed.Index => info.IndexDataItemRule(),
                        Listed.DataPointer => info.DataPointerRule(),
                        _ => info.ProgramPointerRule(),
                    });
            }
            // Pushed last to first, so that the references are reported in the order they are written.
            for (int i = node.ChildCount - 1; i >= 0; i--)
                if (node.GetChild(i) is ParserRuleContext child and not Core.StatementContext)
                    pending.Push(child);
        }
    }

    private static Listed? ListOf(DataItem item) =>
        item.IsGroup ? null
        : item.OperandPic?.Category switch
        {
            PicCategory.Pointer => Listed.DataPointer,
            PicCategory.ProgramPointer => Listed.ProgramPointer,
            _ => ItemClass.ClassOfItem(item) == Table2Class.Index ? Listed.Index : null,
        };

    /// <summary>Where <paramref name="dref"/> is written, in words, when <paramref name="list"/> does not name that place;
    /// null when it does. The nearest construct that decides, from the reference outward, is the place: a subscript, a
    /// reference modifier or an argument list; a relation condition; and otherwise the statement and its phrase.</summary>
    private static string? Refusal(Core.StatementContext statement, Core.DataReferenceContext dref, Listed list,
        ResolvedOperands operands, EditionInfo edition)
    {
        bool usingPhrase = false, returningOfAllocate = false;
        for (RuleContext node = dref; node != statement && node.Parent is { } parent; node = parent)
        {
            switch (parent)
            {
                case Core.RefModPartContext:
                    return "in a reference modifier";
                // A subscript list, or the argument list of a function written without the word FUNCTION (or of a
                // reserved intrinsic name), which the parser reads as one.
                case Core.SubscriptPartContext:
                {
                    RuleContext owner = parent;
                    while (owner is not (Core.DataReferenceContext or Core.FunctionCallContext)
                        && owner.Parent is { } above) owner = above;
                    if (operands.IntrinsicOf((ParserRuleContext)owner) is not null) return IntrinsicArgument(list, edition);
                    return operands.IsActivation((ParserRuleContext)owner)
                        ? UserFunctionArgument(list) : "in a subscript";
                }
                // LENGTH OF asks the size of the item, which its description gives, and references no content of it (ExtensionIds.LengthOf).
                case Core.LengthOfPhraseContext:
                    return null;
                case Core.FunctionCallContext call:
                    return operands.IntrinsicOf(call) is not null ? IntrinsicArgument(list, edition) : UserFunctionArgument(list);
                case Core.InlineMethodInvocationContext:
                    return null;
                // A comparison with no class or sign test is a relation condition, its subject or operator carried over
                // where it is abbreviated (§2023:8.8.4.12.1). The omitted-argument condition (§2023:8.8.4.8), which asks
                // whether an argument was passed and reads nothing of the item, is admitted with it.
                case Core.ComparisonExpressionContext comparison when node is Core.ComparisonOperandContext
                    && (comparison.comparisonOperator() is not null || comparison.OMITTED() is not null
                        || comparison.ChildCount == 1):
                case Core.AbbreviatedRelationContext:
                    return null;
                // Each selection subject and object are compared as a relation condition (§2023:14.9.13.4 GR4a.6).
                case Core.EvaluateSubjectContext or Core.EvaluateWhenItemContext:
                    return null;
                case Core.CallUsingPhraseContext:
                    usingPhrase = true;
                    break;
                case Core.ReceivingIdentifierContext when parent.Parent is Core.AllocateStatementContext:
                    returningOfAllocate = true;
                    break;
            }
        }

        var verb = statement.GetChild(0);
        bool admitted = verb switch
        {
            Core.SetStatementContext => true,
            Core.SearchStatementContext or Core.SearchAllStatementContext => list == Listed.Index,
            Core.CallStatementContext => list != Listed.Index || usingPhrase,
            // The index list names INVOKE's USING phrase; a method may return an index data item (§2023:9.3.6 GRL3.6,
            // and the GET method of a PROPERTY clause has the RETURNING phrase, §2002:13.16.40.3 GR1, §2023:13.18.42.4 GR1), so the
            // RETURNING phrase of INVOKE names one too.
            Core.InvokeStatementContext => true,
            Core.InitializeStatementContext => list != Listed.Index,
            Core.FreeStatementContext => list == Listed.DataPointer,
            Core.AllocateStatementContext => list == Listed.DataPointer && returningOfAllocate,
            _ => false,
        };
        if (admitted) return null;
        return verb is Core.CallStatementContext ? "outside the USING phrase of the CALL statement" : $"in {Verb(statement)}";
    }

    private static string Verb(Core.StatementContext statement) =>
        statement.GetChild(0) is Core.SearchAllStatementContext ? "the SEARCH ALL statement"
        : $"the {statement.Start.Text.ToUpperInvariant()} statement";

    /// <summary>The index list names "an intrinsic function argument" from COBOL-2002 on; the COBOL-85 list
    /// (§1985:VI.5.14.3 SR5) does not. A class rule keeps a pointer out of an intrinsic function's argument.</summary>
    private static string? IntrinsicArgument(Listed list, EditionInfo edition) =>
        list == Listed.Index && !edition.IndexItemMayBeFunctionArgument ? "in an argument of an intrinsic function" : null;

    /// <summary>The pointer lists name "an argument in a function-identifier"; the index list names the argument of an
    /// intrinsic function alone (§2023:13.18.60.3 SR8, SR9, SR10).</summary>
    private static string? UserFunctionArgument(Listed list) =>
        list == Listed.Index ? "in an argument of a user-defined function" : null;
}
