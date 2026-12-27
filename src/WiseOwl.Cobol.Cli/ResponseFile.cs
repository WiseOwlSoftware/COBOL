// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// An argument <c>@FILE</c>: the file's words stand in its place. White space separates them, a line that begins with <c>#</c> is a comment, and
/// between quotation marks a word may hold white space and line ends, a mark written twice being one of the word. A build tool can so
/// pass any text, as a description of several lines.
/// </summary>
internal static class ResponseFile
{
    /// <summary>The words of the file <paramref name="path"/>, or why there are none.</summary>
    internal static bool TryRead(string path, out IReadOnlyList<string>? words, out string? problem)
    {
        try
        {
            words = Words(File.ReadAllText(path));
            problem = null;
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            words = null;
            problem = $"The response file '{path}' cannot be read: {e.Message}";
            return false;
        }
    }

    internal static List<string> Words(string text)
    {
        var words = new List<string>();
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
            for (bool quoted = false; at < text.Length && (quoted || !char.IsWhiteSpace(text[at])); at++)
                if (text[at] != '"') word.Append(text[at]);
                else if (quoted && at + 1 < text.Length && text[at + 1] == '"') word.Append(text[at++]);
                else quoted = !quoted;
            words.Add(word.ToString());
        }
        return words;
    }
}
