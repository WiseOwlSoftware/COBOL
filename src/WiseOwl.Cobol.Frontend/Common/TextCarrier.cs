// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>
/// THE CATALOGUE OF IN-BAND TEXT CARRIERS (kb/Work PB6443): the lines a text stage writes into the text for a LATER stage to
/// decide, each a comment to every reader that does not know it — the floating comment indicator, then a Unicode
/// NONCHARACTER (reserved for process-internal use and never in interchanged text, so no comment a programmer writes is one;
/// kb/Work PB1350), then the kind's name. Every writer spells a carrier with <see cref="Text"/> and every reader asks
/// <see cref="IsAt"/>, <see cref="IsLine"/>, <see cref="HoldsLineAt"/>, <see cref="Strip"/> or <see cref="At"/>; no stage
/// writes its own prefix test (<c>TextCarrierDriftTests</c>).
/// <list type="bullet">
/// <item><see cref="DebugLine"/>: a fixed-form debugging line (indicator <c>D</c>) or a 2002 <c>&gt;&gt;D</c> line, then the
/// line's program text. COPY REPLACING and REPLACE match over that text as if the indicator were absent (the COPY rule of
/// COBOL-85), and the lexer reads the carrier as the hidden <c>DEBUG_LINE</c> marker (<c>CobolLexer.g4</c>, whose spelling
/// <see cref="Text"/> must equal: every <c>DebuggingLineRewriterTests</c> case finds its line by that token), which
/// <c>DebuggingLineRewriter</c> then keeps (the unit's SOURCE-COMPUTER says WITH DEBUGGING MODE) or hides as a comment
/// (kb/Work PB1705).</item>
/// <item><see cref="CommentEntry"/>: a COBOL-85 comment-entry candidate the logical conversion cannot place
/// (docs/CONFORMANCE.md D-CE2; kb/Work PB4281); <c>CommentEntryCarrier</c> is the codec of its body.</item>
/// <item><see cref="CopyNote"/>: the compiler's own note in place of a COPY statement that brought in no text.</item>
/// </list>
/// <para>The writers (the reference-format stage, COPY), the text-manipulation stage, the parser's rewriter and the listing
/// all read it, so it lives in the front end's common layer, below each of them (DESIGN-architecture-review §8.1).</para>
/// </summary>
public sealed class TextCarrier
{
    /// <summary>A debugging line: its body is the line's program text, which text manipulation scans.</summary>
    public static readonly TextCarrier DebugLine = new((char)0xFDD0, "DEBUG ", bodyIsProgramText: true);

    /// <summary>A carried comment-entry candidate line: its body is the encoded physical line, inert to every scanner.</summary>
    public static readonly TextCarrier CommentEntry = new((char)0xFDD1, "ENTRY ", bodyIsProgramText: false);

    /// <summary>The one-line note the compiler writes in place of a COPY statement that brought in no library text (not found,
    /// circular, unreadable, unparsable): its body is the compiler's message, inert. A note spelled with the plain
    /// <c>*&gt;</c> was a floating comment the COBOL-85 gate refused as the 2002 indicator (kb/Work PB5588).</summary>
    public static readonly TextCarrier CopyNote = new((char)0xFDD2, "COPY ", bodyIsProgramText: false);

    /// <summary>Every carrier, the set a scanner skips (<see cref="At"/>).</summary>
    public static ImmutableArray<TextCarrier> All { get; } = [DebugLine, CommentEntry, CopyNote];

    private TextCarrier(char mark, string name, bool bodyIsProgramText)
    {
        Mark = mark;
        Text = CobolSourceText.CommentIndicator + mark + name;
        BodyIsProgramText = bodyIsProgramText;
    }

    /// <summary>The noncharacter that tells this carrier from the others, after the comment indicator.</summary>
    public char Mark { get; }

    /// <summary>The carrier's spelling: the floating comment indicator, <see cref="Mark"/>, then the kind's name.</summary>
    public string Text { get; }

    /// <summary>Whether the text after the carrier, to the end of its line, is program text a scanner reads (a debugging
    /// line's), rather than a body no scanner may read.</summary>
    public bool BodyIsProgramText { get; }

    /// <summary>Whether <paramref name="text"/> holds this carrier at position <paramref name="at"/>.</summary>
    public bool IsAt(string text, int at) => string.CompareOrdinal(text, at, Text, 0, Text.Length) == 0;

    /// <summary>Whether <paramref name="line"/> begins with this carrier.</summary>
    public bool IsLine(string line) => IsAt(line, 0);

    /// <summary>Whether the line of <paramref name="text"/> that holds position <paramref name="pos"/> begins with this carrier.</summary>
    public bool HoldsLineAt(string text, int pos) => IsAt(text, pos == 0 ? 0 : text.LastIndexOf('\n', pos - 1) + 1);

    /// <summary>Whether this carrier occurs anywhere in <paramref name="text"/>: the shortcut of a stage with nothing to do
    /// when it does not.</summary>
    public bool OccursIn(string text) => text.Contains(Text, StringComparison.Ordinal);

    /// <summary><paramref name="line"/> without the carrier it begins with, or unchanged when it begins with none.</summary>
    public string Strip(string line) => IsLine(line) ? line[Text.Length..] : line;

    /// <summary><paramref name="text"/> with every occurrence of this carrier removed.</summary>
    public string RemoveFrom(string text) => text.Replace(Text, "", StringComparison.Ordinal);

    /// <summary>The carrier that begins at position <paramref name="at"/> of <paramref name="text"/>, or null.</summary>
    public static TextCarrier? At(string text, int at)
    {
        if (string.CompareOrdinal(text, at, CobolSourceText.CommentIndicator, 0, CobolSourceText.CommentIndicator.Length) != 0)
            return null;   // the common case: no comment indicator, so no carrier
        foreach (var carrier in All)
            if (carrier.IsAt(text, at)) return carrier;
        return null;
    }
}
