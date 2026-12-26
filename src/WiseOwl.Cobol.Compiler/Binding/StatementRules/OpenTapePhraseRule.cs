// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>⭐ ONE ROW PER OPEN TAPE PHRASE — the two alternatives of ISO §2023:14.9.27.2's per-file-name
/// <c>[ REVERSED | WITH NO REWIND ]</c> bracket, each stating its own ORGANIZATION rule and its own OPEN MODE
/// rule AS DATA, so <see cref="OpenRules.CheckOpenTapePhrase"/> is a lookup rather than a chain of
/// per-phrase methods. The two phrases' rules differ on BOTH axes — NO REWIND admits either sequential kind
/// (§2023:9.1.7.2) and INPUT or OUTPUT (§2023:14.9.27.3 SR5/SR6), REVERSED admits record sequential only and INPUT only
/// — which is exactly why a shared screen has to carry the difference as a row. A third tape phrase is a row
/// here and no edit anywhere else.</summary>
/// <param name="Phrase">The phrase AS WRITTEN, for the message.</param>
/// <param name="AdmitsOrganization">The rule's own organization predicate over the file control entry.</param>
/// <param name="OrganizationFace">How the admitted organization is named in the message.</param>
/// <param name="OrganizationClause">The rule that states the organization rule, in each edition's own number:
/// the 1985 clause is what a program compiled at <c>--std 85</c> reads, <see cref="EditionCite.Iso2002"/> and
/// <see cref="EditionCite.Iso2014"/> the editions' own.</param>
/// <param name="Modes">The open modes the phrase's group may specify.</param>
/// <param name="OpenModeClause">The rule that states the open-mode rule, in each edition's own number.</param>
/// <param name="OrganizationCode">The diagnostic for the organization rule.</param>
/// <param name="OpenModeCode">The diagnostic for the open-mode rule.</param>
internal readonly record struct OpenTapePhraseRule(
    string Phrase, Func<FileModel, bool> AdmitsOrganization, string OrganizationFace, EditionCite OrganizationClause,
    BoundOpenMode[] Modes, EditionCite OpenModeClause, DiagnosticDescriptor OrganizationCode, DiagnosticDescriptor OpenModeCode)
{
    /// <summary>The organization rule's citation text in the edition in force.</summary>
    public string OrganizationClauseIn(EditionInfo edition) => OrganizationClause.AtEveryOrganization(edition.Year);

    /// <summary>The open-mode rule's citation text in the edition in force.</summary>
    public string OpenModeClauseIn(EditionInfo edition) => OpenModeClause.AtEveryOrganization(edition.Year);

    /// <summary>§2023:14.9.27.3 SR5 + SR6 (§2002:14.8.26.2 SR4 + SR5, §2014:14.9.26.2 SR4 + SR5) — NO REWIND is for sequential
    /// files (§2023:9.1.7.2 admits BOTH sequential kinds, the same <see cref="FileModel.IsSequential"/> predicate the CLOSE twin
    /// §2023:14.9.6.3 SR1 tests) under INPUT or OUTPUT.</summary>
    private static readonly OpenTapePhraseRule NoRewind = new(
        "WITH NO REWIND", f => f.IsSequential, "sequential",
        new EditionCite("ISO §2023:14.9.27.3 SR5",
            Sequential1985: "§1985:VII.4.3.2 — the Sequential I-O module's OPEN general format is the one that prints WITH NO REWIND",
            Iso2002: "ISO §2002:14.8.26.2 SR4", Iso2014: "ISO §2014:14.9.26.2 SR4"),
        [BoundOpenMode.Input, BoundOpenMode.Output],
        new EditionCite("ISO §2023:14.9.27.3 SR6",
            Sequential1985: "§1985:VII.4.3.2 — WITH NO REWIND is written in the INPUT and OUTPUT groups only",
            Iso2002: "ISO §2002:14.8.26.2 SR5", Iso2014: "ISO §2014:14.9.26.2 SR5"),
        DiagnosticCatalog.OpenNoRewindOrganization, DiagnosticCatalog.OpenNoRewindOpenMode);

    /// <summary>COBOL-85's REVERSED — NARROWER than its sibling on BOTH axes (VERSION_CHANGE_REFERENCE row
    /// 7.12): RECORD sequential organization only, because the phrase's whole effect is the backward retrieval
    /// §2023:14.9.30.4 GR21c defines over a record number and §2023:14.9.30.3 SR7 denies to LINE SEQUENTIAL; and the
    /// INPUT group only, because the other three modes have no READ for a retrieval direction to govern. A file made line
    /// sequential by its RECORD DELIMITER IS LINE-SEQUENTIAL clause (<see cref="FileModel.LineSequentialByDelimiter"/>) is
    /// admitted: the phrase is COBOL-85's alone, and at COBOL-85 the implementor-name chooses only "the method used for
    /// determining the length of a variable length record" (§1985:VII.2.8.4 GR3), which "will not be reflected in the record
    /// area or the record size" (GR1), so the file is a sequential file, which §1985:VII.4.3.3 SR1 admits; whether its medium can
    /// deliver the records in reversed order is the run time's question (§1985:VII.4.3.4 GR10). Only --std 85 reaches this row
    /// (COBOL2210 and COBOL2211 refuse the phrase's source from COBOL-2002 on, which removed it, §2002:F.1 item 1), so the later
    /// editions' arms name that removal.</summary>
    private static readonly OpenTapePhraseRule Reversed = new(
        "REVERSED", f => f.Organization is FileOrganization.Sequential || f.LineSequentialByDelimiter, "record sequential",
        new EditionCite(
            "ISO §2023:14.9.30.4 GR21c — REVERSED establishes the backward retrieval only a record sequential "
            + "file's record number supports (§2023:14.9.30.3 SR7 denies it to LINE SEQUENTIAL)",
            Sequential1985: "§1985:VII.4.3.3 SR1", Iso2002: RemovedFrom2002),
        [BoundOpenMode.Input],
        new EditionCite(
            "COBOL-85's OPEN general format writes REVERSED in the INPUT group only",
            Sequential1985: "§1985:VII.4.3.2 — REVERSED is written in the INPUT group only", Iso2002: RemovedFrom2002),
        DiagnosticCatalog.OpenReversedOrganization, DiagnosticCatalog.OpenReversedOpenMode);

    private const string RemovedFrom2002 = "ISO §2002:F.1 item 1 — the REVERSED phrase of the OPEN statement is removed";

    /// <summary>⛔ THE ONE LOOKUP, and the reason the rows are named rather than indexed: a switch over the
    /// enum cannot silently mis-key when a member is inserted, and a member with NO row is LOUD at the first
    /// OPEN that writes the phrase instead of reading whichever row happened to sit at its ordinal. That is the
    /// drift guard this structure carries INSTEAD of a test asserting an array's order (CLAUDE.md rule 5 — the
    /// shape that makes the next case automatic).</summary>
    public static OpenTapePhraseRule For(BoundOpenTapePhrase phrase) => phrase switch
    {
        BoundOpenTapePhrase.NoRewind => NoRewind,
        BoundOpenTapePhrase.Reversed => Reversed,
        _ => throw new InvalidOperationException(
            $"no syntax-rule row for the OPEN tape phrase {phrase} — a new alternative of §2023:14.9.27.2's "
            + "per-file-name bracket needs its organization rule and its open-mode rule here (kb/Work PB668)"),
    };
}
