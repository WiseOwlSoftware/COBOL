// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The name of a hatch recording's site (<see cref="UnconvertedStatements.Site"/>; kb/Work PB6848): <c>project/relative/File.cs#Member</c>, taken from the compiler's
/// <c>[CallerFilePath]</c> and <c>[CallerMemberName]</c>, with the path cut at the repository's <c>src</c> folder so the text is the same on every machine (the tree hash
/// and <c>UnconvertedCSharpSites.json</c> read it).
/// </summary>
internal static class SiteName
{
    /// <summary>The site <paramref name="member"/> of <paramref name="file"/>.</summary>
    public static string Of(string file, string member)
    {
        string path = file.Replace('\\', '/');
        int src = path.LastIndexOf("/src/", StringComparison.Ordinal);
        path = src >= 0 ? path[(src + "/src/".Length)..] : path[(path.LastIndexOf('/') + 1)..];
        return $"{path}#{member}";
    }
}
