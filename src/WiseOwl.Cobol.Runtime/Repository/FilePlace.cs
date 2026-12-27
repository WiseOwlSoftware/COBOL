// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.Repository;

/// <summary>Which file a path names, for the compiler, which must not write over a file it reads. Two paths have one key exactly when they lead to
/// one file: by the host's own identity of it (<see cref="HostFile.IdentityAt"/>), so a relative path, another case on a file system that folds
/// case, a link to the file and a link in its directory all give the file's key. A file not there yet has the identity of the nearest directory
/// that is there and the names below it.</summary>
public static class FilePlace
{
    /// <summary>The key of the file <paramref name="path"/> names now. It means nothing but equality, and only while the file is not replaced.</summary>
    public static string KeyOf(string path)
    {
        string full = Path.GetFullPath(path);
        string names = "";
        for (string? at = full; at is not null; at = Path.GetDirectoryName(at))
        {
            if (HostFile.IdentityAt(at) is { } identity)
                return string.Create(CultureInfo.InvariantCulture, $"{identity.Volume:x}:{identity.File:x}/{HostFile.PhysicalFileKey(names)}");
            names = Path.GetFileName(at) + "/" + names;
        }
        return HostFile.PhysicalFileKey(LinksFollowed(full));   // a host that gives no identities
    }

    /// <summary><paramref name="full"/>, a full path, with each link in it replaced by what it leads to.</summary>
    internal static string LinksFollowed(string full)
    {
        string reached = Path.GetPathRoot(full) ?? "";
        foreach (string name in full[reached.Length..].Split(Path.DirectorySeparatorChar, StringSplitOptions.RemoveEmptyEntries))
        {
            reached = Path.Combine(reached, name);
            FileSystemInfo entry = new FileInfo(reached);
            if (entry.LinkTarget is not null && entry.ResolveLinkTarget(returnFinalTarget: true) is { } target) reached = target.FullName;
        }
        return reached;
    }
}
