// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// WRITE, REWRITE and RELEASE name their record, so each is an explicit reference to it (§2023:8.4.5). A program-pointer, a
/// data-pointer and an index data item may be referenced explicitly only in the statements their rule lists (§2023:13.18.60.3
/// SR8, SR9, SR10), and none of the three is listed. A function-pointer has no such list, and neither has a group.
/// </summary>
public sealed class RecordNameExplicitReferenceTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB9354_");

    public void Dispose() { ScratchDirectory.Remove(_dir); }

    private CompilerDriver.Result Compile(string record, string statement)
    {
        string path = Path.Combine(_dir, "t" + Guid.NewGuid().ToString("N")[..6] + ".cob");
        File.WriteAllText(path,
            "       IDENTIFICATION DIVISION.\n" +
            "       PROGRAM-ID. PB9354T.\n" +
            "       ENVIRONMENT DIVISION.\n" +
            "       INPUT-OUTPUT SECTION.\n" +
            "       FILE-CONTROL.\n" +
            "           SELECT F ASSIGN TO \"pb9354.dat\" ORGANIZATION IS SEQUENTIAL.\n" +
            "           SELECT S ASSIGN TO \"pb9354.srt\".\n" +
            "       DATA DIVISION.\n" +
            "       FILE SECTION.\n" +
            "       FD F.\n" +
            record +
            "       SD S.\n" +
            record.Replace(" PR.", " SR.", StringComparison.Ordinal).Replace(" PR ", " SR ", StringComparison.Ordinal) +
            "       PROCEDURE DIVISION.\n" +
            "       MAIN-PARA.\n" +
            "           " + statement + ".\n" +
            "           STOP RUN.\n");
        return CompiledProgramCache.Compile(new CompilerDriver.Options(
            path, EditionInfo.Of(2023), Path.Combine(_dir, "out.dll"), CheckOnly: true,
            CopyPaths: [_dir], SourceFormat: InitialReferenceFormat.Fixed));
    }

    [Theory]
    [InlineData("PROGRAM-POINTER", "WRITE PR")]
    [InlineData("PROGRAM-POINTER", "REWRITE PR")]
    [InlineData("PROGRAM-POINTER", "RELEASE SR")]
    [InlineData("POINTER", "WRITE PR")]
    [InlineData("POINTER", "REWRITE PR")]
    [InlineData("POINTER", "RELEASE SR")]
    [InlineData("INDEX", "WRITE PR")]
    [InlineData("INDEX", "REWRITE PR")]
    [InlineData("INDEX", "RELEASE SR")]
    public void ElementaryRecordOfAListedUsage_IsNotNamed(string usage, string statement)
    {
        var r = Compile($"       01 PR USAGE {usage}.\n", statement);
        Assert.False(r.Success);
        Assert.Contains(r.Diagnostics.Errors(), d => d.Message.Contains("may be referenced explicitly only", StringComparison.Ordinal));
    }

    [Theory]
    [InlineData("WRITE PR")]
    [InlineData("REWRITE PR")]
    [InlineData("RELEASE SR")]
    public void GroupRecordThatHoldsAnIndexItem_IsNamed(string statement)
    {
        var r = Compile("       01 PR.\n          05 IX USAGE INDEX.\n", statement);
        Assert.DoesNotContain(r.Diagnostics.Errors(), d => d.Message.Contains("may be referenced explicitly only", StringComparison.Ordinal));
    }
}
