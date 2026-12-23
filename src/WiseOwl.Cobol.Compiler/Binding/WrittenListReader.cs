// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>THE READER OF A WRITTEN LIST, AS THE PARSE GIVES IT</b> (DESIGN-architecture-review §8.3 (4)). A
/// subscript list and every argument list separate their items by a space alike
/// (§2023:8.3.5 SR1), so one reader serves them all: the leaf-token walk of a parse node, the name-token test, the segmenter of
/// a subscript list (<see cref="SegmentsOf"/>) and the one declaration-informed reading (<see cref="ReadByDeclarations"/>) that
/// decides whether the '(' after a name is that name's or begins the next item. It is a parse utility that holds no binding state: the subscript binder, the reference-modification binder, the intrinsic argument
/// lists, the CONSTANT entries, the report writer and the SEARCH ALL rules call it by this name.
/// </summary>
internal static class WrittenListReader
{
    /// <summary>The parse tree's terminals under <paramref name="node"/>, in source order.</summary>
    internal static void CollectLeafTokens(IParseTree node, List<IToken> tokens)
    {
        if (node is ITerminalNode term) { tokens.Add(term.Symbol); return; }
        for (int i = 0; i < node.ChildCount; i++) CollectLeafTokens(node.GetChild(i), tokens);
    }

    internal static List<IToken> LeafTokens(IParseTree node)
    {
        var tokens = new List<IToken>();
        CollectLeafTokens(node, tokens);
        return tokens;
    }

    /// <summary>A name as the subscript reader reads one: a word that can name a data item, an index-name or a
    /// constant (the lexer's own data-name word set, <c>CobolLexer.SubscriptTriggerTokens</c> — IDENTIFIER plus every
    /// context-sensitive word that can be user-defined). Whether it names one HERE is the resolver's question.</summary>
    internal static bool IsNameToken(IToken t) => CobolLexer.SubscriptTriggerTokens.Contains(t.Type);

    /// <summary>⛔ THE WRITTEN SUBSCRIPT LIST AS SEGMENTS, ONE PER SUBSCRIPT, read off the PARSE. The grammar split the list, each
    /// <c>subscriptItem</c> one operand, separated by §2023:8.3.5's space or comma/semicolon-plus-space, and
    /// <see cref="ReadByDeclarations"/> has given every '(' to the name or the item that owns it, so a segment is an item.
    /// <para>Where a '(' has no reading (<paramref name="unreadable"/>), its item splits there into two pieces that carry no operand,
    /// and the binder refuses them by name (COBOL2363).</para></summary>
    internal static List<PositionSegment> SegmentsOf(Core.SubscriptPartContext group, Core.SubscriptPartContext? unreadable)
    {
        var segments = new List<PositionSegment>();
        foreach (var item in group.subscriptList()?.subscriptItem() ?? [])
        {
            var tokens = LeafTokens(item);
            int at = unreadable is null ? -1 : tokens.IndexOf(unreadable.Start);
            if (at < 0)
            {
                segments.Add(new PositionSegment(tokens, item.functionArgument()));
                continue;
            }
            segments.Add(new PositionSegment(tokens.GetRange(0, at), null));
            segments.Add(new PositionSegment(tokens.GetRange(at, tokens.Count - at), null));
        }
        return segments;
    }

    /// <summary>⛔ THE ITEMS OF A KEYWORD-OMITTED FUNCTION'S ARGUMENT LIST (§2023:8.4.3.2.3 SR2), read from the list the grammar shares
    /// with a table's subscripts. The parse reads <c>ALL W</c> as the subscript ALL and a second item, which it is after a table's name;
    /// after a function's name ALL is no argument of its own (SR8), so an ALL directly before a bare word is the figurative
    /// constant <c>ALL W</c>, W a constant-name (§2023:8.3.3.6.2 Format 6) or a symbolic-character (Format 7), as the FUNCTION-keyword
    /// form's grammar reads it. An item is null where ALL stands alone, which the caller refuses. The nodes are new and adopt the
    /// parse's own children, as every re-read reference does.</summary>
    internal static IReadOnlyList<Core.FunctionArgumentContext?> ArgumentItems(Core.SubscriptListContext list)
    {
        var items = new List<Core.FunctionArgumentContext?>();
        for (int i = 0; i < list.ChildCount; i++)
        {
            if (list.GetChild(i) is not Core.SubscriptItemContext item) continue;   // a separator
            if (item.ALL() is { } all && i + 1 < list.ChildCount && list.GetChild(i + 1) is Core.SubscriptItemContext next
                && SoleOperand.DataRef(next.functionArgument()?.arithmeticExpression()) is { } reference
                && reference.cobolWord() is { } word && reference.ChildCount == 1)
            {
                items.Add(AllOfWord(list, all, word));
                i++;
            }
            else items.Add(item.functionArgument());
        }
        return items;

        static Core.FunctionArgumentContext AllOfWord(ParserRuleContext parent, ITerminalNode all, Core.CobolWordContext word)
        {
            var argument = new Core.FunctionArgumentContext(parent, parent.invokingState);
            var literal = new Core.NonNumericLiteralContext(argument, 0);
            var figurative = new Core.FigurativeConstantContext(literal, 0) { refCobolWord1 = word };
            figurative.AddChild(all);
            figurative.AddChild(word);
            literal.AddChild(figurative);
            argument.AddChild(literal);
            argument.Start = literal.Start = figurative.Start = all.Symbol;
            argument.Stop = literal.Stop = figurative.Stop = word.Stop;
            return argument;
        }
    }

    /// <summary>⛔ THE ONE DECLARATION-INFORMED READING OF A LIST: does the '(' after a name, at the level of the list's own items, belong
    /// to that name, or does it begin the NEXT item? Every list whose items a space may separate (§2023:8.3.5 SR1) asks it, a
    /// subscript list (<see cref="SubscriptBinder.SubscriptSegmentsOf"/>), an argument list of either function-identifier form
    /// (<c>IntrinsicBinder.ReadArguments</c>) and the operand list of a CALL, an INVOKE or an inline invocation, because the lexer types
    /// the paren after a word that can name a data item as that reference's, and only the description says whether the name may
    /// carry it: §2023:8.4.2.3.3 SR2 lets a subscript be written only on a table element, so a paren after a name that is none can
    /// only begin a parenthesized expression. Annex D.3.5.3's <c>DOG (XCOUNTER (- YCOUNTER))</c> is two subscripts,
    /// <c>FUNCTION SUM (A (B - 1) * 2)</c> has the arguments A and (B - 1) * 2, and §1985:VI.6.2.3 SR4 is the same reading from the
    /// expression's side: a unary-led expression that "immediately follows an identifier" stands in its own parentheses.
    /// <para>The expression the paren begins may go on past its ')', so the list is parsed again with the paren as a plain one
    /// (<see cref="ListReading"/>), and the new list takes the old one's place in the tree: every later reader, the edition gates
    /// included, sees the items the descriptions make. A list already read has nothing left to give.</para></summary>
    /// <param name="list">The list as it stands in the tree, asked again after each reading.</param>
    /// <param name="cannotBeSubscripted">Whether a name is a data item's on which no subscript may be written.</param>
    /// <param name="edition">The edition the source is read at.</param>
    /// <param name="words">The words map in force.</param>
    /// <returns>Null, or the first such paren that begins no expression (<c>A (B C)</c>, <c>A ("X")</c>), for the caller to refuse by name.</returns>
    internal static Core.SubscriptPartContext? ReadByDeclarations(Func<ParserRuleContext?> list,
        Func<WrittenQualifiedName, bool> cannotBeSubscripted, EditionInfo edition, CobolWordsMap words)
    {
        while (list() is { } read && FirstNotOfItsName(read, cannotBeSubscripted) is (var reference, var paren))
            if (!ListReading.TryReadAsNextItem(reference, paren.Start, paren.Stop, edition, words)) return paren;
        return null;
    }

    /// <summary>The first subscript list under <paramref name="node"/> hung on a name that cannot be subscripted, with the reference it
    /// hangs on, at the items' OWN level: inside a nested paren (another reference's subscripts or reference modifier, a function's
    /// arguments, a parenthesized expression) the question belongs to that paren's owner, so the walk does not descend there.</summary>
    private static (Core.DataReferenceContext Reference, Core.SubscriptPartContext Paren)? FirstNotOfItsName(ParserRuleContext node,
        Func<WrittenQualifiedName, bool> cannotBeSubscripted)
    {
        switch (node)
        {
            case Core.DataReferenceContext dref:
                // A counter register's word is its qualifier (WrittenQualifiedName.Of), and a register owns no list.
                if (dref.LINAGE_COUNTER() is not null || dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null
                    || dref.cobolWord() is not { } word)
                    return null;
                List<IToken>? qualifiers = null;
                foreach (var suffix in dref.dataReferenceSuffix())
                {
                    Core.SubscriptPartContext? paren = suffix.subscriptPart();
                    if (suffix.qualification() is { } q)
                    {
                        (qualifiers ??= []).Add(q.cobolWord().Start);
                        if (q.subscriptPart() is [var own, ..]) paren = own;
                    }
                    if (paren is null) continue;
                    // §2023:8.4.2.3.2 hangs the list off the whole qualified name: the qualifiers written before it. The first list
                    // decides; what follows it is that list's own reading.
                    return cannotBeSubscripted(new WrittenQualifiedName(word.Start, qualifiers ?? (IReadOnlyList<IToken>)[])) ? (dref, paren) : null;
                }
                return null;
            case Core.SubscriptPartContext or Core.RefModPartContext or Core.FunctionCallContext:
                return null;
            case Core.PrimaryExpressionContext p when p.LPAREN() is not null:
                return null;   // GROUPING-PAREN-ONLY: a parenthesized expression's inside is its own level (FNARG_ / REF_ parens belong to functionCall / subscriptPart, handled above)
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (node.GetChild(i) is ParserRuleContext child && FirstNotOfItsName(child, cannotBeSubscripted) is { } found) return found;
        return null;
    }
}
