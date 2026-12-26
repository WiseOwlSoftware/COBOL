// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The one "a parse node as the programmer wrote it" reader, for both assemblies. <c>GetText()</c>
/// concatenates tokens with no separators (<c>LINAGE-COUNTEROFLPF</c>, <c>FUNCTIONSQRT(4)</c>), which is unreadable
/// in a diagnostic about the spelling itself. It lives in the frontend because a frontend rule
/// (<c>ArithmeticFormationRules</c>, run by the compile-time directive evaluator before any compiler pass exists)
/// quotes source too, and every binder of the compiler quotes source back at the programmer through it,
/// so there is one definition. No message is built from <c>GetText</c>.</summary>
public static partial class WrittenSource
{
    [System.Text.RegularExpressions.GeneratedRegex(@"\s*[\r\n]\s*")]
    private static partial System.Text.RegularExpressions.Regex LineBreakRun();

    /// <summary>The source extent of <paramref name="ctx"/> as written. In a node continued across source lines,
    /// each run of white space holding a line break becomes one space, and a node with no complete source extent (an error-recovered one) falls back
    /// to its token text rather than throwing inside a diagnostic.
    /// <para>A comment-entry paragraph (<see cref="CommentEntryParagraph.Is"/>) is quoted by its header alone, <c>AUTHOR.</c>:
    /// the logical text holds the header and an implied terminating period the reference-format conversion writes for the
    /// discarded entry (<c>AUTHOR. .</c>, LogicalLineConverter.ConvertCommentEntryCandidate), so the extent after the
    /// header's own period is not what the programmer wrote.</para></summary>
    public static string Of(Antlr4.Runtime.ParserRuleContext ctx)
    {
        if (ctx.Start is not { StartIndex: >= 0 } start || ctx.Stop is not { } stop || stop.StopIndex < start.StartIndex
            || start.InputStream is null)
            return ctx.GetText();
        if (CommentEntryParagraph.HeaderPeriod(ctx) is { StopIndex: >= 0 } headerPeriod && headerPeriod.StopIndex >= start.StartIndex)
            stop = headerPeriod;
        return Of(start, stop);
    }

    /// <summary>The source extent from <paramref name="first"/> to <paramref name="last"/>, two tokens of one node, by the same line-break rule: a part
    /// of a node that is no node of its own.</summary>
    public static string Of(Antlr4.Runtime.IToken first, Antlr4.Runtime.IToken last)
    {
        if (first is not { StartIndex: >= 0, InputStream: { } input } || last.StopIndex < first.StartIndex) return Of(first);
        string raw = input.GetText(new Antlr4.Runtime.Misc.Interval(first.StartIndex, last.StopIndex));
        return raw.AsSpan().IndexOfAny('\r', '\n') < 0 ? raw
            : LineBreakRun().Replace(raw, " ");
    }

    /// <summary><see cref="Of(Antlr4.Runtime.ParserRuleContext)"/> of an optional node: <paramref name="absent"/> when the program wrote none
    /// (<c>x?.GetText ?? "identifier-1"</c> in a message).</summary>
    public static string Of(Antlr4.Runtime.ParserRuleContext? ctx, string absent) => ctx is null ? absent : Of(ctx);

    /// <summary>The source extent of <paramref name="node"/>, a child of a rule, as written: a rule by
    /// <see cref="Of(Antlr4.Runtime.ParserRuleContext)"/>, a terminal by <see cref="Of(Antlr4.Runtime.IToken)"/>.</summary>
    public static string Of(Antlr4.Runtime.Tree.IParseTree node) => node switch
    {
        Antlr4.Runtime.ParserRuleContext rule => Of(rule),
        Antlr4.Runtime.Tree.ITerminalNode terminal => Of(terminal.Symbol),
        _ => node.GetText(),
    };

    /// <summary>The source extent of <paramref name="token"/> as written, or its text where it has none (a synthesized
    /// token). <see cref="Antlr4.Runtime.IToken.Text"/> is not what the programmer wrote after a <c>&gt;&gt;COBOL-WORDS</c>
    /// retype, which spells the token as its original word (<c>CobolWordsRewriter.Plan.Apply</c>, ISO §2023:7.3.10.4 GR2, GR4):
    /// a diagnostic that names the word asks the source.</summary>
    public static string Of(Antlr4.Runtime.IToken token)
        => token is { StartIndex: >= 0 } && token.StopIndex >= token.StartIndex && token.InputStream is { } input
            ? input.GetText(new Antlr4.Runtime.Misc.Interval(token.StartIndex, token.StopIndex))
            : token.Text;
}
