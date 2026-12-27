// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;

namespace WiseOwl.Cobol.Listing.Text;

/// <summary>The text of one printed row: a string, or an IL instruction at an indent, which writes itself. The object code prints one row per instruction, tens of thousands in
/// a large program, so such a row is formatted into the writer and has no string of its own.</summary>
[DebuggerDisplay("{ToString(),nq}")]
public readonly struct RowText
{
    /// <summary>The columns an instruction's name takes before its operand.</summary>
    private const int OpCodeColumns = 12;

    private readonly string? _text;
    private readonly ListingInstruction _instruction;
    private readonly int _indent;

    private RowText(string text) => _text = text;

    /// <summary>The row of <paramref name="instruction"/>, <paramref name="indent"/> columns in: its offset, name and operand.</summary>
    public RowText(ListingInstruction instruction, int indent) => (_instruction, _indent) = (instruction, indent);

    /// <summary>The row that prints <paramref name="text"/>.</summary>
    public static implicit operator RowText(string text) => new(text);

    /// <summary>How many characters the row has.</summary>
    public int Length => _text is not null ? _text.Length
        : _indent + new IlOffset(_instruction.Offset).Length + 2
            + (_instruction.Operand is { } operand ? Math.Max(OpCodeColumns, _instruction.OpCode.Length) + 1 + operand.Length : _instruction.OpCode.Length);

    /// <summary>Write the row to <paramref name="writer"/> without its trailing spaces.</summary>
    public void WriteTo(TextWriter writer)
    {
        if (_text is not null)
        {
            writer.Write(_text.AsSpan().TrimEnd(' '));
            return;
        }
        WriteSpaces(writer, _indent);
        Span<char> offset = stackalloc char[IlOffset.MaxLength];
        new IlOffset(_instruction.Offset).TryFormat(offset, out int written, default, null);
        writer.Write(offset[..written]);
        WriteSpaces(writer, 2);
        writer.Write(_instruction.OpCode);
        if (_instruction.Operand is not { } operand) return;
        WriteSpaces(writer, Math.Max(0, OpCodeColumns - _instruction.OpCode.Length) + 1);
        writer.Write(operand.AsSpan().TrimEnd(' '));
    }

    private static void WriteSpaces(TextWriter writer, int count)
    {
        for (; count > 0; count--) writer.Write(' ');
    }

    /// <summary>The row as printed.</summary>
    public override string ToString()
    {
        if (_text is not null) return _text;
        using var row = new StringWriter();
        WriteTo(row);
        return row.ToString();
    }
}
