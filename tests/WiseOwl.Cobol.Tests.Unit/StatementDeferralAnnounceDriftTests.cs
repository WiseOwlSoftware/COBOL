// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ANNOUNCEMENT INVARIANT: a statement the grammar ACCEPTED and the binder REFUSED never leaves the compiler
/// silent. <c>BoundUnsupported</c> must not be the carrier for THREE incompatible jobs — a construct WiseOwl COBOL
/// has not built, an ill-formed OPERAND, and an illegal PLACEMENT — rendered by <c>StatementEmitter</c> as
/// the same <c>NotImplemented.Run(...)</c>. Two consequences: the two user-error jobs
/// tell the programmer THE COMPILER is incomplete when in fact THE SOURCE is wrong, and on a path the flow
/// skips they say NOTHING AT ALL, so illegal source compiles, runs to normal completion, and ships.
/// <para>The separation is structural. The user-error jobs report their own rule and bind to
/// <c>BoundNop</c>; what is left on the carrier is the DEFERRAL, and it is announced from the ONE place it
/// cannot be forgotten — <c>StatementBinder.BindStatement</c>, the single funnel every statement passes
/// through, which already positions the diagnostic cursor. A new <c>BoundUnsupported</c>
/// written in any future verb binder inherits COBOL1756 by construction; nobody has to remember it, which
/// is exactly what the per-site habit failed at (two of START's five refusals carried a diagnostic and three
/// did not).</para>
/// <para>⛔ WHY THIS IS A GATE AND NOT A GREEN TICK. The facts here are the ones that would go
/// wrong: the announce must NOT fail the compile (a deferral is WiseOwl COBOL's gap, not the source's error, so a
/// program whose unimplemented statement is never reached still has a defined meaning and still runs); it must
/// NOT fire on programs it has no business touching; and a violated SYNTAX RULE must draw an ERROR naming the
/// rule, never this warning. A test that asserted only "some diagnostic appeared" would pass in every one of
/// those failure modes (feedback_green_gates_arent_evidence).</para>
/// </summary>
public sealed class StatementDeferralAnnounceDriftTests
{
    /// <summary>INSPECT … FOR ALL LINAGE-COUNTER OF file WAS this class's job-1 exemplar: the INSPECT binder resolved the
    /// register through the reference resolver, which defers a special register (<c>DeferredShape.UnroutedSpecialRegister</c>),
    /// and lowering the reached statement crashed the compiler (kb/Work PB7370). The register is now bound by the one
    /// bare-reference classifier, as every other verb binds it, so the program compiles clean and runs (§2023:14.9.22.3 SR2
    /// admits an elementary item of usage display; §2023:8.4.3.14.4 GR1 makes LINAGE-COUNTER "a temporary unsigned integer data item"
    /// whose usage is implicitly display, §2023:13.18.60.3 SR13).
    /// <para>⚠ THE EXEMPLAR IS WHATEVER LEGAL SOURCE THE COMPILER STILL DEFERS, AND IT CHANGES: ENTRY (a PIN OF THE WRONG KIND —
    /// ISO/IEC 1989 defines no ENTRY statement, now refused COBOL2269), a table SORT over a REDEFINES view or keyed on
    /// one, a SEARCH ALL of an OCCURS DYNAMIC table nested under another table, START FIRST on a sequential file and this
    /// INSPECT each stopped being deferred once built. The PB7370 sweep found no legal source that still reaches a
    /// deferral (every LINAGE-COUNTER position, and each <c>BoundUnsupported</c> site and <c>DeferredShape</c> producer, was
    /// probed); when one appears, write it here with the two facts this class held for the last one — the warning is
    /// drawn at the statement's position and the compile succeeds — never an extension.</para></summary>
    private const string FormerDeferralProgram = """
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236ANNOUNCE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LF1 ASSIGN TO "pb236.lst".
DATA DIVISION.
FILE SECTION.
FD LF1 LINAGE IS 10 LINES.
01 LR PIC X(5).
WORKING-STORAGE SECTION.
01 S PIC X(8).
01 N PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    INSPECT S TALLYING N FOR ALL LINAGE-COUNTER OF LF1.
    DISPLAY "DONE".
    STOP RUN.
""";

    private const string ConformingProgram = """
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236NOANNOUNCE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SRC.
   05 A PIC 9(3) VALUE 1.
01 DST.
   05 A PIC 9(3) VALUE 2.
PROCEDURE DIVISION.
MAIN.
    ADD CORRESPONDING SRC TO DST.
    DISPLAY DST.
    STOP RUN.
""";

    /// <summary>The former exemplar, reached: it compiles clean with no deferral warning (its run is
    /// conformance:cases/14.9.22-INSPECT/inspect_linage_counter_operands).</summary>
    [Fact]
    public void FormerDeferral_LinageCounterInspectOperand_CompilesWithNoDeferral()
    {
        var (ok, errors, warnings) = Compile(FormerDeferralProgram);
        Assert.True(ok, string.Join("\n", errors));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1756", StringComparison.Ordinal));
    }

    [Fact]
    public void ConformingProgram_DrawsNoDeferralWarning()
    {
        var (ok, errors, warnings) = Compile(ConformingProgram);
        Assert.True(ok, string.Join("\n", errors));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1756", StringComparison.Ordinal));
    }

    /// <summary>The other half of the separation: a violated SYNTAX RULE is an ERROR naming the rule, never
    /// the deferral warning. `ADD CORRESPONDING` over an elementary operand violates ISO §2023:14.9.2.3 SR6, and
    /// the binder has had the predicate and the citation all along — only the STAGE was wrong.</summary>
    [Fact]
    public void SyntaxRuleViolation_IsAnError_NotTheDeferralWarning()
    {
        var (ok, errors, warnings) = Compile(ConformingProgram.Replace(
            "ADD CORRESPONDING SRC TO DST.", "ADD CORRESPONDING A OF SRC TO DST."));
        Assert.False(ok);
        Assert.Contains(errors, e => e.Contains("COBOL1757", StringComparison.Ordinal)
                                     && e.Contains("14.9.2.3 SR6", StringComparison.Ordinal));
        Assert.DoesNotContain(warnings, w => w.Contains("COBOL1756", StringComparison.Ordinal));
    }

    private static (bool Ok, IReadOnlyList<string> Errors, IReadOnlyList<string> Warnings) Compile(string source)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB236_");
        try
        {
            string src = Path.Combine(dir, "pb236.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "pb236.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return (r.Success, r.Errors, r.Warnings);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
