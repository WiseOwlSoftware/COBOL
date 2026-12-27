// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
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
/// <para><b>What is known.</b> Everything before the first misread line was read rightly, and the scope terminators bracket the
/// statements of that text (<see cref="OpenStatements"/>). While an exception-checking PERFORM is open that saved another format than
/// the one in force, each physical line that the two formats read differently is read in the saved one, by the areas that format gives
/// the line and by nothing else of it (<see cref="ReadInTheOtherFormat"/>). A line that closes the PERFORM so is its phrase. A line that
/// both formats read alike needs no second reading: the tokens of the pass hold its END-PERFORM.</para>
/// <para><b>A word that a replacing action writes.</b> The phrase is what the source says after text manipulation (§2023:7.2.1), so the
/// line is asked as the REPLACING phrase and the REPLACE statements in force there leave it (<see cref="ReplacementsInForce"/>), with as
/// much of the lines after it as one of their operands can compare.</para>
/// <para><b>A line with two readings.</b> The format in force may read the word as one of another statement or as a remark (a comment,
/// text past margin R, text of a literal, a word of a COPY statement), and then the line is a whole line of the handler too. It is read so,
/// and the other reading, with the line as the phrase, is kept (<see cref="Found.Others"/>) for a source that has no legal text in this
/// one. Only the text after the line can show that, and only while the statements the line stands in are open: a sentence that ends
/// whole settles the lines before its period, unless a directive or an error between them leaves a trace beyond it.</para>
/// <para>The text after the line found was read in the wrong format and nothing of it is used: the next pass reads it.</para>
/// </summary>
internal sealed class EndPerformLocator(IList<IToken> tokens, TokenRetypes retypes, MappedText processed,
    ConditionalCompilationResult manipulated, EditionInfo edition, DiagnosticBag diagnostics, IReadOnlyList<IToken> offenders)
{
    /// <summary>The implicit ops, in boundary order (<see cref="ExceptionPerformDirectiveScope.ImplicitOps"/>), of the exception-checking
    /// PERFORMs closed by the first phrase misread, or by the end of the text when none is.</summary>
    /// <param name="Ops">The implicit PUSH and POP operations of those PERFORMs.</param>
    /// <param name="Misread">Whether a phrase was misread.</param>
    /// <param name="Others">The other readings of the text: for each line with two readings that the text before the first failure left
    /// open, in text order, the ops through it as the phrase.</param>
    /// <param name="Failed">Whether the text went wrong after such a line and before the phrase misread.</param>
    public readonly record struct Found(IReadOnlyList<DirectiveStackOp> Ops, bool Misread, IReadOnlyList<IReadOnlyList<DirectiveStackOp>> Others,
        bool Failed);

    /// <summary>An implicit op and the index of the token it stands before.</summary>
    private readonly record struct PlacedOp(int At, DirectiveStackOp Op);

    private readonly OpenStatements _statements = new();
    private readonly List<PlacedOp> _ops = [];
    private int _next;                  // the token to follow
    private readonly List<List<PlacedOp>> _others = [];   // the ops of each other reading; the last is the POP of its line
    private bool _failed;
    private readonly HashSet<IToken> _offenders = [.. offenders];
    private (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[]? _physicalLines;
    private int[]? _unsettling;

    /// <summary>The physical lines, by file, that the pass reported an error at.</summary>
    private readonly HashSet<SourceOrigin> _refusedLines = [.. diagnostics.Diagnostics
        .Where(d => d is { IsError: true, Location: not null }).Select(d => new SourceOrigin(d.Location!.Value.FileName, d.Location.Value.Line + 1))];

    /// <summary>How many lines were read a second time, in the other format.</summary>
    public int LinesReadAgain { get; private set; }

    /// <summary>Read the tokens of the pass.</summary>
    public Found Read()
    {
        bool misread = manipulated.InclusionFormats.Values.Any(f => f.DirectiveLines.Count > 0)   // else each text is in one format throughout
            ? ReadLines() : FollowTo(int.MaxValue, 0);
        return new(InOrder(_ops), misread, [.. _others.Select(InOrder)], _failed);
    }

    private static IReadOnlyList<DirectiveStackOp> InOrder(List<PlacedOp> ops) => [.. ops.OrderBy(o => o.At).Select(o => o.Op)];

    private bool ReadLines()
    {
        for (int r = 1; r <= processed.Lines.Length; r++)
        {
            var line = processed.Lines[r - 1];
            // The line's own text, then each physical line joined to it: each is asked before its text is followed, for the tokens
            // it gave are those of the wrong format.
            if (HasHandler && !line.Omitted)
            {
                var (map, first, last, goesOn) = PhysicalLines()[r - 1];
                if (!goesOn && first <= last && IsPhrase(map!, first, r)) return true;
            }
            int joinedAt = int.MaxValue;
            foreach (var span in line.Spans)
                if (span.Origin.Line != line.Origin.Line) { joinedAt = span.ResultColumn; break; }
            if (FollowTo(r, joinedAt)) return true;
            if (HasHandler && !line.Omitted)
            {
                var (map, first, last, goesOn) = PhysicalLines()[r - 1];
                for (int joined = goesOn ? first : first + 1; joined <= last; joined++)
                {
                    foreach (var span in line.Spans)
                        if (span.Origin.Line == joined)
                        {
                            if (FollowTo(r, span.ResultColumn)) return true;
                            break;
                        }
                    if (IsPhrase(map!, joined, r)) return true;
                }
            }
            if (FollowTo(r + 1, 0)) return true;
        }
        return FollowTo(int.MaxValue, 0);
    }

    /// <summary>Whether an exception-checking PERFORM is open after its imperative-statement-1.</summary>
    private bool HasHandler => _statements.Holders.Any(h => h.Imperative1End > 0);

    /// <summary>Whether 1-based <paramref name="physical"/> line of <paramref name="map"/>'s text, which resultant line <paramref name="r"/>
    /// stands for, is the phrase of an open PERFORM that saved the format that is not in force there. One that the format in force
    /// reads as a whole line too is none in this reading.</summary>
    private bool IsPhrase(ReferenceFormatMap map, int physical, int r)
    {
        if (physical > map.PhysicalText.Count) return false;
        bool inForce = map.IsFixedAt(physical);
        if (!_statements.Holders.Any(h => h.Imperative1End > 0 && FixedAt(h.Imperative1End) == !inForce)) return false;
        string line = map.PhysicalText[physical - 1];
        var areas = new FixedFormLine(line);
        int inclusion = manipulated.InclusionAt(r);
        var origin = processed.Lines[r - 1].Origin with { Line = physical };
        int longest = manipulated.Replacements.LongestOperand(inclusion, r, origin);
        if (longest <= 1 && line.AsSpan(0, areas.ProgramTextAreaIndex).IsWhiteSpace() && areas.BeyondMarginR.IsWhiteSpace()) return false;

        // The line in the other format, and of the lines after it as much as an operand of a replacing action can compare with it.
        var (texts, origins) = (new List<string>(), new List<LineOrigin>());
        for (int l = physical, words = 0; l <= map.PhysicalText.Count && (l == physical || words < longest); l++)
        {
            var (read, start) = ProgramTextOf(map.PhysicalText[l - 1], !inForce);
            if (l == physical && read.Length == 0) return false;
            texts.Add(read);
            origins.Add(new LineOrigin(new SourceOrigin("", l), start));
            if (longest > 1) words += TextWordScanner.MatchWords(read, directiveLines: true).Count;
        }
        var written = new MappedText(string.Join('\n', texts), [.. origins]);
        if (longest > 0) written = manipulated.Replacements.After(written, inclusion, r, origin);
        if (ReadInTheOtherFormat(written, physical, inForce) is not { } phrase) return false;
        var (closed, at) = phrase;
        var pop = new PlacedOp(_next, new DirectiveStackOp(r, DirectiveStackKind.Pop, null) { PhysicalLine = physical });
        if (BeginsAWord(line, inForce, at) || IsRemark(line, areas, inForce, at))
        {
            if (!_failed) _others.Add([.. _ops, PushOf(closed), pop]);
            return false;
        }
        _ops.AddRange([PushOf(closed), pop]);
        return true;
    }

    /// <summary>Follow <paramref name="text"/>, the text of physical line <paramref name="physical"/> on in the format that is not in
    /// force, after the statements open: the first exception-checking PERFORM that an END-PERFORM of the line closes, when that is one
    /// that saved this format, and where in the line the word, or the text a replacing action writes it for, begins.</summary>
    private (OpenStatements.Holder Closed, int At)? ReadInTheOtherFormat(MappedText text, int physical, bool inForce)
    {
        LinesReadAgain++;
        var read = TokensOf(text.Text);
        if (!read.Any(t => t.Type == CobolLexer.END_PERFORM)) return null;
        var statements = new OpenStatements(_statements);
        for (int i = 0; i < read.Count; i++)
        {
            var at = text.Lines[read[i].Line - 1].PointAt(read[i].Column);
            if (at.Origin.Line != physical) return null;
            if (statements.Follow(read, i) is { Imperative1End: > 0 } closed && _statements.Holders.Contains(closed))
                return FixedAt(closed.Imperative1End) == !inForce ? (closed, at.SourceColumn) : null;
        }
        return null;
    }

    /// <summary>The program text of <paramref name="line"/> in the given form, before an inline comment, and the index in the line it begins
    /// at. A compiler directive has none, nor a fixed-form line with another indicator than a space: neither begins a phrase.</summary>
    private static (string Text, int Start) ProgramTextOf(string line, bool fixedForm)
    {
        int start = 0;
        if (fixedForm)
        {
            var areas = new FixedFormLine(line);
            if (!areas.HasProgramText || areas.Indicator.Value != ' ') return ("", 0);
            (line, start) = (areas.ProgramText, areas.ProgramTextIndex);
        }
        return IsDirective(line) ? ("", 0) : (line[..CobolSourceText.InlineCommentAt(line)], start);
    }

    private List<IToken> TokensOf(string text)
    {
        var lexer = CobolTokenStream.Lexer(text, retypes, edition, new SyntaxErrorFlag());
        var read = new List<IToken>();
        for (var t = lexer.NextToken(); t.Type != TokenConstants.EOF; t = lexer.NextToken()) read.Add(t);
        return read;
    }

    /// <summary>Whether a word begins at <paramref name="at"/> of <paramref name="line"/>, read alone in the given form.</summary>
    private bool BeginsAWord(string line, bool fixedForm, int at)
    {
        var (text, start) = ProgramTextOf(line, fixedForm);
        return TokensOf(text).Any(t => start + t.StartIndex == at);
    }

    private static bool IsDirective(string text) =>
        text.AsSpan().TrimStart(CobolSpace.Separators).StartsWith(">>", StringComparison.Ordinal);

    /// <summary>Whether the given form reads the word at <paramref name="at"/> of <paramref name="line"/> as text that is no word of a
    /// statement, in a line that may be right: of a comment or a debugging line, of a continued line, of a directive, of a literal, or
    /// past margin R. A quotation symbol that a free-form line does not match opens no literal that may be right.</summary>
    private static bool IsRemark(string line, FixedFormLine areas, bool fixedForm, int at)
    {
        if (fixedForm)
        {
            if (at < areas.ProgramTextIndex) return false;
            if (at >= areas.MarginRIndex || areas.Indicator.Value is '*' or '/' or 'D' or 'd' or FixedFormLine.ContinuationIndicator) return true;
            (line, at) = (areas.ProgramText, at - areas.ProgramTextIndex);
        }
        if (IsDirective(line) || at >= CobolSourceText.InlineCommentAt(line)) return true;
        for (int i = 0; i < at; i++)
        {
            if (!CobolSourceText.IsQuotationSymbol(line[i])) continue;
            int end = CobolSourceText.LiteralEnd(line, i);
            if (at < end) return fixedForm || CobolSourceText.ClosingDelimiterAt(line, i + 1, line[i]) < line.Length;
            i = end - 1;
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
            if (_statements.Follow(tokens, _next) is { Imperative1End: > 0 } closed)
            {
                int at = processed.Lines[t.Line - 1].PointAt(t.Column).Origin.Line;
                bool misread = FixedAt(closed.Imperative1End) is { } saved
                    && manipulated.InclusionFormats.TryGetValue(manipulated.InclusionAt(t.Line), out var map) && map.IsFixedAt(at) != saved;
                var pop = new DirectiveStackOp(t.Line, DirectiveStackKind.Pop, null);
                _ops.AddRange([PushOf(closed), new PlacedOp(_next, misread ? pop with { PhysicalLine = at } : pop)]);
                if (misread) return true;
            }
            if (_others.Count == 0 || _failed) continue;
            if (_statements.Unmatched || IsOffending(t)) _failed = true;
            else if (t.Type == CobolLexer.DOT) _others.RemoveAll(o => Unsettling[t.Line] == Unsettling[o[^1].Op.Line - 1]);
        }
        return false;
    }

    /// <summary>Whether the parse failed at <paramref name="t"/>, the last token followed. That a PERFORM has no END-PERFORM is reported at
    /// its first word, and known where <see cref="OpenStatements.Unmatched"/> says it.</summary>
    private bool IsOffending(IToken t) => _offenders.Contains(t) && !_statements.OpensPerform;

    /// <summary>For each 1-based resultant line, how many physical lines through it hold a directive the format answers to or an error:
    /// what a sentence that ends whole does not settle, because its effect may show after the sentence.</summary>
    private int[] Unsettling
    {
        get
        {
            if (_unsettling is not null) return _unsettling;
            _unsettling = new int[processed.Lines.Length + 1];
            for (int r = 1; r < _unsettling.Length; r++)
            {
                var (map, first, last, _) = PhysicalLines()[r - 1];
                _unsettling[r] = _unsettling[r - 1];
                for (int physical = first; physical <= last; physical++)
                    if (map!.HoldsDirectiveAt(physical) || _refusedLines.Contains(processed.Lines[r - 1].Origin with { Line = physical }))
                        _unsettling[r]++;
            }
            return _unsettling;
        }
    }

    private static PlacedOp PushOf(OpenStatements.Holder p) =>
        new(p.HandlerAt, new DirectiveStackOp(p.Imperative1End, DirectiveStackKind.Push, null));

    /// <summary>Whether the text that resultant line <paramref name="r"/> stands for was read in fixed form; null when it has no map.</summary>
    private bool? FixedAt(int r) =>
        manipulated.InclusionFormats.TryGetValue(manipulated.InclusionAt(r), out var map) ? map.IsFixedAt(processed.Lines[r - 1].Origin.Line) : null;

    /// <summary>The physical lines each resultant line stands for, first to last, and the map of their text: its own, and those up to
    /// the next resultant line of the same text (or the text's end), which were joined to it: a continuation, or a COPY
    /// statement over several lines. A resultant line that goes on with a physical line after a COPY statement in it stands only for
    /// those joined to it. None: last before first.</summary>
    private (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[] PhysicalLines()
    {
        if (_physicalLines is not null) return _physicalLines;
        var lines = new (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[processed.Lines.Length];
        var following = new Dictionary<int, int>();   // the resultant line after it of each text, a 1-based one
        for (int r = lines.Length; r >= 1; r--)
        {
            int inclusion = manipulated.InclusionAt(r), physical = processed.Lines[r - 1].Origin.Line;
            if (!manipulated.InclusionFormats.TryGetValue(inclusion, out var map)) { lines[r - 1] = (null, 1, 0, false); continue; }
            lines[r - 1] = (map, physical, map.PhysicalText.Count, false);
            if (following.TryGetValue(inclusion, out int after))
            {
                ref var later = ref lines[after - 1];
                if (later.First == physical) (later.First, later.GoesOn) = (physical + 1, true);
                lines[r - 1].Last = later.First - 1;
            }
            following[inclusion] = r;
        }
        return _physicalLines = lines;
    }
}
