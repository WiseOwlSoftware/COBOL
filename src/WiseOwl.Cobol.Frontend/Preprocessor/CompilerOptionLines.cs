// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// Micro Focus' $SET lines (<see cref="SetLinesIn"/>), and the CBL and PROCESS lines of IBM Enterprise COBOL (<c>ExtensionIds.CompilerOptionLine</c>): compiler options written in the source, before the
/// IDENTIFICATION DIVISION of a compilation unit. The options are that compiler's and none of them governs this one, so the reference-format
/// conversion takes the lines out, and one warning names what they asked for, first the options a program can be written against
/// (<see cref="MayChangeResults(string)"/>).
/// <para>No conforming program holds such a line. Before a unit's first word there is nothing but comments, blank lines and directives, and that word is one
/// the standard names (IDENTIFICATION, a -ID paragraph's, COPY or REPLACE), never CBL or PROCESS; a line that carries either word in a fixed-form
/// sequence area and is a line of the program from position 8 on stays that line (<see cref="OptionWordAt"/>).</para>
/// </summary>
internal static partial class CompilerOptionLines
{
    /// <summary>The options, by the name IBM gives each and its abbreviations, that change nothing of what a correct program does or how it is read: they ask for a listing, for messages,
    /// for optimization, for debugging information or for a form of the object program. A program may depend on any other option, one this list does not know among them.</summary>
    private static readonly HashSet<string> HarmlessOptions = new(CobolKeywords.Comparer)
    {
        "ADATA", "AFP", "ARCH", "AWO", "BUFSIZE", "BUF", "COMPILE", "C", "COPYLOC", "COPYRIGHT", "CPYR", "DATA", "DECK", "D", "DIAGTRUNC", "DTR", "DUMP", "DU", "FASTSRT", "FSRT", "FLAG", "F",
        "FLAGMIG", "FLAGSTD", "HGPR", "INLINE", "INL", "LANGUAGE", "LANG", "LIB", "LINECOUNT", "LC", "LIST", "MAP", "MAXPCF", "MDECK", "MD", "NUMBER", "NUM", "OBJECT", "OBJ",
        "OFFSET", "OFF", "OPTFILE", "OPTIMIZE", "OPT", "PARMCHECK", "PC", "RENT", "RMODE", "RULES", "SEQUENCE", "SEQ", "SERVICE", "SERV", "SIZE", "SZ", "SOURCE", "S", "SPACE", "STGOPT", "SO",
        "SUPPRESS", "SUPP", "TERMINAL", "TERM", "TEST", "THREAD", "TUNE", "VBREF", "XREF", "X",
    };

    [GeneratedRegex(@"\G[\s,]*(?<name>[A-Z][A-Z0-9-]*)(?<sub>\((?:[^()""']|""[^""]*""|'[^']*'|\((?:[^()""']|""[^""]*""|'[^']*')*\))*\))?(?=[\s,]|$)",
        RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex Option();

    /// <summary>Can <paramref name="option"/>, as written (<c>TRUNC(BIN)</c>), change what a correct program does or how it is read, as far as is known here?</summary>
    internal static bool MayChangeResults(string option) => MayChangeResults(option, HarmlessOptions);

    private static bool MayChangeResults(string option, HashSet<string> harmless)
    {
        string name = WordAt(option, 0);
        return !harmless.Contains(name) && !(name.StartsWith("NO", StringComparison.OrdinalIgnoreCase) && harmless.Contains(name[2..].TrimStart('-')));
    }

    /// <summary>One option line.</summary>
    /// <param name="Index">Its 0-based index in the text.</param>
    /// <param name="WordAt">The index of the word CBL or PROCESS in the line.</param>
    /// <param name="Options">The options it lists that this compiler ignores, as written.</param>
    /// <param name="Fixed">The reference format its option SOURCEFORMAT asks for, fixed form or free form, or null for none.</param>
    internal readonly record struct OptionLine(int Index, int WordAt, IReadOnlyList<string> Options, bool? Fixed = null);

    /// <summary>Micro Focus' options, without the NO that negates one, that change nothing of what a correct program does or how it is read (<see cref="HarmlessOptions"/>).</summary>
    private static readonly HashSet<string> HarmlessSetOptions = new(CobolKeywords.Comparer)
    {
        "ANIM", "ASMLIST", "BRIEF", "CHANGE-MESSAGE", "CHANGEMESSAGE", "COBIDY", "CONFIRM", "COPYLIST", "DATAMAP", "DEBUG", "ECHO", "ECHOALL", "ERRFORMAT", "ERRLIST", "ERRQ",
        "FLAG", "FLAGSTD", "FORM", "GNT", "HIDE-MESSAGE", "HIDEMESSAGE", "INFORETURN", "INT", "LINE-COUNT", "LINKCOUNT", "LIST", "LISTPATH", "LISTWIDTH", "LW", "MAXERROR", "MAX-ERROR", "OBJ", "OMF",
        "OPT", "OPTSIZE", "OPTSPEED", "PRINT", "PROFILE", "QUERY", "REF", "REFNO", "SETTINGS", "SETTING", "SHOWDIR", "SHOW-DIR", "TESTCOVER", "TIME", "VERBOSE", "WARN", "WARNING", "WARNINGS", "XREF",
    };

    [GeneratedRegex(@"\G[\s,]*(?<name>[A-Z][A-Z0-9-]*)(?<sub>(?:\s*(?:""[^""]*""|'[^']*'|\((?:[^()""']|""[^""]*""|'[^']*')*\)))*)(?=[\s,]|$)",
        RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex SetOption();

    /// <summary>Can the Micro Focus option <paramref name="option"/>, as written (<c>NOTRUNC</c>, <c>NO-BOUND</c>, <c>ASSIGN"DYNAMIC"</c>), change what a correct program does or how it is
    /// read, as far as is known here?</summary>
    internal static bool SetMayChangeResults(string option) => MayChangeResults(option, HarmlessSetOptions);

    /// <summary>Micro Focus' $SET lines of <paramref name="lines"/>, a source text or a library text whose reference format is fixed form, free form, or (null) not known yet: a line of its own,
    /// anywhere in the text, that begins with $SET from position 1 on or, behind a sequence area, in the indicator area, and lists options. SOURCEFORMAT"FREE" and SOURCEFORMAT"FIXED" act as the
    /// SOURCE FORMAT directive does, and every other option is ignored.
    /// <para>No conforming program holds such a line. No text-word begins with $SET, and the currency sign is no indicator. A fixed-form line whose sequence area holds the characters, with an
    /// indicator after it, is a line of the program (ISO §2023:6.3.2) unless it can be none: it stands before the first word of the source text, or it lists an option with the value
    /// against its name, <c>ASSIGN"DYNAMIC"</c>, where COBOL text has a separator before the literal (§2023:8.3.5 SR5).</para></summary>
    internal static List<OptionLine> SetLinesIn(ReadOnlySpan<PhysicalLine> lines, bool? isFixed, bool isSourceText)
    {
        var found = new List<OptionLine>();
        bool beforeText = isSourceText;
        for (int i = 0; i < lines.Length; i++)
        {
            string text = lines[i].Text;
            if (SourceFormat().Match(text) is { Success: true } directive) isFixed = CobolKeywords.Same(directive.Groups["format"].Value, "FIXED");
            bool before = beforeText;
            beforeText = before && IsBlankOrComment(text, isFixed);
            int at = SkipSpaces(text, 0);
            if (!IsSet(text, at))
            {
                // Behind a sequence number: the line has the positions of fixed form, so what follows margin R is not the list's.
                at = FixedTextAt - 1;
                if (!IsSet(text, at)) continue;
                if (text.Length > MarginR) text = text[..MarginR];
            }
            if (OptionsOf(text[at..], SetOption(), SetWord.Length) is not { Count: > 0 } options) continue;
            if (at < FixedTextAt - 1 && isFixed is not false && !(before && !FirstWords.Contains(WordAt(options[0], 0))) && text.Length >= FixedTextAt && text[FixedTextAt - 1] is ' ' or '*' or '/' or '-' or 'D' or 'd'
                && !options.Exists(static option => option.IndexOfAny(['"', '\'']) is > 0 and var quote && quote == WordAt(option, 0).Length)) continue;
            bool? asked = null;
            foreach (string option in options) asked = FormatOf(option) ?? asked;
            isFixed = asked ?? isFixed;
            beforeText = before;
            found.Add(new OptionLine(i, at, [.. options.Where(static option => FormatOf(option) is null)], asked));
        }
        return found;
    }

    private const string SetWord = "$SET";

    [GeneratedRegex(@"^.{0,6}\s*>>\s*SOURCE\s.*\b(?<format>FREE|FIXED)\b", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex SourceFormat();

    /// <summary>The character position of margin R in fixed form.</summary>
    private const int MarginR = 72;

    private static bool IsSet(string text, int at) =>
        text.Length > at + SetWord.Length && string.Compare(text, at, SetWord, 0, SetWord.Length, StringComparison.OrdinalIgnoreCase) == 0 && text[at + SetWord.Length] == ' ';

    /// <summary>The reference format <paramref name="option"/> asks for: true fixed form, false free form, null when it is another option or another format.</summary>
    private static bool? FormatOf(string option)
    {
        string name = WordAt(option, 0);
        if (!CobolKeywords.Same(name, "SOURCEFORMAT")) return null;
        string value = option[name.Length..].Trim(' ', '(', ')', '"', '\'');
        return CobolKeywords.Same(value, "FREE") ? false : CobolKeywords.Same(value, "FIXED") ? true : null;
    }

    /// <summary>The option lines of <paramref name="lines"/>, a source text whose reference format is fixed form, free form, or (null) not known yet.</summary>
    internal static List<OptionLine> In(ReadOnlySpan<PhysicalLine> lines, bool? isFixed)
    {
        var found = new List<OptionLine>();
        bool beforeUnit = true;
        for (int i = 0; i < lines.Length; i++)
        {
            string text = lines[i].Text;
            if (beforeUnit)
            {
                if (IsBlankOrComment(text, isFixed)) continue;
                if (OptionWordAt(text, isFixed) is { } at && OptionsOf(text[at..], Option(), WordAt(text, at).Length) is { } options)
                {
                    found.Add(new OptionLine(i, at, options));
                    continue;
                }
            }
            // The end marker of a contained program is followed by its container's, and each may be the last line before another unit.
            beforeUnit = EndsUnit(text, isFixed);
        }
        return found;
    }

    /// <summary>The 0-based index of the first position of program text in a fixed-form line.</summary>
    private const int FixedTextAt = 7;

    /// <summary>The words a compilation unit's text begins with, and those of the two text manipulation statements.</summary>
    private static readonly HashSet<string> FirstWords = new(CobolKeywords.Comparer)
        { "IDENTIFICATION", "ID", "PROGRAM-ID", "FUNCTION-ID", "CLASS-ID", "INTERFACE-ID", "COPY", "REPLACE" };

    /// <summary>Where the word CBL or PROCESS stands in <paramref name="line"/> when it heads an option line, or null: the line's first word, in fixed form
    /// from position 1 on (IBM lets it begin anywhere) unless the line is one of the program from position 8 on, or the first word of the program text
    /// behind a sequence area.</summary>
    private static int? OptionWordAt(string line, bool? isFixed)
    {
        int first = SkipSpaces(line, 0);
        if (isFixed is not false && line.Length > FixedTextAt && line[FixedTextAt - 1] == ' ')
        {
            int text = SkipSpaces(line, FixedTextAt);
            if (IsOptionWord(line, text)) return text;
            if (first < FixedTextAt - 1 && FirstWords.Contains(WordAt(line, text))) return null;   // CBL is the sequence area's
        }
        return IsOptionWord(line, first) ? first : null;
    }

    private static int SkipSpaces(string line, int from)
    {
        while (from < line.Length && line[from] == ' ') from++;
        return from;
    }

    private static bool IsOptionWord(string line, int at) =>
        WordAt(line, at) is var word && (CobolKeywords.Same(word, "CBL") || CobolKeywords.Same(word, "PROCESS"));

    private static string WordAt(string line, int at)
    {
        int end = at;
        while (end < line.Length && (char.IsAsciiLetterOrDigit(line[end]) || line[end] == '-')) end++;
        return line[at..end];
    }

    /// <summary>The options <paramref name="text"/> lists after its first <paramref name="after"/> characters, each of the form <paramref name="form"/>, or null when what follows is no list of options.</summary>
    private static List<string>? OptionsOf(string text, Regex form, int after)
    {
        int at = after;
        var options = new List<string>();
        string list = text.TrimEnd(' ');
        if (list.EndsWith('.')) list = list[..^1].TrimEnd(' ');
        while (at < list.Length && list.AsSpan(at).IndexOfAnyExcept(' ', ',') >= 0)
        {
            var option = form.Match(list, at);
            if (!option.Success) return null;
            options.Add(option.Groups["name"].Value + option.Groups["sub"].Value);
            at = option.Index + option.Length;
        }
        return options;
    }

    private static bool IsBlankOrComment(string line, bool? isFixed)
    {
        static bool Passes(ReadOnlySpan<char> text) =>
            text.IsWhiteSpace() || text.TrimStart(' ').StartsWith("*>", StringComparison.Ordinal) || text.TrimStart(' ').StartsWith(">>", StringComparison.Ordinal);
        if (Passes(line)) return true;
        return isFixed is not false && line.Length >= FixedTextAt && (line[FixedTextAt - 1] is '*' or '/' || Passes(line.AsSpan(FixedTextAt - 1)));
    }

    /// <summary>Does <paramref name="line"/> hold the end marker of a unit, after which another unit's option lines may stand?</summary>
    private static bool EndsUnit(string line, bool? isFixed) =>
        isFixed is not false && line.Length > FixedTextAt && line[FixedTextAt - 1] == ' ' && EndMarker().IsMatch(line[FixedTextAt..])
        || isFixed is not true && EndMarker().IsMatch(line);

    [GeneratedRegex(@"^\s*END\s+(PROGRAM|FUNCTION|CLASS|INTERFACE)\s", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex EndMarker();
}
