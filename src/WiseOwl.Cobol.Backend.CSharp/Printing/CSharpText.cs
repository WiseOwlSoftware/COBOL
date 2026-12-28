// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using System.Text;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// A text put together from parts, each a string or a text. The printer makes the text of a node from the texts of its operands, and an operand can stand under any number of others
/// (nested functions, parentheses, NOTs), so a part is referred to and not copied: the characters are written once, by <see cref="Flat"/>. An interpolated string whose
/// target is this type becomes one, and so does a <c>+</c> of which one side is one.
/// <para>There is no <c>ToString</c> on purpose: an interpolated string that C# makes a string of (one with no target type) would copy its parts.</para>
/// </summary>
[InterpolatedStringHandler]
internal sealed class CSharpText
{
    private object[] _parts;   // each a string or a CSharpText
    private int _count;
    private bool _breaks, _slashes;   // it holds a line break; its last line holds `//`
    private char _first, _last;

    /// <summary>An interpolated string of so many characters and holes.</summary>
    public CSharpText(int literalLength, int formattedCount) => _parts = new object[2 * formattedCount + 1];

    /// <summary>An empty text.</summary>
    public CSharpText() => _parts = new object[4];

    /// <summary>The number of its characters.</summary>
    public int Length { get; private set; }

    /// <summary>Whether its last line holds <c>//</c>, which begins a comment there or stands in a literal.</summary>
    public bool HoldsSlashesInLastLine => _slashes;

    public static implicit operator CSharpText(string text)
    {
        var made = new CSharpText(text.Length, 0);
        made.Add(text);
        return made;
    }

    public static CSharpText operator +(CSharpText left, CSharpText right)
    {
        var made = new CSharpText(0, 1);
        made.Add(left);
        made.Add(right);
        return made;
    }

    /// <summary>The text of an interpolated string that stands where C# would make a string of it (an arm of a switch or a conditional whose arms are all strings).</summary>
    public static CSharpText Of(CSharpText text) => text;

    /// <summary>The texts with <paramref name="separator"/> between them.</summary>
    public static CSharpText Join(string separator, IEnumerable<CSharpText> texts)
    {
        var made = new CSharpText();
        bool next = false;
        foreach (var text in texts)
        {
            if (next) made.Add(separator);
            made.Add(text);
            next = true;
        }
        return made;
    }

    /// <summary>The texts one after another.</summary>
    public static CSharpText Concat(IEnumerable<CSharpText> texts) => Join("", texts);

    public void AppendLiteral(string text) => Add(text);
    public void AppendFormatted(string? text) => Add(text ?? "");
    public void AppendFormatted(CSharpText text) => Add(text);

    /// <summary>Appends <paramref name="text"/>.</summary>
    public void Add(string text)
    {
        if (text.Length == 0) return;
        int line = text.LastIndexOf('\n') + 1;
        Add(text, text.Length, line > 0, text.AsSpan(line).Contains("//", StringComparison.Ordinal), text[0], text[^1]);
    }

    /// <summary>Appends <paramref name="text"/>, to which nothing is added after this.</summary>
    public void Add(CSharpText text)
    {
        if (text.Length > 0) Add(text._count == 1 ? text._parts[0] : text, text.Length, text._breaks, text._slashes, text._first, text._last);
    }

    private void Add(object part, int length, bool breaks, bool slashes, char first, char last)
    {
        if (_count == _parts.Length) Array.Resize(ref _parts, 2 * _count);
        _parts[_count++] = part;
        _slashes = slashes || !breaks && (_slashes || Length > 0 && _last == '/' && first == '/');
        _breaks |= breaks;
        if (Length == 0) _first = first;
        _last = last;
        Length = checked(Length + length);
    }

    /// <summary>The characters.</summary>
    public string Flat()
    {
        if (_count == 0) return "";
        if (_count == 1 && _parts[0] is string only) return only;
        var written = new StringBuilder(Length);
        var open = new Stack<(CSharpText Text, int Next)>();
        open.Push((this, 0));
        while (open.TryPop(out var at))
        {
            var (text, next) = at;
            for (; next < text._count; next++)
            {
                if (text._parts[next] is string characters) { written.Append(characters); continue; }
                if (next + 1 < text._count) open.Push((text, next + 1));
                open.Push(((CSharpText)text._parts[next], 0));
                break;
            }
        }
        return written.ToString();
    }
}
