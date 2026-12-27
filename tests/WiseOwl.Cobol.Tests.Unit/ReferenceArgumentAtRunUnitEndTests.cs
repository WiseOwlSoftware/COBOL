// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A .NET program that calls a run unit's first element reads its BY REFERENCE arguments after the run unit ended, and an argument and
/// its formal are one storage (§2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter occupies the same storage area as the argument"),
/// so what was stored before the end is there: a return, a STOP RUN and a fatal condition alike, in the element called and in one it passed the
/// formal on to.</summary>
public sealed class ReferenceArgumentAtRunUnitEndTests : WiseOwlCobolTestBase
{
    private delegate void Entry(ref string text);

    [Theory]
    [InlineData("RETURNS", "GOBACK.", "GOBACK.")]
    [InlineData("STOPSIN", "STOP RUN.", "GOBACK.")]
    [InlineData("STOPSOUT", "GOBACK.", "STOP RUN.")]
    [InlineData("FAILSIN", "RAISE EXCEPTION EC-BOUND-SUBSCRIPT.", "GOBACK.")]
    [InlineData("FAILSOUT", "GOBACK.", "RAISE EXCEPTION EC-BOUND-SUBSCRIPT.")]
    public async Task WhatWasStored_IsInTheArgument(string id, string inner, string outer)
    {
        string source = $"""
            >>TURN EC-BOUND CHECKING ON
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC X(8).
            PROCEDURE DIVISION USING L.
            P1.
                MOVE "AB" TO L(1:2).
                CALL "{id}N" USING L.
                {outer}
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}N.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC X(8).
            PROCEDURE DIVISION USING L.
            P1.
                MOVE "CD" TO L(3:2).
                {inner}
            END PROGRAM {id}N.
            END PROGRAM {id}.
            """;
        string file = Path.Combine(TempDir, $"{id}.cob"), dll = Path.Combine(TempDir, $"{id}.dll");
        File.WriteAllText(file, source);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(file, EditionInfo.Of(2023), dll, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        var entry = ScratchDirectory.LoadAssembly(dll).GetTypes().Single(t => t.Name == id && t.GetMethod("Call") is not null).GetMethod("Call")!.CreateDelegate<Entry>();
        string text = "........";
        bool ended = false;
        await Task.Run(() =>
        {
            try { entry(ref text); }
            catch (RunUnitEndedException) { ended = true; }
        });
        Assert.Equal("ABCD....", text);
        Assert.Equal(id != "RETURNS", ended);
    }
}
