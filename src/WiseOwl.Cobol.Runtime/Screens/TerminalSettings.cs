// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>Which terminal a process entry gives its run unit (<see cref="TerminalSettings.TerminalVariable"/>).</summary>
internal enum TerminalChoice
{
    /// <summary>A console terminal when standard output is a terminal, else a stream terminal that writes nothing.</summary>
    Auto,
    /// <summary>Control sequences to standard output, whatever it is.</summary>
    Vt,
    /// <summary>No screen and no keyboard.</summary>
    None,
}

/// <summary>The environment settings of the terminal layer (docs/rearchitecture/DESIGN-screen-facility.md section 5.2), registered
/// in <see cref="RuntimeConfig"/>. A value the runtime cannot read stops the run, as for every other setting.</summary>
internal static class TerminalSettings
{
    /// <summary><c>WISEOWL_COBOL_TERMINAL</c>: <c>auto</c>, <c>vt</c> or <c>none</c>.</summary>
    public const string TerminalVariable = "WISEOWL_COBOL_TERMINAL";

    /// <summary><c>WISEOWL_COBOL_TERMINAL_SIZE</c>: <c>&lt;lines&gt;x&lt;columns&gt;</c>, the size when no device reports one.</summary>
    public const string SizeVariable = "WISEOWL_COBOL_TERMINAL_SIZE";

    /// <summary><c>WISEOWL_COBOL_SCREEN_DUMP</c>: the file that receives the virtual screen after every screen statement.</summary>
    public const string DumpVariable = "WISEOWL_COBOL_SCREEN_DUMP";

    /// <summary><c>NO_COLOR</c>: the convention of terminal programs for a user who wants no color; any value but an empty one.</summary>
    public const string NoColorVariable = "NO_COLOR";

    /// <summary><c>TERM</c>: the operating system's name of the terminal's type; <c>dumb</c> is a terminal without color.</summary>
    public const string TermVariable = "TERM";

    /// <summary>Whether the terminal is monochrome (row I6 of the design's section 2.14): <see cref="NoColorVariable"/> is set to
    /// anything, or <see cref="TermVariable"/> is <c>dumb</c>. The colors of a screen are then left out and its other
    /// attributes stay.</summary>
    internal static bool Monochrome() =>
        (Environment.GetEnvironmentVariable(NoColorVariable) ?? "").Length > 0
        || string.Equals(Environment.GetEnvironmentVariable(TermVariable), "dumb", StringComparison.Ordinal);

    /// <summary>The size when no device reports one and the setting gives none (row I12 of the design's section 2.14).</summary>
    internal static readonly TerminalSize DefaultSize = new(24, 80);

    /// <summary>The most lines or columns a setting may give: three digits each, which is what a cursor locator of six
    /// characters holds for a line and for a column.</summary>
    internal const int LargestDimension = 999;

    /// <summary>The terminal the environment chooses.</summary>
    internal static TerminalChoice Choice() => ParseChoice((Environment.GetEnvironmentVariable(TerminalVariable) ?? "").Trim());

    /// <summary>The size the environment gives a run with no screen device.</summary>
    internal static TerminalSize Size() => ParseSize((Environment.GetEnvironmentVariable(SizeVariable) ?? "").Trim());

    /// <summary>The dump file, or null when the environment names none.</summary>
    internal static string? DumpFile() => (Environment.GetEnvironmentVariable(DumpVariable) ?? "").Trim() is { Length: > 0 } path ? path : null;

    /// <summary>The choice a value of <see cref="TerminalVariable"/> names; an empty value is <see cref="TerminalChoice.Auto"/>.</summary>
    internal static TerminalChoice ParseChoice(string value)
    {
        if (value.Length == 0 || Is(value, "auto")) return TerminalChoice.Auto;
        if (Is(value, "vt")) return TerminalChoice.Vt;
        if (Is(value, "none")) return TerminalChoice.None;
        throw EnvironmentSetting.Unreadable(TerminalVariable, value, "auto, vt or none", "choose the terminal by what standard output is");
    }

    /// <summary>The size a value of <see cref="SizeVariable"/> gives; an empty value is <see cref="DefaultSize"/>.</summary>
    internal static TerminalSize ParseSize(string value)
    {
        if (value.Length == 0) return DefaultSize;
        int x = value.IndexOfAny(['x', 'X']);
        if (x > 0 && Dimension(value.AsSpan(0, x)) is { } lines && Dimension(value.AsSpan(x + 1)) is { } columns)
            return new TerminalSize(lines, columns);
        throw EnvironmentSetting.Unreadable(SizeVariable, value,
            $"<lines>x<columns>, each from 1 to {LargestDimension} (24x80)", "use 24 lines of 80 columns");
    }

    private static int? Dimension(ReadOnlySpan<char> digits) =>
        digits.Length is > 0 and <= 3 && !digits.ContainsAnyExceptInRange('0', '9')
        && int.Parse(digits, NumberStyles.None, CultureInfo.InvariantCulture) is >= 1 and var n ? n : null;

    private static bool Is(string value, string word) => value.Equals(word, StringComparison.OrdinalIgnoreCase);   // not a COBOL word: an environment variable value
}

/// <summary>
/// The dump of the virtual screen (docs/rearchitecture/DESIGN-screen-facility.md sections 5.2 and 6.2): after every screen
/// statement the engine hands the screen here, and when <see cref="TerminalSettings.DumpVariable"/> names a file the screen is
/// appended to it as text. A test of what a statement draws reads the file.
/// </summary>
/// <remarks>
/// One dump is a heading line, <c>=== screen N: L lines, C columns, cursor LINE,COLUMN shown|hidden ===</c>, then the L lines of
/// the screen with trailing spaces removed, then one line for each run of cells of a line that share attributes or colors other
/// than none: <c>LINE,FIRST-LAST: NAME ... foreground N background N</c>, with the attributes by their clause names. N counts
/// the dumps of the process from 1. The heading says two more things when they are so, before its closing <c> ===</c>:
/// <c>, bell N</c> when the process's terminal was asked for N audio tones since the dump before (the BELL clause,
/// §2023:13.18.6.3 GR1, and a key the editor refused), and <c>, default foreground N background N</c> with the default colors
/// the screen has (BLANK SCREEN, §2023:13.18.7.3 GR3 and GR4), each only when set. The file is UTF-8 with line feeds.
/// </remarks>
internal static class ScreenDump
{
    private static readonly UTF8Encoding Utf8 = new(encoderShouldEmitUTF8Identifier: false);
    private static int _count;
    private static int _bells;

    /// <summary>The process's terminal was asked for an audio tone.</summary>
    internal static void Bell() => Interlocked.Increment(ref _bells);

    /// <summary>A screen statement has ended with this screen.</summary>
    internal static void AfterStatement(VirtualScreen screen)
    {
        int bells = Interlocked.Exchange(ref _bells, 0);
        if (TerminalSettings.DumpFile() is not { } path) return;
        string text = Render(screen, Interlocked.Increment(ref _count), bells);
        try { File.AppendAllText(path, text, Utf8); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or NotSupportedException or ArgumentException)
        {
            throw EnvironmentSetting.Unreadable(TerminalSettings.DumpVariable, path, $"a file this run can append to ({e.Message})",
                "write no dump");
        }
    }

    /// <summary>The text of one dump: number <paramref name="number"/>, after <paramref name="bells"/> audio tones.</summary>
    internal static string Render(VirtualScreen screen, int number, int bells = 0)
    {
        var text = new StringBuilder();
        var runs = new StringBuilder();
        TerminalSize size = screen.Size;
        text.Append(CultureInfo.InvariantCulture,
            $"=== screen {number}: {size.Lines} lines, {size.Columns} columns, cursor {screen.CursorLine},{screen.CursorColumn} {(screen.CursorVisible ? "shown" : "hidden")}");
        if (bells > 0) text.Append(CultureInfo.InvariantCulture, $", bell {bells}");
        if (screen.DefaultForeground >= 0 || screen.DefaultBackground >= 0)
        {
            text.Append(", default");
            if (screen.DefaultForeground >= 0) text.Append(CultureInfo.InvariantCulture, $" foreground {screen.DefaultForeground}");
            if (screen.DefaultBackground >= 0) text.Append(CultureInfo.InvariantCulture, $" background {screen.DefaultBackground}");
        }
        text.Append(" ===\n");
        char[] line = new char[size.Columns];
        for (int l = 1; l <= size.Lines; l++)
        {
            int runStart = 0;
            for (int c = 1; c <= size.Columns; c++)
            {
                ScreenCell cell = screen[l, c];
                line[c - 1] = cell.Character;
                bool plain = IsPlain(cell);
                if (runStart != 0 && (plain || !SameRendition(cell, screen[l, runStart])))
                {
                    AppendRun(runs, screen[l, runStart], l, runStart, c - 1);
                    runStart = 0;
                }
                if (runStart == 0 && !plain) runStart = c;
            }
            if (runStart != 0) AppendRun(runs, screen[l, runStart], l, runStart, size.Columns);
            text.Append(line.AsSpan().TrimEnd(' ')).Append('\n');
        }
        return text.Append(runs).ToString();
    }

    private static bool IsPlain(ScreenCell cell) => cell.Attributes == ScreenAttributes.None && cell.Foreground < 0 && cell.Background < 0;

    private static bool SameRendition(ScreenCell a, ScreenCell b) =>
        a.Attributes == b.Attributes && a.Foreground == b.Foreground && a.Background == b.Background;

    private static void AppendRun(StringBuilder runs, ScreenCell cell, int line, int first, int last)
    {
        runs.Append(CultureInfo.InvariantCulture, $"{line},{first}-{last}:");
        if ((cell.Attributes & ScreenAttributes.Bell) != 0) runs.Append(" BELL");
        if ((cell.Attributes & ScreenAttributes.Blink) != 0) runs.Append(" BLINK");
        if ((cell.Attributes & ScreenAttributes.Highlight) != 0) runs.Append(" HIGHLIGHT");
        if ((cell.Attributes & ScreenAttributes.Lowlight) != 0) runs.Append(" LOWLIGHT");
        if ((cell.Attributes & ScreenAttributes.ReverseVideo) != 0) runs.Append(" REVERSE-VIDEO");
        if ((cell.Attributes & ScreenAttributes.Underline) != 0) runs.Append(" UNDERLINE");
        if (cell.Foreground >= 0) runs.Append(CultureInfo.InvariantCulture, $" foreground {cell.Foreground}");
        if (cell.Background >= 0) runs.Append(CultureInfo.InvariantCulture, $" background {cell.Background}");
        runs.Append('\n');
    }
}
