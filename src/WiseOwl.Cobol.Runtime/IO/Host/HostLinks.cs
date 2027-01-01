// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The one reading of symbolic links and directory links (on Windows junctions too) in a path. A file connector has its physical file by the path that is reached
/// (<see cref="FileConnector.Associate"/>), so the run unit's tables, the locks and logs beside the file and what takes the file's place all know it by one path, whatever name a program came by. A
/// hard link is no link here: each name of such a file is as good as the other, and the host does not say what the others are.
/// </summary>
internal static class HostLinks
{
    /// <summary>More links than this on one path lead nowhere: as many as the host itself follows.</summary>
    private static readonly int Limit = OperatingSystem.IsWindows() ? 63 : 40;

    /// <summary>The path that the absolute path <paramref name="full"/> leads to now, with no link left in it; the components that do not exist stay as they are. <paramref name="full"/> itself when
    /// there is no link on the way, which costs one question for each component. Throws an <see cref="IOException"/> for links that lead in a circle.</summary>
    /// <param name="full">The absolute path.</param>
    /// <param name="link">Where the link is that the last name of the path itself is, by a path whose directories are no links: what the removal of that name removes. Null when that name is no link.</param>
    internal static string Follow(string full, out string? link)
    {
        link = null;
        string reached = Path.GetPathRoot(full) ?? "";
        if (reached.Length == 0 || IsDevice(full)) return full;
        int links = 0;
        var ahead = new Stack<string>();
        Push(full[reached.Length..]);
        while (ahead.TryPop(out string? name))
        {
            if (name == "..")
            {
                reached = Path.GetDirectoryName(reached) ?? reached;
                continue;
            }
            string next = Path.Combine(reached, name);
            if (TargetOf(next) is not { } target)
            {
                reached = next;
                continue;
            }
            if (++links > Limit) throw new IOException($"more than {Limit} links in '{full}'");
            if (ahead.Count == 0 && !Path.EndsInDirectorySeparator(full)) link ??= next;
            string root = Path.GetPathRoot(target) ?? "";
            if (root.Length > 0) reached = Path.IsPathFullyQualified(target) ? root : Path.GetPathRoot(reached)!;   // on Windows "\data\a.dat" is on the drive of the link
            Push(target[root.Length..]);
        }
        // Links that the host makes up as it goes (/proc/self/fd/0) do not say a path that leads where they lead.
        return links == 0 || HostFile.IdentityAt(full) != HostFile.IdentityAt(reached) ? full : reached;

        void Push(string names)
        {
            string[] split = names.Split([Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar], StringSplitOptions.RemoveEmptyEntries);
            for (int i = split.Length - 1; i >= 0; i--)
                if (split[i] != ".") ahead.Push(split[i]);
        }
    }

    /// <summary>Whether the symbolic link with <paramref name="identity"/> that stood at <paramref name="link"/> is there now. Without an identity any link there is that one.</summary>
    internal static bool IsThere(string link, PhysicalFileIdentity? identity) =>
        TargetOf(link) is not null && (identity is null || IdentityOf(link) is not { } there || there == identity);

    /// <summary>The identity of the symbolic link at <paramref name="link"/> itself, or null when the host does not tell.</summary>
    internal static PhysicalFileIdentity? IdentityOf(string link) => HostFile.Told(HostFileIdentity.OfTheNameAt(link));

    /// <summary>What the link at <paramref name="path"/> says; null when there is no link, and when the host does not let this process look.</summary>
    private static string? TargetOf(string path)
    {
        try
        {
            if (!OperatingSystem.IsWindows()) return new FileInfo(path).LinkTarget;
            var attributes = new FileInfo(path).Attributes;   // one question, where the target costs a handle
            if ((int)attributes == -1 || !attributes.HasFlag(FileAttributes.ReparsePoint)) return null;
            return attributes.HasFlag(FileAttributes.Directory) ? new DirectoryInfo(path).LinkTarget : new FileInfo(path).LinkTarget;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or NotSupportedException) { return null; }   // the OPEN's own look says what is wrong
    }

    /// <summary>A name of a Windows device, which has no links in it, and may not bear to be asked.</summary>
    private static bool IsDevice(string full) => full.StartsWith(@"\\.\", StringComparison.Ordinal);
}
