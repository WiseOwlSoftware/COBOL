// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// Finds the END-PERFORM of an exception-checking PERFORM that a pass of <see cref="ImplicitOpFixedPoint"/> read in the wrong
/// reference format.
/// <para><b>The staging that makes this necessary.</b> §2023:14.9.28.4 GR14 puts an implicit POP ALL "Immediately preceding the END
/// PERFORM phrase", so the phrase's line is read in the format saved at the end of imperative-statement-1. The reference format is
/// settled line by line before COPY and before any token exists (§2023:6.5), and only a parse can say which PERFORM a line closes. A
/// pass that does not know the POP yet therefore reads the phrase in the format the handler left in force, and its tokens may not
/// hold it at all: read in fixed form, <c>END-PERFORM</c> at position 1 is a sequence area and an indicator. The tree of that pass
/// cannot be asked either: from the misread line on it is a tree of other text, and the parser's recovery may leave the PERFORM
/// itself out of it.</para>
/// <para><b>What is known.</b> Everything BEFORE the first misread line was read rightly. So the parser is asked about that text alone:
/// the lines before the candidate, the candidate read in the other format, and as many END-PERFORM phrases as close the PERFORMs
/// still open (<see cref="ReadThrough"/>). The candidate is the phrase when this text parses and an exception-checking PERFORM that
/// saved the other format is closed on the candidate's line. The parser alone matches the phrases with the PERFORMs, and the
/// token is the compiler's own, so a literal, an inline comment, an omitted line and the END-PERFORM of a nested PERFORM are none.
/// The text after the line found was read in the wrong format and nothing of it is used: a pass finds one line, and the next
/// pass reads the text after it.</para>
/// <para>A line is a candidate as a line of its own: a phrase cut in two by a fixed-form continuation, and one that a REPLACING phrase
/// or a REPLACE statement writes, are read only when the format in force reads them too.</para>
/// </summary>
internal sealed class EndPerformLocator(TokenRetypes retypes, MappedText processed, IReadOnlyDictionary<int, ReferenceFormatMap> formats,
    Func<int, int> inclusionAt, CobolWordsMap words, EditionInfo edition, string sourcePath, FixedFormAreas areas)
{
    private const string Closer = "END-PERFORM ";

    private readonly string[] _resultantLines = processed.Text.Split('\n');

    /// <summary>Whether the line asked stands in a declarative portion, which its text through that line leaves open.</summary>
    private bool _inDeclaratives;

    /// <summary>A PERFORM that may be open: one whose words do not say that it names a procedure.</summary>
    private sealed class Open(int line)
    {
        /// <summary>The first resultant line of it whose format <see cref="Formats"/> does not say yet.</summary>
        public int Unread { get; set; } = line;

        /// <summary>The formats of its lines up to the last WHEN or FINALLY after it, none before there is one: the format at the end of
        /// its imperative-statement-1, if it is an exception-checking PERFORM, is among them.</summary>
        public HashSet<bool> Formats { get; } = [];
    }

    /// <summary>The first phrase the pass misread and the text read through it, or null when it misread none.</summary>
    public LocatedEndPerform? FirstMisread()
    {
        if (!formats.Values.Any(f => f.DirectiveLines.Count > 0)) return null;   // each text is in one format throughout
        var tokens = Lex(processed.Text).GetTokens();
        if (!tokens.Any(IsHandlerWord) || tokens.All(t => t.Type != CobolLexer.PERFORM)) return null;

        var linesOf = PhysicalLines();
        var open = new List<Open>();
        int next = 0;
        for (int r = 1; r <= processed.Lines.Length; r++)
        {
            var (map, first, last, goesOn) = linesOf[r - 1];
            for (int line = first; line <= last; line++)
            {
                // The first line begins the resultant line; the others were joined to it, after its tokens.
                bool joined = goesOn || line > first;
                if (joined) FollowThrough(r);
                if (!MayClose(map!, line, r, open)) continue;
                var (found, readable) = ReadThrough(map!, line, r, joined, open.Count);
                if (found is not null || !readable) return found;
            }
            FollowThrough(r);
        }
        return null;

        void FollowThrough(int r)
        {
            for (; next < tokens.Count && tokens[next].Line <= r; next++) Follow(tokens, next, open);
        }
    }

    /// <summary>The physical lines each resultant line stands for, first to last, and the map of their text: its own, and those up to
    /// the next resultant line of the same text (or the text's end), which were joined to it: a continuation, or a COPY
    /// statement over several lines. A resultant line that goes on with a physical line after a COPY statement in it stands only for
    /// those joined to it. None: last before first.</summary>
    private (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[] PhysicalLines()
    {
        var lines = new (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[processed.Lines.Length];
        var following = new Dictionary<int, int>();   // the resultant line after it of each text, a 1-based one
        for (int r = lines.Length; r >= 1; r--)
        {
            int inclusion = inclusionAt(r), physical = processed.Lines[r - 1].Origin.Line;
            if (!formats.TryGetValue(inclusion, out var map)) { lines[r - 1] = (null, 1, 0, false); continue; }
            lines[r - 1] = (map, physical, map.PhysicalText.Count, false);
            if (following.TryGetValue(inclusion, out int after))
            {
                ref var later = ref lines[after - 1];
                if (later.First == physical) (later.First, later.GoesOn) = (physical + 1, true);
                lines[r - 1].Last = later.First - 1;
            }
            following[inclusion] = r;
        }
        return lines;
    }

    /// <summary>Keep <paramref name="open"/> the PERFORMs that may be open after token <paramref name="i"/> (every one that is, and
    /// perhaps one that names a procedure through a qualified name), and whether a declarative portion is.</summary>
    private void Follow(IList<IToken> tokens, int i, List<Open> open)
    {
        var t = tokens[i];
        if (t.Channel != TokenConstants.DefaultChannel) return;
        if (t.Type == CobolLexer.PERFORM)
        {
            var following = tokens.Skip(i + 1).Where(n => n.Channel == TokenConstants.DefaultChannel).Take(2).ToList();
            bool namesProcedure = following is [{ Type: CobolLexer.IDENTIFIER or CobolLexer.INTEGERLIT }, { Type: not (CobolLexer.TIMES or CobolLexer.OF
                or CobolLexer.IN or CobolLexer.LPAREN) }];
            if (!namesProcedure) open.Add(new Open(t.Line));
        }
        else if (t.Type == CobolLexer.END_PERFORM && open.Count > 0) open.RemoveAt(open.Count - 1);
        else if (t.Type == CobolLexer.DECLARATIVES) _inDeclaratives = !_inDeclaratives;   // DECLARATIVES, then END DECLARATIVES
        else if (IsHandlerWord(t))
            foreach (var p in open)
                for (; p.Unread <= t.Line; p.Unread++)
                    if (FixedAt(p.Unread) is { } isFixed) p.Formats.Add(isFixed);
    }

    private static bool IsHandlerWord(IToken t) => t.Type is CobolLexer.WHEN or CobolLexer.FINALLY;

    /// <summary>Whether 1-based <paramref name="physical"/> line of <paramref name="map"/>'s text, which resultant line
    /// <paramref name="r"/> stands for, may hold the phrase: it is in the text, one of the PERFORMs open before it was in the other
    /// format before a WHEN or FINALLY phrase, and read in that format the line has an END_PERFORM token, one that the format
    /// in force does not show to be a comment, a literal or text that a COPY statement used up.</summary>
    private bool MayClose(ReferenceFormatMap map, int physical, int r, List<Open> open)
    {
        if (physical > map.PhysicalText.Count || processed.Lines[r - 1].Omitted) return false;
        bool inForce = map.IsFixedAt(physical);
        if (!open.Any(p => p.Formats.Contains(!inForce))) return false;
        string line = map.PhysicalText[physical - 1];
        var found = PhrasesOf(line, !inForce);
        if (found.Count == 0) return false;
        var read = PhrasesOf(line, inForce);
        bool inTheText = PhrasesOf(_resultantLines[r - 1], fixedForm: false).Count > 0;
        return found.Any(at => read.Contains(at) ? inTheText : !IsNoProgramText(line, inForce, at));
    }

    /// <summary>Whether the text that resultant line <paramref name="r"/> stands for was read in fixed form; null when it has no map.</summary>
    private bool? FixedAt(int r) =>
        formats.TryGetValue(inclusionAt(r), out var map) ? map.IsFixedAt(processed.Lines[r - 1].Origin.Line) : null;

    /// <summary>Parse the text before 1-based <paramref name="physical"/> line of <paramref name="map"/>'s text, that line read in the format
    /// that is not in force there, and the phrases that close what is still open, at most <paramref name="mayBeOpen"/> PERFORMs.
    /// Found: the line closes an exception-checking PERFORM that saved the other format. Readable: the text before the line has no
    /// syntax error, so a later line may still be the phrase.</summary>
    private (LocatedEndPerform? Found, bool Readable) ReadThrough(ReferenceFormatMap map, int physical, int r, bool joined, int mayBeOpen)
    {
        bool other = !map.IsFixedAt(physical);
        var lines = _resultantLines[..(r - 1)].ToList();
        if (joined)
        {
            // The part of the resultant line that comes from the physical lines before this one.
            int cut = _resultantLines[r - 1].Length;
            foreach (var span in processed.Lines[r - 1].Spans)
                if (span.Origin.Line >= physical) { cut = Math.Min(cut, span.ResultColumn); break; }
            lines.Add(_resultantLines[r - 1][..cut]);
        }
        lines.Add(ProgramTextOf(map.PhysicalText[physical - 1], other).Text);
        int at = lines.Count;   // the 1-based line of the candidate in the text parsed; the closers stand on the next one
        string text = string.Join('\n', lines) + "\n", end = _inDeclaratives ? ".\nEND DECLARATIVES." : ".";
        for (int closers = mayBeOpen; ;)
        {
            var (_, offender, tree) = GroupParse.ParseCopyOf(Lex(text + string.Concat(Enumerable.Repeat(Closer, closers)) + end).GetTokens(),
                retypes, edition, words, sourcePath, areas);
            if (offender is { } o && o.Line <= at && o.Type != TokenConstants.EOF) return (null, o.Line == at);
            if (offender is { Type: not TokenConstants.EOF } extra && extra.Line == at + 1 && extra.Column / Closer.Length < closers)
            {
                closers = extra.Column / Closer.Length;   // the phrase that closes nothing
                continue;
            }
            bool closes = Trees.FindAllRuleNodes(tree, CobolParserCore.RULE_performStatement).Cast<CobolParserCore.PerformStatementContext>()
                .Any(p => PerformFormat.IsFormat3(p) && ExceptionPerformDirectiveScope.EndPerformOf(p)?.Line == at
                    && p.statementBlock()?.Stop is { } imperative1End && FixedAt(imperative1End.Line) == other);
            return (closes ? new LocatedEndPerform(tree, at, r, physical) : null, true);
        }
    }

    /// <summary>The token stream of <paramref name="text"/> as the parse of the pass reads it.</summary>
    private CommonTokenStream Lex(string text)
    {
        var tokens = CobolTokenStream.Prepare(text, edition, retypes, () => new SyntaxErrorFlag(), CobolTokenStream.NoDebuggingLines,
            rewriteZero: true, CobolTokenStream.Retype.WholeText).Tokens;
        tokens.Fill();
        return tokens;
    }

    /// <summary>Where each END_PERFORM token of <paramref name="line"/> begins, the line read alone in the given form.</summary>
    private List<int> PhrasesOf(string line, bool fixedForm)
    {
        var (text, start) = ProgramTextOf(line, fixedForm);
        var found = new List<int>();
        if (text.Length == 0) return found;
        var lexer = CobolTokenStream.Lexer(text, retypes, edition, new SyntaxErrorFlag());
        for (var t = lexer.NextToken(); t.Type != TokenConstants.EOF; t = lexer.NextToken())
            if (t.Type == CobolLexer.END_PERFORM) found.Add(start + t.StartIndex);
        return found;
    }

    /// <summary>The program text of <paramref name="line"/> before an inline comment, and the index it begins at. A fixed-form line
    /// with another indicator than a space begins no phrase.</summary>
    private static (string Text, int Start) ProgramTextOf(string line, bool fixedForm)
    {
        int start = 0;
        if (fixedForm)
        {
            var read = new FixedFormLine(line);
            if (!read.HasProgramText || read.Indicator.Value != ' ') return ("", 0);
            (line, start) = (read.ProgramText, read.ProgramTextIndex);
        }
        return (line[..CobolSourceText.InlineCommentAt(line)], start);
    }

    /// <summary>Whether the given form reads the character at <paramref name="at"/> of <paramref name="line"/> as part of a comment, of
    /// a closed literal or of what stands past margin R.</summary>
    private static bool IsNoProgramText(string line, bool fixedForm, int at)
    {
        if (fixedForm)
        {
            var read = new FixedFormLine(line);
            if (read.Indicator.Value is '*' or '/' || at >= read.MarginRIndex) return true;
            if (!read.HasProgramText || at < read.ProgramTextIndex) return false;
            at -= read.ProgramTextIndex;
            line = read.ProgramText;
        }
        if (at >= CobolSourceText.InlineCommentAt(line)) return true;
        for (int i = 0; i <= at; i++)
        {
            if (!CobolSourceText.IsQuotationSymbol(line[i])) continue;
            int end = CobolSourceText.LiteralEnd(line, i);
            if (at < end) return CobolSourceText.ClosingDelimiterAt(line, i + 1, line[i]) < line.Length;
            i = end - 1;
        }
        return false;
    }
}
