// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>Where the library text a COPY statement names is, and its text (§2023:7.2.3.4 GR1–GR3; the DOC-A.1-40
/// determination in docs/CONFORMANCE.md §7): the library places, the text-name's suffixes and case probing, the
/// OF / IN library, and the read. The seam <see cref="CopyProcessor"/> asks (DESIGN-architecture-review §8.3, R0-0029);
/// it knows nothing of the COPY statement's syntax or its REPLACING phrase.
/// <para>Every probe and read goes through the compilation's ambient-input gateway <paramref name="inputs"/> (kb/Work
/// PB985), so the record names each library text the group incorporated AND each candidate that was not there.</para></summary>
internal sealed class CopyTextLocator(IEnumerable<string>? searchPaths, CompilationInputs inputs)
{
    /// <summary>The text of the library text at <paramref name="copybookPath"/> (a path <see cref="FindCopybook"/>
    /// returned), read through <see cref="SourceTextFindings.Read"/>, the one funnel the main source is read by too; null
    /// when a marked file is not well-formed in its encoding, which that read reports (COBOL5434; A.1 items 25 and 26,
    /// kb/Work PB1397).</summary>
    internal string? ReadLibraryText(string copybookPath, DiagnosticBag? diagnostics)
        => SourceTextFindings.Read(inputs, copybookPath, diagnostics);

    /// <summary>The suffixes tried, in order, after a text-name as spelled (the DOC-A.1-40 determination —
    /// GnuCOBOL's list and order; see <see cref="LocateInLibrary"/>).</summary>
    private static readonly string[] CopybookSuffixes = [".CPY", ".CBL", ".COB", ".cpy", ".cbl", ".cob"];

    /// <summary>The configured search paths, fixed at construction (<see cref="LibraryPlaces"/>).</summary>
    private readonly string[] _searchPaths = [.. searchPaths ?? []];

    /// <summary>The places searched for library text, in order — THE default COBOL library of the DOC-A.1-40
    /// determination (§2023:7.2.3.4 GR3 "The implementor defines the mechanism for identifying the default COBOL
    /// library"; GnuCOBOL's order, CLAUDE.md rule 1): the compiler process's current working directory, then each
    /// configured search path (<c>--copy DIR</c> in command-line order, then the <c>--nist</c> copylib) — and nothing
    /// else, so the source file's own directory is searched only when it is one of these.</summary>
    internal IEnumerable<string> LibraryPlaces()
    {
        yield return inputs.GetWorkingDirectory();
        foreach (var searchPath in _searchPaths) yield return searchPath;
    }

    /// <summary>The library text <paramref name="textName"/> names in the directory <paramref name="library"/>: the
    /// name as spelled, then — unless its FILE NAME (the part after the last directory separator) already contains a
    /// period — with each of <see cref="CopybookSuffixes"/> in order; the FIRST regular file that exists IS the
    /// library text, so a text-name names exactly one text in a library (§2023:7.2.3.3 SR3 "Within one COBOL library,
    /// each text-name shall be unique"). A period in a directory part (<c>"../lib/BOOK"</c>) is not an extension, so
    /// that name still takes the suffixes. The returned path names the file as its directory entry spells it
    /// (<see cref="CompilationInputs.LocateFile"/>), not as it was probed: on a case-insensitive file system the
    /// probe <c>BOOK.CPY</c> finds <c>book.cpy</c>, and every consumer — the already-included set, the source origin,
    /// the diagnostics — must see <c>book.cpy</c> (kb/Work PB1680). Null when the library holds no such text.</summary>
    private string? LocateInLibrary(string library, string textName)
    {
        string spelled = Path.Combine(library, textName);   // an absolute name stays as written
        if (inputs.LocateFile(spelled) is { } asWritten) return asWritten;
        if (Path.GetFileName(textName.AsSpan()).Contains('.')) return null;
        foreach (var suffix in CopybookSuffixes)
            if (inputs.LocateFile(spelled + suffix) is { } withSuffix) return withSuffix;
        return null;
    }

    /// <summary>Locate the library text a COPY statement names (§2023:7.2.3.4 GR1–GR3; the DOC-A.1-40 determination in
    /// docs/CONFORMANCE.md §7). Without OF/IN each place of <see cref="LibraryPlaces"/> is a candidate library, tried
    /// in order. With OF/IN, library-name-1 (or literal-2's value) names a subdirectory: the FIRST place holding a
    /// subdirectory of that name IS the library, and the text is located in it alone — GR2 "Library-name-1 names a
    /// resource that shall be available to the compiler and shall provide access to the library text", so there is
    /// no fallback to another library. Null when no text is found (the caller reports CBL3620).
    /// <paramref name="libraryAvailable"/> is whether a place holds the library library-name-1 names (false without
    /// OF/IN): the libraries a compilation has available (<see cref="CopyProcessor.CountLibraries"/>; kb/Work PB5473).</summary>
    internal string? FindCopybook(string textName, string? libraryName, out bool libraryAvailable)
    {
        libraryAvailable = false;
        if (!string.IsNullOrEmpty(libraryName))
        {
            foreach (var place in LibraryPlaces())
            {
                string library = Path.Combine(place, libraryName);
                if (!inputs.DirectoryExists(library)) continue;
                libraryAvailable = true;
                return LocateInLibrary(library, textName);
            }
            return null;
        }
        foreach (var place in LibraryPlaces())
            if (LocateInLibrary(place, textName) is { } found) return found;
        return null;
    }
}
