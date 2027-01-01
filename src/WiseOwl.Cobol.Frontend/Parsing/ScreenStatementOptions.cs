// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>What an option of the vendors' ACCEPT or DISPLAY at a screen position asks for.</summary>
public enum ScreenStatementOption
{
    /// <summary>Accepted, and nothing here: PROMPT, TAB.</summary>
    None,
    /// <summary>HIGHLIGHT.</summary>
    Highlight,
    /// <summary>LOWLIGHT.</summary>
    Lowlight,
    /// <summary>BLINK.</summary>
    Blink,
    /// <summary>BELL, BEEP.</summary>
    Bell,
    /// <summary>REVERSE-VIDEO, REVERSE, REVERSED.</summary>
    ReverseVideo,
    /// <summary>UNDERLINE.</summary>
    Underline,
    /// <summary>AUTO, AUTO-SKIP, AUTOTERMINATE: the ACCEPT ends when the field is full.</summary>
    Auto,
    /// <summary>SECURE, NO-ECHO, OFF: what the operator keys is not shown.</summary>
    Secure,
    /// <summary>FULL, LENGTH-CHECK.</summary>
    Full,
    /// <summary>REQUIRED, EMPTY-CHECK.</summary>
    Required,
    /// <summary>UPDATE: the field starts with the value of the item.</summary>
    Update,
    /// <summary>CONVERSION: the characters are converted to the number of a numeric item, as every ACCEPT does.</summary>
    Conversion,
}

/// <summary>The words Micro Focus and GnuCOBOL write for the options of an ACCEPT or DISPLAY at a screen position: the one list the parser recognizes them by and the
/// binder reads them with. None is a word this compiler reserves for them, and a word the program names something with is the program's.</summary>
public static class ScreenStatementOptions
{
    private static readonly FrozenDictionary<string, ScreenStatementOption> Words = new Dictionary<string, ScreenStatementOption>
    {
        ["HIGHLIGHT"] = ScreenStatementOption.Highlight,
        ["LOWLIGHT"] = ScreenStatementOption.Lowlight,
        ["BLINK"] = ScreenStatementOption.Blink,
        ["BELL"] = ScreenStatementOption.Bell,
        ["BEEP"] = ScreenStatementOption.Bell,
        ["REVERSE-VIDEO"] = ScreenStatementOption.ReverseVideo,
        ["REVERSE"] = ScreenStatementOption.ReverseVideo,
        ["REVERSED"] = ScreenStatementOption.ReverseVideo,
        ["UNDERLINE"] = ScreenStatementOption.Underline,
        ["AUTO"] = ScreenStatementOption.Auto,
        ["AUTO-SKIP"] = ScreenStatementOption.Auto,
        ["AUTOTERMINATE"] = ScreenStatementOption.Auto,
        ["SECURE"] = ScreenStatementOption.Secure,
        ["NO-ECHO"] = ScreenStatementOption.Secure,
        ["OFF"] = ScreenStatementOption.Secure,
        ["FULL"] = ScreenStatementOption.Full,
        ["LENGTH-CHECK"] = ScreenStatementOption.Full,
        ["REQUIRED"] = ScreenStatementOption.Required,
        ["EMPTY-CHECK"] = ScreenStatementOption.Required,
        ["UPDATE"] = ScreenStatementOption.Update,
        ["CONVERSION"] = ScreenStatementOption.Conversion,
        ["PROMPT"] = ScreenStatementOption.None,
        ["TAB"] = ScreenStatementOption.None,
    }.ToFrozenDictionary(CobolNames.Comparer);

    /// <summary>Whether <paramref name="option"/> says how a field is keyed, which a DISPLAY has nothing of: it is accepted beside a position or an attribute of one and makes no statement a
    /// DISPLAY at a screen position.</summary>
    public static bool BelongsToAcceptAlone(ScreenStatementOption option) => option is not (ScreenStatementOption.Highlight or ScreenStatementOption.Lowlight or ScreenStatementOption.Blink
        or ScreenStatementOption.Bell or ScreenStatementOption.ReverseVideo or ScreenStatementOption.Underline);

    /// <summary>The words of the list.</summary>
    internal static IEnumerable<string> Spellings => Words.Keys;

    /// <summary>The option <paramref name="word"/> writes, or null when it is no word of the list.</summary>
    public static ScreenStatementOption? Of(string word) => Words.TryGetValue(word, out var option) ? option : null;
}
