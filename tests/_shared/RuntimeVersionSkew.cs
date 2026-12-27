// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE ONE PLACE A TEST MAKES A RUNTIME VERSION OF ANOTHER MAJOR. A run unit refuses a module whose recorded runtime
/// MAJOR differs from its own, in either direction (<see cref="RuntimeAbi.Skew"/>), so a skew witness needs a version
/// text whose major is not the running runtime's, for EVERY runtime major the project will ship.
/// </summary>
/// <remarks>
/// <para>The skewed text keeps the length of the recorded one: a witness may patch it over the text a compiled module
/// recorded in its user-string heap, whose entries are length-prefixed and so cannot grow or shrink. The next major
/// keeps the digit count except at an all-nines major, where the previous one does (9 → 8, 99 → 98).</para>
/// <para>Each witness takes the skewed text from here rather than building <c>Major + 1</c> itself: at major 9 that
/// gives "10.0.0.0", longer than the recorded "9.0.0.0", so a byte-patch witness would fail in its own setup.
/// Witnesses that compile a fresh string would not notice.</para>
/// </remarks>
internal static class RuntimeVersionSkew
{
    /// <summary>The running runtime's version text, as a compiled module records it.</summary>
    public static string Current { get; } = RuntimeAbi.Version.ToString();

    /// <summary><see cref="Current"/> with its major replaced by another of the same digit count.</summary>
    public static string OtherMajor { get; } = OtherMajorOf(Current);

    /// <summary>Makes the compiled module at <paramref name="dll"/> one another runtime major compiled: every occurrence of the
    /// recorded <see cref="Current"/> text, in <paramref name="encoding"/> (UTF-8 for the repository attribute's blob, UTF-16 for the
    /// user-string heap), becomes <see cref="OtherMajor"/>, in the same number of bytes so every offset of the assembly stays.
    /// Returns the number replaced; a caller asserts it is not zero, because zero means the module records its version
    /// nowhere in that encoding and the fixture damaged nothing.</summary>
    public static int Patch(string dll, System.Text.Encoding encoding)
    {
        byte[] recorded = encoding.GetBytes(Current), skewed = encoding.GetBytes(OtherMajor);
        if (recorded.Length != skewed.Length)
            throw new InvalidOperationException($"the skewed version '{OtherMajor}' is not as long as '{Current}' in {encoding.WebName}");
        return ByteImage.PatchFile(dll, recorded, skewed);
    }

    /// <summary><paramref name="versionText"/> with its major replaced by the next major, or by the previous one when
    /// the next would gain a digit; every other component is kept, so the text keeps its length.</summary>
    public static string OtherMajorOf(string versionText)
    {
        int dot = versionText.IndexOf('.');
        string majorText = dot < 0 ? versionText : versionText[..dot];
        int major = int.Parse(majorText, NumberStyles.None, CultureInfo.InvariantCulture);
        string next = (major + 1).ToString(CultureInfo.InvariantCulture);
        string other = next.Length == majorText.Length ? next : (major - 1).ToString(CultureInfo.InvariantCulture);
        return other + versionText[majorText.Length..];
    }
}
