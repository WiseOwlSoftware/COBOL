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
/// <para><b>What is known.</b> Everything BEFORE the first misread line was read rightly, and the scope terminators bracket the
/// statements of that text (<see cref="OpenStatements"/>). While an exception-checking PERFORM is open that saved another format than
/// the one in force, each physical line that the two formats read differently is read in the saved one, by the areas that format gives
/// the line and by nothing else of it (<see cref="ReadInTheOtherFormat"/>). A line that closes the PERFORM so is its phrase. A line that
/// both formats read alike needs no second reading: the tokens of the pass hold its END-PERFORM.</para>
/// <para><b>A line with two readings.</b> The format in force may read the word as a remark (a comment, text past margin R, text of a
/// literal, a word of a COPY statement), and then the line is a whole line of the handler too. The remark is the first reading: the lines
/// are passed over, and the fact that there were some is told (<see cref="Found.HasRemark"/>). The phrase is the second, for a source that has
/// no legal text in the first: then the phrase is the last such line before the first line the pass refused, or before the end of a
/// sentence that leaves a PERFORM without its END-PERFORM, for what follows the phrase is text of the other format.</para>
/// <para>The text after the line found was read in the wrong format and nothing of it is used: the next pass reads it. A phrase that
/// a REPLACING phrase or a REPLACE statement writes is found only when the format in force reads the text it replaces.</para>
/// </summary>
internal sealed class EndPerformLocator(IList<IToken> tokens, TokenRetypes retypes, MappedText processed,
    IReadOnlyDictionary<int, ReferenceFormatMap> formats, Func<int, int> inclusionAt, EditionInfo edition,
    DiagnosticBag diagnostics, bool remarksArePhrases)
{
    /// <summary>The implicit ops, in boundary order (<see cref="ExceptionPerformDirectiveScope.ImplicitOps"/>), of the exception-checking
    /// PERFORMs closed by the first phrase misread, or by the end of the text when none is.</summary>
    /// <param name="Misread">Whether a phrase was misread.</param>
    /// <param name="HasRemark">Whether a line that the format in force reads as a remark is a phrase in the other format.</param>
    public readonly record struct Found(IReadOnlyList<DirectiveStackOp> Ops, bool Misread, bool HasRemark);

    /// <summary>An implicit op and the index of the token it stands before.</summary>
    private readonly record struct PlacedOp(int At, DirectiveStackOp Op);

    private readonly OpenStatements _statements = new();
    private readonly List<PlacedOp> _ops = [];
    private int _next;                  // the token to follow
    private List<PlacedOp>? _remark;    // the ops through the phrase of the sentence that was read as a remark
    private bool _hasRemark;

    /// <summary>The physical lines, by file, that the pass reported an error at.</summary>
    private readonly HashSet<SourceOrigin> _refusedLines = [.. diagnostics.Diagnostics
        .Where(d => d is { IsError: true, Location: not null }).Select(d => new SourceOrigin(d.Location!.Value.FileName, d.Location.Value.Line + 1))];

    /// <summary>How many lines were read a second time, in the other format.</summary>
    public int LinesReadAgain { get; private set; }

    /// <summary>Read the tokens of the pass.</summary>
    public Found Read()
    {
        bool misread = formats.Values.Any(f => f.DirectiveLines.Count > 0)   // else each text is in one format throughout
            ? ReadLines() : FollowTo(int.MaxValue, 0);
        return new([.. (misread ? _remark ?? _ops : _ops).OrderBy(o => o.At).Select(o => o.Op)], misread, _hasRemark);
    }

    private bool ReadLines()
    {
        (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[]? physicalLines = null;
        for (int r = 1; r <= processed.Lines.Length; r++)
        {
            var line = processed.Lines[r - 1];
            // The line's own text, then each physical line joined to it: each is asked before its text is followed, for the tokens
            // it gave are those of the wrong format.
            if (HasHandler && !line.Omitted)
            {
                var (map, first, last, goesOn) = (physicalLines ??= PhysicalLines())[r - 1];
                if (!goesOn && first <= last && IsPhrase(map!, first, r)) return true;
            }
            int joinedAt = int.MaxValue;
            foreach (var span in line.Spans)
                if (span.Origin.Line != line.Origin.Line) { joinedAt = span.ResultColumn; break; }
            if (FollowTo(r, joinedAt)) return true;
            if (HasHandler && !line.Omitted)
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
    /// reads as a remark is kept as such.</summary>
    private bool IsPhrase(ReferenceFormatMap map, int physical, int r)
    {
        if (physical > map.PhysicalText.Count) return false;
        bool inForce = map.IsFixedAt(physical);
        if (!_statements.Holders.Any(h => h.Imperative1End > 0 && FixedAt(h.Imperative1End) == !inForce)) return false;
        string line = map.PhysicalText[physical - 1];
        var areas = new FixedFormLine(line);
        if (line.AsSpan(0, areas.ProgramTextAreaIndex).IsWhiteSpace() && areas.BeyondMarginR.IsWhiteSpace()) return false;

        if (ReadInTheOtherFormat(line, areas, inForce) is not { } phrase) return false;
        var (closed, at) = phrase;
        var pop = new PlacedOp(_next, new DirectiveStackOp(r, DirectiveStackKind.Pop, null) { PhysicalLine = physical });
        var phrases = PhrasesOf(line, areas, inForce);
        bool isText = phrases.Contains(at) ? AreRead(r, physical, phrases.Count) : !IsRemark(line, areas, inForce, at);
        if (!isText && !IsRefused(r, physical))
        {
            _hasRemark = true;
            if (remarksArePhrases) _remark = [.. _ops, PushOf(closed), pop];
            return false;
        }
        _remark = null;
        _ops.AddRange([PushOf(closed), pop]);
        return true;
    }

    /// <summary>Read <paramref name="line"/> in the format that is not in force, after the statements open: the first exception-checking
    /// PERFORM that an END-PERFORM of the line closes, when that is one that saved this format, and the index of the word in the
    /// line.</summary>
    private (OpenStatements.Holder Closed, int At)? ReadInTheOtherFormat(string line, FixedFormLine areas, bool inForce)
    {
        LinesReadAgain++;
        var (read, start) = TokensOf(line, areas, !inForce);
        if (!read.Any(t => t.Type == CobolLexer.END_PERFORM)) return null;
        var statements = new OpenStatements(_statements);
        for (int i = 0; i < read.Count; i++)
            if (statements.Follow(read, i) is { Imperative1End: > 0 } closed && _statements.Holders.Contains(closed))
                return FixedAt(closed.Imperative1End) == !inForce ? (closed, start + read[i].StartIndex) : null;
        return null;
    }

    /// <summary>Whether the pass's tokens of resultant line <paramref name="r"/> hold all <paramref name="count"/> END-PERFORMs of physical
    /// line <paramref name="physical"/>, and a COPY or a REPLACE statement none.</summary>
    private bool AreRead(int r, int physical, int count)
    {
        for (int i = _next; i < tokens.Count && tokens[i].Line <= r; i++)
            if (tokens[i].Type == CobolLexer.END_PERFORM && processed.Lines[r - 1].PointAt(tokens[i].Column).Origin.Line == physical) count--;
        return count <= 0;
    }

    /// <summary>The tokens of <paramref name="line"/> read alone in the given form, before an inline comment, and the index in the line
    /// its text begins at. A compiler directive has none, nor a fixed-form line with another indicator than a space: neither begins
    /// a phrase.</summary>
    private (List<IToken> Tokens, int Start) TokensOf(string line, FixedFormLine areas, bool fixedForm)
    {
        int start = 0;
        if (fixedForm)
        {
            if (!areas.HasProgramText || areas.Indicator.Value != ' ') return ([], 0);
            (line, start) = (areas.ProgramText, areas.ProgramTextIndex);
        }
        if (IsDirective(line)) return ([], 0);
        var lexer = CobolTokenStream.Lexer(line[..CobolSourceText.InlineCommentAt(line)], retypes, edition, new SyntaxErrorFlag());
        var read = new List<IToken>();
        for (var t = lexer.NextToken(); t.Type != TokenConstants.EOF; t = lexer.NextToken()) read.Add(t);
        return (read, start);
    }

    /// <summary>Where the END-PERFORMs of <paramref name="line"/> begin, read alone in the given form.</summary>
    private List<int> PhrasesOf(string line, FixedFormLine areas, bool fixedForm)
    {
        var (read, start) = TokensOf(line, areas, fixedForm);
        return [.. read.Where(t => t.Type == CobolLexer.END_PERFORM).Select(t => start + t.StartIndex)];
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
    /// that was read in another format than its PERFORM saved, or shows that a remark was one, at which it stops.</summary>
    private bool FollowTo(int r, int column)
    {
        for (; _next < tokens.Count && (tokens[_next].Line < r || tokens[_next].Line == r && tokens[_next].Column < column); _next++)
        {
            var t = tokens[_next];
            if (_statements.Follow(tokens, _next) is { Imperative1End: > 0 } closed)
            {
                int at = processed.Lines[t.Line - 1].PointAt(t.Column).Origin.Line;
                bool misread = FixedAt(closed.Imperative1End) is { } saved
                    && formats.TryGetValue(inclusionAt(t.Line), out var map) && map.IsFixedAt(at) != saved;
                var pop = new DirectiveStackOp(t.Line, DirectiveStackKind.Pop, null);
                _ops.AddRange([PushOf(closed), new PlacedOp(_next, misread ? pop with { PhysicalLine = at } : pop)]);
                if (misread)
                {
                    _remark = null;
                    return true;
                }
            }
            if (_remark is null) continue;
            if (_statements.Unmatched || IsRefused(t.Line, processed.Lines[t.Line - 1].PointAt(t.Column).Origin.Line)) return true;
            if (t.Type == CobolLexer.DOT) _remark = null;   // the sentence is whole as it was read
        }
        return false;
    }

    /// <summary>Whether the pass reported an error at physical line <paramref name="physical"/>, which resultant line <paramref name="r"/> stands
    /// for.</summary>
    private bool IsRefused(int r, int physical) => _refusedLines.Contains(processed.Lines[r - 1].Origin with { Line = physical });

    private static PlacedOp PushOf(OpenStatements.Holder p) =>
        new(p.HandlerAt, new DirectiveStackOp(p.Imperative1End, DirectiveStackKind.Push, null));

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
