// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A LIBRARY TEXT WHOSE STATEMENTS HAVE NO CODE (kb/Work PB8563). COPY incorporates the text where it is written (§2023:7.2.3.1), and CONTINUE is a
/// no-operation statement (§2023:14.9.9.1), so the program runs as it does without the text. No code is that file's, so the debug information names it nowhere,
/// whichever back end writes the program.
/// </summary>
public sealed class LibraryTextWithNoCodeTests
{
    /// <summary>The program whose paragraph P1 holds <paramref name="statements"/> between two DISPLAYs, and whose P2 holds <paramref name="last"/>.</summary>
    private static string Program(string statements, string last) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P8563A.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 V PIC X VALUE "V".
        PROCEDURE DIVISION.
        P1.
            DISPLAY "A"
            {statements}
            PERFORM P2
            DISPLAY V.
            STOP RUN.
        P2.
            {last}
            .
        """;

    public static TheoryData<BackendId, string, string, string> Places
    {
        get
        {
            var places = new TheoryData<BackendId, string, string, string>();
            foreach (var backend in new[] { BackendId.CSharp, BackendId.CilSrm, BackendId.CilCecil })
            {
                places.Add(backend, "COPY NOCODE.", "CONTINUE", "");
                places.Add(backend, "CONTINUE", "COPY NOCODE.", "");
                places.Add(backend, "IF V = \"V\" COPY NOCODE. ELSE DISPLAY \"X\" END-IF", "CONTINUE", "");
                places.Add(backend, "PERFORM 2 TIMES COPY NOCODE. END-PERFORM", "COPY NOCODE.", "");
                places.Add(backend, "COPY SHOWZ. COPY NOCODE.", "COPY NOCODE.", "SHOWZ.cpy");   // the text beside it has code and is named
            }
            return places;
        }
    }

    [Theory]
    [MemberData(nameof(Places))]
    public void TheProgramRuns_AndItsDebugInformationNamesTheFilesThatHaveCode(BackendId backend, string statements, string last, string named)
    {
        string dir = ScratchDirectory.Create("nocode");
        try
        {
            string source = Path.Combine(dir, "P8563A.cob"), dll = Path.Combine(dir, "P8563A.dll");
            File.WriteAllText(source, Program(statements, last));
            File.WriteAllText(Path.Combine(dir, "NOCODE.cpy"), "    CONTINUE\n");
            File.WriteAllText(Path.Combine(dir, "SHOWZ.cpy"), "    DISPLAY \"Z\"\n");
            var r = CompiledProgramCache.CompileCold(new CompilerDriver.Options(source, EditionInfo.Of(2023), dll, CopyPaths: [dir], SourceFormat: InitialReferenceFormat.Free), backend);
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            var (exit, stdout, stderr) = CutRunner.RunExit(dll, dir);
            Assert.Equal((0, named.Length == 0 ? "A\nV" : "A\nZ\nV", ""), (exit, stdout.ReplaceLineEndings("\n").TrimEnd('\n'), stderr));
            using var pdb = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(File.ReadAllBytes(Path.ChangeExtension(dll, ".pdb"))));
            var reader = pdb.GetMetadataReader();
            Assert.Equal(new[] { "P8563A.cob", named }.Where(n => n.Length > 0).Order(StringComparer.Ordinal),
                reader.Documents.Select(d => Path.GetFileName(reader.GetString(reader.GetDocument(d).Name))).Where(n => !n.EndsWith(".cs", StringComparison.Ordinal)).Order(StringComparer.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
