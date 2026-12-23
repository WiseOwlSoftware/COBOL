// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// Finds the END-PERFORM of an exception-checking PERFORM that a pass of <see cref="ImplicitOpFixedPoint"/> read in the wrong
/// reference format, in one forward read of the pass's tokens.
/// <para><b>The staging that makes this necessary.</b> §2023:14.9.28.4 GR14 puts an implicit POP ALL "Immediately preceding the END
/// PERFORM phrase", so the phrase's line is read in the format saved at the end of imperative-statement-1. The reference format is
/// settled line by line before COPY and before any token exists (§2023:6.5), and only the statements can say which PERFORM a line
/// closes. A pass that does not know the POP yet therefore reads the phrase in the format the handler left in force, and its tokens may
/// not hold it at all. The tree of that pass cannot be asked: from the misread line on it is a tree of other text, and the parser's
/// recovery may leave the PERFORM itself out of it.</para>
/// <para><b>What is known.</b> Everything BEFORE the first misread line was read rightly, and the scope terminators bracket the
/// statements of that text: every inline PERFORM has its END-PERFORM (§2023:14.9.28.2 Formats 2 and 3), which closes the last one open.
/// So the read keeps the statements open (<see cref="Follow"/>), and at each line knows the PERFORM that an END-PERFORM there would
/// close. When that is an exception-checking PERFORM that saved another format than the one in force, its phrase is the first of:
/// an END-PERFORM the pass read; and a line in fixed form that, read in free form, has one that begins in the sequence number area or
/// the indicator area, where fixed form reads no word. A phrase that begins further right is the same word in both forms, so a literal, a
/// comment, an omitted line and the END-PERFORM of a nested PERFORM are never taken for it. The text after the line found was read in the
/// wrong format and nothing of it is used: the next pass reads it.</para>
/// <para>A phrase that a REPLACING phrase or a REPLACE statement writes is found only when the format in force reads the
/// text it replaces.</para>
/// </summary>
internal sealed class EndPerformLocator(IList<IToken> tokens, TokenRetypes retypes, MappedText processed,
    IReadOnlyDictionary<int, ReferenceFormatMap> formats, Func<int, int> inclusionAt, EditionInfo edition)
{
    /// <summary>A statement open whose WHEN phrases are its own: an EVALUATE, a SEARCH or an inline PERFORM.</summary>
    private sealed class Holder(int depth, bool isPerform)
    {
        /// <summary>Where it stands among the open statements.</summary>
        public int Depth => depth;

        public bool IsPerform => isPerform;

        /// <summary>Whether it is a PERFORM with a LOCATION phrase, which is exception-checking without a WHEN phrase.</summary>
        public bool HasLocation { get; init; }

        /// <summary>The line the imperative-statement-1 of an exception-checking PERFORM ends on; 0 until a WHEN or FINALLY phrase
        /// ends it.</summary>
        public int Imperative1End { get; set; }

        /// <summary>The place of its implicit PUSH ALL among the ops.</summary>
        public int Push { get; set; }
    }

    // The statements open that an explicit scope terminator closes, by grammar rule (one never closed stays until what holds it
    // ends), and those of them that hold WHEN phrases.
    private readonly List<int> _open = [];
    private readonly List<Holder> _holders = [];
    private readonly List<DirectiveStackOp?> _ops = [];   // a PUSH is null until its PERFORM is closed
    private int _next;       // the token to follow
    private IToken? _last;   // the last one followed

    /// <summary>How many lines were read a second time, in free form.</summary>
    public int LinesReadAgain { get; private set; }

    /// <summary>The implicit ops, in boundary order (<see cref="ExceptionPerformDirectiveScope.ImplicitOps"/>), of the exception-checking
    /// PERFORMs closed by the first phrase misread, or by the end of the text when none is; and whether one is.</summary>
    public (IReadOnlyList<DirectiveStackOp> Ops, bool Misread) Read()
    {
        bool misread = formats.Values.Any(f => f.DirectiveLines.Count > 0)   // else each text is in one format throughout
            ? ReadLines() : FollowTo(int.MaxValue, 0);
        return ([.. _ops.OfType<DirectiveStackOp>()], misread);
    }

    private bool ReadLines()
    {
        (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[]? physicalLines = null;
        for (int r = 1; r <= processed.Lines.Length; r++)
        {
            var line = processed.Lines[r - 1];
            // The line's own text, then each physical line joined to it. A joined line is asked before its text is followed, for the
            // tokens it gave are those of the wrong format.
            if (SavedFreeForm && !line.Omitted)
            {
                var (map, first, last, goesOn) = (physicalLines ??= PhysicalLines())[r - 1];
                if (!goesOn && first <= last && IsPhrase(map!, first, r)) return true;
            }
            int joinedAt = int.MaxValue;
            foreach (var span in line.Spans)
                if (span.Origin.Line != line.Origin.Line) { joinedAt = span.ResultColumn; break; }
            if (FollowTo(r, joinedAt)) return true;
            if (SavedFreeForm && !line.Omitted)
            {
                var (map, first, last, goesOn) = (physicalLines ??= PhysicalLines())[r - 1];
                for (int joined = goesOn ? first : first + 1; joined <= last; joined++)
                {
                    foreach (var span in line.Spans)
                        if (span.Origin.Line == joined)
                        {
                            if (FollowTo(r, span.ResultColumn)) return true;
                            break;
                        }
                    if (SavedFreeForm && IsPhrase(map!, joined, r)) return true;
                }
            }
            if (FollowTo(r + 1, 0)) return true;
        }
        return false;
    }

    /// <summary>The innermost inline PERFORM open: the one the next END-PERFORM closes.</summary>
    private Holder? Innermost => _holders.FindLast(h => h.IsPerform);

    /// <summary>Whether the next END-PERFORM closes a PERFORM that saved free form at the end of its imperative-statement-1.</summary>
    private bool SavedFreeForm => Innermost is { Imperative1End: > 0 } p && FixedAt(p.Imperative1End) == false;

    /// <summary>Whether 1-based <paramref name="physical"/> line of <paramref name="map"/>'s text, read in fixed form, is in free form the phrase
    /// of the innermost PERFORM: its END-PERFORM begins in the sequence number area or the indicator area.</summary>
    private bool IsPhrase(ReferenceFormatMap map, int physical, int r)
    {
        const int programTextArea = 7;   // the areas before it are the first seven character positions (§2023:6.3.1)
        if (physical > map.PhysicalText.Count || !map.IsFixedAt(physical)) return false;
        string line = map.PhysicalText[physical - 1];
        int start = 0;
        while (start < line.Length && line[start] == ' ') start++;
        if (start >= Math.Min(programTextArea, line.Length)) return false;
        LinesReadAgain++;
        var lexer = CobolTokenStream.Lexer(line[..CobolSourceText.InlineCommentAt(line)], retypes, edition, new SyntaxErrorFlag());
        for (var t = lexer.NextToken(); t.Type != TokenConstants.EOF && t.StartIndex < programTextArea; t = lexer.NextToken())
            if (t.Type == CobolLexer.END_PERFORM)
            {
                Close(Innermost!, new DirectiveStackOp(r, DirectiveStackKind.Pop, null) { PhysicalLine = physical });
                return true;
            }
        return false;
    }

    /// <summary>Follow the tokens before column <paramref name="column"/> of resultant line <paramref name="r"/>; true when one is a phrase
    /// that was read in another format than its PERFORM saved, at which it stops.</summary>
    private bool FollowTo(int r, int column)
    {
        for (; _next < tokens.Count && (tokens[_next].Line < r || tokens[_next].Line == r && tokens[_next].Column < column); _next++)
        {
            var t = tokens[_next];
            if (t.Channel != TokenConstants.DefaultChannel || t.Type == TokenConstants.EOF) continue;
            if (Follow(t)) return true;
            _last = t;
        }
        return false;
    }

    private bool Follow(IToken t)
    {
        if (t.Type == CobolLexer.DOT) CloseFrom(0);   // a separator period ends every statement open
        else if (t.Type == CobolLexer.WHEN) BeginHandler(_holders.LastOrDefault());
        else if (t.Type == CobolLexer.FINALLY) BeginHandler(Innermost);
        else if (t.Type == CobolLexer.END_PERFORM)
        {
            if (Innermost is not { } p) return false;
            if (p.HasLocation) BeginHandler(p);
            var pop = new DirectiveStackOp(t.Line, DirectiveStackKind.Pop, null);
            int at = processed.Lines[t.Line - 1].PointAt(t.Column).Origin.Line;
            bool misread = p.Imperative1End > 0 && FixedAt(p.Imperative1End) is { } saved
                && formats.TryGetValue(inclusionAt(t.Line), out var map) && map.IsFixedAt(at) != saved;
            Close(p, misread ? pop with { PhysicalLine = at } : pop);
            return misread;
        }
        else if (ParserGrammarFacts.ScopeTerminator(t.Type) is { } terminator)
        {
            int opened = _open.FindLastIndex(rule => terminator.Statements.Contains(CobolParserCore.ruleNames[rule]));
            if (opened >= 0) CloseFrom(opened);
        }
        else if (t.Type == CobolLexer.PERFORM)
        {
            if (_last?.Type != CobolLexer.EXIT && IsInline(_next + 1, out bool hasLocation))
            {
                _holders.Add(new Holder(_open.Count, isPerform: true) { HasLocation = hasLocation });
                _open.Add(CobolParserCore.RULE_performStatement);
            }
        }
        else if (ParserGrammarFacts.TerminatedStatementOpenedBy(t.Type) is { } statement)
        {
            if (t.Type is CobolLexer.EVALUATE or CobolLexer.SEARCH) _holders.Add(new Holder(_open.Count, isPerform: false));
            _open.Add(statement);
        }
        return false;
    }

    /// <summary>A WHEN, FINALLY or END-PERFORM phrase of <paramref name="p"/> begins. The first one ends imperative-statement-1, and the
    /// implicit PUSH ALL stands there.</summary>
    private void BeginHandler(Holder? p)
    {
        if (p is not { IsPerform: true, Imperative1End: 0 } || _last is null) return;
        p.Imperative1End = _last.Line;
        p.Push = _ops.Count;
        _ops.Add(null);
    }

    /// <summary>Close <paramref name="p"/> and the statements open in it; <paramref name="pop"/> is its implicit POP ALL when it is
    /// exception-checking.</summary>
    private void Close(Holder p, DirectiveStackOp pop)
    {
        if (p.Imperative1End > 0)
        {
            _ops[p.Push] = new DirectiveStackOp(p.Imperative1End, DirectiveStackKind.Push, null);
            _ops.Add(pop);
        }
        CloseFrom(p.Depth);
    }

    private void CloseFrom(int depth)
    {
        _open.RemoveRange(depth, _open.Count - depth);
        while (_holders.Count > 0 && _holders[^1].Depth >= depth) _holders.RemoveAt(_holders.Count - 1);
    }

    /// <summary>Whether the PERFORM before token <paramref name="i"/> is an inline one (§2023:14.9.28.2 Formats 2 and 3): a statement, a
    /// phrase of its own or an operand followed by TIMES comes next. An out-of-line PERFORM has a procedure-name there, and the
    /// operand of its TIMES phrase is a second one.</summary>
    private bool IsInline(int i, out bool hasLocation)
    {
        hasLocation = false;
        bool first = true, connected = true;   // connected: the next word goes on with the operand
        int depth = 0;
        for (; i < tokens.Count; i++)
        {
            var t = tokens[i];
            if (t.Channel != TokenConstants.DefaultChannel) continue;
            if (first)
            {
                if (t.Type == CobolLexer.WITH) continue;
                hasLocation = t.Type == CobolLexer.LOCATION && BeginsStatement(i + 1);
                if (hasLocation || t.Type is CobolLexer.UNTIL or CobolLexer.VARYING or CobolLexer.TEST or CobolLexer.FUNCTION
                    || ParserGrammarFacts.StatementOpeners.Contains(t.Type)) return true;
                first = false;
            }
            if (t.Text == "(") depth++;
            else if (t.Text == ")") depth--;
            else if (depth > 0) continue;
            else if (t.Type is CobolLexer.OF or CobolLexer.IN or CobolLexer.COLONCOLON) connected = true;
            else if (!connected) return t.Type == CobolLexer.TIMES;
            else connected = false;
        }
        return false;
    }

    private bool BeginsStatement(int i)
    {
        while (i < tokens.Count && tokens[i].Channel != TokenConstants.DefaultChannel) i++;
        return i < tokens.Count && ParserGrammarFacts.StatementOpeners.Contains(tokens[i].Type);
    }

    /// <summary>Whether the text that resultant line <paramref name="r"/> stands for was read in fixed form; null when it has no map.</summary>
    private bool? FixedAt(int r) =>
        formats.TryGetValue(inclusionAt(r), out var map) ? map.IsFixedAt(processed.Lines[r - 1].Origin.Line) : null;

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
}
