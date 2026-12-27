// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Cst;

/// <summary>Where a member of a written argument list or subscript list stands in it. The lists have no limit of length, and the
/// passes ask for every member, so a list is numbered once and each question is one lookup.</summary>
public sealed class ArgumentPositions
{
    private static readonly ConditionalWeakTable<ParserRuleContext, ArgumentPositions> Numbered = new();

    private readonly Dictionary<ParserRuleContext, ArgumentPosition> _of = new(ReferenceEqualityComparer.Instance);
    private readonly int _children;

    private ArgumentPositions(ParserRuleContext list)
    {
        _children = list.ChildCount;
        foreach (var child in list.children)
        {
            CobolParserCore.FunctionArgumentContext? argument;
            switch (child)
            {
                case CobolParserCore.FunctionArgumentContext written: argument = written; break;
                case CobolParserCore.SubscriptItemContext item: argument = item.functionArgument(); break;
                default: continue;   // a separator
            }
            _of.Add((ParserRuleContext)child, new(_of.Count, Operands));
            if (argument?.fnArgPhraseWord() is null) Operands++;
        }
    }

    /// <summary>The members of the list that are operands: a phrase word of the function's format (<c>fnArgPhraseWord</c>) is none.</summary>
    public int Operands { get; private set; }

    /// <summary>The positions of the members of <paramref name="list"/> as it is written now: the parser's readings may still replace a member.</summary>
    /// <param name="list">A <c>functionArgList</c> or a <c>subscriptList</c>.</param>
    /// <param name="member">The member asked for, a child of the list.</param>
    public static (ArgumentPosition Position, int Operands) Of(ParserRuleContext list, ParserRuleContext member)
    {
        if (!Numbered.TryGetValue(list, out var numbered) || numbered._children != list.ChildCount || !numbered._of.ContainsKey(member))
            Numbered.AddOrUpdate(list, numbered = new(list));
        return numbered._of.TryGetValue(member, out var position)
            ? (position, numbered.Operands)
            : throw new InvalidOperationException("the member is not in the list its parent names");
    }
}

/// <summary>The place of one member of a written list.</summary>
/// <param name="Before">The members written before it.</param>
/// <param name="OperandsBefore">The operands written before it: the phrase words of a function's format are not counted.</param>
public readonly record struct ArgumentPosition(int Before, int OperandsBefore);
