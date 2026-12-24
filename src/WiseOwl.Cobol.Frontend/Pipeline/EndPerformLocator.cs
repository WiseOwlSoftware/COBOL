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
/// Reads the tokens of one pass of <see cref="ImplicitOpFixedPoint"/> forward, once: which PERFORM each END-PERFORM closes, the first line
/// at which the text goes wrong, and the lines before it that are the END-PERFORM phrase of an exception-checking PERFORM when they are
/// read in the reference format that PERFORM saved.
/// <para><b>The staging that makes this necessary.</b> §2023:14.9.28.4 GR14 puts an implicit POP ALL "Immediately preceding the END
/// PERFORM phrase", so the phrase's line is read in the format saved at the end of imperative-statement-1. The reference format is
/// settled line by line before COPY and before any token exists (§2023:6.5), and only the statements can say which PERFORM a line
/// closes. A pass that does not know the POP yet therefore reads the phrase in the format the handler left in force, and its tokens may
/// not hold it at all. The tree of that pass cannot be asked: from the misread line on it is a tree of other text, and the parser's
/// recovery may leave the PERFORM itself out of it.</para>
/// <para><b>What is known.</b> Everything before the first misread line was read rightly, and the scope terminators bracket the
/// statements of that text (<see cref="OpenStatements"/>). While an exception-checking PERFORM is open that saved another format than
/// the one in force, each physical line that the two formats read differently is read in the saved one, by the areas that format gives
/// the line and by nothing else of it (<see cref="ReadInTheOtherFormat"/>). A line that closes the PERFORM so may be its phrase; whether
/// it is, only the text after it says, and the pass that takes the line as the phrase reads that text.</para>
/// <para><b>Where the text goes wrong</b> (<see cref="Reading.FailedAt"/>): a line the pass reported an error at, a sentence that leaves a
/// PERFORM without its END-PERFORM, and an END-PERFORM read in another format than its PERFORM saved, which GR14 leaves none
/// to be.</para>
/// </summary>
/// <param name="ranWith">The implicit ops the pass ran with.</param>
/// <param name="conceded">The last resultant line whose failures are passed over: those known to be the source's own, and those of the
/// text before the phrase the pass tries.</param>
/// <param name="trial">Whether the pass tries a phrase. One that does not passes over a failure no phrase before it could explain.</param>
internal sealed class EndPerformLocator(IList<IToken> tokens, TokenRetypes retypes, MappedText processed,
    ConditionalCompilationResult texts, EditionInfo edition, DiagnosticBag diagnostics, ImplicitFormatOps ranWith, int conceded, bool trial)
{
    /// <summary>What the tokens of the pass say.</summary>
    /// <param name="Ops">The implicit ops, in boundary order (<see cref="ExceptionPerformDirectiveScope.ImplicitOps"/>), of the
    /// exception-checking PERFORMs closed before the failure, or in the whole text when there is none.</param>
    /// <param name="FailedAt">The resultant line the text goes wrong at; null when it does not.</param>
    /// <param name="MayBePhrases">The lines that may be a phrase in the sentence that fails, through the failure, in text order.</param>
    /// <param name="WholeThrough">The resultant line of the last separator period before the failure: the sentences through it are
    /// whole as they were read.</param>
    /// <param name="PhrasesRead">The places of the END-PERFORMs that close the PERFORMs of <paramref name="Ops"/>.</param>
    /// <param name="PassedAMisreadPhrase">Whether an END-PERFORM read in another format than its PERFORM saved was passed over.</param>
    public readonly record struct Reading(IReadOnlyList<DirectiveStackOp> Ops, int? FailedAt, IReadOnlyList<Phrase> MayBePhrases,
        int WholeThrough, IReadOnlySet<PhrasePlace> PhrasesRead, bool PassedAMisreadPhrase);

    /// <summary>A physical line of one inclusion of a text.</summary>
    public readonly record struct PhrasePlace(int Inclusion, int Line);

    /// <summary>A line that may be the END-PERFORM phrase of a PERFORM.</summary>
    /// <param name="Place">The line.</param>
    /// <param name="At">The resultant line that stands for it.</param>
    /// <param name="SavedAt">The resultant line at whose end the PERFORM saved its format.</param>
    /// <param name="Ops">The implicit ops of the text through the phrase.</param>
    public sealed record Phrase(PhrasePlace Place, int At, int SavedAt, IReadOnlyList<DirectiveStackOp> Ops);

    /// <summary>An implicit op and the index of the token it stands before.</summary>
    private readonly record struct PlacedOp(int At, DirectiveStackOp Op);

    private readonly IReadOnlyDictionary<int, ReferenceFormatMap> _formats = texts.InclusionFormats;
    private readonly ReplacedWords _replaced = new(texts.ReplacingOperands, edition);
    private readonly Dictionary<string, bool> _mayBecomeEndPerform = new(CobolKeywords.Comparer);
    private readonly OpenStatements _statements = new();
    private readonly List<PlacedOp> _ops = [];
    private readonly HashSet<PhrasePlace> _phrasesRead = [];
    private readonly List<Phrase> _mayBePhrases = [];   // of the sentence that is open
    private int _next;                  // the token to follow
    private int? _failedAt;
    private int _wholeThrough;
    private bool _passedAMisreadPhrase, _metRefusal;

    private readonly RefusedLines _refused = new(diagnostics, texts);

    /// <summary>How many lines were read a second time, in the other format.</summary>
    public int LinesReadAgain { get; private set; }

    /// <summary>Read the tokens of the pass.</summary>
    public Reading Read()
    {
        if (_formats.Values.Any(f => f.DirectiveLines.Count > 0)) ReadLines();
        else FollowTo(int.MaxValue, 0);   // each text is in one format throughout
        return new(InOrder(_ops), _failedAt, _failedAt is null ? [] : _mayBePhrases, _wholeThrough, _phrasesRead, _passedAMisreadPhrase);
    }

    /// <summary>Follow the text line by line to its first failure. Each physical line is asked whether it may be a phrase before the
    /// tokens it gave are followed, for those are the tokens of the format in force.</summary>
    private void ReadLines()
    {
        (ReferenceFormatMap? Map, int First, int Last, bool GoesOn)[]? physicalLines = null;
        for (int r = 1; r <= processed.Lines.Length; r++)
        {
            var line = processed.Lines[r - 1];
            // The line's own text, then each physical line joined to it.
            if (HasHandler && !line.Omitted)
            {
                var (map, first, last, goesOn) = (physicalLines ??= PhysicalLines())[r - 1];
                if (!goesOn && first <= last) Ask(map!, first, r);
            }
            int joinedAt = int.MaxValue;
            foreach (var span in line.Spans)
                if (span.Origin.Line != line.Origin.Line) { joinedAt = span.ResultColumn; break; }
            if (FollowTo(r, joinedAt)) return;
            if (HasHandler && !line.Omitted)
            {
                var (map, first, last, goesOn) = (physicalLines ??= PhysicalLines())[r - 1];
                for (int joined = goesOn ? first : first + 1; joined <= last; joined++)
                {
                    foreach (var span in line.Spans)
                        if (span.Origin.Line == joined)
                        {
                            if (FollowTo(r, span.ResultColumn)) return;
                            break;
                        }
                    Ask(map!, joined, r);
                    if (IsRefused(line.Origin with { Line = joined }, r) && Fail(r)) return;
                }
            }
            if (FollowTo(r + 1, 0) || IsRefused(r) && Fail(r)) return;
        }
        // An error at a line that none of the text stands for is met where the text ends.
        if (!FollowTo(int.MaxValue, 0) && diagnostics.HasErrors && !_metRefusal) Fail(processed.Lines.Length + 1);
    }

    /// <summary>Whether an exception-checking PERFORM is open after its imperative-statement-1.</summary>
    private bool HasHandler => _statements.Holders.Any(h => h.Imperative1End > 0);

    /// <summary>The text goes wrong at resultant line <paramref name="r"/>: true when the reading ends there.</summary>
    private bool Fail(int r)
    {
        if (r <= conceded || !trial && _mayBePhrases.Count == 0) return false;
        _failedAt = r;
        return true;
    }

    /// <summary>Note 1-based <paramref name="physical"/> line of <paramref name="map"/>'s text, which resultant line <paramref name="r"/>
    /// stands for, when it may be the phrase of an open PERFORM that saved the format that is not in force there.</summary>
    private void Ask(ReferenceFormatMap map, int physical, int r)
    {
        if (physical > map.PhysicalText.Count) return;
        bool inForce = map.IsFixedAt(physical);
        if (!_statements.Holders.Any(h => h.Imperative1End > 0 && FixedAt(h.Imperative1End) == !inForce)) return;
        string line = map.PhysicalText[physical - 1];
        var areas = new FixedFormLine(line);
        // A line that both formats read alike needs no second reading: the tokens of the pass hold its END-PERFORM.
        if (line.AsSpan(0, areas.ProgramTextAreaIndex).IsWhiteSpace() && areas.BeyondMarginR.IsWhiteSpace()) return;
        if (ReadInTheOtherFormat(line, areas, inForce) is { } closed) MayBePhrase(closed, new(texts.InclusionAt(r), physical), r);
    }

    /// <summary>The line at <paramref name="place"/> may be the phrase of <paramref name="closed"/>.</summary>
    private void MayBePhrase(OpenStatements.Holder closed, PhrasePlace place, int r)
    {
        if (_mayBePhrases.Exists(p => p.Place == place && p.SavedAt == closed.Imperative1End)) return;
        var pop = new DirectiveStackOp(r, DirectiveStackKind.Pop, null) { PhysicalLine = place.Line };
        _mayBePhrases.Add(new(place, r, closed.Imperative1End, InOrder([.. _ops, PushOf(closed), new PlacedOp(_next, pop)])));
    }

    /// <summary>Read <paramref name="line"/> in the format that is not in force, after the statements open: the first exception-checking
    /// PERFORM that an END-PERFORM of the line closes, when that is one that saved this format.</summary>
    private OpenStatements.Holder? ReadInTheOtherFormat(string line, FixedFormLine areas, bool inForce)
    {
        LinesReadAgain++;
        var read = TokensOf(line, areas, !inForce);
        if (!read.Any(t => t.Type == CobolLexer.END_PERFORM)) return null;
        var statements = new OpenStatements(_statements);
        for (int i = 0; i < read.Count; i++)
            if (statements.Follow(read, i) is { Imperative1End: > 0 } closed && _statements.Holders.Contains(closed))
                return FixedAt(closed.Imperative1End) == !inForce ? closed : null;
        return null;
    }

    /// <summary>The tokens of <paramref name="line"/> read alone in the given form, before an inline comment. A compiler directive has
    /// none, nor a fixed-form line with another indicator than a space: neither begins a phrase. A word that a replacing action may
    /// make END-PERFORM of stands for one, for no replacing action has seen the line in this form.</summary>
    private List<IToken> TokensOf(string line, FixedFormLine areas, bool fixedForm)
    {
        if (fixedForm)
        {
            if (!areas.HasProgramText || areas.Indicator.Value != ' ') return [];
            line = areas.ProgramText;
        }
        if (line.AsSpan().TrimStart(CobolSpace.Separators).StartsWith(">>", StringComparison.Ordinal)) return [];
        var read = Lex(line[..CobolSourceText.InlineCommentAt(line)]);
        for (int i = 0; i < read.Count; i++)
            if (read[i].Type != CobolLexer.END_PERFORM && MayBecomeEndPerform(read[i].Text))
                read[i] = new CommonToken(read[i]) { Type = CobolLexer.END_PERFORM };
        return read;
    }

    private bool MayBecomeEndPerform(string word) =>
        _mayBecomeEndPerform.TryGetValue(word, out bool known) ? known
            : _mayBecomeEndPerform[word] = _replaced.MayBecome(word, to => Lex(to) is [{ Type: CobolLexer.END_PERFORM }]);

    private List<IToken> Lex(string text)
    {
        var lexer = CobolTokenStream.Lexer(text, retypes, edition, new SyntaxErrorFlag());
        var read = new List<IToken>();
        for (var t = lexer.NextToken(); t.Type != TokenConstants.EOF; t = lexer.NextToken()) read.Add(t);
        return read;
    }

    /// <summary>Follow the tokens before column <paramref name="column"/> of resultant line <paramref name="r"/>; true when the text goes
    /// wrong at one, at which it stops.</summary>
    private bool FollowTo(int r, int column)
    {
        for (; _next < tokens.Count && (tokens[_next].Line < r || tokens[_next].Line == r && tokens[_next].Column < column); _next++)
        {
            var t = tokens[_next];
            var closed = _statements.Follow(tokens, _next);
            if (_statements.Unmatched && diagnostics.HasErrors && Fail(t.Line)) return true;
            if (closed is { Imperative1End: > 0 } perform && Close(perform, t)) return true;
            if (t.Type != CobolLexer.DOT) continue;
            if (IsRefused(t.Line) && Fail(t.Line)) return true;
            _mayBePhrases.Clear();
            _wholeThrough = t.Line;
        }
        return false;
    }

    /// <summary><paramref name="end"/> closes <paramref name="perform"/>; true when the text goes wrong there, because its line was read in
    /// another format than the PERFORM saved and the pass did not run with a POP ALL before it. A line that closes several PERFORMs
    /// is read in the format of the last.</summary>
    private bool Close(OpenStatements.Holder perform, IToken end)
    {
        var place = new PhrasePlace(texts.InclusionAt(end.Line), processed.Lines[end.Line - 1].PointAt(end.Column).Origin.Line);
        bool misread = FixedAt(perform.Imperative1End) is { } saved
            && _formats.TryGetValue(place.Inclusion, out var map) && map.IsFixedAt(place.Line) != saved
            && !ranWith.In(place.Inclusion).Any(o => o.Kind == DirectiveStackKind.Pop && o.Line == place.Line);
        if (misread)
        {
            MayBePhrase(perform, place, end.Line);
            if (Fail(end.Line)) return true;
            _passedAMisreadPhrase = true;
        }
        _ops.AddRange([PushOf(perform), new PlacedOp(_next, new DirectiveStackOp(end.Line, DirectiveStackKind.Pop, null))]);
        _phrasesRead.Add(place);
        return false;
    }

    /// <summary>Whether the pass reported an error at resultant line <paramref name="r"/> or a physical line whose text stands in it.</summary>
    private bool IsRefused(int r)
    {
        if (!_refused.Any) return false;
        var line = processed.Lines[r - 1];
        if (_refused.At.Contains(r) || IsRefused(line.Origin, r)) return _metRefusal = true;
        foreach (var span in line.Spans)
            if (IsRefused(span.Origin, r)) return true;
        return false;
    }

    /// <summary>Whether the pass reported an error at the physical line <paramref name="line"/>, for which resultant line
    /// <paramref name="r"/> stands.</summary>
    private bool IsRefused(SourceOrigin line, int r)
    {
        bool refused = _refused.Lines.Contains(line) || _refused.Places.Count > 0 && _refused.Places.Contains(new(texts.InclusionAt(r), line.Line));
        _metRefusal |= refused;
        return refused;
    }

    /// <summary>The lines the pass reported an error at, each as exactly as its report says: the resultant line, the physical line of one
    /// inclusion, or the physical line of a file. The report of a statement that is not closed stands at the statement and not where
    /// the text goes wrong, which <see cref="OpenStatements.Unmatched"/> says.</summary>
    private sealed class RefusedLines
    {
        public readonly HashSet<int> At = [];
        public readonly HashSet<PhrasePlace> Places = [];
        public readonly HashSet<SourceOrigin> Lines = [];

        public RefusedLines(DiagnosticBag diagnostics, ConditionalCompilationResult texts)
        {
            foreach (var d in diagnostics.Diagnostics)
            {
                if (!d.IsError || d.Location is not { } at || d.Code == DiagnosticDescriptors.COBOL2996.Code) continue;
                if (at.ResultantLine > 0) At.Add(at.ResultantLine);
                else if (texts.InclusionOfReport.TryGetValue(d, out int inclusion)) Places.Add(new(inclusion, at.Line + 1));
                else Lines.Add(new(at.FileName, at.Line + 1));
            }
        }

        public bool Any => At.Count + Places.Count + Lines.Count > 0;
    }

    private static IReadOnlyList<DirectiveStackOp> InOrder(IReadOnlyList<PlacedOp> ops) => [.. ops.OrderBy(o => o.At).Select(o => o.Op)];

    private static PlacedOp PushOf(OpenStatements.Holder p) =>
        new(p.HandlerAt, new DirectiveStackOp(p.Imperative1End, DirectiveStackKind.Push, null));

    /// <summary>Whether the text that resultant line <paramref name="r"/> stands for was read in fixed form; null when it has no map.</summary>
    private bool? FixedAt(int r) =>
        _formats.TryGetValue(texts.InclusionAt(r), out var map) ? map.IsFixedAt(processed.Lines[r - 1].Origin.Line) : null;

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
            int inclusion = texts.InclusionAt(r), physical = processed.Lines[r - 1].Origin.Line;
            if (!_formats.TryGetValue(inclusion, out var map)) { lines[r - 1] = (null, 1, 0, false); continue; }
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
