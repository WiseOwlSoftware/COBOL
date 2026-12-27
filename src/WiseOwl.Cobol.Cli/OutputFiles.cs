// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Cli;

/// <summary>The files a command line has the compiler read and write, by full path: a file it would write over one it reads, or over another one it writes, is a mistake
/// of the command line, found before anything is lost.</summary>
internal sealed class OutputFiles
{
    private readonly Dictionary<string, string> _named = new(OperatingSystem.IsWindows() || OperatingSystem.IsMacOS() ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal);   // not a COBOL word: a file path
    private readonly List<string> _conflicts = [];

    /// <summary>What is wrong, one text for each file.</summary>
    internal IReadOnlyList<string> Conflicts => _conflicts;

    /// <summary>The command reads <paramref name="path"/>.</summary>
    internal void Reads(string path)
    {
        if (Full(path) is { } full) _named.TryAdd(full, "the command reads it");
    }

    /// <summary>The option <paramref name="option"/> writes <paramref name="path"/>.</summary>
    internal void Writes(string option, string path)
    {
        if (Full(path) is not { } full) return;
        if (_named.TryGetValue(full, out string? already)) _conflicts.Add($"{option}: '{path}' cannot be written: {already}.");
        else _named.Add(full, $"{option} writes it");
    }

    /// <summary>The full path, or null for a name that is none, which the compilation refuses where it uses it.</summary>
    private static string? Full(string path)
    {
        try { return Path.GetFullPath(path); }
        catch (ArgumentException) { return null; }
    }
}
