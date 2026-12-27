// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.CommandLine;
using System.Text;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// An argument <c>@FILE</c>: the file's words stand in its place. White space separates them, a line that begins with <c>#</c> is a comment, and
/// between quotation marks a word may hold white space and line ends, a mark written twice being one of the word. A word of the file that begins with
/// <c>@</c> names a further file, but not one written with a quotation mark: it is what it says. A build tool can so pass any text, a description of
/// several lines and a folder named <c>@books</c> among it.
/// </summary>
internal static class ResponseFile
{
    /// <summary>One word, and whether a quotation mark was in it.</summary>
    internal readonly record struct Word(string Text, bool Quoted)
    {
        /// <summary>The file this word stands for, or null when it stands for itself.</summary>
        internal string? File => !Quoted && Text.Length > 1 && Text[0] == '@' ? Text[1..] : null;
    }

    /// <summary>Parse <paramref name="args"/>, with the words of each response file in the file's place. A file that cannot be read is the one error.</summary>
    /// <param name="command">The command.</param>
    /// <param name="args">Its arguments.</param>
    /// <param name="read">Takes each file read, by full path.</param>
    internal static ParseResult Parse(Command command, IReadOnlyList<string> args, List<string> read)
    {
        var words = new List<string>();
        // The parser would read a file for a word that is meant as it is written, so it reads none; it reports the one that failed, beside a source, whose absence
        // would be an error too.
        return Expand([.. args.Select(a => new Word(a, Quoted: false))], [], words, read) is not { } problem
            ? command.Parse(words, new ParserConfiguration { ResponseFileTokenReplacer = null })
            : command.Parse(["@problem", "source"], new ParserConfiguration
            {
                ResponseFileTokenReplacer = (string _, out IReadOnlyList<string>? none, out string? why) =>
                {
                    (none, why) = (null, problem);
                    return false;
                },
            });
    }

    /// <summary>Add <paramref name="given"/> to <paramref name="words"/>, those of the files it names in their place; why a file has none, or null.</summary>
    private static string? Expand(IReadOnlyList<Word> given, IReadOnlyList<string> within, List<string> words, List<string> read)
    {
        foreach (var word in given)
        {
            if (word.File is not { } file)
            {
                words.Add(word.Text);
                continue;
            }
            string path = Path.GetFullPath(file);
            if (within.Contains(path)) return $"The response file '{file}' names itself.";
            try
            {
                string text = System.IO.File.ReadAllText(path);
                read.Add(path);
                if (Expand(Words(text), [.. within, path], words, read) is { } problem) return problem;
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                return $"The response file '{file}' cannot be read: {e.Message}";
            }
        }
        return null;
    }

    internal static List<Word> Words(string text)
    {
        var words = new List<Word>();
        bool lineBegins = true;
        for (int at = 0; at < text.Length;)
        {
            if (char.IsWhiteSpace(text[at]))
            {
                lineBegins |= text[at++] == '\n';
                continue;
            }
            if (lineBegins && text[at] == '#')
            {
                while (at < text.Length && text[at] != '\n') at++;
                continue;
            }
            lineBegins = false;
            var word = new StringBuilder();
            bool marked = false;
            for (bool quoted = false; at < text.Length && (quoted || !char.IsWhiteSpace(text[at])); at++)
                if (text[at] != '"') word.Append(text[at]);
                else if (quoted && at + 1 < text.Length && text[at + 1] == '"') word.Append(text[at++]);
                else (quoted, marked) = (!quoted, true);
            words.Add(new(word.ToString(), marked));
        }
        return words;
    }
}
