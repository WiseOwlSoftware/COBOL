// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance.Listing;

/// <summary>
/// ⛔ A LISTING ON EVERY OUTCOME THAT READ THE SOURCE (DESIGN-listing.md sections 4.4 and 4.6; section 10 item 8). The listing's
/// one exit builds from what the compilation deposited, never from which return it took, so each kind of outcome is a case:
/// the sections present, the <see cref="ListingSectionStatus"/> of each, the outcome the header names and the file written.
/// <see cref="Listing1985Tests.AFailedCompilation_StillListsItsSource"/> holds the front-end, bind and missing-source cases of
/// the 1985 minimum; this class holds the rest, and the listed pass of a failed parse (section 4.4). A backend error has no
/// source that reaches it (it is Roslyn refusing generated C#, a compiler defect: <c>IntrinsicFloatLaneArgumentRunDriftTests</c>
/// treats it as one); the exit cannot tell it from the other late returns, and <c>ListingOutcomeMapTests</c> of the Unit assembly
/// holds the outcome map total.
/// </summary>
public sealed class ListingOutcomeTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("listingoutcome");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private const string Program = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OUTCOME.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   DISPLAY "OUTCOME".
                   STOP RUN.
        """;

    private string Source(string text = Program)
    {
        string source = Path.Combine(_dir, "outcome.cob");
        File.WriteAllText(source, text);
        return source;
    }

    /// <summary>Compile, and hold every listing produced to the JSON contract (DESIGN-listing.md section 10 item 5).</summary>
    private static CompilerDriver.Result Compile(CompilerDriver.Options options)
    {
        var result = CompiledProgramCache.CompileCold(options);
        if (result.Listing is { } listing) ListingJsonContract.AssertHolds(listing);
        return result;
    }

    /// <summary>Every section (DESIGN-listing.md section 4.3): the source (the source text was read), the programs (the parser built a
    /// tree), the diagnostics (always: what was reported), the options and the statistics (always: the standard sections, step 5).</summary>
    private static void AssertEverySectionProduced(ListingDocument listing) =>
        Assert.Equal([(ListingSection.Source, true, (string?)null), (ListingSection.Programs, true, null), (ListingSection.Diagnostics, true, null),
             (ListingSection.Options, true, null), (ListingSection.Statistics, true, null)],
            listing.Sections.Select(s => (s.Section, s.Produced, s.Reason)));

    /// <summary>Check-only (a library caller's parse and bind, no code generated) is a success that still lists.</summary>
    [Fact]
    public void CheckOnly_ListsTheSource()
    {
        string source = Source();
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), CheckOnly: true, Listing: new ListingRequest()));
        Assert.Equal(CompilerDriver.Outcome.Success, result.Status);
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        Assert.Equal(ListingOutcome.Success, listing.Header.Outcome);
        AssertEverySectionProduced(listing);
        Assert.Equal(File.ReadAllText(source).Split('\n').Length, listing.Lines.Count);
        Assert.Equal("OUTCOME", Assert.Single(listing.Programs).Name);
        string lst = Path.Combine(_dir, "outcome" + ListingOutput.Extension(ListingFormats.Text));
        Assert.Equal([Path.GetFullPath(lst)], result.OutputFiles);
        Assert.False(File.Exists(Path.Combine(_dir, "outcome.dll")));
    }

    /// <summary>The host refuses a write of the compilation's output (the last return of the compilation): the outcome is
    /// OutputNotWritable and the listing, whose own path is writable, is still written (DESIGN-listing.md section 4.6).</summary>
    [Fact]
    public void ARefusedOutputWrite_StillWritesTheListing()
    {
        string source = Source();
        // A directory where the assembly's PDB is renamed into place: every back end writes the PDB beside the assembly through
        // OutputFileProtocol, so the host refuses the rename on every back end and operating system. (A directory at the
        // assembly's own path is refused before the source is read, Options.OutputPathFault; the generated C# is written by
        // the C# back end alone, so it is no trigger for the IL back ends.)
        string dll = Path.Combine(_dir, "outcome.dll");
        Directory.CreateDirectory(Path.ChangeExtension(dll, ".pdb"));
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), dll, Listing: new ListingRequest()));
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        Assert.Contains(result.Diagnostics.Errors(), e => e.ToString().StartsWith("cannot write the output of ", StringComparison.Ordinal));
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        Assert.Equal(ListingOutcome.OutputNotWritable, listing.Header.Outcome);
        AssertEverySectionProduced(listing);
        string lst = Path.GetFullPath(Path.Combine(_dir, "outcome" + ListingOutput.Extension(ListingFormats.Text)));
        Assert.Contains(lst, result.OutputFiles);
        Assert.Contains("DISPLAY \"OUTCOME\".", File.ReadAllText(lst), StringComparison.Ordinal);
    }

    /// <summary>An output that names no file in a directory is refused before the source is read: nothing to list.</summary>
    [Fact]
    public void AnOutputRefusedBeforeTheSourceIsRead_ListsNothing()
    {
        string source = Source();
        string root = Path.GetPathRoot(Path.GetFullPath(_dir))!;
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), root, Listing: new ListingRequest()));
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        Assert.Null(result.Listing);
        Assert.Empty(result.OutputFiles);
    }

    /// <summary>A listing the host refuses to write is one error and the compilation is OutputNotWritable, like one whose
    /// assembly the host refuses; the command prints the error and exits 73 (the manual's command-line page). The assembly is there,
    /// the document is still returned, and it names the outcome of the compilation it lists (DESIGN-listing.md section 4.6).</summary>
    [Fact]
    public void ARefusedListingWrite_IsOneError_AndTheOutputIsNotWritable()
    {
        string source = Source();
        string taken = Path.Combine(_dir, "taken");
        Directory.CreateDirectory(taken + ListingOutput.Extension(ListingFormats.Text));   // a directory at the listing's path
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), Path.Combine(_dir, "outcome.dll"),
            Listing: new ListingRequest(OutputBase: taken)));
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        using var output = new StringWriter();
        using var errors = new StringWriter();
        Assert.Equal(73, WiseOwl.Cobol.Cli.Program.Report(result, output, errors));
        Assert.Contains($"cannot write the listing '{taken}", errors.ToString(), StringComparison.Ordinal);
        var error = Assert.Single(result.Diagnostics.Errors());
        Assert.StartsWith($"cannot write the listing '{taken}{ListingOutput.Extension(ListingFormats.Text)}': ", error.ToString(), StringComparison.Ordinal);
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        Assert.Equal(ListingOutcome.Success, listing.Header.Outcome);
        AssertEverySectionProduced(listing);
        Assert.DoesNotContain(result.OutputFiles, f => f.EndsWith(ListingOutput.Extension(ListingFormats.Text), StringComparison.Ordinal));
        Assert.True(File.Exists(Path.Combine(_dir, "outcome.dll")));
    }

    /// <summary>A directory of the listing's path that is not there is created, as the assembly's is (<c>-o</c>); a file where the directory would be, and a
    /// place that names no file, are faults of the command line, found before the source is compiled.</summary>
    [Fact]
    public void AListingInADirectoryThatIsNotThere_IsWritten()
    {
        string source = Source();
        string dll = Path.Combine(_dir, "made.dll");
        string deeper = Path.Combine(_dir, "not-there", "deeper", "made");
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), dll, Listing: new ListingRequest(OutputBase: deeper)));
        Assert.True(result.Success, string.Join("\n", result.Diagnostics));
        Assert.True(File.Exists(deeper + ListingOutput.Extension(ListingFormats.Text)));

        foreach (string refused in (string[])[Path.Combine(dll, "made"), deeper + Path.DirectorySeparatorChar])
        {
            var fault = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), Path.Combine(_dir, "none.dll"), Listing: new ListingRequest(OutputBase: refused)));
            Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, fault.Status);
            Assert.StartsWith($"listing output '{refused}' ", Assert.Single(fault.Diagnostics.Errors()).ToString(), StringComparison.Ordinal);
            Assert.False(File.Exists(Path.Combine(_dir, "none.dll")));
        }
    }

    /// <summary>The DEFAULT place of a listing is beside the output assembly, in a directory the backend makes when
    /// the compilation reaches it. A compilation that fails before the backend (a bind error here) still lists its source, so
    /// the compilation makes that directory; the listing is the output such a compilation is read for.</summary>
    [Fact]
    public void AFailedCompilation_ListsBesideAnAssemblyInADirectoryItNeverMade()
    {
        string source = Source(Program.Replace("DISPLAY \"OUTCOME\".", "DISPLAY \"OUTCOME\" FOO BAR BAZ.", StringComparison.Ordinal));
        string dll = Path.Combine(_dir, "new-directory", "outcome.dll");
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Of(85), dll, Listing: new ListingRequest()));
        Assert.Equal(CompilerDriver.Outcome.BindError, result.Status);
        Assert.DoesNotContain(result.Diagnostics.Errors(), e => e.ToString().StartsWith("cannot write the listing", StringComparison.Ordinal));
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        Assert.Equal(ListingOutcome.BindError, listing.Header.Outcome);
        string lst = Path.GetFullPath(Path.Combine(_dir, "new-directory", "outcome" + ListingOutput.Extension(ListingFormats.Text)));
        Assert.Contains(lst, result.OutputFiles);
        Assert.Contains("FOO BAR BAZ", File.ReadAllText(lst), StringComparison.Ordinal);
        Assert.False(File.Exists(dll));
    }

    /// <summary>
    /// The listed pass of a failed parse (DESIGN-listing.md section 4.4): a <c>&gt;&gt;SOURCE FORMAT IS
    /// FREE</c> in an exception-checking PERFORM's WHEN phrase and a syntax error after END-PERFORM. §2023:14.9.28.4 GR14 places an
    /// implicit POP ALL immediately before the END-PERFORM phrase, so only the lines between the directive and END-PERFORM are free
    /// form. The pass that reads them so is the one whose diagnostics are reported, and the listing describes that same pass: the
    /// line the reported syntax error names is a listed line holding the offending word.
    /// </summary>
    [Fact]
    public void AFailedParse_ListsThePassWhoseDiagnosticsAreReported()
    {
        string[] lines =
        [
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. PB1066L.",
            "       PROCEDURE DIVISION.",
            "           PERFORM",
            "               DISPLAY \"IMP1\"",
            "           WHEN EC-SIZE",
            "       >>SOURCE FORMAT IS FREE",
            "               DISPLAY \"HANDLER\"",
            "           END-PERFORM",
            "           FOO BAR BAZ.",
            "           STOP RUN.",
        ];
        string source = Source(string.Join("\n", lines));
        var result = Compile(new CompilerDriver.Options(source, EditionInfo.Latest, Path.Combine(_dir, "outcome.dll"), Listing: new ListingRequest()));
        Assert.Equal(CompilerDriver.Outcome.FrontendError, result.Status);
        // The reported diagnostics name the program's own error.
        Assert.Contains(result.Diagnostics.Errors(), e => e.Message.Contains("'FOO'", StringComparison.Ordinal));

        var listing = Assert.IsType<ListingDocument>(result.Listing);
        Assert.Equal(ListingOutcome.FrontendError, listing.Header.Outcome);
        Assert.Equal(lines.Length, listing.Lines.Count);
        int directive = Array.FindIndex(lines, l => l.Contains(">>SOURCE", StringComparison.Ordinal)) + 1;   // 1-based
        int endPerform = Array.FindIndex(lines, l => l.Contains("END-PERFORM", StringComparison.Ordinal)) + 1;
        foreach (var line in listing.Lines)
            Assert.Equal(line.FileLine > directive && line.FileLine < endPerform ? ListingLineForm.Free : ListingLineForm.Fixed, line.Form);
        int foo = Array.FindIndex(lines, l => l.Contains("FOO", StringComparison.Ordinal)) + 1;
        Assert.Contains(result.Diagnostics.Errors(), e => e.ToString().Contains($"outcome.cob({foo},", StringComparison.Ordinal) && e.Message.Contains("'FOO'", StringComparison.Ordinal));
        var fooLine = listing.Lines.Single(l => l.FileLine == foo);
        Assert.Contains("FOO", fooLine.Text, StringComparison.Ordinal);
        // Step 3's anchoring (section 4.4): each reported syntax error is placed on the line, and at the column, its record names in
        // the listed pass; the one naming FOO on FOO's line, at FOO (column 12 of the line as written).
        var error = Assert.Single(listing.Diagnostics, d => d.Message.Contains("'FOO'", StringComparison.Ordinal));
        Assert.Equal((fooLine.Number, 1, foo, lines[foo - 1].IndexOf("FOO", StringComparison.Ordinal) + 1),
            (error.Line, error.File, error.FileLine, error.Column));
        Assert.Contains(error.Id, fooLine.Diagnostics);
        foreach (var record in result.Diagnostics.Where(d => d.IsError))
        {
            var at = Assert.NotNull(record.Location);
            var placed = Assert.Single(listing.Diagnostics, d => d.Message == record.Message && d.Code == record.Code);
            Assert.Equal((at.Line + 1, at.Column + 1), (placed.FileLine, placed.Column));
        }
    }
}
