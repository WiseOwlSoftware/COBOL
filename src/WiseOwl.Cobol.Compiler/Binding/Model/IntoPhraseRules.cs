// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ <b>THE RULES OF ONE <c>… INTO</c> PHRASE</b> — READ (ISO §2023:14.9.30) and RETURN (§2023:14.9.34), one row each.
/// It is the INTO twin of <c>FromPhraseRules</c>, and it exists for the same reason: each verb states the
/// phrase's syntax rules FOR ITSELF, in wording that DIFFERS, so a scalar column would reject legal source on
/// one arm or wave an illegal program through on the other.
///
/// <para><b>What the two verbs say, verbatim.</b> §2023:14.9.30.3 SR1 admits the phrase <i>"a) If no record
/// description entry or only one record description is subordinate to the file description entry, or b) If the
/// data item referenced by identifier-1 and all record-names associated with file-name-1 describe an
/// alphanumeric group item or an elementary item of category alphanumeric or category national."</i>
/// §2023:14.9.34.3 SR2 is the same rule for RETURN with arm a) reading <i>"If only one record description is
/// subordinate to the sort-merge file description entry"</i>. §2023:14.9.30.3 SR2 adds, for a strongly-typed
/// identifier-1, <i>"there shall be at most one record area subordinate to the FD for file-name-1. This record
/// area, if specified, shall be a strongly-typed group item of the same type as identifier-1"</i>; §2023:14.9.34.3
/// SR3 is its twin with <i>"exactly one record area subordinate to the SD"</i> and no <i>"if specified"</i>.</para>
///
/// <para><b>The ONE difference, and why it is one field rather than two.</b> Both of READ's rules admit a
/// RECORD-LESS description entry and both of RETURN's require a record; that is not two coincidences but one
/// fact about the description entry each verb reads — §2023:13.4.5.3 SR3 permits an FD with no record description
/// entries (which is why <c>MaterializeImpliedRecord</c> exists, FILES design D18), while
/// §2023:13.4.6.3 SR2 requires at least one under an SD and the binder already rejects an SD without one. So
/// <see cref="AdmitsRecordLessEntry"/> is a property of the ENTRY KIND, carried once and read by both rules.</para>
///
/// <para><b>What is NOT on this row.</b> The second sentence of SR2 / SR3 — <i>"shall be a strongly-typed group
/// item of the same type as identifier-1"</i> — is the same predicate over the same pair that §2023:14.9.25.3 SR2
/// applies to this phrase's implicit-move SENDER, which IS the record area. It is checked once, by
/// <c>MoveTable16.Validity</c> (COBOL1533), which leaves out the implied record of an FD with no record description entry
/// (READ's "if specified"), and writing it here too would be one rule in two
/// places.</para>
/// </summary>
/// <param name="Statement">The phrase as the programmer wrote it, for every diagnostic.</param>
/// <param name="MoveRule">The general rule that makes the phrase a MOVE — §2023:14.9.30.4 GR4b / §2023:14.9.34.4
/// GR5 b), which are the same sentence twice; at COBOL-85 READ's GR8 b of its I-O module and RETURN's §1985:XI.4.3.4 GR6 b.</param>
/// <param name="AdmitsRecordLessEntry">True when the verb's description entry may legally have no record
/// description entry at all — an FD (§2023:13.4.5.3 SR3) but not an SD (§2023:13.4.6.3 SR2).</param>
/// <param name="Admissibility">The verb's own admissibility rule — §2023:14.9.30.3 SR1 / §2023:14.9.34.3 SR2; at COBOL-85 a
/// general rule, READ's GR7 of its I-O module and RETURN's §1985:XI.4.3.4 GR5.</param>
/// <param name="AdmissibilityArmA">That rule's arm a), quoted as the edition words it, because the two verbs word it differently
/// and a diagnostic that paraphrases it sends the reader to the wrong sentence.</param>
/// <param name="AdmissibilityArmB">Its arm b), what identifier-1 and every record-name shall describe, quoted as the edition
/// words it.</param>
/// <param name="StrongReceiverCite">The verb's strongly-typed-receiver rule — §2023:14.9.30.3 SR2 / §2023:14.9.34.3 SR3.</param>
/// <param name="StrongReceiverCount">That rule's record-area count requirement, quoted.</param>
/// <param name="EntryFace">How the description entry names itself in a message — "FD" / "SD".</param>
/// <param name="AreaVerb">The verb's place in <c>RecordAreaRule</c>: identifier-1 shall not be the file's record area
/// at the editions before COBOL-2014.</param>
public sealed record IntoPhraseRules(
    string Statement,
    EditionCite MoveRule,
    bool AdmitsRecordLessEntry,
    EditionCite Admissibility,
    EditionCite AdmissibilityArmA,
    EditionCite AdmissibilityArmB,
    string StrongReceiverCite,
    string StrongReceiverCount,
    string EntryFace,
    RecordAreaVerb AreaVerb)
{
    /// <summary>The <see cref="ImplicitMovePhrase"/> every move of THIS verb's INTO phrase carries at
    /// <paramref name="dialectLevel"/> for a file of <paramref name="organization"/>: the verb's phrase, citing the MOVE rule as the
    /// edition numbers it, as <c>FromPhraseRules.PhraseAt</c> does.</summary>
    public ImplicitMovePhrase PhraseAt(int dialectLevel, FileOrganization organization) =>
        new(Statement, MoveRule.At(dialectLevel, organization));

    /// <summary>Arm b) of the admissibility rule from COBOL-2002 (§2023:14.9.30.3 SR1 b, §2023:14.9.34.3 SR2b.</summary>
    private const string ArmB2023 =
        "\"describe an alphanumeric group item or an elementary item of category alphanumeric or category national\"";

    /// <summary>Arm b) in COBOL-85 (§1985:VII.4.4.4 GR7 b and its twins, §1985:XI.4.3.4 GR5b.</summary>
    private const string ArmB1985 = "\"describe a group item or an elementary alphanumeric item\"";

    /// <summary>The record-area COUNT this verb's admissibility arm a) and strong-receiver rule admit: 1, or
    /// 0 and 1 where the description entry may be record-less. Read by both rules, never re-derived.</summary>
    public bool AdmitsRecordCount(int count) => count == 1 || (count == 0 && AdmitsRecordLessEntry);

    /// <summary><c>READ … INTO</c> — both organizations. ISO §2023:14.9.30.4 GR4b: "The current record is moved
    /// from the record area to the area specified by identifier-1 according to the rules for the MOVE statement
    /// without the CORRESPONDING phrase."</summary>
    public static readonly IntoPhraseRules Read = new(
        "READ INTO",
        new("ISO §2023:14.9.30.4 GR4 b)", "§1985:VII.4.4.4 GR8b", "§1985:VIII.4.5.4 GR8b", "§1985:IX.4.5.4 GR8b",
            Iso2002: "ISO §2002:14.8.29.3 GR4b", Iso2014: "ISO §2014:14.9.29.3 GR4b"),
        AdmitsRecordLessEntry: true,
        new("ISO §2023:14.9.30.3 SR1", "§1985:VII.4.4.4 GR7", "§1985:VIII.4.5.4 GR7", "§1985:IX.4.5.4 GR7"),
        new("\"If no record description entry or only one record description is subordinate to the file description "
            + "entry\"", "\"If only one record description is subordinate to the file description entry\""),
        new(ArmB2023, ArmB1985),
        "ISO §2023:14.9.30.3 SR2",
        "\"there shall be at most one record area subordinate to the FD for file-name-1\"",
        "FD", RecordAreaVerb.Read);

    /// <summary><c>RETURN … INTO</c>. ISO §2023:14.9.34.4 GR5b — the identical sentence, which is why the two
    /// phrases share one binder and one sender builder rather than one each.</summary>
    public static readonly IntoPhraseRules Return = new(
        "RETURN INTO",
        new("ISO §2023:14.9.34.4 GR5 b)", "§1985:XI.4.3.4 GR6b",
            Iso2002: "ISO §2002:14.8.32.3 GR5b", Iso2014: "ISO §2014:14.9.32.3 GR5b"),
        AdmitsRecordLessEntry: false,
        new("ISO §2023:14.9.34.3 SR2", "§1985:XI.4.3.4 GR5"),
        new("\"If only one record description is subordinate to the sort-merge file description entry\""),
        new(ArmB2023, ArmB1985),
        "ISO §2023:14.9.34.3 SR3",
        "\"there shall be exactly one record area subordinate to the SD for file-name-1\"",
        "SD", RecordAreaVerb.Return);
}
