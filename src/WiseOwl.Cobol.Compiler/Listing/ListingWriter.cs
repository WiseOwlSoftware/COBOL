// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Listing;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>What the listing's exit produced: the document, the files written (none when the request writes none or the host
/// refused each) and the errors the host's refusals are reported as, one per file refused.</summary>
internal sealed record ListingWritten(ListingDocument Document, IReadOnlyList<string> Files, IReadOnlyList<Frontend.Diagnostics.Diagnostic> Errors);

/// <summary>
/// The listing's one exit from a compilation: <c>CompilerDriver.Compile</c> asks it once the
/// body has returned, whatever return the body took. With no source text deposited there is no listing (null); with source,
/// the listing is built once (<see cref="ListingBuilder"/>) and each requested format renders that one document
/// (<see cref="ListingOutput.Write(ListingFormats, ListingDocument, ListingRequest, Stream)"/>), streamed into <c>BASE</c> plus the format's extension, unless the request writes no file. A
/// listing file the host refuses to write is one error, which the driver answers with <c>OutputNotWritable</c>; the other formats are still written.
/// </summary>
internal static class ListingWriter
{
    /// <summary>The path of each file a listing <paramref name="request"/> asks for is written to, in the order of its formats; none when it goes to
    /// standard output.</summary>
    internal static IEnumerable<string> FilesOf(ListingRequest request, string outputDll) =>
        request.WritesFiles ? ListingOutput.Each(request.Formats).Select(format => PathOf(request, outputDll, format)) : [];

    private static string PathOf(ListingRequest request, string outputDll, ListingFormats format) =>
        (request.OutputBase ?? Path.ChangeExtension(outputDll, null)) + ListingOutput.Extension(format);

    public static ListingWritten? Write(ListingFacts facts, ListingOutcome outcome, string? backend)
    {
        if (facts.Frontend is null) return null;
        var document = ListingBuilder.Build(facts, outcome, backend);
        if (!facts.Request.WritesFiles) return new ListingWritten(document, [], []);
        List<string> files = [];
        List<Frontend.Diagnostics.Diagnostic> errors = [];
        foreach (var format in ListingOutput.Each(facts.Request.Formats))
        {
            string path = PathOf(facts.Request, facts.OutputDll, format);
            try
            {
                // The directory of an output is the compilation's to make, the listing's as the assembly's: a compilation that stops
                // before the back end never makes the assembly's, and the listing is what such a compilation is read for.
                if (Path.GetDirectoryName(Path.GetFullPath(path)) is { Length: > 0 } directory)
                    Directory.CreateDirectory(directory);
                using (var file = Create(path))
                    ListingOutput.Write(format, document, facts.Request, file);
                files.Add(Path.GetFullPath(path));
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                errors.Add(Frontend.Diagnostics.Diagnostic.OfTheHost($"cannot write the listing '{path}': {e.Message}"));
            }
        }
        return new ListingWritten(document, files, errors);
    }

    /// <summary>The file, held for this compilation alone. Two builds of one project that write one listing can meet at it, as those of its target
    /// frameworks do, side by side; the later waits for the moment the other writes, and a file held for longer is one the host refuses.</summary>
    private static FileStream Create(string path)
    {
        for (int tries = 1; ; tries++)
            try
            {
                return new FileStream(path, FileMode.Create, FileAccess.Write, FileShare.None, FileBufferSize);   // not a compilation input: the listing the compilation writes
            }
            catch (IOException e) when (tries < 40 && IsHeld(e)) { Thread.Sleep(50); }

        // Another process has the file: a sharing or lock violation of Windows, EAGAIN of Linux and of macOS.
        static bool IsHeld(IOException e) => (e.HResult & 0xFFFF) is var code && (OperatingSystem.IsWindows() ? code is 32 or 33 : code is 11 or 35);
    }

    /// <summary>The bytes the file stream buffers before it writes: each format streams to its file.</summary>
    private const int FileBufferSize = 64 * 1024;
}
