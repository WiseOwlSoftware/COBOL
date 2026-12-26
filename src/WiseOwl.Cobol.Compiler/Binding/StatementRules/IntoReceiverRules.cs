// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The rules of the item an INTO or FROM phrase names: what READ INTO and RETURN INTO may receive into (§2023:14.9.30.3,
/// §2023:14.9.34.3), and that the item is not the file's record area.</summary>
internal sealed class IntoReceiverRules(EditionContext edition)
{
    /// <summary>
    /// ⛔ <b>THE ONE ADMISSIBILITY SCREEN FOR AN <c>… INTO</c> RECEIVER</b> — READ (ISO §2023:14.9.30.3 SR1 and SR2)
    /// and RETURN (§2023:14.9.34.3 SR2 and SR3), four syntax rules over two verbs, reached from the ONE place all
    /// three INTO arms funnel through (<c>MoveBinder.BindIntoPhrase</c>), so the next INTO-bearing verb inherits
    /// the rule by construction rather than by an edit.
    ///
    /// <para><b>What it enforces.</b> (1) The admissibility pair, which is the whole of the rule: the phrase is
    /// admitted when the description entry has at most one record description (arm a), OR when identifier-1 AND
    /// EVERY record-name of the file <i>"describe an alphanumeric group item or an elementary item of category
    /// alphanumeric or category national"</i> (arm b). (2) The strongly-typed receiver's record-area COUNT.
    /// Both rules' wording, and the one place they differ, ride <see cref="IntoPhraseRules"/>.</para>
    ///
    /// <para><b>Why arm b) is worded over ALL the record-names.</b> Several record descriptions share ONE record
    /// area (§2023:13.4.2), and the phrase moves <i>the record area</i> (§2023:14.9.30.4 GR4b). Which description the area
    /// currently holds is a run-time fact, so the only way the move's category can be known at compile time is
    /// for every description — and the receiver — to be a shape a group move copies without conversion.</para>
    ///
    /// <para><b>What this screen deliberately does NOT check.</b> The second sentence of §2023:14.9.30.3 SR2 /
    /// §2023:14.9.34.3 SR3 (<i>"shall be a strongly-typed group item of the same type as identifier-1"</i>) is the same
    /// predicate over the same pair that §2023:14.9.25.3 SR2 already applies to this move's SENDER — which IS the
    /// record area — and <c>MoveTable16.Validity</c> refuses it under SR2 and <c>MoveBinder</c> reports it as COBOL1533, naming the phrase. A second
    /// copy here is one rule in two places, this repository's most reproducible defect. The COUNT obligation is
    /// checked here because nothing else can express it: with several record areas the MOVE screen inspects only
    /// <c>FileModel.AreaRecord</c>, so a file whose LARGEST record happens to be the right type passed
    /// everything (probe 5). READ's sentence says "if specified", so an FD with no record description entry meets the
    /// rule, and the MOVE screen leaves its implied record (<c>DataItem.IsImpliedRecord</c>) out.</para>
    ///
    /// <para><b>No edition gate, and none is needed</b> (feedback_four_editions_one_compiler — the question was
    /// asked, not skipped). The admissibility rule is an all-editions rule, present since COBOL-85. The two
    /// shapes that make the 2023 wording NARROWER than its '85 ancestor — <i>alphanumeric</i> group item rather
    /// than any group item, and category <i>national</i> — cannot be DECLARED below the edition that introduced
    /// them (TYPEDEF/TYPE and USAGE NATIONAL are COBOL-2002, DYNAMIC LENGTH is COBOL-2014), so one predicate is
    /// per-edition-correct by construction rather than by a gate that could drift. §2023:13.4.5.3 SR3's record-less FD
    /// needs no arm of its own in the count: the binder materializes the implied record area (FILES design D18), so arm a)
    /// answers the same at every edition.</para>
    /// </summary>
    /// <param name="file">The file whose record area is the phrase's sender.</param>
    /// <param name="receiver">identifier-1, as resolved.</param>
    /// <param name="rules">The verb's own rules row.</param>
    /// <returns>true when the phrase conforms; false after reporting.</returns>
    public bool CheckIntoReceiver(FileModel file, Place receiver, IntoPhraseRules rules)
    {
        using var atOperand = edition.On(receiver);
        CheckPhraseOperandIsNotRecordArea(file, receiver, rules.AreaVerb, rules.Statement);
        int count = file.Records.Count;
        // Arm a) of the admissibility rule and the strong-receiver rule impose THE SAME condition, which is why
        // one predicate answers both: READ's read "no record description entry or only one" and "at most one
        // record area" (count ≤ 1); RETURN's read "only one" and "exactly one" (count = 1).
        bool admittedByCount = rules.AdmitsRecordCount(count);

        // ── §2023:14.9.30.3 SR2 / §2023:14.9.34.3 SR3, the COUNT obligation. A strongly-typed identifier-1 is unreachable
        //    below COBOL-2002 (the TYPE clause's edition), so this arm needs no gate of its own.
        //    The receiver's PLACE KIND is deliberately not filtered the way arm b) filters it below: a
        //    reference-modified or RENAMES view of a strongly-typed group — which §2023:8.4.3.3.4 GR6 would make an
        //    elementary alphanumeric item, outside this rule's reach — cannot BE written. Measured, not assumed:
        //    `READ f INTO WS-STRONG(1:4)` draws COBOL1647 (§2023:8.4.3.3.3 SR1, reference modification of a
        //    strongly-typed group item) and a RENAMES over one draws COBOL1532 (§2023:13.18.57.3 SR4), both before
        //    this screen runs. A guard for a shape nothing can reach is a guard nothing can contradict. ──
        if (StrongTypeModel.IsStrongGroup(receiver.Item))
        {
            // ⛔ THE ADMISSIBILITY RULE IS NOT ALSO REPORTED FOR A STRONG RECEIVER, and that is a derivation, not
            // a preference: §2023:13.18.29.4 GR3 excludes a strongly-typed group from the alphanumeric group items, so
            // arm b) can NEVER admit one, leaving arm a) — which is the condition just tested. For this receiver
            // the two rules say the same thing and SR2/SR3 is the one that names the reason; emitting both is
            // emitting one fact twice.
            if (admittedByCount) return true;
            edition.Error(DiagnosticCatalog.IntoPhraseStrongReceiverRecordAreas,
                $"{rules.Statement} '{ReceiverFace(receiver)}': identifier-1 is a strongly-typed group item, so "
                + $"{rules.StrongReceiverCount} ({rules.StrongReceiverCite}) — {EntryFace(file, rules, count)}. The record descriptions "
                + "share one record area, so which type the area holds is not decidable from the statement.");
            return false;
        }

        // ── §2023:14.9.30.3 SR1 / §2023:14.9.34.3 SR2, arm a) then arm b). ──
        if (admittedByCount) return true;
        // BOTH halves of arm b), and the FIRST offender of each is kept so the message names WHICH item failed
        // rather than restating the rule. identifier-1 is reported in preference to a record: it is the operand
        // the programmer chose, and a record-name they may not have written.
        DataItem? badRecord = file.Records.FirstOrDefault(r => !AdmitsIntoRecord(r, edition.Edition));
        bool badReceiver = !AdmitsIntoOperand(receiver, edition.Edition);
        if (badRecord is null && !badReceiver) return true;

        string why = badReceiver
            ? $"identifier-1 '{ReceiverFace(receiver)}' is {ItemCategory.Face(receiver.Item, edition.Edition)}"
            : $"the record '{badRecord!.DisplayName}' is {ItemCategory.Face(badRecord, edition.Edition)}";
        // The rule as the edition being compiled numbers and words it: a general rule of the file's I-O module at
        // COBOL-85, the 2023 syntax rule from 2002.
        int level = edition.DialectLevel;
        edition.Error(DiagnosticCatalog.IntoPhraseReceiverNotAdmissible,
            $"{rules.Statement} '{ReceiverFace(receiver)}': {rules.Admissibility.At(level, file.Organization)} admits the phrase on two "
            + $"grounds and neither holds — a) {rules.AdmissibilityArmA.At(level, file.Organization)}, but {EntryFace(file, rules, count)}; "
            + $"or b) identifier-1 and ALL record-names associated with file-name-1 {rules.AdmissibilityArmB.At(level, file.Organization)}, "
            + $"but {why}. Write the statement without the INTO phrase and MOVE from the record-name you mean.");
        return false;
    }

    /// <summary>Arm b) applied to identifier-1. A level-66 THROUGH alias is "an alphanumeric group item" by
    /// §2023:13.18.45.4 GR2 — the FIRST alternative arm b) admits, not the elementary one — and is admitted without
    /// reading the entry behind it; the alias is a group item, NOT a composed elementary view (the same
    /// reading <c>MoveTable16.OperandItem</c> takes of the alias for SR9). A REFERENCE-MODIFIED receiver
    /// is read through its VIEW's category, the ONE reader <see cref="ItemCategory.IsAlphanumericOrNational(Place, EditionInfo)"/>:
    /// §2023:8.4.3.3.4 GR6 gives the unique data item "the same class, category, and usage as
    /// that defined for" identifier-1 and §1985:IV.4.3.8.4.4 GR5 "the same class and category as that defined for" it (the
    /// 1985 rule has no usage to keep: it has no national usage), and each rewrites only the edited and numeric categories
    /// to alphanumeric (from 2002, national under a national usage; GR6 c), so <c>READ F INTO WS-NUM(1:4)</c> is admitted while
    /// <c>READ F INTO WS-ALPHA(1:4)</c> over a category-alphabetic item draws the refusal its unsliced twin draws.
    /// A blanket "every reference-modified place is alphanumeric" admitted the alphabetic slice.</summary>
    private static bool AdmitsIntoOperand(Place p, EditionInfo edition) =>
        p is RenamesPlace || ItemCategory.IsAlphanumericOrNational(p, edition);

    /// <summary>Arm b) applied to ONE record-name — "an alphanumeric group item or an elementary item of category
    /// alphanumeric or category national", which is exactly <see cref="ItemCategory.IsAlphanumericOrNational"/>:
    /// its group arm IS §2023:13.18.29.4 GR3's alphanumeric group item and its national arm covers both the elementary
    /// national item and the GR2 b) national group. Never a second category walk.</summary>
    private static bool AdmitsIntoRecord(DataItem item, EditionInfo edition) => ItemCategory.IsAlphanumericOrNational(item, edition);

    /// <summary>How identifier-1 names itself in these two diagnostics.</summary>
    private static string ReceiverFace(Place p) => p.Item.DisplayName;

    /// <summary>How the description entry names itself in these two diagnostics. A method rather than a local,
    /// so the string is built on the DIAGNOSTIC path only — <see cref="CheckIntoReceiver"/> runs on every INTO
    /// phrase in the source element and almost all of them conform.</summary>
    private static string EntryFace(FileModel file, IntoPhraseRules rules, int count) =>
        $"this {rules.EntryFace} for '{file.DisplayName}' has {count}";

    /// <summary>⛔ THE ONE ENFORCEMENT OF "THE FROM / INTO OPERAND SHALL NOT BE THE FILE'S RECORD AREA" —
    /// §1985:IX.4.5.3 SR1 and its nine siblings, §2002:14.8.29.2 SR2 and its four (<see cref="RecordAreaRule"/> words each).
    /// Asked by <c>MoveBinder.BindFromPhrase</c> (WRITE, REWRITE, RELEASE: the sender) and by <see cref="CheckIntoReceiver"/>
    /// (READ, RETURN: the receiver), the two funnels every FROM and INTO phrase passes through, so the next phrase of
    /// the family inherits it. The decision is <see cref="StorageSharing.IsRecordAreaOf"/>; the edition scope is
    /// <see cref="RecordAreaRule.InForce"/> (COBOL-2014 dropped the rule, §2014:E.3, for the overlapping-operand rules
    /// COBOL-2023 keeps, §2023:14.6.10).
    /// Returns true when the operand is acceptable; false after reporting.</summary>
    public bool CheckPhraseOperandIsNotRecordArea(FileModel file, Place operand, RecordAreaVerb verb, string statement)
    {
        using var atOperand = edition.On(operand);
        if (!edition.Edition.PhraseOperandIsOutsideRecordArea || !StorageSharing.IsRecordAreaOf(file, operand)) return true;
        var (cite, words) = RecordAreaRule.Describe(verb, file.Organization, edition.Edition.Year);
        edition.Error(DiagnosticCatalog.IoPhraseOperandIsRecordArea,
            // The operand's own item names it: a reference modification or a table element of the record names no item of its own
            // (DenotedItem is null for the slice), and the message names the item its storage is taken from.
            $"{statement} {operand.Item.DisplayName}: the operand names the record area of file '{file.DisplayName}' "
            + $"({cite}: \"{words}\")");
        return false;
    }
}
