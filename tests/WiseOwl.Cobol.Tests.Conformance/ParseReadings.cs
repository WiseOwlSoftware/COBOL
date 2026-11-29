// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE TOKEN-STREAM AND PARSE-TREE OBSERVATION OF ONE COMPILE (kb/Work PB2350; docs/rearchitecture/
/// DESIGN-architecture-review.md §4 item 3, §4.2): the oracle of every grammar and lexer wave. It is the second
/// observation of each <see cref="ArchOracle"/> case, made while the case compiles exactly as the emitted-C# observation
/// does, so its population is the same enumerator's (<c>ArchOracle.Population</c>), never a second list of inputs.
/// <para><b>Tokens</b>, one section per stream a reading prepared (<see cref="CobolTokenStream.Prepare"/>), in the order
/// the compile prepared them: every token's type, channel, start and stop offsets, line, column and text, then each
/// error the reading's last lexer reported and the mode (and mode stack) that lexer ended in — kb/Work PB1715's
/// replay form. <b>Trees</b>, one section per parse any parser ran, in order: its outermost rule, whether SLL
/// prediction bailed (the speculative pass of the whole-group parse, whose partial tree is no reading) or how many
/// syntax errors it reported, and then the tree's SHAPE, one node a line indented by its depth: a rule node by its rule
/// name (and its alternative's label when it has one), a terminal by its token type and index, an error node the
/// same, marked <c>!</c>. A shape names no text: the tokens section carries the text, and a tree over a token list no
/// reading prepared (a parameterized class's expansion, a copy of the stream) still names each terminal's type.</para>
/// <para>Each section is serialized when it is heard, so a token a later step retypes in place is observed as the
/// reading prepared it and as the parse read it (the tree's terminal type).</para>
/// </summary>
internal sealed class ParseReadings : IReadingObserver
{
    /// <summary>What one compile read: its token streams and its parse trees, each a canonical text.</summary>
    internal sealed record Observation(string Tokens, string Trees);

    private readonly StringBuilder tokens = new();
    private readonly StringBuilder trees = new();
    private readonly Dictionary<CobolLexer, List<string>> lexerErrors = new(ReferenceEqualityComparer.Instance);
    private int streams;
    private int parses;

    private ParseReadings() { }

    /// <summary>Run <paramref name="compile"/> on this execution context with a fresh observer, and answer what it
    /// read. The observer is set for the compile alone (<see cref="IReadingObserver.Current"/>), so parallel cases
    /// never hear each other.</summary>
    internal static Observation Observe(Action compile)
    {
        var readings = new ParseReadings();
        var prior = IReadingObserver.Current.Value;
        IReadingObserver.Current.Value = readings;
        try
        {
            compile();
        }
        finally { IReadingObserver.Current.Value = prior; }

        return new(readings.tokens.ToString(), readings.trees.ToString());
    }

    public IAntlrErrorListener<int> LexerErrors(CobolLexer lexer)
    {
        var errors = new List<string>();
        lexerErrors[lexer] = errors;
        return new LexerErrorRecorder(errors);
    }

    public void Prepared(CommonTokenStream stream, CobolLexer lexer)
    {
        IList<IToken> list = stream.GetTokens();
        tokens.Append("== stream ").Append(++streams).Append(": ").Append(list.Count).Append(" tokens\n");
        foreach (IToken t in list)
        {
            tokens.Append(t.TokenIndex).Append(' ').Append(TypeName(t.Type)).Append(' ').Append(t.Channel).Append(' ')
                .Append(t.StartIndex).Append("..").Append(t.StopIndex).Append(' ').Append(t.Line).Append(':')
                .Append(t.Column).Append(' ');
            AppendQuoted(tokens, t.Text);
            tokens.Append('\n');
        }

        // Only the reading's LAST lexer describes the stream (an earlier one lexed a debugging-line carrier the reading
        // has since blanked, kb/Work PB4233); the earlier lexers' errors are dropped with them.
        if (lexerErrors.Remove(lexer, out var errors))
        {
            foreach (string e in errors)
            {
                tokens.Append("lexer-error ");
                AppendQuoted(tokens, e);
                tokens.Append('\n');
            }
        }
        lexerErrors.Clear();
        tokens.Append("mode ").Append(ModeName(lexer, lexer.CurrentMode));
        foreach (int m in lexer.ModeStack)
            tokens.Append(' ').Append(ModeName(lexer, m));
        tokens.Append('\n');
    }

    public IParseTreeListener ParseListener(CobolParserCore parser) => new TreeRecorder(this, parser);

    private static string TypeName(int type) =>
        type == TokenConstants.EOF ? "EOF" : CobolLexer.DefaultVocabulary.GetSymbolicName(type) ?? type.ToString(System.Globalization.CultureInfo.InvariantCulture);

    private static string ModeName(CobolLexer lexer, int mode) =>
        mode >= 0 && mode < lexer.ModeNames.Length ? lexer.ModeNames[mode] : mode.ToString(System.Globalization.CultureInfo.InvariantCulture);

    /// <summary>A text as one line: quoted, with the backslash, the quote and every control character escaped.</summary>
    private static void AppendQuoted(StringBuilder sb, string? text)
    {
        if (text is null)
        {
            sb.Append("null");
            return;
        }

        sb.Append('"');
        foreach (char c in text)
        {
            switch (c)
            {
                case '\\': sb.Append(@"\\"); break;
                case '"': sb.Append("\\\""); break;
                case '\n': sb.Append(@"\n"); break;
                case '\r': sb.Append(@"\r"); break;
                case '\t': sb.Append(@"\t"); break;
                case < ' ': sb.Append(@"\u").Append(((int)c).ToString("x4", System.Globalization.CultureInfo.InvariantCulture)); break;
                default: sb.Append(c); break;
            }
        }
        sb.Append('"');
    }

    /// <summary>Records each finished parse of one parser: an outermost rule's exit (its context has no parent) is a
    /// finished tree, written then, before any later step can change it.</summary>
    private sealed class TreeRecorder(ParseReadings owner, CobolParserCore parser) : IParseTreeListener
    {
        public void VisitTerminal(ITerminalNode node) { }

        public void VisitErrorNode(IErrorNode node) { }

        public void EnterEveryRule(ParserRuleContext ctx) { }

        public void ExitEveryRule(ParserRuleContext ctx)
        {
            if (ctx.Parent is not null) return;
            var sb = owner.trees;
            sb.Append("== parse ").Append(++owner.parses).Append(": ").Append(parser.RuleNames[ctx.RuleIndex]);
            // The speculative SLL pass of the whole-group parse (Frontend.ParsePass) bails with BailErrorStrategy, which
            // marks every open context with its exception; its partial tree is discarded and the LL pass parses again.
            if (parser.ErrorHandler is BailErrorStrategy && ctx.exception is { } bailed)
            {
                sb.Append(" SLL bailed at @").Append(bailed.OffendingToken?.TokenIndex ?? -1).Append('\n');
                return;
            }

            sb.Append(" (syntax errors ").Append(parser.NumberOfSyntaxErrors).Append(")\n");
            AppendShape(sb, ctx, parser.RuleNames);
        }
    }

    /// <summary>The tree's shape, depth first, one node a line indented one space per level (iterative: a deep
    /// expression nests further than a recursive walk should).</summary>
    private static void AppendShape(StringBuilder sb, ParserRuleContext root, string[] ruleNames)
    {
        var pending = new Stack<(IParseTree Node, int Depth)>();
        pending.Push((root, 0));
        while (pending.Count > 0)
        {
            var (node, depth) = pending.Pop();
            sb.Append(' ', depth);
            switch (node)
            {
                case ParserRuleContext rule:
                    string name = ruleNames[rule.RuleIndex];
                    sb.Append(name);
                    // A labeled alternative is its own context class (`# Label` in the grammar); an unlabeled rule's class
                    // is the rule's name, capitalized.
                    string type = rule.GetType().Name;
                    if (type != char.ToUpperInvariant(name[0]) + name[1..] + "Context")
                        sb.Append('#').Append(type.EndsWith("Context", StringComparison.Ordinal) ? type[..^"Context".Length] : type);
                    for (int i = rule.ChildCount - 1; i >= 0; i--)
                        pending.Push((rule.GetChild(i), depth + 1));
                    break;
                case IErrorNode error:
                    sb.Append('!').Append(TypeName(error.Symbol.Type)).Append('@').Append(error.Symbol.TokenIndex);
                    break;
                case ITerminalNode terminal:
                    sb.Append(TypeName(terminal.Symbol.Type)).Append('@').Append(terminal.Symbol.TokenIndex);
                    break;
                default:
                    sb.Append('?').Append(node.GetType().Name);
                    break;
            }
            sb.Append('\n');
        }
    }

    /// <summary>One lexer's errors, as the lexer reported them: line, column and message.</summary>
    private sealed class LexerErrorRecorder(List<string> errors) : IAntlrErrorListener<int>
    {
        public void SyntaxError(TextWriter output, IRecognizer recognizer, int offendingSymbol, int line, int charPositionInLine,
            string msg, RecognitionException e) =>
            errors.Add(string.Create(System.Globalization.CultureInfo.InvariantCulture, $"{line}:{charPositionInLine} {msg}"));
    }
}
