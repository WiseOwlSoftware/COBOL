// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <b>EC-OO-RESOURCE is declared by the statement that raises it.</b> ISO §2023:16.2.1.2 GR2: "If resources
/// needed to create a new object are not available, the returned object reference is set to NULL, and the
/// EC-OO-RESOURCE exception condition is set to exist and is propagated back to the runtime element that invoked the
/// New method." The runtime raise site (<c>BASE__FACTORY.__New</c> → <c>CheckedCondition.OoResource</c>) fires only
/// while <c>ExceptionEngine.IsChecked(CheckedCondition.OoResource)</c> is true, and the one thing that sets that flag is the INVOKE statement's
/// checking guard — which the binder wraps for the EC-OO-RESOURCE name as well as the EC-OO-NULL / -METHOD / -UNIVERSAL names, so
/// <c>&gt;&gt;TURN EC-OO-RESOURCE CHECKING ON</c> reaches the raise site (a guard that omitted the name would leave
/// the flag off for every statement). A golden cannot exhaust memory
/// (<see cref="StandardClassBaseNewResourceTests"/> injects the failure at the creation seam), so this reads the emitted
/// C#: the guard around an INVOKE … "NEW" sets the flag exactly when the name is enabled at the statement.
/// </summary>
public sealed class OoResourceStatementGuardTests
{
    private static string EmitCSharp(string turn)
    {
        string dir = ScratchDirectory.Create("pb3102oo");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, $$"""
                {{turn}}
                       IDENTIFICATION DIVISION.
                       PROGRAM-ID. PB3102OO.
                       ENVIRONMENT DIVISION.
                       CONFIGURATION SECTION.
                       REPOSITORY.
                           CLASS CNEW.
                       DATA DIVISION.
                       WORKING-STORAGE SECTION.
                       01 C USAGE OBJECT REFERENCE CNEW.
                       PROCEDURE DIVISION.
                       MAIN-P.
                           INVOKE CNEW "NEW" RETURNING C.
                           STOP RUN.
                       END PROGRAM PB3102OO.

                       IDENTIFICATION DIVISION.
                       CLASS-ID. CNEW INHERITS FROM BASE.
                       ENVIRONMENT DIVISION.
                       CONFIGURATION SECTION.
                       REPOSITORY.
                           CLASS BASE.
                       IDENTIFICATION DIVISION.
                       OBJECT.
                       PROCEDURE DIVISION.
                       END OBJECT.
                       END CLASS CNEW.
                """);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), CheckOnly: false, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, "the program must compile: " + string.Join("; ", r.Diagnostics.Errors()));
            Assert.NotNull(r.GeneratedSourcePath);
            return File.ReadAllText(r.GeneratedSourcePath!);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void InvokeNew_WithTheNameEnabled_SetsTheCheckingFlagAroundTheStatement()
    {
        string cs = EmitCSharp("       >>TURN EC-OO-RESOURCE CHECKING ON");
        var (low, high) = CheckingFlags.Encode([CheckedCondition.OoResource]);
        Assert.Contains($".BeginChecking({low}UL, {high}UL);", cs, StringComparison.Ordinal);
    }

    [Fact]
    public void InvokeNew_WithCheckingOff_EmitsNoGuard()
    {
        string cs = EmitCSharp("");
        Assert.DoesNotContain(".BeginChecking(", cs, StringComparison.Ordinal);
    }
}
