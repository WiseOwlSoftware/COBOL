// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The reference formats PUSH directives have saved and no POP directive has restored, the oldest first (true: fixed
/// form): the SOURCE FORMAT directive's part of the "stack" of §2023:7.3.4 GR3, as a value.</summary>
public sealed class SavedFormats : IEquatable<SavedFormats>
{
    /// <summary>Nothing is saved.</summary>
    public static readonly SavedFormats Empty = new([]);

    private readonly bool[] _fixed;

    private SavedFormats(bool[] isFixed) => _fixed = isFixed;

    /// <summary>The value of the saved formats <paramref name="saved"/>, the oldest first.</summary>
    public static SavedFormats Of(IEnumerable<bool> saved) => saved.ToArray() is { Length: > 0 } some ? new(some) : Empty;

    /// <summary>How many formats are saved.</summary>
    public int Count => _fixed.Length;

    /// <summary>The saved formats, the oldest first.</summary>
    public IEnumerable<bool> All => _fixed;

    /// <summary>These, and the formats <paramref name="later"/> saved after them.</summary>
    public SavedFormats Then(SavedFormats later) => later.Count == 0 ? this : Count == 0 ? later : new([.. _fixed, .. later._fixed]);

    /// <inheritdoc/>
    public bool Equals(SavedFormats? other) => other is not null && _fixed.AsSpan().SequenceEqual(other._fixed);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => Equals(obj as SavedFormats);

    /// <inheritdoc/>
    public override int GetHashCode() => _fixed.Length;
}

/// <summary>What a library text did to the formats saved before it: it restored the last <paramref name="Restored"/> of them and
/// left <paramref name="Saved"/> of its own.</summary>
public readonly record struct SavedFormatChange(int Restored, SavedFormats Saved)
{
    /// <summary>The text left the saved formats as it found them.</summary>
    public bool IsNone => Restored == 0 && Saved.Count == 0;

    /// <summary><paramref name="saved"/> after the text.</summary>
    public SavedFormats ApplyTo(SavedFormats saved) =>
        IsNone ? saved : SavedFormats.Of(saved.All.Take(Math.Max(saved.Count - Restored, 0))).Then(Saved);
}

/// <summary>
/// The saved reference formats of ONE text while <see cref="LogicalLineConverter"/> reads it: the text's instance of the one
/// <see cref="DirectiveStateStack"/>, begun with the formats saved before the text, and what the text did to them.
/// </summary>
public sealed class SavedFormatWalk
{
    private const string Row = Constructs.SourceFormatDirective2002;

    private readonly DirectiveStateStack _stack;
    private readonly List<(int FromLine, SavedFormats Saved)> _changes;
    private readonly int _before;     // the formats saved before the text
    private int _fewest;              // the fewest saved at any place of the text so far
    private bool _foundNone;          // a POP found nothing saved

    /// <param name="format">The carrier of the format in effect.</param>
    /// <param name="before">The formats saved before the text.</param>
    public SavedFormatWalk(IDirectiveStateCarrier format, SavedFormats before)
    {
        _stack = new DirectiveStateStack().Carry(Row, format);
        _stack.Exchange(Row, 0, before.All.Cast<object?>());
        _before = _fewest = before.Count;
        _changes = [(1, before)];
    }

    private SavedFormats Now => _changes[^1].Saved;

    /// <summary>Apply the PUSH or POP <paramref name="op"/>, which acts from 1-based physical line
    /// <paramref name="fromLine"/> on. False when it is a POP that names the SOURCE FORMAT directive and nothing is saved, the
    /// unsuccessful POP of §2023:7.3.20.4 GR2: this walk holds the one answer for that directive.</summary>
    public bool Apply(DirectiveStackOp op, int fromLine)
    {
        if (op.Row is not null and not Row) return true;   // another directive's state: this stage holds the format alone
        bool foundNone = op.Kind == DirectiveStackKind.Pop && Now.Count == 0;
        _foundNone |= foundNone;
        _stack.Apply(op);
        Record(fromLine);
        return !foundNone || op.Row is null;
    }

    /// <summary>Apply what the library text of a COPY statement did, from the line after the statement on. The format in
    /// effect is not touched: it reverts to the COPY statement's (§2023:7.3.24.3 GR5).</summary>
    public void Apply(SavedFormatChange change, int fromLine)
    {
        if (change.Restored > Now.Count) _foundNone = true;
        _fewest = Math.Min(_fewest, Math.Max(Now.Count - change.Restored, 0));
        _stack.Exchange(Row, change.Restored, change.Saved.All.Cast<object?>());
        Record(fromLine);
    }

    private void Record(int fromLine)
    {
        _changes.Add((fromLine, SavedFormats.Of(_stack.SavedOf(Row).Cast<bool>())));
        _fewest = Math.Min(_fewest, Now.Count);
    }

    /// <summary>The formats saved at 1-based physical <paramref name="line"/>.</summary>
    public SavedFormats At(int line) => _changes.FindLast(c => c.FromLine <= line).Saved ?? SavedFormats.Empty;

    /// <summary>Whether the text was given formats saved before it.</summary>
    public bool WasGivenAny => _before > 0;

    /// <summary>Whether a POP of the text restores, or finds missing, a format saved before the text.</summary>
    public bool AsksForEarlier => _foundNone || _fewest < _before;

    /// <summary>What the whole text did to the formats saved before it.</summary>
    public SavedFormatChange Change => new(_before - _fewest, SavedFormats.Of(Now.All.Skip(_fewest)));
}

/// <summary>
/// ⛔ THE SAVED REFERENCE FORMATS ACROSS COPY STATEMENTS. "A 'stack' is maintained that the state of a directive may be pushed on
/// to. A subsequent POP directive removes the item from the stack and restores the state of the directive to that when it was
/// pushed" (§2023:7.3.4 GR3): one stack for the compilation group, so a POP in library text restores what a PUSH before the COPY
/// statement saved, and a PUSH in library text saves for a POP after it (§2023:7.3.20.4 GR1). At the end of library text it is the
/// FORMAT IN EFFECT that reverts (§2023:7.3.24.3 GR5), not what is saved.
/// <para>Each text is converted by its own walk, and the text that writes a COPY statement is converted whole before the
/// statement is expanded. So what a run of the text stages finds is the input of the next run (<c>TextStages.Run</c>): the
/// formats saved where an inclusion begins, for one whose text asks for them, and what each inclusion did to them, for one that
/// did anything. Most programs have neither, and their first run is their last. Inclusions are numbered in text order, as
/// <see cref="CommentEntryPins"/> numbers them, and a run is right at least as far as the first place its input was wrong, so
/// each run settles the start or the end of one more inclusion.</para>
/// </summary>
public sealed class SavedFormatFlow : IEquatable<SavedFormatFlow>
{
    /// <summary>One COPY statement's effect in the text that writes it, from 1-based physical line <paramref name="FromLine"/> on.</summary>
    public readonly record struct CopyEffect(int FromLine, SavedFormatChange Change);

    /// <summary>No library text saves or restores a format across its COPY statement.</summary>
    public static readonly SavedFormatFlow None = new([], [], 0);

    private readonly Dictionary<int, SavedFormats> _before;
    private readonly Dictionary<int, List<CopyEffect>> _copies;

    private SavedFormatFlow(Dictionary<int, SavedFormats> before, Dictionary<int, List<CopyEffect>> copies, int inclusions)
        => (_before, _copies, Inclusions) = (before, copies, inclusions);

    /// <summary>How many library texts the run that found this brought in.</summary>
    public int Inclusions { get; }

    /// <summary>The formats saved where inclusion <paramref name="inclusion"/> begins.</summary>
    public SavedFormats Before(int inclusion) => _before.GetValueOrDefault(inclusion, SavedFormats.Empty);

    /// <summary>The effects of the COPY statements inclusion <paramref name="inclusion"/> writes, in text order.</summary>
    public IReadOnlyList<CopyEffect> CopiesIn(int inclusion) => _copies.TryGetValue(inclusion, out var copies) ? copies : [];

    /// <summary>Equal flows make equal conversions: the fixed-point test of <c>TextStages.Run</c>.</summary>
    public bool Equals(SavedFormatFlow? other) => other is not null
        && _before.Count == other._before.Count && _copies.Count == other._copies.Count
        && _before.All(b => other._before.TryGetValue(b.Key, out var theirs) && b.Value.Equals(theirs))
        && _copies.All(c => other._copies.TryGetValue(c.Key, out var theirs) && c.Value.SequenceEqual(theirs));

    /// <inheritdoc/>
    public override bool Equals(object? obj) => Equals(obj as SavedFormatFlow);

    /// <inheritdoc/>
    public override int GetHashCode() => HashCode.Combine(_before.Count, _copies.Count);

    /// <summary>The recorder of one run: <see cref="CopyProcessor"/> tells it of each inclusion as its text is converted.</summary>
    internal sealed class Recorder
    {
        private readonly record struct Inclusion(int Parent, int LastLine, SavedFormats Before, SavedFormatWalk Walk);

        private readonly List<Inclusion> _inclusions = [];   // inclusion n at index n - 1

        /// <summary>Record the next inclusion: a COPY statement on lines <paramref name="firstLine"/> to
        /// <paramref name="lastLine"/> of inclusion <paramref name="parent"/>, whose walk is <paramref name="parentWalk"/> (null
        /// when a caller converted the text without one), brought in the text <paramref name="walk"/> read.</summary>
        public void Add(int parent, SavedFormatWalk? parentWalk, int firstLine, int lastLine, SavedFormatWalk walk)
        {
            var before = parentWalk?.At(firstLine) ?? SavedFormats.Empty;
            // A text that asked for nothing was given nothing, so what was saved before it stands under what it has now.
            if (parentWalk is { WasGivenAny: false } && parent != CommentEntryPins.SourceText)
                before = _inclusions[parent - 1].Before.Then(before);
            // A COPY statement that ends on this one's first line acts on its text from the next line on, and on this one now.
            // The inclusions of one text follow it, so the search ends there.
            int same = _inclusions.Count;
            for (int i = same - 1; i >= parent && (_inclusions[i].Parent != parent || _inclusions[i].LastLine >= firstLine); i--)
                if (_inclusions[i].Parent == parent) same = i;
            for (int i = same; i < _inclusions.Count; i++)
                if (_inclusions[i].Parent == parent) before = _inclusions[i].Walk.Change.ApplyTo(before);
            _inclusions.Add(new Inclusion(parent, lastLine, before, walk));
        }

        /// <summary>What the run found: the input of the next.</summary>
        public SavedFormatFlow Found()
        {
            var before = new Dictionary<int, SavedFormats>();
            var copies = new Dictionary<int, List<CopyEffect>>();
            for (int i = 0; i < _inclusions.Count; i++)
            {
                var inclusion = _inclusions[i];
                if (inclusion.Walk.AsksForEarlier && inclusion.Before.Count > 0) before[i + 1] = inclusion.Before;
                if (inclusion.Walk.Change is not { IsNone: false } change) continue;
                if (!copies.TryGetValue(inclusion.Parent, out var list)) copies[inclusion.Parent] = list = [];
                list.Add(new CopyEffect(inclusion.LastLine + 1, change));
            }
            return new SavedFormatFlow(before, copies, _inclusions.Count);
        }
    }
}
