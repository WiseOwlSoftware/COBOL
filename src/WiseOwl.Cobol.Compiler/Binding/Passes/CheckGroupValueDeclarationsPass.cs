// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckGroupValueDeclarations pass: row 17 of the per-unit resolve pipeline (StrongTypeChecked to StrongTypeChecked).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.18.63.3 SR13/SR14 group-level VALUE subordinate screen. Placed HERE because SR14's "explicitly or IMPLICITLY described with usage DISPLAY" needs UsageInheritancePass to have propagated a group-level USAGE down to the leaves (§2023:13.18.60.4 GR1) — an inherited COMP must be caught exactly as a written one is — and nothing later than that: it reads only declared shape.
/// </para>
/// <para><b>The rule this pass enforces.</b></para>
/// THE group-level VALUE declaration screen (ISO §2023:13.18.63.3 SR13/SR14) — the syntax rules that
/// restrict what may sit UNDER an entry carrying a group-level VALUE clause (<see cref="DataItem.HasGroupValue"/>), run
/// as this declared pass (see <c>BindPipeline</c>).
///
/// <para><b>Why this exists as its own pass.</b> Three rules share one subject, and no other code states them, so a
/// source that violates them is caught only here. Without this screen each of these compiles clean and runs:</para>
/// <list type="bullet">
///   <item><c>01 GV VALUE "40537". 05 GB PIC 9 COMP-5 OCCURS 5.</c> — every occurrence initialized ZERO (the
///     group VALUE dropped on the floor).</item>
///   <item><c>01 GJ VALUE "ABCD". 05 J1 PIC X(2) JUSTIFIED RIGHT.</c> — accepted silently.</item>
///   <item><c>01 GV VALUE "ABCD". 05 B PIC X(2) VALUE "ZZ".</c> — accepted silently, B's own VALUE discarded.</item>
/// </list>
///
/// <para><b>Not a §2023:13.18.63.4 GR5 distribution gap.</b> GR5 initializes "the group area … without
/// consideration for the individual elementary or group items contained within this group", which could suggest
/// that a COMP-5 leaf takes its slice of the literal's BYTES and that the <c>GroupValueSlicer</c> screen that
/// excludes byte-form leaves is predicate drift. SR14 refutes that reading: an alphanumeric group item is a group for which no
/// GROUP-USAGE clause is specified or implied, that is not strongly typed and is not a variable-length group
/// (§2023:13.18.29.4 GR3; §2023:8.5.2.1 — "an alphanumeric group item has class and category alphanumeric"), and SR14
/// requires EVERY data item subordinate to such a group carrying a VALUE to be usage
/// DISPLAY. The measured program is therefore NOT CONFORMING; there is no conforming area for the byte-form
/// distribution to exist over. GR5 is already implemented, correctly, for the whole population SR14 admits —
/// where every subordinate is usage DISPLAY, so the character image IS the byte image and a positional
/// character slice IS the area deposit. What was missing was the DIAGNOSTIC on the complement.</para>
///
/// <para>A syntax rule is a "shall", so the only conforming response to a violation is a compile-time
/// diagnostic (the same posture as the §2023:13.18.63.3 SR2/SR3 numeric-VALUE screen, COBOL1625) — never a
/// silent member-wise substitute, and it is NOT dialect-gated: no edition of the standard permitted this.</para>
/// </remarks>
internal sealed class CheckGroupValueDeclarationsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckGroupValueDeclarations";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.StrongTypeChecked;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.StrongTypeChecked;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.GroupValue;

    /// <summary>The §2023:13.18.63.3 SR1/SR13/SR14 group-level VALUE restrictions — ONE verdict per offending
    /// entry (the entry the programmer must change), anchored at that entry.
    ///
    /// <para>⛔ Runs over <see cref="DataForests.CompositionForest"/>, NOT <see cref="DataForests.ConformanceForest"/>. These rules are
    /// properties of the COMPOSED entry, not of the written clause list: `01 R TYPE T VALUE "ABCD".` composes an
    /// SR14 violation out of a VALUE the reference site wrote and a usage the TEMPLATE wrote, and neither entry
    /// carries it alone. The first landing of this screen took the written-entry forest, whose final filter drops
    /// every item with a non-null <c>TypeAnchor</c> — and <c>ExpandType</c> sets <c>TypeName</c> on the SUBJECT of
    /// the TYPE clause — so the reference site AND its whole clone subtree fell out. Measured: that program
    /// compiled clean (A = 0000, B = spaces) while its byte-identical inline spelling was rejected. §2023:13.18.57.4
    /// GR3 makes the reference-site VALUE meaningful ("the content of the literal associated with that VALUE
    /// clause is used for the initial value associated with the subject of the entry"), and its NOTE points at
    /// the VALUE clause's own syntax rules for exactly this composition.</para>
    ///
    /// <para><b>Once per WRITTEN VALUE clause.</b> The subject test reads <see cref="DataItem.ValueCopiedFrom"/>:
    /// a template's VALUE assumed by a reference site (§2023:13.18.57.4 GR1) or a SAME AS subject (§2023:13.18.49.4 GR1)
    /// names the SAME source entry the template already answered for. Measured: `01 A VALUE "ABCD".
    /// 05 X PIC 9(4) COMP. 01 B SAME AS A.` reported COBOL1702 twice, both anchored at X's one declaration.
    /// (A SAME AS entry can never carry its OWN VALUE — §2023:13.16.3 SR12, enforced as COBOL1555 — so the SAME AS
    /// population is covered entirely by its target.) That holds for SR13 and SR14 — properties of the entry that
    /// wrote the clause — and NOT for SR1, a property of what the subject IS, which a TYPE reference can compose
    /// out of a template that conforms alone (<see cref="ScreenAssumedGroupValueSubject"/>).</para>
    ///
    /// <para><b>SR1, both SR14 conjuncts, and SR13's second sentence.</b> SR14 is a single sentence carrying TWO
    /// independent restrictions and this repo's most reproducible defect shape is a two-arm rule with one arm
    /// implemented ([[two_arm_dispatch]], 9 instances); SR13's second sentence restricts the same subject's
    /// subtree, and SR1 restricts what the subject may BE. All four live here rather than in four places. SR16
    /// makes SR13/SR14 apply to the format 2 (table) VALUE as well, so the subject test reads BOTH VALUE
    /// carriers.</para>
    ///
    /// <para><b>SR13 for format 5.</b> §2023:13.18.63.3 SR36 applies SR13 to the content-validation entries, and SR24 leaves it out for the
    /// condition-name format, so the VALUE clauses of a group and of its subordinates are weighed within one format, never one format
    /// against another (<see cref="GroupValueFormat"/>): a condition-name or an initial value below a group with a content-validation entry
    /// stays legal, and so does a content-validation entry below a group with an initial value. SR14 is not in SR36's list. COBOL-2002 and
    /// COBOL-2014 state the rule under "FORMATS 1 AND 2" (§2002:13.16.61.2 SR11; §2014:13.18.63.2 SR12) and bar no such entry. SR13's first
    /// sentence is asked of a format 5 literal with the literals of the condition-names: at entry bind for a bit or national group, and by
    /// <c>CheckValueLiteralClassesPass</c> for an alphanumeric one.</para></summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.Forests.CompositionForest())
        {
            if (binder.Edition.Edition.ContentEntryTakesGroupValueRule
                && IsGroupValueSubject(item, GroupValueFormat.ContentValidation)
                && !AncestorIsGroupValueSubject(item, GroupValueFormat.ContentValidation))
                foreach (var sub in RecordTree.DescendantsOf(item))
                    ScreenSubordinateValue(binder, item, sub, GroupValueFormat.ContentValidation);

            // The SUBJECT: a GROUP entry that WROTE a VALUE clause — format 1 (RawValue) or, per SR16,
            // format 2 (TableValues). A level-88 entry is a condition-name, not a node in the forest
            // (DataBinder's level stack attaches it to its conditional variable), so every descendant
            // reached below is a real data item — SR13/SR14's "data items subordinate to" exactly.
            if (!item.HasGroupValue) continue;
            string subject = item.DisplayName;

            // ⛔ A VALUE THE ENTRY ONLY ASSUMED (§2023:13.18.57.4 GR1 / §2023:13.18.49.4 GR1) is screened where it was
            // WRITTEN for every predicate its source could already answer — but SR1 is not such a predicate when
            // the composition is what creates its shape. See ScreenAssumedGroupValueSubject.
            if (item.ValueCopiedFrom is { } assumedFrom)
            {
                ScreenAssumedGroupValueSubject(binder, item, assumedFrom, subject);
                continue;
            }

            // SR1 — the subject shall not be a strongly-typed group item or a variable-length group. Reported
            // at the subject and the subtree walk is SKIPPED: the entry itself has to change, and SR14's usage
            // conjunct does not govern either shape (§2023:13.18.29.4 GR3 excludes both from "alphanumeric group
            // item"), so continuing would name a rule that does not apply.
            if (Sr1SubjectShape(binder.Edition.Edition, item) is { } shape)
            {
                using var _ = binder.Edition.At(item);
                binder.Edition.Error(DiagnosticCatalog.GroupValueSubjectShape, $"data item '{subject}' specifies a "
                    + $"group-level VALUE clause but is {shape} — the subject of the entry shall not be a "
                    + $"strongly-typed group item or a variable-length group ({binder.Edition.Edition.CiteRule("§2023:13.18.63.3 SR1", "§2023:13.18.63.3 SR1", y2002: "§2002:13.16.61.2 SR1", y2014: "§2014:13.18.63.2 SR1")})");
                continue;
            }

            // SR13 sentence 2 already rejects a VALUE at subordinate levels within a VALUE-carrying group, so a
            // nested subject re-walks ground its ancestor covered: `01 A VALUE "XX". 05 B VALUE "YY".
            // 10 C PIC 9 COMP.` reported C's usage violation once per VALUE-carrying ancestor. One offender,
            // one verdict — the outer subject's walk reaches the whole subtree.
            if (AncestorIsGroupValueSubject(item, GroupValueFormat.InitialValue)) continue;

            // ⛔ NO BIT-PACKED REFUSAL HERE. A group with a USAGE BIT descendant is not rejected by name on the
            // ground that §2023:13.18.63.4 GR5 has no area to deposit into. It has one, in the OTHER UNIT:
            // §2023:13.18.29.4 GR1b makes a bit group an as-if `PICTURE 1(m)` item, so its area is m BOOLEAN
            // POSITIONS from the §2023:8.5.1.6.3 walk, and GroupArea.Of composes it for both
            // initializer lanes.
            // ⚠ A refusal here would also sit in front of the rule that governs the other half of that
            // population: `01 G VALUE "AB". 05 B1 PIC 1(8) USAGE BIT.` is an ALPHANUMERIC group item with a
            // subordinate that is not usage DISPLAY — an SR14 violation, reported below. Non-conforming source
            // named as a compiler gap is the worse of the two errors, so the SR14 arm sees it.

            // ── §2023:13.18.63.3 SR13 sentence 1 + SR4/SR5/SR10 (their group sentences) — the LITERAL, screened
            //    against the SUBJECT'S OWN category and size. A group HAS both: §2023:8.5.2.1 gives
            //    it class and category, §2023:13.18.29.4 GR1b/GR2b give a bit / national group its as-if PICTURE, and
            //    SR13 sentence 1 says "literal-1 shall be of the same category as the group item or shall be a
            //    figurative constant that is permitted in a MOVE statement to a receiving item of that
            //    category". That is the SAME question ValidateValueCategory already answers for every elementary
            //    subject, so the group asks IT rather than carrying a second copy of the answer.
            //    ⛔ BOTH VALUE CARRIERS. SR16 — "Syntax rules 10, 11,12,13,14,and 15 above apply" — extends
            //    SR13 to the format 2 (table) VALUE, and this arm read only the format-1 one. That was harmless
            //    while a group entry's table VALUE was DISCARDED; it stopped being harmless the moment
            //    §2023:13.18.63.4 GR5's area deposit reached it, because an unscreened literal then
            //    reaches storage. MEASURED before this arm: `05 GT OCCURS 2 VALUE "ABCDEFG" FROM (1) TO (2).`
            //    over two PIC X(2) members deposited a SILENTLY TRUNCATED "ABCD" where SR4's group sentence
            //    ("Alphanumeric literals in the VALUE clause of an alphanumeric group item shall not exceed the
            //    size of the group item") rejects it, and `VALUE 42 FROM (1) TO (2)` deposited SPACES where
            //    SR13 sentence 1 requires literal-1 to be of the group's own category — both diagnosed on the
            //    format-1 spelling of the identical entry. The ELEMENTARY subject's occurrence-literals ride
            //    ValueLiteralScreen.ScreenTableValueLiterals; a GROUP subject's ride HERE, through the same
            //    ValidateValueCategory, because the SUBJECT is the group and its size is the group's.
            if (item.RawValue is not null || item.TableValues is not null)
            {
                using var _ = binder.Edition.At(item);
                var subjectPic = GroupSubjectPic(item);
                var groupSubject = ValueSubject.ForGroup(item, subjectPic.Length);
                string groupWhere = $"data item '{subject}' ({GroupCategoryWord(subjectPic.Category)} group item, "
                    + binder.Edition.Edition.CiteRule("§1985:VI.5.15.6 GR3", "§2023:13.18.63.3 SR13",
                        y2002: "§2002:13.16.61.2 SR11",
                        y2014: "§2014:13.18.63.2 SR12") + ")";
                if (item.RawValue is { } literal)
                    item.RawValue = binder.ValueLiterals.ValidateValueCategory(subjectPic, literal, groupWhere, groupSubject);
                if (item.TableValues is { Count: > 0 } tableSpecs)
                {
                    var screened = new List<TableValueSpec>(tableSpecs.Count);
                    bool rewritten = false;
                    foreach (var spec in tableSpecs)
                    {
                        var lits = new List<string>(spec.Literals.Count);
                        foreach (string lit in spec.Literals)
                        {
                            string kept = binder.ValueLiterals.ValidateValueCategory(subjectPic, lit,
                                $"data item '{subject}' ({GroupCategoryWord(subjectPic.Category)} group item), "
                                + $"Format 2 VALUE FROM ({spec.FromText}) "
                                + $"({binder.Edition.Edition.CiteRuleFrom2002("§2002:13.16.61.2 SR11", "§2023:13.18.63.3 SR13 through SR16", y2014: "§2014:13.18.63.2 SR12")})", groupSubject);
                            rewritten |= !string.Equals(kept, lit, StringComparison.Ordinal);
                            lits.Add(kept);
                        }
                        screened.Add(spec with { Literals = lits });
                    }
                    if (rewritten) item.TableValues = screened;
                }
            }

            // SR14's usage conjunct is scoped to an ALPHANUMERIC group item — a group for which no GROUP-USAGE
            // clause is specified or implied, that is not strongly typed and is not a variable-length group
            // (§2023:13.18.29.4 GR3; the last two are unreachable here, SR1 rejected them above, and the predicate
            // states the rule rather than the residue). A national group's / bit group's subordinates take
            // usage NATIONAL / BIT by their OWN rules (§2023:13.18.29.3), which is why §2023:13.18.63.3 SR14 names only the
            // alphanumeric one. THE predicate is ItemCategory's: a private second copy of GR3 here would drift
            // from it.
            bool alphanumericGroup = ItemCategory.IsAlphanumericGroup(item);

            foreach (var sub in RecordTree.DescendantsOf(item))
            {
                // Anchor at the offending entry — except where that entry is a CLONE of a type declaration's (or a
                // SAME AS target's) member: its DeclaredAt points into the declaration, which is legal on its own,
                // and the violation exists only at the reference site that added the VALUE. Anchor there instead —
                // the ONE answer is DataItem.ReferenceSite, which covers the TYPE
                // clause and a SAME AS copy alike.
                using var _ = binder.Edition.At(sub.ReferenceSite);
                string name = sub.DisplayName;

                // SR14 conjunct 1 — no JUSTIFIED, no SYNCHRONIZED anywhere in the subtree. (Unlike the usage
                // conjunct this one is NOT scoped to alphanumeric groups: the sentence's first clause says
                // "subordinate items within that group", full stop.)
                if (sub.Justified || sub.Synchronized is not null)
                    binder.Edition.Error(DiagnosticCatalog.GroupValueSubordinate, $"data item '{name}' is subordinate to "
                        + $"'{subject}', which specifies a group-level VALUE clause, and is described with a "
                        + $"{(sub.Justified ? "JUSTIFIED" : "SYNCHRONIZED")} clause — subordinate items within that "
                        + "group shall not be described with a JUSTIFIED or SYNCHRONIZED clause "
                        + $"({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.63.3 SR14",
                            y2002: "§2002:13.16.61.2 SR12",
                            y2014: "§2014:13.18.63.2 SR13")})");

                ScreenSubordinateValue(binder, item, sub, GroupValueFormat.InitialValue);

                // SR14 conjunct 2 — every data item subordinate to an ALPHANUMERIC group item carrying a VALUE
                // shall be explicitly or implicitly usage DISPLAY. "Implicitly" is why this pass runs after
                // UsageInheritancePass: a group-level USAGE has already propagated to its leaves (§2023:13.18.60.4
                // GR1), so an inherited COMP is caught on the leaf exactly as a written one is. A nested GROUP
                // is itself a data item — it is usage DISPLAY when it is an alphanumeric group ("An
                // alphanumeric group item is treated as though it had a usage of display", §2023:8.5.2), and is
                // NOT when it carries GROUP-USAGE NATIONAL or BIT.
                if (!alphanumericGroup) continue;
                if (SubordinateUsageOf(sub) is not { } usage || usage is Usage.Display) continue;
                binder.Edition.Error(DiagnosticCatalog.GroupValueSubordinate, $"data item '{name}' is subordinate to "
                    + $"'{subject}', an alphanumeric group item specifying a group-level VALUE clause, and is "
                    + $"described with usage {UsageFamilies.UsageWord(usage)} — all data items subordinate to an alphanumeric "
                    + "group item shall be explicitly or implicitly described with usage DISPLAY "
                    + $"({binder.Edition.Edition.CiteRuleByChain("§2023:13.18.63.3 SR14",
                        y2002: "§2002:13.16.61.2 SR12",
                        y2014: "§2014:13.18.63.2 SR13")})");
            }
        }
    }

    /// <summary>The VALUE clauses §2023:13.18.63.3 SR13 weighs together: the initial value of an item, or its content-validation entries. The
    /// condition-name format, which SR24 leaves out of the rule, has no member here.</summary>
    private enum GroupValueFormat
    {
        /// <summary>Formats 1 and 2 (SR13; SR16 for format 2).</summary>
        InitialValue,

        /// <summary>Format 5, a level-88 entry with the VALID or the INVALID phrase (SR36).</summary>
        ContentValidation,
    }

    /// <summary>SR13's second sentence, for one item subordinate to a group whose own entry has a VALUE clause of <paramref name="format"/>:
    /// "The VALUE clause shall not be specified at subordinate levels within this group." An initial value of the group is given to its area
    /// "without consideration for the individual elementary or group items contained within this group" (§2023:13.18.63.4 GR5), so one below it
    /// has no defined effect. Each clause of that format the subordinate item has is reported once, at the entry that wrote it, or at the entry
    /// whose TYPE or SAME AS clause brought it under the group.</summary>
    private static void ScreenSubordinateValue(DataBinder binder, DataItem group, DataItem sub, GroupValueFormat format)
    {
        var sink = binder.Edition;
        if (format is GroupValueFormat.InitialValue)
        {
            if (!sub.HasInitialValue) return;
            using var _ = sink.At(sub.ReferenceSite);
            Refuse($"data item '{sub.DisplayName}' specifies a VALUE clause and is", "a group-level VALUE clause", via: "");
            return;
        }
        foreach (var entry in sub.ContentEntryValues)
        {
            bool copied = entry.ClonedFrom is not null;
            using var _ = copied ? sink.At(sub.ReferenceSite) : sink.At(entry.DeclaredAt);
            string phrase = "a VALUE clause with the VALID or INVALID phrase";
            Refuse($"{entry.Subject} specifies {phrase}, and '{sub.DisplayName}' is", phrase + " too", CheckValuePlacementPass.Via(sub, copied));
        }

        void Refuse(string subordinate, string groupClause, string via) =>
            sink.Error(DiagnosticCatalog.GroupValueSubordinate, $"{subordinate} subordinate to '{group.DisplayName}', which specifies "
                + $"{groupClause} — the VALUE clause shall not be specified at subordinate levels within this group ("
                + sink.Edition.CiteRule("§1985:VI.5.15.6 GR3",
                    $"§2023:13.18.63.3 SR13{(format is GroupValueFormat.ContentValidation ? ", applied to format 5 by SR36" : "")}",
                    y2002: "§2002:13.16.61.2 SR11", y2014: "§2014:13.18.63.2 SR12") + $"){via}");
    }

    /// <summary>The §2023:13.18.63.3 VALUE-clause SUBJECT picture of a GROUP item: its §2023:8.5.2.1 class-and-category and
    /// the size the rules measure a literal against.
    ///
    /// <para>⛔ NOT <see cref="DataItem.OperandPic"/>, which is deliberately null for an alphanumeric group
    /// because such a group is not an elementary OPERAND — §2023:14.9.25.4 GR4 makes a MOVE across it a conversion-free
    /// character copy that Table 16 does not describe. Here the group is the SUBJECT OF A VALUE CLAUSE, a position
    /// in which §2023:8.5.2.1 gives it a category outright ("an alphanumeric group item has class and category
    /// alphanumeric"; "a bit group item has class and category boolean"; "a national group item has class and
    /// category national") and §2023:13.18.63.3 SR4/SR5/SR10 give it a size ("the size of the group item"). The bit and
    /// national arms are §2023:13.18.29.4 GR1b/GR2b's as-if PICTURE, already derived once on the model
    /// (<see cref="DataItem.AsIfPic"/>) — boolean positions for a bit group, national positions for a national
    /// one; the alphanumeric arm is GR3's residue, its character positions being
    /// <see cref="DataItemLayout.extension(DataItem).ImageWidth"/> and its usage display (§2023:8.5.2 — "An alphanumeric group item is treated as
    /// though it had a usage of display").</para></summary>
    internal static PicInfo GroupSubjectPic(DataItem group) =>
        group.AsIfPic
        ?? new PicInfo(PicCategory.Alphanumeric, Usage.Display, group.ImageWidth, Digits: 0, Scale: 0, Signed: false);

    /// <summary>The §2023:8.5.2.1 name of a group item's category, for the SR13 diagnostic's subject description —
    /// the words the standard uses for the three kinds of group item, so the message names the rule's own
    /// vocabulary rather than an enum member.</summary>
    private static string GroupCategoryWord(PicCategory category) => category switch
    {
        PicCategory.Boolean => "a bit",
        PicCategory.National => "a national",
        _ => "an alphanumeric",
    };

    /// <summary>The subject of §2023:13.18.63.3 SR13/SR14 (and of SR1 as written): a GROUP entry that WROTE a VALUE
    /// clause of <paramref name="format"/>. A VALUE this entry only ASSUMED from a type declaration or a SAME AS target belongs to the entry
    /// that wrote it (see <see cref="DataItem.ValueCopiedFrom"/>), which is screened where it is declared.</summary>
    private static bool IsGroupValueSubject(DataItem item, GroupValueFormat format) => format is GroupValueFormat.InitialValue
        ? item.HasGroupValue && item.ValueCopiedFrom is null
        : item.IsGroup && item.ContentEntryValues.Any(static e => e.ClonedFrom is null);

    /// <summary>SR1 for a group whose VALUE clause was ASSUMED from <paramref name="source"/> — the TYPE template's
    /// group, the cloned member it reproduces, or the SAME AS target (§2023:13.18.57.4 GR1, §2023:13.18.58.4 GR1,
    /// §2023:13.18.49.4 GR1).
    ///
    /// <para>⛔ <b>Suppress only a predicate the source could already answer</b> (the same hazard
    /// as for a TYPEDEF template member). SR13 and SR14 are properties of the entry that wrote the clause and the entries under it, and the
    /// source answered for them. SR1 is a property of what the subject IS, and §2023:8.5.3.1 makes a group strongly
    /// typed only when it is described with, or subordinate to an item described with, a TYPE clause naming a
    /// STRONG declaration — so the group inside <c>01 U IS TYPEDEF STRONG. 05 G VALUE "AB".</c> conforms (a
    /// template is not a typed item) and <c>01 V TYPE U.</c> is what composes the violation: V.G is a
    /// strongly-typed group item (§2023:8.5.3.1 second case) that carries the VALUE (§2023:13.18.58.4 GR3). The screen
    /// therefore asks the composed entry, and stays silent only when the source was already in the same shape —
    /// a chained declaration (<c>01 S2 TYPEDEF TYPE S</c>) or a SAME AS target already reported where the
    /// strength was first composed.</para>
    ///
    /// <para>Anchored at the entry whose TYPE clause composed the shape — the outermost strongly-typed entry
    /// (<see cref="StrongTypeModel.StrongRoot"/>), which for a nested reference is NOT the nearest TYPE clause
    /// (<c>01 Q IS TYPEDEF STRONG. 05 H2 TYPE S. 01 R TYPE Q.</c> is strong through R's clause, not H2's). The
    /// declaration is legal on its own, exactly as the SR14 arm's clone anchoring reasons, and the message names
    /// the subject because one reference site can compose several VALUE-carrying groups.</para></summary>
    private static void ScreenAssumedGroupValueSubject(DataBinder binder, DataItem item, DataItem source, string subject)
    {
        if (Sr1SubjectShape(binder.Edition.Edition, item) is not { } shape || Sr1SubjectShape(binder.Edition.Edition, source) is not null) return;
        var anchor = StrongTypeModel.StrongRoot(item) ?? StrongTypeModel.TypeAnchor(item) ?? item;
        using var _ = binder.Edition.At(anchor);
        binder.Edition.Error(DiagnosticCatalog.GroupValueSubjectShape, $"data item '{subject}' carries a group-level "
            + $"VALUE clause assumed from the description of '{source.DisplayName}' and is {shape}, "
            + $"composed by the TYPE clause of '{anchor.DisplayName}' "
            + "— the subject of the entry shall not be a strongly-typed group item or a variable-length group "
            + $"({binder.Edition.Edition.CiteRule("§2023:13.18.63.3 SR1", "§2023:13.18.63.3 SR1", y2002: "§2002:13.16.61.2 SR1", y2014: "§2014:13.18.63.2 SR1")}; {binder.Edition.Edition.CiteFrom2002("§2002:13.16.56.3 GR3", "§2023:13.18.58.4 GR3", y2014: "§2014:13.18.58.3 GR3")})");
    }

    /// <summary>Whether any ancestor of <paramref name="item"/> is itself a group-level VALUE subject of <paramref name="format"/> — the
    /// SR13-sentence-2 shape, already rejected once at the outer subject, whose subtree walk covers this one.</summary>
    private static bool AncestorIsGroupValueSubject(DataItem item, GroupValueFormat format)
    {
        for (var p = item.Parent; p is not null; p = p.Parent)
            if (IsGroupValueSubject(p, format)) return true;
        return false;
    }

    /// <summary>The §2023:13.18.63.3 SR1 shapes barred from being the subject of a VALUE clause, as the clause of the
    /// diagnostic naming which one was found, or null. A "variable-length group" is §2023:8.5.1.12.1's — "a group item
    /// whose data description has at least one dynamic-length elementary item or dynamic-capacity table as a
    /// subordinate item" — NOT an occurs-depending group, whose size is its maximum.</summary>
    internal static string? Sr1SubjectShape(EditionInfo edition, DataItem item) =>
        StrongTypeModel.IsStrongGroup(item) ? "a strongly-typed group item (ISO §2023:8.5.3)"
        : RecordTree.HasVariableLengthSubordinate(item)
            ? $"a variable-length group ({edition.CiteRuleFrom2014("§2014:8.5.1.9", "§2023:8.5.1.12.1")} — a dynamic-length elementary item or a "
              + "dynamic-capacity table is subordinate to it)"
        : null;

    /// <summary>The effective USAGE of one subordinate entry for §2023:13.18.63.3 SR14: an elementary item's own
    /// (already inherited) usage; a nested group's <c>DISPLAY</c> unless it carries GROUP-USAGE NATIONAL or BIT.
    /// Null for an entry with neither (a recovery leaf with no PICTURE and no children) — SR14 cannot speak
    /// about an item the binder failed to describe, and a second diagnostic there would be noise.</summary>
    private static Usage? SubordinateUsageOf(DataItem sub) =>
        sub.IsGroup
            ? sub.GroupUsage switch
            {
                GroupUsage.National => Usage.National,
                GroupUsage.Bit => Usage.Bit,
                _ => Usage.Display,     // §2023:8.5.2 — an alphanumeric group is treated as though usage display
            }
            : sub.Pic?.Usage;

}
