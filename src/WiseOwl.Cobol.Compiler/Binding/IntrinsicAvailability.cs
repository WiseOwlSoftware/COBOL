// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// Why a word is no intrinsic function of this compilation, told one way wherever the standard requires an
/// intrinsic-function-name: the function-identifier (<c>IntrinsicBinder</c>, §2023:8.4.3.2) and the REPOSITORY
/// paragraph's <c>FUNCTION intrinsic-function-name-1 … INTRINSIC</c> (<c>RepositorySpecifierBinder.BindIntrinsicSpecifier</c>,
/// §2023:12.3.8.2). An intrinsic-function-name is "a COBOL word that identifies a specific intrinsic function. The list
/// of intrinsic function names is given in 8.11" (§2002:8.3.1.1.5, §2014:8.3.1.1.5, §2023:8.3.2.6): the list of the
/// edition in force, which is the catalogue's edition window (<see cref="IntrinsicSig.Window"/>), and the list as the
/// &gt;&gt;COBOL-WORDS directive left it (<see cref="FunctionWord"/>). The three causes (a word a directive withdrew, a
/// function outside the edition's window, a word of no edition) each have one report here; the membership question
/// itself is <c>UserWordDeclarations.TryIntrinsicOfThisCompilation</c>'s.
/// </summary>
internal static class IntrinsicAvailability
{
    /// <summary>The codes the edition window of an intrinsic function reports its verdicts under: COBOL1502
    /// for a function the edition has not introduced, COBOL1503 for one it removed. The verdict and its severity are the
    /// window's (<see cref="EditionWindow.VerdictAt"/>).</summary>
    private static readonly EditionGateCodes WindowCodes = new(
        NotYetIntroduced: DiagnosticCatalog.IntrinsicFunctionNotYetIntroduced.Code,
        Removed: DiagnosticCatalog.IntrinsicFunctionRemoved.Code);

    /// <summary>Is <paramref name="code"/> the report of a function the edition in force lacks (<see cref="WindowCodes"/>)?</summary>
    internal static bool IsWindowCode(string code) => code == WindowCodes.NotYetIntroduced || code == WindowCodes.Removed;

    /// <summary>Is <paramref name="sig"/> no function of the edition in force, so that a reference to it is refused?</summary>
    internal static bool Refuses(IntrinsicSig sig, EditionContext edition) =>
        sig.Window.VerdictAt(edition.Edition, WindowCodes, sig.Name, $"the {sig.Name} intrinsic function") is { Severity: DiagnosticSeverity.Error };

    /// <summary>Report <paramref name="sig"/> when the edition in force lies outside its edition window: COBOL1502 for a function a
    /// later edition introduced, COBOL1503 for one an earlier edition removed, at the window's severity. The report reads
    /// "<paramref name="subject"/> was introduced by ISO/IEC 1989:yyyy …". True when a verdict was reported.</summary>
    /// <param name="sig">The function's catalog row, whose window is asked.</param>
    /// <param name="edition">The edition in force, and where the report goes.</param>
    /// <param name="subject">The reference as the message leads with it (<c>FUNCTION TRIM</c>).</param>
    internal static bool ReportOutsideWindow(IntrinsicSig sig, EditionContext edition, string subject)
    {
        if (sig.Window.VerdictAt(edition.Edition, WindowCodes, sig.Name, $"the {sig.Name} intrinsic function") is not { } gate)
            return false;
        string message = gate.Availability switch
        {
            ConstructAvailability.NotYetIntroduced => $"{subject} was introduced by ISO/IEC 1989:{sig.IntroducedIn} "
                + $"(§15) — it requires --std {sig.IntroducedIn} or later (targeting COBOL-{edition.DialectLevel})",
            ConstructAvailability.Removed => $"{subject} was removed by ISO/IEC 1989:{sig.RemovedIn} — "
                + $"it is not available when targeting COBOL-{edition.DialectLevel}",
            _ => throw new System.Diagnostics.UnreachableException(
                $"FUNCTION {sig.Name}: an intrinsic window carries no obsolete edition, so {gate.Availability} has no report"),
        };
        edition.Report(new EditionDiagnostic(gate.Code, gate.Severity, "", message, $"FUNCTION {sig.Name}",
            DiagnosticCatalog.IntrinsicFunctionNotYetIntroduced.IsoSection, gate.Flag));
        return true;
    }

    /// <summary>The cause of a function name's removal, for COBOL5776: the directive as written (its
    /// words are held upper-case, without quotes), where it stands in the user's source (<see cref="CobolWordsOp.At"/>
    /// through the line map), and the rule that withdrew the name, ISO §2023:7.3.10.4 GR3 (UNDEFINE) or GR4 (SUBSTITUTE,
    /// whose literal-5 takes over the role, so it is named as the spelling to write).</summary>
    internal static string RemovalClause(CobolWordsOp op, EditionContext edition)
    {
        var origin = edition.OriginOf(op.At.Line);
        string where = $"{origin.File} line {origin.Line}";
        return op.Action == CobolWordsAction.Undefine
            ? $"{op.AsWritten} ({where}) withdrew the word as an intrinsic function name "
              + "(ISO §2023:7.3.10.4 GR3)"
            : $"{op.AsWritten} ({where}) withdrew the word as an intrinsic "
              + $"function name; FUNCTION {op.New} now denotes it (ISO §2023:7.3.10.4 GR4)";
    }
}
