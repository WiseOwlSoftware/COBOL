// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The P2.1 edition channels and severity seam (VERSION_TEST_MATRIX_DESIGN "Phase-2 implementation plan"):
/// <see cref="EditionContext.Diagnostics"/> is errors-only and fails the compile; <see cref="EditionContext.Warnings"/>
/// never fails; <see cref="EditionContext.Removed"/> is THE strict/permissive policy — error when strict,
/// warning (same code) when permissive; and the driver carries the warnings on every outcome (<c>Result.Diagnostics</c>).
/// </summary>
public sealed class EditionContextTests
{
    [Fact]
    public void Removed_IsError_WhenStrict()
    {
        var ed = new EditionContext(EditionInfo.Of(2023));                     // strict is the default axis (§10 #1)
        Assert.False(ed.Permissive);
        ed.Removed(EditionCodes.RemovedConstruct, "LABEL RECORDS clause removed in COBOL-2002");
        Assert.True(ed.HasErrors);
        Assert.Empty(ed.Warnings);
        Assert.Contains(ed.Diagnostics, d => d.StartsWith("<source>(1,1): error COBOL0902", StringComparison.Ordinal));
    }

    [Fact]
    public void Removed_IsWarning_WhenPermissive()
    {
        var ed = new EditionContext(EditionInfo.Of(2023, permissive: true));   // the documented migration mode
        ed.Removed(EditionCodes.RemovedConstruct, "LABEL RECORDS clause removed in COBOL-2002");
        Assert.False(ed.HasErrors);                             // permissive must NOT fail the compile
        Assert.Contains(ed.Warnings, w => w.StartsWith("<source>(1,1): warning COBOL0902", StringComparison.Ordinal));
    }

    [Fact]
    public void Warning_NeverFails_OnEitherAxis()
    {
        foreach (bool permissive in new[] { false, true })
        {
            var ed = new EditionContext(EditionInfo.Of(2023, permissive));
            ed.Warning(EditionCodes.ObsoleteFlag, "EXIT PROGRAM is archaic in COBOL-2023 (ISO Annex F.1)");
            Assert.False(ed.HasErrors);
            Assert.Single(ed.Warnings);
        }
    }

    [Fact]
    public void Error_Fails_OnBothAxes()
    {
        // Introduction gating (0900) is an error even under permissive — the targeted edition has no
        // semantics for a construct newer than itself (P2.3 band table).
        var ed = new EditionContext(EditionInfo.Of(85, permissive: true));
        ed.Error(EditionCodes.Introduction, "EXIT METHOD requires COBOL-2002 (targeting COBOL-85)");
        Assert.True(ed.HasErrors);
    }

    /// <summary>ISO §2023:13.18.40.3 SR14 — "the number of digit positions described by character-string-1 shall range
    /// from 1 through 31": BOTH ends are asked by the ONE screen. The lower bound is reached from
    /// source by <c>PIC LL EDITING L IS ":"</c> (<c>conformance:cases/13.18.40-PICTURE/pb529-picture-editing-no-digit-position</c>); the
    /// screen itself is witnessed here on every edition's capacity, COBOL-85's 18 included.</summary>
    [Theory]
    [InlineData(2023, 0, "COBOL2882")]
    [InlineData(85, 0, "COBOL2882")]
    [InlineData(2023, 1, null)]
    [InlineData(2023, 31, null)]
    [InlineData(2023, 32, "COBOL0801")]
    [InlineData(85, 18, null)]
    [InlineData(85, 19, "COBOL0802")]
    public void CheckDigitCapacity_AsksSr14sRangeAtBothEnds(int edition, int digits, string? code)
    {
        var ed = new EditionContext(EditionInfo.Of(edition, Acceptance.Strict));
        ed.CheckDigitCapacity(digits, "data item 'X' (PICTURE Q)");
        if (code is null)
            Assert.False(ed.HasErrors);
        else
            Assert.Contains(ed.Diagnostics, d => d.Contains($"error {code}:", StringComparison.Ordinal));
    }

    /// <summary>The 31-digit refusal of an ITEM names the clause that limits an item, §2023:13.18.40.3 SR14 — not §2023:8.3.3.3.2,
    /// which is the fixed-point LITERAL rule (the item clause is not the literal wording).</summary>
    [Fact]
    public void CheckDigitCapacity_Over31NamesTheItemClause()
    {
        var ed = new EditionContext(EditionInfo.Of(2023, Acceptance.Strict));
        ed.CheckDigitCapacity(34, "data item 'X' (PICTURE 9(34))");
        string message = Assert.Single(ed.Diagnostics, d => d.Contains("error COBOL0801:", StringComparison.Ordinal));
        Assert.Contains("§2023:13.18.40.3 SR14", message, StringComparison.Ordinal);
    }

    [Fact]
    public void Driver_CarriesWarnings_OnSuccess()
    {
        // A clean program compiles warning-free on both axes.
        string dir = ScratchDirectory.Create("WiseOwlCobol_EdCtx_");
        try
        {
            string src = Path.Combine(dir, "clean.cob");
            File.WriteAllText(src,
                "IDENTIFICATION DIVISION.\nPROGRAM-ID. CLEAN-ED.\nPROCEDURE DIVISION.\nM.\n    STOP RUN.\n");
            foreach (bool permissive in new[] { false, true })
            {
                var r = CompilerDriver.Compile(new CompilerDriver.Options(
                    src, EditionInfo.Of(EditionInfo.Latest.Year, permissive), Path.Combine(dir, "clean.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
                Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
                Assert.Empty(r.Diagnostics);
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A reference answers "reported earlier" only for a declaration the refusal ledger holds, by identity: a caller that
    /// wrongly claims it leaves <see cref="EditionContext.ErrorsRecorded"/> at zero and the backstop of
    /// <see cref="EditionContext.NoteRefusal"/> still fires; an equal-looking but distinct declaration is not on the ledger.</summary>
    [Fact]
    public void NoteCauseReportedAtEntry_AnswersOnlyForADeclarationTheLedgerHolds()
    {
        var ed = new EditionContext(EditionInfo.Of(2023));
        var refused = new object();
        Assert.False(ed.NoteCauseReportedAtEntry(refused));
        Assert.False(ed.NoteCauseReportedAtEntry((object?)null));
        Assert.Equal(0, ed.ErrorsRecorded);

        ed.NoteEntryRefusalReported(refused);
        Assert.True(ed.IsEntryRefusalReported(refused));
        Assert.Equal(0, ed.ErrorsRecorded);   // a probe's question records nothing
        Assert.True(ed.NoteCauseReportedAtEntry(refused));
        Assert.Equal(1, ed.ErrorsRecorded);
        Assert.False(ed.NoteCauseReportedAtEntry(new object()));   // another declaration of the same shape
        Assert.True(ed.NoteCauseReportedAtEntry([new object(), refused]));   // any of the declarations a name resolves to
        Assert.Equal(2, ed.ErrorsRecorded);
    }
}
