// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// How often a COMMIT has replaced what a plain file held (an OPEN OUTPUT of the transaction). An OPEN OUTPUT under SHARING WITH ALL OTHER or READ ONLY admits other connectors before the COMMIT
/// (§2023:14.9.27.4 GR4, Table 19), and one of them can stand in the old content when it goes. Its file position indicator is a record number (§2023:9.1.11), which a COMMIT does not change, so it
/// has to look for its record in the new content: the byte where it stood means nothing there.
/// <para>The count is a name in the file's lock directory. It is made before the first byte of the old content goes, and it stays while a connector may be open that saw the file before.</para>
/// </summary>
internal static class ContentReplacements
{
    /// <summary>A WIRE VALUE: what the name begins with; the count follows, in decimal.</summary>
    internal const string Prefix = "replaced-";

    /// <summary>The count for the file whose lock directory is <paramref name="directory"/>: 0 where nothing says otherwise.</summary>
    internal static long CountOf(string directory)
    {
        if (!Directory.Exists(directory)) return 0;
        long count = 0;
        try
        {
            foreach (string path in Directory.EnumerateFiles(directory, Prefix + "*"))
                if (long.TryParse(Path.GetFileName(path.AsSpan())[Prefix.Length..], NumberStyles.None, CultureInfo.InvariantCulture, out long n)) count = Math.Max(count, n);
        }
        catch (DirectoryNotFoundException) { }   // its last user has just removed it
        return count;
    }

    /// <summary>The old content is about to go. For the caller who holds <see cref="HostRegionLocks.AppendByte"/> of the file exclusively, before it cuts the file. One more than the replacements
    /// there were does no harm, so a COMMIT that is done again after a death counts again.</summary>
    internal static void Note(IHostMedium medium, string directory)
    {
        long count = CountOf(directory);
        using (medium.OpenAuxiliary(NameOf(directory, count + 1), FileMode.CreateNew, FileAccess.Write)) { }
        if (count > 0) medium.RetireName(NameOf(directory, count));
    }

    private static string NameOf(string directory, long count) => Path.Combine(directory, Prefix + count.ToString(CultureInfo.InvariantCulture));
}

/// <summary>The bytes asked for are of content that a COMMIT has replaced since the view was told which content it reads (<see cref="FileViewStream.TakeTheContentAsItIs"/>).</summary>
internal sealed class ContentReplacedException(string hostPath) : IOException($"a COMMIT has replaced the content of '{hostPath}'");
