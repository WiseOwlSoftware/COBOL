// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ A HOLE: A CONVERTED NODE INSIDE UNCONVERTED TEXT (kb/Work PB6838 plan section 2.1, the hatch's holes; PB6863; DESIGN-emit-tree.md section 5). A family converts to
/// nodes one package at a time, and a converted renderer (<c>PlaceRenderer.Read</c> of a field, say) still has callers that compose C# text around what it returns. Such a
/// caller receives <see cref="Text(EmitNode)"/>: a marker the text carries opaquely (it is two control characters around a number, so a caller that concatenates,
/// interpolates or passes it on needs no change). The writer resolves the markers of every line it records into that line's <see cref="RecordedOperation.Holes"/>, and the
/// C# printer prints each hole's node where its marker stands. The converse (unconverted text inside a converted parent) is <see cref="EmitBuilder.Text"/>, which makes the
/// hatch's <see cref="UnconvertedExpr"/> and unwraps a text that is nothing but one hole, so a node that crossed into text and back is the node, not text about it.
/// <para>The table of hole nodes lives for one lowering (<see cref="Begin"/>, opened by <c>Lowerer.Lower</c>); a marker that outlives it cannot be resolved and is refused
/// loudly. A text that holds a marker is NOT a C# fragment until the printer has printed it: nothing may measure it, compare it or parse it. The markers are control characters
/// because no text of a program holds one raw (<c>CSharpLiteral</c> escapes every control character of a COBOL literal, and a name or a comment holds none), while a private-use
/// character, which it writes as it is, can stand in a COBOL literal. A marker character that is not part of a well-formed marker of this lowering's table is refused where the text enters a recording (<see cref="Check"/>).</para>
/// </summary>
public static class EmitHole
{
    private const char Open = '\u0001';
    private const char Close = '\u0002';

    private static readonly AsyncLocal<List<EmitNode>?> s_table = new();

    /// <summary>Open the table of one lowering; disposing it closes the table (and restores the enclosing one, for a lowering run inside another).</summary>
    public static Scope Begin()
    {
        var outer = s_table.Value;
        s_table.Value = [];
        return new Scope(outer);
    }

    /// <summary>The scope of one table.</summary>
    public readonly struct Scope : IDisposable
    {
        private readonly List<EmitNode>? _outer;

        internal Scope(List<EmitNode>? outer) => _outer = outer;

        /// <summary>Close the table.</summary>
        public void Dispose() => s_table.Value = _outer;
    }

    /// <summary>The text that stands for <paramref name="node"/> (an expression, or one single-line statement) inside unconverted text.</summary>
    /// <exception cref="InvalidOperationException">No lowering is open: the node would have nowhere to be resolved.</exception>
    public static string Text(EmitNode node)
    {
        if (node is not (EmitExpr or EmitStmt)) throw new ArgumentException("only an expression or a statement stands in text", nameof(node));
        var table = s_table.Value ?? throw new InvalidOperationException("a hole was made outside a lowering (EmitHole.Begin)");
        table.Add(node);
        return Marker(table.Count - 1);
    }

    /// <summary>⛔ A MARKER COLLISION IS IMPOSSIBLE, NOT UNLIKELY: the marker characters are control characters, and every C# string-literal renderer
    /// escapes them (<c>CSharpLiteral</c>; <c>EmitHoleTests.AProgramWhoseLiteralsCarryEveryControlCharacter_CompilesAndWritesNoneRaw</c> compiles literals holding U+0000 to U+001F), but the guarantee that matters is checked where the text enters a recording
    /// (<see cref="EmitBuilder.TextStatement"/>, <see cref="EmitBuilder.Text"/>): a marker character that is not part of a marker this lowering's table made is refused, so no text can make a
    /// hole the writer did not.</summary>
    /// <exception cref="InvalidOperationException">The text holds a marker character outside a well-formed marker of this lowering's table.</exception>
    public static void Check(string text)
    {
        if (text.AsSpan().IndexOfAny(Open, Close) < 0) return;
        int known = s_table.Value?.Count ?? 0;
        for (int i = 0; i < text.Length; i++)
        {
            char c = text[i];
            if (c == Open && TryMarker(text, i, out int number, out int next) && number < known) { i = next - 1; continue; }
            if (c is Open or Close) throw new InvalidOperationException($"a hole marker character (U+000{(int)c}) stands in text at {i} outside any hole this lowering made: {text}");
        }
    }

    /// <summary>Whether <paramref name="text"/> carries a hole marker.</summary>
    /// <summary>The text with each hole replaced by <paramref name="map"/> of its node, or the hole kept where <paramref name="map"/> answers null. The compile-time fold
    /// (<c>ConstantFold</c>) reads the constants a hole stands for through it.</summary>
    public static string Replace(string text, Func<EmitNode, string?> map)
    {
        var rewritten = new StringBuilder(text.Length);
        for (int i = 0; i < text.Length; i++)
        {
            char c = text[i];
            if (c != Open || !TryMarker(text, i, out int global, out int next)) { rewritten.Append(c); continue; }
            rewritten.Append(map(Table[global]) ?? text[i..next]);
            i = next - 1;
        }
        return rewritten.ToString();
    }

    public static bool Has(string text)
    {
        for (int i = text.IndexOf(Open, StringComparison.Ordinal); i >= 0; i = text.IndexOf(Open, i + 1, StringComparison.Ordinal))
            if (TryMarker(text, i, out _, out _)) return true;
        return false;
    }

    /// <summary>The expression <paramref name="text"/> is, when it is nothing but one hole of this lowering; else false.</summary>
    public static bool TryExpression(string text, out EmitExpr expression)
    {
        expression = null!;
        if (!TryMarker(text, 0, out int at, out int next) || next != text.Length || Table[at] is not EmitExpr found) return false;
        expression = found;
        return true;
    }

    /// <summary>Whether two texts are the same code: equal character for character, a hole standing for its node's canonical dump (<see cref="EmitTreeDump"/>), so two holes made for equal nodes are equal though they are two holes.</summary>
    public static bool SameText(string a, string b) => string.Equals(a, b, StringComparison.Ordinal) || (Has(a) || Has(b)) && string.Equals(Canonical(a), Canonical(b), StringComparison.Ordinal);

    private static string Canonical(string text)
    {
        var sb = new StringBuilder(text.Length);
        for (int i = 0; i < text.Length; i++)
        {
            if (text[i] != Open || !TryMarker(text, i, out int global, out int next)) { sb.Append(text[i]); continue; }
            sb.Append(Open).Append(EmitTreeDump.Dump(Table[global])).Append(Close);
            i = next - 1;
        }
        return sb.ToString();
    }

    /// <summary>The text with each marker renumbered to its place among the holes it returns: the recording of a line is self-contained, whatever the table held before.</summary>
    public static string Resolve(string text, out ImmutableArray<EmitNode> holes)
    {
        var found = ImmutableArray.CreateBuilder<EmitNode>();
        var local = new Dictionary<EmitNode, int>(ReferenceEqualityComparer.Instance);      // one hole per node, however often the text names it
        var rewritten = new StringBuilder(text.Length);
        for (int i = 0; i < text.Length; i++)
        {
            char c = text[i];
            if (c != Open || !TryMarker(text, i, out int global, out int next)) { rewritten.Append(c); continue; }
            var node = Table[global];
            if (!local.TryGetValue(node, out int ordinal))
            {
                ordinal = found.Count;
                local.Add(node, ordinal);
                found.Add(node);
            }
            rewritten.Append(Marker(ordinal));
            i = next - 1;
        }
        holes = found.ToImmutable();
        return rewritten.ToString();
    }

    /// <summary>The pieces of a resolved text for a printer: each literal stretch, and each hole's ordinal in place of its marker.</summary>
    public static IEnumerable<(string Literal, int? Hole)> Split(string text)
    {
        int from = 0;
        for (int i = 0; i < text.Length; i++)
        {
            if (text[i] != Open || !TryMarker(text, i, out int ordinal, out int next)) continue;
            yield return (text[from..i], ordinal);
            from = next;
            i = next - 1;
        }
        if (from < text.Length || from == 0) yield return (text[from..], null);
    }

    private static List<EmitNode> Table => s_table.Value ?? throw new InvalidOperationException("a hole marker outlived its lowering (EmitHole.Begin)");

    private static string Marker(int number) => Open + number.ToString(CultureInfo.InvariantCulture) + Close;

    /// <summary>Whether a well-formed marker (the opening character, digits, the closing one) begins at <paramref name="open"/>: its number, and the index just past it.</summary>
    private static bool TryMarker(string text, int open, out int number, out int next)
    {
        number = 0;
        next = open;
        int close = open + 1;
        while (close < text.Length && text[close] is >= '0' and <= '9') close++;
        if (close == open + 1 || close >= text.Length || text[close] != Close
            || !int.TryParse(text.AsSpan(open + 1, close - open - 1), NumberStyles.None, CultureInfo.InvariantCulture, out number)) return false;
        next = close + 1;
        return true;
    }
}
