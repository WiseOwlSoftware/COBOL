// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The syntax rules of the OPEN statement (§2023:14.9.27.3).</summary>
internal sealed class OpenRules(EditionContext edition)
{
    /// <summary>⛔ THE ONE AND ONLY ENFORCEMENT OF ISO §2023:14.9.27.3 SR8 — "When file-name-1 is not subject to an
    /// APPLY COMMIT clause, then if the sharing phrase is omitted from the OPEN statement and the ALL phrase is
    /// specified in the SHARING clause of the file control entry for file-name-1 or if the ALL phrase is
    /// specified on the OPEN statement, the LOCK MODE clause shall be specified in the file control entry for
    /// file-name-1." The rule is a SYNTAX RULE OF THE OPEN STATEMENT about file-name-1, so the OPEN binder is
    /// its only possible home; a second copy at the file control entry would have to drop the
    /// antecedent — the antecedent names an OPEN statement the SELECT cannot see, and its leading conjunct names
    /// an I-O-CONTROL clause bound later — and so would reject legal source while double-reporting the violations.
    /// <para>THE ANTECEDENT IS WRITTEN OUT IN FULL, IN THE RULE'S OWN ORDER. (1) The leading conjunct: a file
    /// subject to an APPLY COMMIT clause is EXEMPT, and the exemption is load-bearing rather than decorative
    /// because §2023:12.4.5.9.3 SR1 forbids writing a LOCK MODE clause "for a file that is the subject of an APPLY
    /// COMMIT clause" — without the exemption the two rules would make such a file unwritable; the clause is accepted
    /// for every organization §2023:9.1.18.2 admits. (2) The two disjuncts collapse to ONE test on the EFFECTIVE sharing mode, which is what the
    /// caller passes: <c>sharing ?? file.Sharing</c> is the ALL phrase when the OPEN group wrote one and the
    /// file control entry's clause when it did not (§2023:14.9.27.4 GR23), which is exactly "[ALL on the OPEN]" OR
    /// "[phrase omitted AND the SELECT says ALL]". A phrase that is present and is NOT ALL satisfies neither
    /// disjunct, and a file with no OPEN statement is never asked at all — both are legal.</para>
    /// <para>Pure: returns false when the rule is violated so a call site reads as a screen.</para></summary>
    public bool CheckOpenSharingAllOther(FileModel file, SharingMode? effectiveSharing)
    {
        if (file.SubjectToApplyCommit) return true;   // SR8's leading conjunct — cf. §2023:12.4.5.9.3 SR1
        if (!(effectiveSharing is SharingMode.AllOther && file.LockMode is null)) return true;
        edition.Error(DiagnosticCatalog.OpenSharingAllRequiresLockMode, $"OPEN of file '{file.DisplayName}' with SHARING WITH ALL OTHER "
            + "requires the file to have a LOCK MODE clause ("
            + edition.Edition.CiteRuleFrom2002("§2002:14.8.26.2 SR6", "§2023:14.9.27.3 SR8", y2014: "§2014:14.9.26.2 SR6") + ")");
        return false;
    }

    /// <summary>⛔ THE ONE SCREEN for the OPEN statement's per-file-name TAPE PHRASE — both alternatives of
    /// §2023:14.9.27.2's <c>[ REVERSED | WITH NO REWIND ]</c> bracket, over ONE table
    /// (<see cref="OpenTapePhraseRule"/>, one NAMED row per phrase behind
    /// <see cref="OpenTapePhraseRule.For"/>). Each phrase constrains the same two axes — the file's ORGANIZATION
    /// and its group's OPEN MODE — so the table has a column per axis and the next tape phrase is a ROW, not a
    /// third pair of methods. Returns true when the phrase stands; false when it was REPORTED and the caller
    /// shall drop it (both rules are screens, not branches: §2023:14.9.27.3's violations are reported and the
    /// statement still binds, so the run-time phrase effects only ever see combinations their general rules
    /// define).
    /// <para>NO REWIND's two rules are §2023:14.9.27.3 SR5 — <i>"The NO REWIND phrase may be specified only for
    /// sequential files"</i>, the EXACT twin of the CLOSE rule §2023:14.9.6.3 SR1 that <c>BindClose</c> enforces as
    /// COBOL1693, which is why the OPEN half went unchecked for so long — and SR6, <i>"The NO REWIND phrase
    /// may be specified only when the INPUT or OUTPUT phrase is specified"</i>, which §2023:14.9.27.4 GR12a
    /// corroborates by naming only EXTEND as the mode that suppresses the positioning the phrase talks about.
    /// SR5's predicate is ORGANIZATION, not access mode — §2023:9.1.7.2 puts record sequential and line sequential
    /// both under sequential organization — and it is what makes §2023:14.9.27.4 GR11 answerable: GR11 keys on the
    /// storage medium and a relative or indexed file is category (d) Non-sequential under §2023:14.9.6.4 GR2 — a
    /// category for which §2023:14.9.27.4 defines no NO REWIND effect in either GR11 or GR12.</para>
    /// <para>REVERSED's two rules come from the COBOL-85 general format this repository does not hold
    /// (VERSION_CHANGE_REFERENCE row 7.12): the INPUT group only, and — one step NARROWER than its sibling —
    /// record sequential organization only, because the phrase's whole effect is the backward retrieval
    /// §2023:14.9.30.4 GR21c defines and §2023:14.9.30.3 SR7 denies the backward walk to LINE SEQUENTIAL
    /// organization.</para></summary>
    public bool CheckOpenTapePhrase(FileModel file, BoundOpenMode mode, BoundOpenTapePhrase phrase)
    {
        if (phrase is BoundOpenTapePhrase.None) return true;
        var rule = OpenTapePhraseRule.For(phrase);
        if (!rule.AdmitsOrganization(file))
        {
            edition.Error(rule.OrganizationCode,
                $"OPEN '{file.DisplayName}' {rule.Phrase} — the phrase may be specified only for "
                + $"{rule.OrganizationFace} files ({rule.OrganizationClauseIn(edition.Edition)})");
            return false;
        }
        if (!rule.Modes.Contains(mode))
        {
            edition.Error(rule.OpenModeCode,
                $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' {rule.Phrase} — the phrase may be specified only "
                + $"when the {string.Join(" or ", rule.Modes.Select(OpenModeFace))} phrase is specified "
                + $"({rule.OpenModeClauseIn(edition.Edition)})");
            return false;
        }
        return true;
    }

    /// <summary>⛔ THE ONE SCREEN for the OPEN statement's syntax rules that pair a group's OPEN MODE with a
    /// property of the FILE — the two rules that had no site at all:
    /// <list type="bullet">
    /// <item>§2023:14.9.27.3 SR1 — <i>"The OPEN statement for a report file shall not contain the INPUT phrase or the
    /// I-O phrase."</i> §2023:13.18.46.3 SR3 states the same boundary from the file's side ("the OPEN statement with the
    /// OUTPUT or EXTEND phrase").</item>
    /// <item>§2023:14.9.27.3 SR2 — <i>"The EXTEND phrase shall be specified only if the access mode of the file
    /// connector referenced by file-name-1 is sequential and the LINAGE clause is not specified in the file
    /// description entry for file-name-1."</i> ONE sentence, TWO conjuncts, and it keys on the ACCESS MODE, not the
    /// organization, so EXTEND stays legal on a relative or indexed file with ACCESS MODE IS SEQUENTIAL. Both
    /// conjuncts are reported when both fail — every rule a statement violates is reported.</item>
    /// </list>
    /// The rules that pair the TAPE PHRASE with the mode (SR5/SR6) are <see cref="CheckOpenTapePhrase"/>'s; SR8 is
    /// <see cref="CheckOpenSharingAllOther"/>'s; SR9 (<i>"The I-O phrase shall not be specified if the FORMAT clause is specified in the file
    /// description entry for file-name-1"</i>, §2023:14.9.27.3 SR9; §2002:14.8.26.2 SR7) is the third screen below. The X3.23-1985 multiple file reel rules (§1985:VII.4.3.3 SR2,
    /// §1985:VII.4.3.4 GR20d read the file's <see cref="FileModel.MultipleFileReels"/>. Pure: false when a rule was violated and reported; the
    /// statement still binds (a screen, not a branch — the compile has already failed).</summary>
    public bool CheckOpenModeForFile(FileModel file, BoundOpenMode mode)
    {
        bool ok = true;
        if (file.IsReportFile && mode is BoundOpenMode.Input or BoundOpenMode.IO)
        {
            edition.Error(DiagnosticCatalog.OpenReportFileMode,
                $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' — a report file shall not be opened INPUT or I-O "
                + $"({edition.Edition.CiteRule("§1985:XIII.4.5.3 SR1", "§2023:14.9.27.3 SR1; §2023:13.18.46.3 SR3",
                y2002: "§2002:14.8.26.2 SR1; §2002:13.16.44.2 SR3", y2014: "§2014:14.9.26.2 SR1; §2014:13.18.46.2 SR3")})");
            ok = false;
        }
        if (file.Format is not null && mode is BoundOpenMode.IO)
        {
            edition.Error(DiagnosticCatalog.FormatClauseViolation,
                $"OPEN I-O '{file.DisplayName}' — the file description entry specifies a FORMAT clause, and the I-O phrase shall not be specified for such a file "
                + $"({FormatOpenIoRule})");
            ok = false;
        }
        var extendRefusals = mode is BoundOpenMode.Extend ? file.ExtendRefusals : ExtendRefusal.None;   // the model's ONE rule
        if (extendRefusals.HasFlag(ExtendRefusal.AccessMode))
        {
            edition.Error(DiagnosticCatalog.OpenExtendAccessLinage,
                $"OPEN EXTEND '{file.DisplayName}' — the file's access mode is "
                + $"{file.AccessMode.ToString().ToUpperInvariant()}; EXTEND requires sequential access "
                + $"({edition.Edition.CiteRule(file.Organization is FileOrganization.Indexed ? "§1985:IX.4.4.3 SR1" : "§1985:VIII.4.4.3 SR1", "§2023:14.9.27.3 SR2",
                y2002: "§2002:14.8.26.2 SR2", y2014: "§2014:14.9.26.2 SR2")})");
            ok = false;
        }
        if (extendRefusals.HasFlag(ExtendRefusal.Linage))
        {
            edition.Error(DiagnosticCatalog.OpenExtendAccessLinage,
                $"OPEN EXTEND '{file.DisplayName}' — the file description entry specifies a LINAGE clause, which "
                + $"EXTEND does not admit ({edition.Edition.CiteRule("§1985:VII.4.3.3 SR3", "§2023:14.9.27.3 SR2", y2002: "§2002:14.8.26.2 SR2", y2014: "§2014:14.9.26.2 SR2")})");
            ok = false;
        }
        // The X3.23-1985 multiple file reel rules: the MULTIPLE FILE TAPE clause is the program's statement
        // that a file shares a reel (§1985:VII.2.11.3 GR1), which OPEN's SR2 and GR20 d then read.
        // SR2 (no EXTEND on a multiple file reel) is the Sequential I-O OPEN's; a report file's OPEN is the Report Writer's, whose SR1 admits
        // OUTPUT or EXTEND and does not restate it (§1985:XIII.4.5.3 SR1), so only GR20 d (restated by the Report Writer) reaches it.
        if (file.MultipleFileReels.Count > 0)
        {
            if (extendRefusals.HasFlag(ExtendRefusal.MultipleFileReel))
            {
                edition.Error(DiagnosticCatalog.OpenExtendMultipleFileReel,
                    $"OPEN EXTEND '{file.DisplayName}' — the file is named in a MULTIPLE FILE TAPE clause, so it resides on a "
                    + "multiple file reel, for which the EXTEND phrase must not be specified (§1985:VII.4.3.3 SR2)");
                ok = false;
            }
            foreach (var member in file.MultipleFileReels.SelectMany(r => r.Members).Distinct().Where(f => !f.IsSequential))
            {
                edition.Error(DiagnosticCatalog.OpenMultipleFileReelNotSequential,
                    $"OPEN {OpenModeFace(mode)} '{file.DisplayName}' — the file resides on a multiple file reel with "
                    + $"'{member.DisplayName}', whose organization is {member.OrganizationFace(edition.Edition)}; each of the files of a multiple "
                    + "file reel must be a sequential file (§1985:VII.4.3.4 GR20d)");
                ok = false;
            }
        }
        return ok;
    }

    /// <summary>The written form of an open mode, for a diagnostic (§2023:14.9.27.2's four phrase words).</summary>
    private static string OpenModeFace(BoundOpenMode mode) => mode switch
    {
        BoundOpenMode.Output => "OUTPUT",
        BoundOpenMode.Extend => "EXTEND",
        BoundOpenMode.IO => "I-O",
        _ => "INPUT",
    };

    /// <summary>The FORMAT clause's OPEN I-O rule by edition (no FORMAT clause in COBOL-85: its edition gate reads 2002).</summary>
    private string FormatOpenIoRule
    {
        get
        {
            const string y2002 = "ISO §2002:14.8.26.2 SR7";
            return edition.Edition.Cite(y2002, "ISO §2023:14.9.27.3 SR9", y2002, "ISO §2014:14.9.26.2 SR7");
        }
    }
}
