// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>INITIALIZE WITH FILLER REPLACING BOOLEAN stores the gaps between the occurrences of an ALIGNED bit table (§2023:14.9.20.4 GR5 a 2,
/// §2023:8.5.1.6.3) in a number of stores that grows with the logarithm of the occurrence count. Each store rebuilds the table's whole pad
/// string, so one store per gap makes the statement quadratic.</summary>
public sealed class InitializeTablePadCodeTests
{
    [Theory, InlineData(9, 1 + 3), InlineData(1025, 1 + 10), InlineData(100_000, 1 + 17)]
    public void PadStores_GrowWithTheLogarithmOfTheOccurrences(int occurrences, int stores)
    {
        string dir = ScratchDirectory.Create("initpad");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. INITPAD.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 G.
                   05 T PIC 1(3) USAGE BIT ALIGNED OCCURS {occurrences}.
                PROCEDURE DIVISION.
                MAIN-PARA.
                    INITIALIZE G WITH FILLER REPLACING BOOLEAN DATA BY B"1".
                    STOP RUN.
                """);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, string.Join("; ", r.Diagnostics.Errors()));
            string code = File.ReadAllText(r.GeneratedSourcePath!);
            Assert.Equal(stores, code.Split("CobolString.SpliceInto(G.__bf0").Length - 1);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
