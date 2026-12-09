// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>THE READER OF A WRITTEN LIST, AS THE PARSE GIVES IT</b> (DESIGN-architecture-review §8.3 (4), kb/Work PB6290). A
/// subscript list and the argument list of either function-identifier form separate their items by a space alike
/// (§2023:8.3.5 SR1), so one reader serves both: the leaf-token walk of a parse node, the name-token test, the segmenter of
/// a subscript list (<see cref="SegmentsOf"/>) and the one declaration-informed cut (<see cref="GiveAwayClosingList"/>,
/// kb/Work PB136, PB5781) that decides whether the '(' after a name is that name's or begins the next item. It is a parse
/// utility that holds no binding state: the subscript binder, the reference-modification binder, the intrinsic argument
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

    /// <summary>⛔ THE WRITTEN SUBSCRIPT LIST AS SEGMENTS, ONE PER SUBSCRIPT, read off the PARSE (kb/Work PB2113).
    /// The grammar already split the list — each <c>subscriptItem</c> is one operand, separated by §2023:8.3.5's space or
    /// comma/semicolon-plus-space — so a segment is an item. The one decision the grammar cannot make is
    /// <see cref="GiveAwayClosingList"/>'s, the declarations' (kb/Work PB136): Annex D.3.5.3's <c>DOG (XCOUNTER (- YCOUNTER))</c>
    /// is two subscripts, <c>DOG (BAKER (I) 3)</c> two with BAKER(I) the first. A list given away makes the item two
    /// segments: the item itself, whose reference is read without the list (<see cref="ReferenceResolver.ReadWritten"/>),
    /// and the list's single item, written in its own parentheses.
    /// <para>⚠ A list hung on a name that cannot own it, with no reading the tree can give (<see cref="ListCut.Unreadable"/>:
    /// <c>T (A + X (- Y) + 1)</c>, where the tree joins <c>+ 1</c> to <c>X (- Y)</c>, or a second such list in one item),
    /// splits the item at the list into pieces that carry no operand, and the binder refuses them by name (COBOL2363)
    /// rather than re-cut the expression out of its tokens (DESIGN-binder-bound-tree.md §3.9.2).</para></summary>
    internal static List<PositionSegment> SegmentsOf(Core.SubscriptPartContext group,
        Func<WrittenQualifiedName, bool>? parenSplitsAfterName)
    {
        var segments = new List<PositionSegment>();
        if (group.subscriptList() is not { } list) return segments;
        foreach (var item in list.subscriptItem())
        {
            var tokens = LeafTokens(item);
            switch (GiveAwayClosingList(item, parenSplitsAfterName, out var cutList))
            {
                case ListCut.None:
                    segments.Add(new PositionSegment(tokens, item.functionArgument()));
                    break;
                case ListCut.Unreadable:
                    int at = tokens.IndexOf(cutList!.Start);
                    segments.Add(new PositionSegment(tokens.GetRange(0, at), null));
                    segments.Add(new PositionSegment(tokens.GetRange(at, tokens.Count - at), null));
                    break;
                case ListCut.GivenAway:
                    int cut = tokens.IndexOf(cutList!.Start);
                    segments.Add(new PositionSegment(tokens.GetRange(0, cut), item.functionArgument()));
                    segments.Add(new PositionSegment(tokens.GetRange(cut, tokens.Count - cut), GivenAwayOperand(cutList),
                        FromCutList: true));
                    break;
            }
        }
        return segments;
    }

    /// <summary>What <see cref="GiveAwayClosingList"/> found in one list item.</summary>
    internal enum ListCut
    {
        /// <summary>No parenthesis in the item hangs on a name that cannot own it: the item is one operand as parsed.</summary>
        None,
        /// <summary>The item ends with such a list, which the declarations gave to the NEXT item (the list is marked
        /// <c>SubscriptPartOwnership.GiveToNextItem</c>): the item is two operands, the second the list's content
        /// (<see cref="GivenAwayOperand"/>).</summary>
        GivenAway,
        /// <summary>Such a list stands where the tree gives it no reading — followed by more of the item, or a second one
        /// in the item — and nothing is given away.</summary>
        Unreadable,
    }

    /// <summary>⛔ THE ONE DECLARATION-INFORMED READING OF A LIST ITEM (kb/Work PB136, PB5781): does the '(' after a name, at
    /// the item's own level, belong to that name, or does it begin the NEXT item of the list? Every list whose items a
    /// space may separate (§2023:8.3.5 SR1) asks it — a subscript list (<see cref="SegmentsOf"/>), and an argument list of
    /// either function-identifier form (<c>IntrinsicBinder.ArgumentsOf</c>) — because the lexer typed the paren after
    /// a data-name-capable word as that reference's, and only the description says whether the name may carry it:
    /// §2023:8.4.2.3.3 SR2 lets a subscript be written only on a table element, so a paren after a name that is none can
    /// only begin a parenthesized expression, the next item. §1985:VI.6.2.3 SR4 is the same reading from the expression's
    /// side: a unary-led expression that "immediately follows an identifier" stands in its own parentheses, so
    /// <c>FUNCTION MIN (A (- B))</c> has two arguments.
    /// <para>A list is given away only when the tree has that reading: the list CLOSES the item and it is the only such
    /// list in the item. It is then marked <c>SubscriptPartOwnership.GiveToNextItem</c>, which every reader of the written reference honours,
    /// and returned in <paramref name="list"/> — also for <see cref="ListCut.Unreadable"/>, whose list is where the item
    /// splits. What the list holds is the next item's own question (<see cref="GivenAwayOperand"/>). The marking is
    /// idempotent: the same item and the same declarations give the same answer to every reader.</para></summary>
    internal static ListCut GiveAwayClosingList(Antlr4.Runtime.ParserRuleContext item,
        Func<WrittenQualifiedName, bool>? cannotBeSubscripted, out Core.SubscriptPartContext? list)
    {
        list = null;
        if (cannotBeSubscripted is null) return ListCut.None;
        List<Core.SubscriptPartContext>? cuts = null;
        CollectCuts(item, cannotBeSubscripted, ref cuts);
        if (cuts is null) return ListCut.None;
        list = cuts[0];
        if (cuts.Count != 1 || !ReferenceEquals(item.Stop, list.Stop)) return ListCut.Unreadable;
        list.GiveToNextItem();
        return ListCut.GivenAway;
    }

    /// <summary>The operand a list given to the next item begins (<see cref="ListCut.GivenAway"/>): the parenthesized
    /// expression it is, written as the list's single item — or null when it holds anything else (none, several, ALL, a
    /// literal that is no expression), which no parenthesized expression is, and the caller refuses by name.</summary>
    internal static Core.FunctionArgumentContext? GivenAwayOperand(Core.SubscriptPartContext list) =>
        list.subscriptList()?.subscriptItem() is [{ } single]
        && single.functionArgument() is { } operand
        && (operand.arithmeticExpression() is not null || operand.booleanExpression() is not null)
            ? operand
            : null;

    /// <summary>The cut points of one list item (see <see cref="GiveAwayClosingList"/>): every subscript list hung on a
    /// name that cannot be subscripted, at the item's OWN level — inside a nested paren (another reference's
    /// subscripts or reference modifier, a function's arguments, a parenthesized expression) the split question
    /// belongs to that paren's owner, so the walk does not descend there.</summary>
    private static void CollectCuts(IParseTree node, Func<WrittenQualifiedName, bool> cannotBeSubscripted,
        ref List<Core.SubscriptPartContext>? cuts)
    {
        switch (node)
        {
            case Core.DataReferenceContext dref:
                // A counter register's word is its qualifier (WrittenQualifiedName.Of), and a register owns no list.
                if (dref.LINAGE_COUNTER() is not null || dref.LINE_COUNTER() is not null || dref.PAGE_COUNTER() is not null
                    || dref.cobolWord() is not { } word)
                    return;
                var head = word.Start;
                List<IToken>? qualifiers = null;
                foreach (var suffix in dref.dataReferenceSuffix())
                {
                    Core.SubscriptPartContext? sp = suffix.subscriptPart();
                    if (suffix.qualification() is { } q)
                    {
                        (qualifiers ??= []).Add(q.cobolWord().Start);
                        if (q.subscriptPart() is [var qsp, ..]) sp = qsp;
                    }
                    if (sp is null) continue;
                    // §2023:8.4.2.3.2 hangs the list off the whole qualified name (kb/Work PB1455's sweep): the qualifiers
                    // written before it
                    if (cannotBeSubscripted(new WrittenQualifiedName(head, qualifiers ?? (IReadOnlyList<IToken>)[]))) (cuts ??= []).Add(sp);
                    return;   // the first list decides; what follows it is that list's own reading
                }
                return;
            case Core.SubscriptPartContext or Core.RefModPartContext or Core.FunctionCallContext:
                return;
            case Core.PrimaryExpressionContext p when p.LPAREN() is not null:
                return;   // GROUPING-PAREN-ONLY: a parenthesized expression's inside is its own level (FNARG_ / REF_ parens belong to functionCall / subscriptPart, handled above)
        }
        for (int i = 0; i < node.ChildCount; i++) CollectCuts(node.GetChild(i), cannotBeSubscripted, ref cuts);
    }
}
