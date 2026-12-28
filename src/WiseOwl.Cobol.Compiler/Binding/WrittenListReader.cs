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
/// <b>The reader of a written list, as the parse gives it</b>. A
/// subscript list and every argument list separate their items by a space alike
/// (§2023:8.3.5 SR1), so one reader serves them all: the leaf-token walk of a parse node, the name-token test, the segmenter of
/// a subscript list (<see cref="SegmentsOf"/>) and the one declaration-informed reading (<see cref="ReadByDeclarations"/>) that
/// decides whether the '(' after a name is that name's or begins the next item. It is a parse utility that holds no binding state: the subscript binder, the reference-modification binder, the intrinsic argument
/// lists, the CONSTANT entries, the report writer and the SEARCH ALL rules all call it.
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

    /// <summary>The one terminal under <paramref name="node"/>, or null when it has none or several.</summary>
    internal static IToken? SoleToken(IParseTree node)
    {
        while (node is not ITerminalNode)
        {
            IParseTree? only = null;
            for (int i = 0; i < node.ChildCount; i++)
            {
                var child = node.GetChild(i);
                if (child is not ITerminalNode && child.ChildCount == 0) continue;
                if (only is not null) return null;
                only = child;
            }
            if (only is null) return null;
            node = only;
        }
        return ((ITerminalNode)node).Symbol;
    }

    /// <summary>A name as the subscript reader reads one: a word that can name a data item, an index-name or a
    /// constant (the lexer's own data-name word set, <c>CobolLexer.SubscriptTriggerTokens</c>, IDENTIFIER plus every
    /// context-sensitive word that can be user-defined). Whether it names one here is the resolver's question.</summary>
    internal static bool IsNameToken(IToken t) => CobolLexer.SubscriptTriggerTokens.Contains(t.Type);

    /// <summary>The written subscript list as segments, one per subscript, read off the parse. The grammar split the list, each
    /// <c>subscriptItem</c> one operand, separated by §2023:8.3.5's space or comma/semicolon-plus-space, and
    /// <see cref="ReadByDeclarations"/> has given every '(' to the name or the item that owns it, so a segment is an item.
    /// <para>Where a '(' has no reading (<paramref name="unreadable"/>), its item splits there into two pieces that carry no operand,
    /// and the binder refuses them by name (COBOL2363).</para></summary>
    internal static List<PositionSegment> SegmentsOf(Core.SubscriptPartContext group, Core.SubscriptPartContext? unreadable)
    {
        var segments = new List<PositionSegment>();
        foreach (var item in group.subscriptList()?.subscriptItem() ?? [])
        {
            if (unreadable is null || LeafTokens(item) is var tokens && tokens.IndexOf(unreadable.Start) is var at && at < 0)
            {
                segments.Add(new PositionSegment(item, item.functionArgument()));
                continue;
            }
            segments.Add(new PositionSegment(tokens.GetRange(0, at)));
            segments.Add(new PositionSegment(tokens.GetRange(at, tokens.Count - at)));
        }
        return segments;
    }

    /// <summary>The items of a keyword-omitted function's argument list (§2023:8.4.3.2.3 SR2), read from the list the grammar shares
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

    /// <summary>The one declaration-informed reading of a list: does the '(' after a name, at the level of the list's own items, belong
    /// to that name, or does it begin the next item? Every list whose items a space may separate (§2023:8.3.5 SR1) asks it, a
    /// subscript list (<see cref="SubscriptBinder.SubscriptSegmentsOf"/>), an argument list of either function-identifier form
    /// (<c>IntrinsicBinder.ReadArguments</c>) and the operand list of a CALL, an INVOKE or an inline invocation, because the lexer types
    /// the paren after a word that can name a data item as that reference's, and only the description says whether the name may
    /// carry it: §2023:8.4.2.3.3 SR2 lets a subscript be written only on a table element, so a paren after a name that is none can
    /// only begin a parenthesized expression. Annex D.3.5.3's <c>DOG (XCOUNTER (- YCOUNTER))</c> is two subscripts,
    /// <c>FUNCTION SUM (A (B - 1) * 2)</c> has the arguments A and (B - 1) * 2, and §1985:VI.6.2.3 SR4 is the same reading from the
    /// expression's side: a unary-led expression that "immediately follows an identifier" stands in its own parentheses.
    /// <para>The expression the paren begins may go on past its ')', so the list is parsed again with the paren as a plain one
    /// (<see cref="ListReading"/>), and the new list takes the old one's place in the tree: every later reader, the edition gates
    /// included, sees the items the descriptions make. The lists inside it are read with it.</para></summary>
    /// <param name="list">The list as it stands in the tree, asked again after each reading.</param>
    /// <param name="cannotBeSubscripted">Whether a name is a data item's on which no subscript may be written.</param>
    /// <param name="read">The lists of the unit in which every paren has its owner: they have nothing left to give.</param>
    /// <param name="edition">The edition the source is read at.</param>
    /// <param name="words">The words map in force.</param>
    /// <returns>Null, or the first such paren that begins no expression (<c>A (B C)</c>, <c>A ("X")</c>), for the caller to refuse by name.</returns>
    internal static Core.SubscriptPartContext? ReadByDeclarations(Func<ParserRuleContext?> list,
        Func<WrittenQualifiedName, bool> cannotBeSubscripted, HashSet<ParserRuleContext> read, EditionInfo edition, CobolWordsMap words)
    {
        // A paren of a list inside this one that has no such reading is that list's to refuse, so this one is then read for its own alone.
        bool ownAlone = false;
        while (list() is { } standing && !read.Contains(standing))
        {
            var lists = new List<ParserRuleContext>();
            var unowned = ListReading.UnownedIn(standing, node => NotOfItsName(node, cannotBeSubscripted), lists).FindAll(u => u.AtItems && (u.Depth == 0 || !ownAlone));
            if (unowned.Count == 0)
            {
                if (!ownAlone) read.UnionWith(lists);
                return null;
            }
            if (ListReading.ReadAsNextItems(unowned, edition, words) is not { } refused) continue;
            if (ownAlone) return (Core.SubscriptPartContext)refused.Paren;
            ownAlone = true;
        }
        return null;
    }

    /// <summary>The subscript list hung on the reference <paramref name="node"/> when its name cannot be subscripted, or null.</summary>
    private static (IToken Open, IToken Close, ParserRuleContext Paren)? NotOfItsName(ParserRuleContext node, Func<WrittenQualifiedName, bool> cannotBeSubscripted)
    {
        // A counter register names no word, and it owns no list.
        if (node is not Core.DataReferenceContext dref || dref.cobolWord() is not { } word) return null;
        List<IToken>? qualifiers = null;
        for (int i = 0; i < dref.ChildCount; i++)
        {
            if (dref.GetChild(i) is not Core.DataReferenceSuffixContext suffix) continue;
            if (suffix.qualification() is { } q) (qualifiers ??= []).Add(q.cobolWord().Start);
            if (suffix.subscriptPart() is not { } paren) continue;
            // §2023:8.4.2.3.2 hangs the list off the whole qualified name: the qualifiers written before it. The first list
            // decides; what follows it is that list's own reading.
            return cannotBeSubscripted(new WrittenQualifiedName(word.Start, qualifiers ?? (IReadOnlyList<IToken>)[])) ? (paren.Start, paren.Stop, paren) : null;
        }
        return null;
    }
}
