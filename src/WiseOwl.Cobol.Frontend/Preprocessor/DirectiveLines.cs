// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// THE ONE DIRECTIVE-LINE PASS over the text the post-COPY directive stages read: the text is split into
/// lines ONCE, each line is parsed as a compiler-directive line ONCE
/// (<see cref="CompilerDirectiveLine.TryParse(string, out CompilerDirectiveLine)"/>), and each stage
/// (<see cref="DirectiveSiteProcessor"/>, <see cref="TurnDirectiveProcessor"/>,
/// <see cref="PropagateDirectiveProcessor"/>, <see cref="RefModZeroLengthDirectiveProcessor"/>,
/// <see cref="FlagDirectiveProcessor"/>, <see cref="CobolWordsDirectiveProcessor"/>,
/// <see cref="LeapSecondDirectiveProcessor"/>) is a handler that takes the directives of its own word from here, owning
/// only that word's syntax, gating and events, and <see cref="Consume"/>s each line it owns.
/// <para>⛔ A consumed line is BLANKED, never deleted (hazard H3: every stage's event lines are the parser's token lines, so
/// the line count of the text is fixed from the end of COPY onward). That is this type's invariant, held by construction —
/// no stage holds the text, so no stage can change its line count — rather than a guard after each stage. A consumed line
/// is no directive to a later handler, as the blank line it is.</para>
/// <para>The handlers' ORDER is the pipeline's (<c>TextStages.Preprocess</c>): the sites and the PUSH/POP program first, the
/// TURN, PROPAGATE, REF-MOD-ZERO-LENGTH and FLAG toggles over them, COBOL-WORDS after the DEFINE timeline, and LEAP-SECOND
/// after the comment-entry decision, which rewrites carried lines and so is read anew (<see cref="Read"/> of its result).</para>
/// </summary>
public sealed class DirectiveLines
{
    /// <summary>One directive line: its 0-based <paramref name="Index"/> in the text, the line as written (its
    /// <see cref="Column"/> is where the indicator stands), and the parse.</summary>
    public readonly record struct Directive(int Index, string Text, CompilerDirectiveLine Parsed)
    {
        /// <summary>The 1-based line: the frame every directive event and the parser's tokens share.</summary>
        public int Line => Index + 1;

        /// <summary>The 0-based index of the compiler-directive indicator in the line, the column a diagnostic names.</summary>
        public int Column => CompilerDirectiveLine.IndicatorIndex(Text);

        /// <summary>Where the directive and the words of its operand stand in the source: the lines of the text as
        /// <paramref name="lineMap"/> maps them, or the text itself without a map.</summary>
        public DirectivePosition PositionIn(SourceLineMap? lineMap, string sourcePath)
        {
            int line = Line, index = Index, indicator = Column;
            return new(Locate(0), Parsed, Locate);

            SourceLocation Locate(int offset) => lineMap?.Locate(line, indicator + offset, sourcePath)
                ?? new SourceLocation(sourcePath, 0, index, indicator + offset);
        }
    }

    private readonly string _text;
    private string[]? _lines;
    private readonly Directive[] _directives;
    private readonly bool[] _consumed;
    private string? _current;   // the text as it now stands; null after a consumption until it is next asked for

    private DirectiveLines(string text, string[]? lines, Directive[] directives)
    {
        _text = text;
        _lines = lines;
        _directives = directives;
        _consumed = new bool[directives.Length];
        _current = text;
    }

    /// <summary>Read <paramref name="text"/>'s directive lines. A text without the indicator is not split.</summary>
    public static DirectiveLines Read(string text)
    {
        if (!text.Contains(CompilerDirectiveLine.Indicator, StringComparison.Ordinal)) return new(text, null, []);
        var lines = text.Split('\n');
        var directives = new List<Directive>();
        for (int i = 0; i < lines.Length; i++)
            if (CompilerDirectiveLine.TryParse(lines[i], out var parsed)) directives.Add(new Directive(i, lines[i], parsed));
        return new(text, lines, [.. directives]);
    }

    /// <summary>Whether any directive line is still unconsumed: a handler with none to read returns at once.</summary>
    public bool Any => Array.IndexOf(_consumed, false) >= 0;

    /// <summary>The unconsumed directive lines, in line order. A line a handler consumes while it iterates is not
    /// yielded again.</summary>
    public IEnumerable<Directive> All
    {
        get
        {
            for (int k = 0; k < _directives.Length; k++)
                if (!_consumed[k]) yield return _directives[k];
        }
    }

    /// <summary>The unconsumed directive lines whose directive word is <paramref name="word"/> (§2023:7.3.3 SR6: matched as a
    /// keyword, <see cref="CobolKeywords.Same"/>), in line order.</summary>
    public IEnumerable<Directive> Of(string word) => All.Where(d => CobolKeywords.Same(d.Parsed.Word, word));

    /// <summary>The number of lines of the text.</summary>
    public int LineCount => Lines.Length;

    /// <summary>Line <paramref name="index"/> (0-based) as the text now stands: blank when a handler consumed it.</summary>
    public string this[int index] => Lines[index];

    /// <summary>Blank <paramref name="directive"/>'s line: the handler that owns the word has taken it.</summary>
    public void Consume(Directive directive)
    {
        int k = Array.BinarySearch(_directives, directive, IndexOrder.Instance);
        if (k < 0 || _consumed[k]) throw new InvalidOperationException($"DirectiveLines: line {directive.Line} is not an unconsumed directive line");
        _consumed[k] = true;
        Lines[directive.Index] = "";   // blank, never delete — line-count preserving (hazard H3)
        _current = null;
    }

    /// <summary>The text with every consumed line blanked; the same line count as the text read, always.</summary>
    public string Text => _current ??= string.Join('\n', Lines);

    private string[] Lines => _lines ??= _text.Split('\n');

    private sealed class IndexOrder : IComparer<Directive>
    {
        public static readonly IndexOrder Instance = new();
        public int Compare(Directive x, Directive y) => x.Index.CompareTo(y.Index);
    }
}
