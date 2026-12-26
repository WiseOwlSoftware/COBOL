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
/// ISO §2023:8.8.1.1 admits only a numeric identifier in an arithmetic expression, and the
/// <c>--permissive</c> digit-decoding extension reads an alphanumeric item's digit CHARACTERS. An object reference holds
/// a reference, not characters (§2023:8.5.2.1 Table 2's class object), so under --permissive it is refused — accepting it with a warning would let the generated program fail to build (Roslyn CS1503, object → Int128). SELF, which
/// the expression tier carries as an identifier (§2023:8.4.3.1.2 Format 6), takes the same verdict.
/// </summary>
public sealed class ReferenceOperandArithmeticTests
{
    private const string Source =
        "       IDENTIFICATION DIVISION.\n"
        + "       PROGRAM-ID. PB1425RM.\n"
        + "       PROCEDURE DIVISION.\n"
        + "       MAIN.\n"
        + "           STOP RUN.\n"
        + "       END PROGRAM PB1425RM.\n"
        + "       IDENTIFICATION DIVISION.\n"
        + "       CLASS-ID. PB1425RA INHERITS FROM BASE.\n"
        + "       ENVIRONMENT DIVISION.\n"
        + "       CONFIGURATION SECTION.\n"
        + "       REPOSITORY.\n"
        + "           CLASS BASE.\n"
        + "       IDENTIFICATION DIVISION.\n"
        + "       OBJECT.\n"
        + "       PROCEDURE DIVISION.\n"
        + "       METHOD-ID. M.\n"
        + "       DATA DIVISION.\n"
        + "       LOCAL-STORAGE SECTION.\n"
        + "       01 O USAGE OBJECT REFERENCE.\n"
        + "       01 N PIC 9.\n"
        + "       PROCEDURE DIVISION.\n"
        + "           COMPUTE N = O\n"
        + "           COMPUTE N = SELF.\n"
        + "       END METHOD M.\n"
        + "       END OBJECT.\n"
        + "       END CLASS PB1425RA.\n";

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ObjectReferenceInArithmetic_IsRefusedUnderEveryDialect(bool permissive)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_RefArith_");
        try
        {
            string src = Path.Combine(dir, "pb1425r.cob");
            File.WriteAllText(src, Source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2002, permissive), Path.Combine(dir, "pb1425r.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            // Both operands are refused by §2023:8.8.1.1 itself, as errors — never handed to the back end.
            Assert.Equal(2, r.Diagnostics.Errors().Count(e => e.ToString().Contains("error COBOL0844:", StringComparison.Ordinal)));
            Assert.DoesNotContain(r.Diagnostics.Errors(), e => e.Message.Contains("backend compilation failed", StringComparison.Ordinal));
            Assert.DoesNotContain(r.Diagnostics.Errors(), e => e.Message.Contains("digit-decoding", StringComparison.Ordinal));
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
