// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Frontend;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A COMPILATION READS ITS SOURCE WHATEVER ELSE HOLDS IT OPEN (kb/Work PB6076). <see cref="CompilationInputs.ReadSourceText"/>
/// read with <c>File.ReadAllBytes</c>, which shares read only, so a file another handle held with write or delete access was
/// refused with "being used by another process": the gate's Conformance host saw it on a staged source
/// (<c>.cache/compiled-programs/src/&lt;hash&gt;/&lt;case&gt;.cob</c>), which <c>CompiledProgramCache.StageFile</c> places by a
/// write and a <c>File.Move</c>, and a move still holds the file with delete access for a moment after its name is visible
/// (measured 2026-11-29: 1,498 of 3,000 reads right after a move refused, none with a read that shares write and delete).
/// <para>These hold the file open through a second handle with write access and with delete access, deterministically, the
/// state the race leaves for that moment, and require the read to succeed with the file's exact text; on Windows, whose
/// share modes are mandatory, the <c>File.ReadAllBytes</c> beside each proves the held handle really refuses a read-only
/// share.</para>
/// </summary>
public sealed class CompilationInputsSharedReadTests : IDisposable
{
    private const string Text = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. P.\n";

    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_PB6076_");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private string Source()
    {
        string path = Path.Combine(_dir, "prog.cob");
        File.WriteAllText(path, Text, new UTF8Encoding(false));
        return path;
    }

    [Theory]
    [InlineData(FileAccess.Write)]
    [InlineData(FileAccess.ReadWrite)]
    public void ASourceAnotherHandleHoldsForWriting_IsStillRead(FileAccess held)
    {
        string path = Source();
        using var holder = new FileStream(path, FileMode.Open, held, FileShare.ReadWrite | FileShare.Delete);
        if (OperatingSystem.IsWindows()) Assert.Throws<IOException>(() => File.ReadAllBytes(path));   // a read-only share is refused

        var inputs = new CompilationInputs();
        Assert.Equal(Text, inputs.ReadSourceText(path, null));
        Assert.Equal([Path.GetFullPath(path)], inputs.FilesRead);
    }

    [Fact]
    public void ASourceAnotherHandleHoldsWithDeleteAccess_IsStillRead()
    {
        string path = Source();
        // delete access is what a rename's handle holds; FileOptions.DeleteOnClose opens the file with it
        using var holder = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 4096,
            FileOptions.DeleteOnClose);
        if (OperatingSystem.IsWindows()) Assert.Throws<IOException>(() => File.ReadAllBytes(path));

        Assert.Equal(Text, new CompilationInputs().ReadSourceText(path, null));
    }
}
