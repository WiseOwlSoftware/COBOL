// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The rules every verb binder states about its own statement: an operand the general format does not admit, a phrase its
/// syntax rules forbid here, and a phrase its format requires.</summary>
internal sealed class StatementPhraseRules(EditionContext edition)
{
    /// <summary>A SORT/MERGE operand list the statement's GENERAL FORMAT does not print —
    /// §2023:14.9.24.2's MERGE format prints <c>USING file-name-2 {file-name-3}…</c> (two names minimum) and
    /// requires one of <c>OUTPUT PROCEDURE</c> or <c>GIVING</c>; §2023:14.9.40.3's table-sort rules fix what a key
    /// may be. ISO §2023:4.2.2 ¶2 puts violations of "the general formats and the explicit syntax rules" in the
    /// compile-time warning mechanism, so these are compile-time diagnostics, not run-time louds.</summary>
    public bool RejectStatementOperand(string message)
    {
        edition.Error(DiagnosticCatalog.StatementOperandRule, message);
        return false;
    }

    /// <summary>The citation of an input-output statement's rule in the edition in force (kb/Work PB4950): COBOL-85 states each
    /// statement once per I-O module, so its rule is the sequential (chapter VII), relative (VIII) or indexed (IX) module's
    /// according to the file's organization; every later edition states it once. Returned as a message prints it, designated by
    /// <c>EditionInfo.CiteRule</c>.</summary>
    /// <param name="sequential">The 1985 rule in the sequential I-O module (also a line-sequential file's).</param>
    /// <param name="relative">The 1985 rule in the relative I-O module.</param>
    /// <param name="indexed">The 1985 rule in the indexed I-O module.</param>
    /// <param name="later">The 2023 rule.</param>
    /// <param name="y2002">The 2002 rule.</param>
    /// <param name="y2014">The 2014 rule.</param>
    public string IoRule(FileModel file, string sequential, string relative, string indexed, string later, string y2002, string y2014) =>
        edition.Edition.CiteRule(file.Organization switch
        {
            FileOrganization.Relative => relative,
            FileOrganization.Indexed => indexed,
            _ => sequential,
        }, later, y2002, y2014);

    /// <summary>⛔ THE ONE SCREEN for the L1–L3 "phrase written where this statement's syntax rules forbid it"
    /// leniency family. Three syntax rules across READ/REWRITE/DELETE say a phrase "shall not be
    /// specified" in a particular access mode or organization, and all three were TOLERATED unconditionally with
    /// a "CCVS-lenient" comment and no strict arm — so at <c>--std 2023</c> strict the compiler accepted source
    /// the standard forbids, silently (measured, not assumed: a REWRITE with INVALID KEY on both a
    /// sequential-organization and a relative-sequential-access file compiled clean and printed no diagnostic).
    /// <para>The severity decision routes through <see cref="EditionContext.Removed"/> — THE policy seam, which
    /// already carries documented-dialect-leniency gating as well as removed-construct gating: an ERROR under
    /// strict, a WARNING under <c>--permissive</c> with the bind UNCHANGED, so the CCVS-85 corpus that motivated
    /// the leniency keeps compiling and keeps its existing semantics. Never a local <c>Permissive</c> test and
    /// never a parallel <c>Lenient()</c> method.</para>
    /// <para>Returns true when the phrase is forbidden (the caller may still bind it — under permissive it must,
    /// and under strict the compile has already failed), so a call site reads as a screen, not a branch.</para></summary>
    /// <param name="forbidden">Whether the rule's condition holds — computed by the caller, since only it knows
    /// the statement's own access-mode/organization test.</param>
    /// <param name="phrase">The phrase as the program wrote it, e.g. "INVALID KEY".</param>
    /// <param name="verb">The statement, e.g. "REWRITE".</param>
    /// <param name="because">The rule's own condition, quoted from it, e.g. "a file with sequential organization".</param>
    /// <param name="citation">The §/SR, e.g. "ISO §2023:14.9.35.3 SR2".</param>
    public bool ScreenForbiddenPhrase(bool forbidden, string phrase, string verb, string because, string citation)
    {
        if (!forbidden) return false;
        edition.Removed(DiagnosticCatalog.IoPhraseForbiddenHere.Code,
            $"the {phrase} phrase shall not be specified for a {verb} statement that references {because} "
            + $"({citation})");
        return true;
    }

    /// <summary>⛔ THE ONE SCREEN for the MIRROR of <see cref="ScreenForbiddenPhrase"/>: a phrase the printed
    /// general format shows WITHOUT brackets, and that the program omitted. ISO §2023:5.2.6.2 makes
    /// brackets the ONLY convention that lets a portion of a format be omitted and §2023:5.2.2 makes an underlined
    /// keyword required subject to those conventions, so an unbracketed phrase line is MANDATORY — a grammar
    /// that writes it <c>phrase?</c> under-rejects, which is the falsely-PERMISSIVE twin of the transcription's
    /// falsely-restrictive OCR bias.
    /// <para>⚠ THIS IS A HARD ERROR AT EVERY EDITION, deliberately NOT routed through
    /// <see cref="EditionContext.Removed"/> the way its forbidden-phrase mirror is. That seam exists because the
    /// CCVS-85 corpus really does write the phrases §2023:14.9.30.3 SR6 forbids, and tolerating them leaves the bind
    /// UNCHANGED. Nothing is lenient about the omission this screen catches: measured over
    /// <c>conformance-suite</c> and <c>tests/nist</c>, every RETURN in them writes its AT END, and a
    /// permissive arm would keep alive exactly the wrong answer — control falling THROUGH a
    /// RETURN at end of data onto an undefined record area (§2023:14.9.34.4 GR3).</para>
    /// <para>⚠ It is screened HERE and not in the grammar on purpose. The grammar already produces a tree the
    /// binder can read, and a bind-time diagnostic can NAME the omitted phrase, the statement and the clause,
    /// where an ANTLR parse error can only report an unexpected token. Making the phrase mandatory in the
    /// grammar would also make the §2023:14.9.34.3 SR4 reversed spelling report as a token-level surprise. The
    /// grammar rule carries a comment pointing here; <c>RequiredFormatPhraseDriftTests</c> re-derives from the
    /// transcription that RETURN's AT END is still the only §2023:14.9 CONDITIONAL-PHRASE line this applies to. The other
    /// callers are the unbracketed lines of SEND (§2023:14.9.38.2: END-SEND in both formats, Format 1's RETURNING;
    /// <c>DeclinedFacilityBinder.ScreenSendRequiredPhrases</c>), found by the inverse class of
    /// <c>scripts/spec/audit_grammar_optional_words.py</c>, which a grammar rule's <c>audit:required-word</c> line
    /// answers by naming the member that screens the word.</para>
    /// <para>Returns true when the phrase was omitted, so a call site reads as a screen, not a branch. The
    /// caller may still bind the statement — the compile has already failed.</para></summary>
    /// <param name="omitted">Whether the phrase is absent — computed by the caller, which alone knows how its
    /// own parse tree spells the phrase's presence.</param>
    /// <param name="phrase">The phrase as the format prints it, e.g. "AT END".</param>
    /// <param name="verb">The statement, e.g. "RETURN".</param>
    /// <param name="because">Why the format makes it mandatory, in the format's own terms.</param>
    /// <param name="citation">The §, e.g. "ISO §2023:14.9.34.2".</param>
    public bool ScreenOmittedRequiredPhrase(bool omitted, string phrase, string verb, string because, string citation)
    {
        if (!omitted) return false;
        edition.Error(DiagnosticCatalog.FormatRequiredPhraseOmitted,
            $"the {phrase} phrase is required on every {verb} statement and is omitted — {because} "
            + $"({citation}; brackets are the only convention that makes a portion of a general format "
            + $"omissible, {edition.Edition.CiteRule("§1985:IV.2.1.4", "§2023:5.2.6.2", y2002: "§2002:5.1.5.1", y2014: "§2014:5.2.5.1")})");
        return true;
    }
}
