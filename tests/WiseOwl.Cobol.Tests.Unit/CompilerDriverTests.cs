// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Smoke tests for the greenfield WiseOwl COBOL pipeline via <see cref="CompilerDriver"/>. These anchor the current
/// G2/G3 capability (typed WS fields, MOVE, DISPLAY, arithmetic) and give the G2 bound-tree rebuild a regression
/// net. (The full 364-program differential harness is <c>NistDifferentialTests</c>; see DESIGN §2.)
/// </summary>
public sealed class CompilerDriverTests : WiseOwlCobolTestBase
{
    [Fact]
    public void Hello_DisplaysLiteral()
    {
        var (ok, stdout, detail) = CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. HELLO.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "HELLO FROM WISEOWL".
                STOP RUN.
            """);
        Assert.True(ok, detail);
        Assert.Equal("HELLO FROM WISEOWL", stdout);
    }

    [Fact]
    public void MoveAndDisplay_TypedFields()
    {
        var (ok, stdout, detail) = CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MV.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-NAME PIC X(6) VALUE "BOB".
            01 WS-N    PIC 9(4) VALUE 5.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "NAME=" WS-NAME.
                DISPLAY "N=" WS-N.
                STOP RUN.
            """);
        Assert.True(ok, detail);
        Assert.Equal("NAME=BOB   \r\nN=0005", stdout);
    }

    /// <summary>The driver's options refuse a <c>default(EditionInfo)</c> where they are made, in the constructor and
    /// in a <c>with</c> expression alike, so no compilation runs for an edition that does not exist.</summary>
    [Fact]
    public void CompilerDriver_Options_RefuseADefaultEdition()
    {
        string source = Path.Combine(TempDir, "does-not-exist.cob");
        Assert.Throws<InvalidOperationException>(() => new CompilerDriver.Options(source, default));
        var options = new CompilerDriver.Options(source, EditionInfo.Of(2014, permissive: true));
        Assert.Throws<InvalidOperationException>(() => options with { Edition = default });
        Assert.Equal(EditionInfo.Of(2014, permissive: true), options.Edition);
    }

    [Fact]
    public void CompilerDriver_ReportsSourceNotFound()
    {
        var result = CompilerDriver.Compile(new CompilerDriver.Options(
            Path.Combine(TempDir, "does-not-exist.cob"), EditionInfo.Latest, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.Equal(CompilerDriver.Outcome.SourceNotFound, result.Status);
        Assert.False(result.Success);
    }

    /// <summary>An output path that names no file in a directory (a volume root on every host; the NUL device,
    /// which `-o /dev/null` from a POSIX shell becomes on Windows) is refused as OutputNotWritable before the bind, where its
    /// null directory would throw ArgumentNullException out of the external repository's search space.</summary>
    [Fact]
    public void CompilerDriver_RefusesAnOutputWithNoDirectory()
    {
        string source = Path.Combine(TempDir, "pb4502.cob");
        File.WriteAllText(source, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB4502.
                   PROCEDURE DIVISION.
                   MAIN-PARA.
                       STOP RUN.
            """);
        var outputs = new List<string> { Path.GetPathRoot(Path.GetFullPath(TempDir))! };
        if (OperatingSystem.IsWindows()) outputs.Add("NUL");
        foreach (string output in outputs)
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, output, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
            Assert.Contains("names no file in a directory", Assert.Single(result.Diagnostics.Errors()).Message);
            Assert.Empty(result.OutputFiles);
        }
    }

    /// <summary>kb/Work PB827: an output operand that names a directory (`-o outdir`, which died with an unhandled IOException
    /// and later waited out ten rename attempts before blaming "another process"; `-o outdir/`, which reached the back end
    /// as an assembly with an empty name and exited 70, the status of a compiler defect), or whose directory cannot be
    /// created because a FILE stands at that path, is refused before the source is compiled: OutputNotWritable (exit 73),
    /// one error naming the operand and the reason, and nothing written.</summary>
    [Fact]
    public void CompilerDriver_RefusesAnOutputThatNamesADirectoryOrSitsUnderAFile()
    {
        string root = Path.Combine(TempDir, "pb827");
        Directory.CreateDirectory(root);
        string source = Path.Combine(root, "pb827.cob");
        File.WriteAllText(source, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB827.
                   PROCEDURE DIVISION.
                   MAIN-PARA.
                       STOP RUN.
            """);
        string directory = Path.Combine(root, "outdir");
        Directory.CreateDirectory(directory);
        string file = Path.Combine(root, "afile");
        File.WriteAllText(file, "x");
        foreach (var (output, reason) in new[]
        {
            (directory, "names a directory, not a file"),
            (directory + Path.DirectorySeparatorChar, "names a directory, not a file"),
            (Path.Combine(root, "missing") + Path.DirectorySeparatorChar, "names a directory, not a file"),
            (Path.Combine(file, "out.dll"), $"'{file}' is a file"),
            (Path.Combine(file, "deeper", "out.dll"), $"'{file}' is a file"),
        })
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, output, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
            var error = Assert.Single(result.Diagnostics.Errors());
            Assert.StartsWith($"output path '{output}' ", error.ToString(), StringComparison.Ordinal);
            Assert.Contains(reason, error.ToString(), StringComparison.Ordinal);
            Assert.Empty(result.OutputFiles);
        }
        Assert.Empty(Directory.GetFileSystemEntries(directory));
        Assert.False(Directory.Exists(Path.Combine(root, "missing")));

        // A missing parent directory is no fault: the compilation creates it.
        string nested = Path.Combine(root, "nosuch", "deeper", "out.dll");
        var created = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, nested, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(created.Success, string.Join("\n", created.Diagnostics.Errors()));
        Assert.True(File.Exists(nested));
    }

    /// <summary>An output the file system refuses AFTER the path checks pass is OutputNotWritable
    /// with the host's message, not an unhandled exception. A directory standing where the `.g.cs` is written makes the
    /// write fail the same way on every host (`-o /dev/null` on Linux fails at that write for the same reason).</summary>
    [Fact]
    public void CompilerDriver_ReportsAnOutputTheFileSystemRefuses()
    {
        string source = Path.Combine(TempDir, "pb4502w.cob");
        File.WriteAllText(source, """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB4502W.
                   PROCEDURE DIVISION.
                   MAIN-PARA.
                       STOP RUN.
            """);
        string output = Path.Combine(TempDir, "pb4502w-out", "prog.dll");
        Directory.CreateDirectory(Path.ChangeExtension(output, ".g.cs"));
        var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, output, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        Assert.StartsWith($"cannot write the output of '{output}': ", Assert.Single(result.Diagnostics.Errors()).ToString());
        Assert.False(File.Exists(output));
    }
}
