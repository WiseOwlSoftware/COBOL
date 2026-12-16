// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Compiler.Listing;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ NO LISTING ASKED, NO LISTING WRITTEN (DESIGN-listing.md section 9). A compilation whose <c>Options.Listing</c> is null
/// returns no listing, writes no <c>.lst</c>, hashes no file and reads no clock for a program without WHEN-COMPILED; a
/// program that reaches every listing directive compiles without a listing, and the same program with a listing records
/// each directive.
/// </summary>
public sealed class ListingOffDoesNoWorkDriftTests : WiseOwlCobolTestBase
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NOWORK.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
                   COPY NOWORKC.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   DISPLAY X.
                   STOP RUN.
        """;

    private (CompilerDriver.Options Options, string Source) Write(WiseOwl.Cobol.Listing.ListingRequest? listing)
    {
        string src = Path.Combine(TempDir, "nowork.cob");
        File.WriteAllText(src, Source);
        File.WriteAllText(Path.Combine(TempDir, "NOWORKC.cpy"), "       01 X PIC X(4) VALUE \"ABCD\".\n");
        return (new CompilerDriver.Options(src, EditionInfo.Of(85), CopyPaths: [TempDir], Listing: listing), src);
    }

    [Fact]
    public void WithoutAListing_TheCompilationReturnsAndWritesNone()
    {
        var (options, _) = Write(listing: null);
        var result = CompilerDriver.Compile(options, new RoslynBackend());
        Assert.True(result.Success, string.Join("\n", result.Errors));
        Assert.Null(result.Listing);
        Assert.DoesNotContain(result.OutputFiles, f => f.EndsWith(ListingOutput.Extension(ListingFormats.Text), StringComparison.Ordinal));
        Assert.False(result.Inputs.ReadsCompilationTime);
        Assert.Empty(result.Inputs.FileDigests);
    }

    /// <summary>A 2023 program that reaches EVERY recording point of step 4a (DESIGN-listing.md section 4.4): a LISTING directive,
    /// PUSH and POP of its state, a LISTING OFF in library text (the end-of-inclusion restore), a PAGE directive, a DISPLAY
    /// directive with no UPON phrase, COPY ... SUPPRESS REPLACING and a REPLACE statement.</summary>
    private (CompilerDriver.Options Options, string Source) WriteHooks(WiseOwl.Cobol.Listing.ListingRequest? listing)
    {
        string src = Path.Combine(TempDir, "hooks.cob");
        File.WriteAllText(src, string.Join("\n",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. HOOKS.",
            "       REPLACE ==:V:== BY ==VALUE 1==.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       >>PUSH LISTING",
            "       >>LISTING OFF",
            "       01 A PIC 9 :V:.",
            "       >>POP LISTING",
            "       >>PAGE",
            "       >>DISPLAY \"HOOKS\"",
            "       COPY HOOKBOOK SUPPRESS REPLACING ==:N:== BY ==B==.",
            "       PROCEDURE DIVISION.",
            "           STOP RUN."));
        File.WriteAllText(Path.Combine(TempDir, "HOOKBOOK.cpy"), "       >>LISTING OFF\n       01 :N: PIC X.\n");
        return (new CompilerDriver.Options(src, EditionInfo.Of(2023), CopyPaths: [TempDir], CheckOnly: true, Listing: listing), src);
    }

    /// <summary>Without a listing, a program that reaches every step-4a recording point compiles with the front end recording
    /// into <see cref="TextStageTrace.None"/>, whose recording methods throw: so each recording call asks
    /// <see cref="TextStageTrace.Records"/> first (DESIGN-listing.md section 9), and the DISPLAY directive's LISTING destination is
    /// a <see cref="CompileOutputStream.Listing"/> transfer for the command line to write.</summary>
    [Fact]
    public void WithoutAListing_TheDirectiveHooksRecordNothing()
    {
        var (options, src) = WriteHooks(listing: null);
        var frontend = CompilerDriver.NewFrontend(options, new CompilationInputs(), recordsListing: false);
        var bag = new DiagnosticBag();
        var parsed = frontend.Parse(src, bag);
        Assert.NotNull(parsed.Tree);
        Assert.DoesNotContain(bag.Diagnostics, d => d.IsError);
        Assert.Same(TextStageTrace.None, parsed.Listed.Trace);
        Assert.Equal([new CompileOutputLine(CompileOutputStream.Listing, "HOOKS")], bag.CompileOutput);
    }

    /// <summary>The control: with a listing, the same program records each fact, and transfers no line to an output stream.</summary>
    [Fact]
    public void WithAListing_TheDirectiveHooksRecord()
    {
        var (options, src) = WriteHooks(new WiseOwl.Cobol.Listing.ListingRequest());
        var frontend = CompilerDriver.NewFrontend(options, new CompilationInputs { DigestsFiles = true }, recordsListing: true);
        var bag = new DiagnosticBag();
        var parsed = frontend.Parse(src, bag);
        Assert.NotNull(parsed.Tree);
        var trace = parsed.Listed.Trace;
        Assert.Equal([TextListingSwitchCause.Directive, TextListingSwitchCause.Pop, TextListingSwitchCause.Directive,
            TextListingSwitchCause.InclusionEnd], trace.ListingSwitches.Select(s => s.Cause));
        Assert.Single(trace.PageDirectives);
        Assert.Equal("HOOKS", Assert.Single(trace.Displays).Text);
        Assert.True(Assert.Single(trace.Inclusions).Suppress);
        Assert.Equal(2, trace.ReplacedLines.Count);   // the REPLACE match on A's line, the REPLACING match in the library text
        Assert.Empty(bag.CompileOutput);
    }
}
