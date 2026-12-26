// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The WiseOwl COBOL <c>&gt;&gt;FLAG-02</c> / <c>&gt;&gt;FLAG-14</c> / <c>&gt;&gt;FLAG-85</c> /
/// <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> migration-flagging directive stage (ISO §2023:7.3.14 / §2023:7.3.15;
/// §2002:7.2.11 / §2002:7.2.12; greenfield-only — the legacy pipeline keeps consuming the words via
/// <see cref="ConditionalCompilationProcessor"/>'s <c>KnownIgnoredDirectives</c>): parses each surviving
/// <c>&gt;&gt;FLAG-nn { ALL | option… } { ON | OFF }</c> line of the FINAL preprocessed text into a
/// <see cref="FlagEvent"/> (via the ONE <see cref="FlagDirectiveLine"/> parser), reports a malformed operand, and
/// blanks the line — line-count preserving, so every later token line number is stable (the <c>&gt;&gt;TURN</c> H3
/// discipline). The events build the compile-time <see cref="FlagState"/> that
/// <see cref="Validation.FlagConformancePass"/> folds per source line to decide whether a construct is flagged.
/// Design SSOT: <c>docs/rearchitecture/DESIGN-flag-directives.md</c>.
/// </summary>
/// <remarks>The directive-WORD edition gate (>>FLAG-14 = a 2023 introduction; >>FLAG-02 = a 2014 introduction,
/// obsolete at 2023) is Increment 0b — added here through the ONE <see cref="Editions.ConstructRegistry"/> like
/// <see cref="RefModZeroLengthDirectiveProcessor"/>.</remarks>
public static class FlagDirectiveProcessor
{
    /// <summary>Process <paramref name="lines"/>: edition-gate each directive word, collect the FLAG-02/FLAG-14
    /// toggle events, syntax-check each operand, and blank the directive lines. Line-count preserving.</summary>
    /// <para><paramref name="stackOps"/> are the PUSH/POP directives of the same text, replayed over the toggles —
    /// FLAG-02 and FLAG-14 are two directives, saved and restored independently (§2023:7.3.20 / §2023:7.3.22).</para>
    public static DirectiveTimeline<FlagEvent> Process(
        DirectiveLines lines, EditionInfo edition, DiagnosticBag diagnostics, string sourcePath, SourceLineMap? lineMap = null,
        IReadOnlyList<DirectiveStackOp>? stackOps = null)
    {
        if (!lines.Any) return DirectiveTimeline<FlagEvent>.Empty;
        var events = new DirectiveEventLog<FlagEvent>();
        // The ONE compiler-directive line parse, done once by DirectiveLines: the indicator's optional
        // space (§2023:7.3.3 SR5) and the trailing inline comment (SR3/SR4) are its rules, not this stage's — `>>FLAG-14
        // ALL ON *> why` is a well-formed option list.
        foreach (var line in lines.All)
        {
            if (FlagDirectiveLine.OfWord(line.Parsed.Word) is not { } directive) continue;

            string operand = line.Parsed.Operand;
            var position = line.PositionIn(lineMap, sourcePath);

            // The directive-WORD edition gate already fired at the ONE directive-recognition point
            // (CompilerDirectiveCatalog, from the flag-14-directive-2023 and flag-02-directive-2014 rows'
            // directiveWords): >>FLAG-14 is a 2023 introduction (COBOL0900 below 2023);
            // >>FLAG-02 is a 2014 introduction that is OBSOLETE at 2023 (COBOL0900 below 2014, then the
            // COBOL0903 obsolete WARNING at 2023 — §2023:7.3.14.1 NOTE / §2023:4.2.13: obsolete elements are still
            // SUPPORTED and merely flagged, never rejected/removed). This stage collects the options.

            if (FlagDirectiveLine.TryParse(directive, operand, out var options, out bool on, out string? error, out int errorWord))
                events.Add(FlagDirectiveLine.Row(directive), line.Line, new FlagEvent(line.Line, directive, on, options));
            else
                ReportMalformed(directive, error, edition, diagnostics, errorWord < 0 ? position.At : position.OperandWord(errorWord));

            lines.Consume(line);   // blank, never delete — line-count preserving (the >>TURN H3 discipline)
        }
        return events.ToTimeline(stackOps ?? []);
    }

    /// <summary>The SYNTAX-ONLY check of one <c>&gt;&gt;FLAG-02</c> / <c>&gt;&gt;FLAG-14</c> operand — what ISO §2023:7.2.1
    /// asks of a directive line in an OMITTED conditional-compilation branch ("syntactically correct in the initial source
    /// text and library text"): the same parse and the same COBOL1622 the compiled directive gets,
    /// and nothing applied. <paramref name="word"/> is the directive word (<c>FLAG-02</c> / <c>FLAG-14</c>).</summary>
    internal static void CheckOperand(string word, string operand, EditionInfo edition, DiagnosticBag diagnostics, DirectivePosition position)
    {
        var directive = FlagDirectiveLine.OfWord(word)
            ?? throw new ArgumentException($"'{word}' is not a migration-flagging directive word", nameof(word));
        if (!FlagDirectiveLine.TryParse(directive, operand, out _, out _, out string? error, out int errorWord))
            ReportMalformed(directive, error, edition, diagnostics, errorWord < 0 ? position.At : position.OperandWord(errorWord));
    }

    /// <summary>The ONE COBOL1622 sentence — the compiled directive and its omitted twin say the same thing.</summary>
    private static void ReportMalformed(FlagDirective directive, string? error, EditionInfo edition, DiagnosticBag diagnostics,
        SourceLocation loc)
    {
        // A directive the edition lacks is refused by its gate alone (kb/Work PB9223): its format is another edition's.
        if (Editions.ConstructRegistry.GateErrorCodeAt(edition, FlagDirectiveLine.Row(directive)) is not null) return;
        diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.FlagDirectiveMalformed.Code,
            $">>{FlagDirectiveLine.DirectiveWord(directive)} is malformed: {error} "
            + $"({FlagDirectiveLine.FormatCitation(directive, edition)})",
            loc, default);
    }
}
