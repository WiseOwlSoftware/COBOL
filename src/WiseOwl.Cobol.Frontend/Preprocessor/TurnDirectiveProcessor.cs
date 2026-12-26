// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>One <c>&gt;&gt;TURN</c> directive event (ISO/IEC 1989:2023 §2023:7.3.25), anchored to its 1-based line in
/// the FINAL preprocessed text — directly comparable to an ANTLR token's <c>Start.Line</c>. The compile-time
/// TurnState folds these events to decide WHETHER an EC guard is emitted at each statement (deep-dive D10).</summary>
/// <param name="Line">The directive's 1-based line in the final preprocessed text. A directive applies to
/// SUCCEEDING statements only (§2023:7.3.25.4 GR5); strict <c>eventLine &lt; statementLine</c> realizes that because a
/// directive occupies its own whole line after free-form normalization.</param>
/// <param name="Names">The (exception-name, file-name-or-null) pairs the directive toggles, pre-expansion —
/// EC-ALL / level-2 expansion (GR2/GR3) is the TurnState's matching predicate, not stored pairs.</param>
/// <param name="On">CHECKING ON vs OFF.</param>
/// <param name="WithLocation">ON WITH LOCATION (GR7 — saves EXCEPTION-LOCATION/-STATEMENT information).</param>
public sealed record TurnEvent(int Line, IReadOnlyList<(string Ec, string? File)> Names, bool On, bool WithLocation);

/// <summary>
/// The WiseOwl COBOL <c>&gt;&gt;TURN</c> directive stage (ISO §2023:7.3.25; greenfield-only — the legacy pipeline keeps
/// consuming TURN in <see cref="ConditionalCompilationProcessor"/>): parses each surviving <c>&gt;&gt;TURN</c>
/// line of the FINAL preprocessed text into a <see cref="TurnEvent"/>, enforces the directive's syntax rules
/// (SR2 — every exception-name is one of §2023:14.6.13.1's, in this edition; SR3 — no duplicate (exception-name,
/// file-name) pair per directive; SR4 — a file-name only with an <c>EC-I-O…</c> name), and blanks the line (line-count preserving, so every later token line number is stable
/// — scout hazard H3: the stage asserts the line count is unchanged).
/// </summary>
public static class TurnDirectiveProcessor
{
    /// <summary>Process <paramref name="lines"/>: collect the TURN events, blank the directive lines. At
    /// <paramref name="dialectLevel"/> &lt; 2002 a <c>&gt;&gt;TURN</c> is the four-compilers diagnostic (the EC
    /// model is 2002+ — CONDITIONS_EXCEPTIONS_DESIGN per-edition gating), never silently ignored.</summary>
    /// <para><paramref name="stackOps"/> are the PUSH/POP directives of the same text (§2023:7.3.20 / §2023:7.3.22), replayed
    /// over this stage's events so a POP revokes the toggles written since its PUSH.</para>
    public static DirectiveTimeline<TurnEvent> Process(
        DirectiveLines lines, int dialectLevel, DiagnosticBag diagnostics, string sourcePath, SourceLineMap? lineMap = null,
        IReadOnlyList<DirectiveStackOp>? stackOps = null)
    {
        if (!lines.Any) return DirectiveTimeline<TurnEvent>.Empty;
        var events = new DirectiveEventLog<TurnEvent>();
        // The ONE compiler-directive line parse, done once by DirectiveLines: the indicator's optional
        // space (§2023:7.3.3 SR5) and the trailing inline comment (SR3/SR4) are its rules, not this stage's.
        foreach (var line in lines.Of("TURN"))
        {
            string operand = line.Parsed.Operand;
            var position = line.PositionIn(lineMap, sourcePath);
            // The introduction gate fires at the ONE directive-recognition point (CompilerDirectiveCatalog,
            // from the turn-directive-2002 row) with COBOL0900, so this stage runs no `if (dialectLevel < 2002)` of
            // its own. The bespoke COBOL0875 is RETIRED; never reallocate it.
            // dialectLevel is still needed here because
            // ParseTurn passes it to the §2023:8.3.2.1 word-length rule and to the exception-name edition window
            // (§2023:14.6.13.1, ExceptionNameRule.Window), different rules.
            if (ParseTurn(operand, line.Line, dialectLevel, diagnostics, position) is { } ev)
                events.Add(Constructs.TurnDirective2002, line.Line, ev);
            lines.Consume(line);   // blank, never delete — line-count preserving (H3)
        }
        return events.ToTimeline(stackOps ?? []);
    }

    /// <summary>The SYNTAX-ONLY check of one <c>&gt;&gt;TURN</c> operand — what ISO §2023:7.2.1 asks of a directive line in an
    /// OMITTED conditional-compilation branch ("syntactically correct in the initial source text and library text"):
    /// the same parse the compiled directive gets, reporting what it reports and applying nothing —
    /// §2023:7.3.25.3 SR2's unknown exception-name and edition-window diagnostics (COBOL0711/0878) included.</summary>
    internal static void CheckOperand(string operand, int dialectLevel, DiagnosticBag diagnostics, DirectivePosition position) =>
        ParseTurn(operand, 0, dialectLevel, diagnostics, position);

    /// <summary>Parse one directive body: <c>{ec-name [file-name]…}… CHECKING {ON [WITH LOCATION] | OFF}</c>
    /// (§2023:7.3.25.2). SR1: any word starting <c>EC-</c> is an exception-name, not a file-name. Null on a malformed
    /// directive (reported).</summary>
    private static TurnEvent? ParseTurn(string body, int line, int dialectLevel,
        DiagnosticBag diagnostics, DirectivePosition position)
    {
        var words = body.SplitSpaces();
        var names = new List<(string Ec, string? File)>();
        var seen = new HashSet<string>(CobolNames.Comparer);
        // ⛔ What "twice" means is the edition's (VCR 7.126): 2002 SR3 and 2014 SR3 refuse an exception-NAME written more than
        // once in a directive, whatever file-names follow it (SR4 then refuses a file-name repeated for one exception
        // condition, which the pair set above keeps); 2023 SR3 refuses only a repeated exception-name/file-name COMBINATION.
        var edition = EditionInfo.Of(dialectLevel);
        // Below COBOL-2002 the directive itself is the refusal (COBOL0900): what its rules say of a name it carries adds no
        // second diagnostic there (the repetition rules and the per-name edition window alike).
        bool directiveExists = ConstructRegistry.IsAvailable(edition, Constructs.TurnDirective2002);
        bool nameAloneIsUnique = !DialectBehaviors.IsActive(DialectBehavior.TurnDirectiveRepeatsOnlyNameFileCombination, dialectLevel);
        var seenNames = new HashSet<string>(CobolNames.Comparer);
        int k = 0;   // the word being read: a report about a word of the operand stands at it, one about the directive at the directive
        bool? on = null;
        bool withLocation = false;
        int checkingEnd = -1;   // the index just past the last word the CHECKING phrase consumed

        // §2023:8.3.2.1 applies to DIRECTIVE-carried words too — the tree-walk funnel never sees them, so this was
        // the hole through which a 44-character exception-name compiled at --std 2002 (CobolWordRule; the R05
        // fact that found it). One check per operand word; a file-name is a user-defined word (§2023:8.3.2.2), so it is asked
        // that word's rules, the letter it shall contain among them, and an exception-name begins with letters.
        void CheckWord(string w, bool isFileName)
        {
            foreach (var (code, violation, flag) in isFileName
                ? Common.CobolWordRule.UserDefinedWordViolations(w, "file-name", edition)
                : Common.CobolWordRule.DirectiveWordViolations(w, dialectLevel))
                diagnostics.Report(code, DiagnosticSeverity.Error, violation, position.OperandWord(k), default, flag);
        }

        string? currentEc = null;
        int currentEcAt = 0;
        EcInfo currentInfo = default;
        bool currentEcResolved = false;
        bool currentEcHasFiles = false;
        bool currentEcRepeated = false;   // the name repeats an earlier one: reported once, so its pairs are not reported again
        bool anyUnresolved = false;   // a name SR2 refused: already reported, so an empty `names` is not also "malformed"
        void Flush()
        {
            // An EC name with no trailing file-names is one (ec, null) pair.
            if (currentEc is not null && !currentEcHasFiles) AddPair(currentEc, null);
            currentEc = null;
            currentEcResolved = false;
            currentEcHasFiles = false;
            currentEcRepeated = false;
        }
        void AddPair(string ec, string? file)
        {
            if (!seen.Add(ec + "|" + (file ?? "")))
            {
                if (!currentEcRepeated && directiveExists)
                    diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                        $">>TURN: the exception-name/file-name combination '{ec}{(file is null ? "" : " " + file)}' is "
                        + $"specified more than once in this directive ({edition.CiteRuleFrom2002("§2002:7.2.19.2 SR4", "§2023:7.3.25.3 SR3", "§2014:7.3.20.2 SR4")})",
                        position.OperandWord(currentEcAt), default);
            }
            else if (currentEcResolved)   // the catalog's canonical spelling: the binder's fold matches on it
                names.Add((currentInfo.Name, file is null ? null : CobolNames.UpperFold(file)));
        }

        // ⛔ §2023:7.3.25.3 SR2 — "Exception-name-1 shall be one of the exception names listed in 14.6.13.1" — is a SYNTAX
        // rule of the directive, so it is asked HERE, where a compiled line and an omitted-branch line (§2023:7.2.1,
        // CheckOperand) are parsed alike, through the one rule both this stage and the binder's written-name funnel
        // share (ExceptionNameRule). The binder fold alone would not do: it reads compiled
        // events only. Below COBOL-2002 the directive itself is refused (COBOL0900), so the per-name edition
        // window has nothing to add there.
        bool ResolveName(string w)
        {
            if (!ExceptionNameRule.TryGet(w, ">>TURN", edition, out currentInfo, out var unknown))
            {
                diagnostics.ReportError(unknown.Descriptor.Code, unknown.Message, position.OperandWord(k), default);
                return false;
            }
            if (directiveExists && ExceptionNameRule.Window(currentInfo, dialectLevel, ">>TURN") is { } later)
            {
                diagnostics.ReportError(later.Descriptor.Code, later.Message, position.OperandWord(k), default);
                return false;
            }
            return true;
        }

        for (; k < words.Length; k++)
        {
            string w = words[k];
            if (CobolKeywords.Same(w, "CHECKING"))
            {
                Flush();
                // { ON [ WITH LOCATION ] | OFF } — the printed diagram (PDF page 115) underlines OFF and LOCATION and
                // NOTHING ELSE: ON and WITH are optional words (§2023:5.2.3), so an alternative made of them is omissible
                // and `CHECKING` alone, `CHECKING WITH LOCATION` and `CHECKING LOCATION` select ON, which §2023:7.3.25.4 GR6
                // says in as many words: "If the ON phrase is specified or implied".
                int q = k + 1;
                if (q < words.Length && CobolKeywords.Same(words[q], "OFF"))
                {
                    on = false;
                    q++;
                }
                else
                {
                    on = true;
                    if (q < words.Length && CobolKeywords.Same(words[q], "ON")) q++;
                    int r = q;
                    if (r < words.Length && CobolKeywords.Same(words[r], "WITH")) r++;
                    if (r < words.Length && CobolKeywords.Same(words[r], "LOCATION"))
                    {
                        withLocation = true;   // GR7
                        q = r + 1;
                    }
                }
                checkingEnd = q;
                break;
            }
            if (CobolNames.StartsWith(w, "EC-"))   // SR1 — an EC- word is an exception-name. // Annex C: an exception-name, as ExceptionCatalog folds it
            {
                Flush();
                CheckWord(w, isFileName: false);
                currentEc = w;
                currentEcAt = k;
                if (nameAloneIsUnique && !seenNames.Add(w))
                {
                    currentEcRepeated = true;
                    if (directiveExists)
                        diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                            $">>TURN: the exception-name '{w}' is specified more than once in this directive "
                            + $"({edition.CiteRuleFrom2002("§2002:7.2.19.2 SR3", "§2023:7.3.25.3 SR3", "§2014:7.3.20.2 SR3")})", position.OperandWord(k), default);
                }
                currentEcResolved = ResolveName(w);
                anyUnresolved |= !currentEcResolved;
            }
            else if (currentEc is not null)
            {
                // A non-EC word after an exception-name is a file-name (SR1) — unless it duplicates a compiler-directive
                // word (§2023:8.12), which SR1's second sentence interprets as that directive word: ON, OFF, WITH, LOCATION,
                // ALL… can never be file-name-1, so the directive matches no format.
                if (CompilerDirectiveWords.IsReserved(w, dialectLevel))
                {
                    diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                        $">>TURN: '{w}' duplicates a compiler-directive word, so it is interpreted as that directive "
                        + "word and not as file-name-1, and the directive matches no format ("
                        + $"{EditionInfo.Designated(CompilerDirectiveWords.Citation(dialectLevel, CompilerDirectiveWords.Site.TurnFileName))}; "
                        + $"{CompilerDirectiveWords.TableCitation(dialectLevel)})",
                        position.OperandWord(k), default);
                    return null;
                }
                // SR4 — a file-name only with an EC-I-O… name.
                if (!CobolNames.StartsWith(currentEc, "EC-I-O"))   // Annex C: an exception-name, as ExceptionCatalog folds it
                    diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnFileNameNonIo.Code,
                        $">>TURN: file-name '{w}' specified with exception-name '{currentEc}', which does not begin "
                        + "with 'EC-I-O' (ISO §2023:7.3.25.3 SR4)", position.OperandWord(k), default);
                else
                {
                    CheckWord(w, isFileName: true);
                    AddPair(currentEc, w);
                    currentEcHasFiles = true;
                }
            }
            else
            {
                diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                    $">>TURN: unexpected word '{w}' — expected an exception-name (a word beginning 'EC-', "
                    + "ISO §2023:7.3.25.3 SR1)", position.OperandWord(k), default);
                return null;
            }
        }

        // ⛔ THE DIRECTIVE ENDS AT THE CHECKING PHRASE. §2023:7.3.3 SR3: a directive "may be followed only by
        // space characters and an optional inline comment". TURN is owned by THIS stage, so the shared closed-word screen
        // (CompilerDirectiveCatalog.CheckOperand, COBOL1911) skips it by design — and the loop above `break`s at CHECKING,
        // so a word after ON / OFF [WITH LOCATION] was never looked at (`>>TURN EC-ALL CHECKING OFF JUNK` took effect).
        if (checkingEnd >= 0 && checkingEnd < words.Length)
        {
            diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                $">>TURN: unexpected word '{words[checkingEnd]}' after the CHECKING phrase — the directive ends at "
                + "CHECKING {ON [WITH LOCATION] | OFF} (ISO §2023:7.3.25.2), and may be followed only by space characters "
                + "and an optional inline comment (ISO §2023:7.3.3 SR3)", position.OperandWord(checkingEnd), default);
            return null;
        }

        if (on is not null && names.Count == 0 && anyUnresolved) return null;   // every name was refused by SR2 above
        if (on is null || names.Count == 0)
        {
            diagnostics.ReportError(Editions.Diagnostics.DiagnosticCatalog.TurnDirectiveMalformed.Code,
                ">>TURN: malformed directive — the format is '>>TURN {exception-name [file-name]…}… CHECKING "
                + "{ON [WITH LOCATION] | OFF}' (ISO §2023:7.3.25.2)", position.At, default);
            return null;
        }
        return new TurnEvent(line, names, on.Value, withLocation);
    }
}
