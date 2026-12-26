// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The ISO §2023:8.5.2.1 Table-2 CLASSES.</summary>
/// <remarks>
/// Distinct from <see cref="PicCategory"/>, which is the CATEGORY axis — several categories map to one class, and
/// §15's argument rules are written against the CLASS. The two rows that matter here and are easy to read the
/// wrong way: <b>numeric-edited (usage display) is class ALPHANUMERIC</b>, not numeric; and a group item takes
/// its class from its own kind rather than from an (absent) PICTURE.
/// <para>
/// ⚠ <see cref="Alphabetic"/> IS a member: a class the model could not produce would make the §2023:15.3
/// type-1 arm dead code that reads as coverage. <see cref="PicCategory"/> does fold <c>PIC A</c> into
/// <see cref="PicCategory.Alphanumeric"/>, but the CLASS question is answered from
/// <c>PicInfo.IsAlphabetic</c> in <see cref="OperandClass.ClassOfPlace"/>, not from the category — so the member is
/// reachable and the exclusions that name it (§2023:15.95.3 AR1, §2023:15.93.3 AR1) are enforced.
/// </para>
/// </remarks>
internal enum Table2Class
{
    Alphanumeric,

    /// <summary>Class ALPHABETIC — §2023:8.5.2.1 Table 2's own first row ("Alphabetic | Alphabetic"), distinct from
    /// Alphanumeric (AR-15.3-1). The STORAGE model folds PIC A into
    /// PicCategory.Alphanumeric (one string carrier); the CLASS question un-folds here via
    /// <c>PicInfo.IsAlphabetic</c>, so a category-worded rule ("shall be of category alphanumeric or
    /// national" — NUMVAL and the AlphanumericOrNational kind's rows) rejects a PIC A item while a class-worded rule
    /// ("class alphabetic, alphanumeric, or national" — UPPER-CASE and the AlphabeticAlphanumericOrNational kind's rows) admits it.
    /// Cross rules treat alphabetic and alphanumeric as ONE block — §2023:15.59.3 AR2's own exception ("mixing of
    /// arguments of alphabetic and alphanumeric classes is allowed"), the same two-block shape §2023:15.87.3 AR2
    /// and §2023:15.96.3 AR2 write out — see <see cref="IntrinsicArgumentRules.CrossViolation"/>.</summary>
    Alphabetic,

    /// <summary>
    /// NUMERIC-EDITED with usage display — Table 2 class ALPHANUMERIC, modelled apart so the STRING family can
    /// admit it as the alphanumeric item Table 2 says it is, without the screen having to pretend it is numeric.
    /// </summary>
    /// <remarks>
    /// ⚠ Anywhere a rule says "shall be of CLASS alphanumeric", this counts as alphanumeric — that is what
    /// Table 2 says and this member does not change it.
    /// <para>
    /// ⛔ THE NAME IS HISTORICAL: THE REASONING "such an item DE-EDITS to a defined numeric value and is therefore a
    /// legal arithmetic operand" IS FALSE (owner decision). §2023:8.8.1.1 admits "an identifier referencing a NUMERIC data
    /// item"; §2023:8.5.2.13 calls this a "numeric-edited data item", a distinct defined term; and §2023:15.43.3 AR1 shows
    /// that when the standard means to admit one it says "category numeric OR NUMERIC-EDITED" explicitly, which
    /// §2023:15.3's integer and numeric types do not. De-editing is granted by the MOVE rules (§2023:14.9.25.4 GR5/GR6d1)
    /// and nowhere extended to arithmetic. The <c>Integer</c> and <c>Numeric</c> arms therefore BOTH exclude it now;
    /// only the <c>AlphabeticAlphanumericOrNational</c> string family admits it. See DEVLOG 1142 and <c>pb1-integer-arg-numeric-edited</c>.
    /// </para>
    /// </remarks>
    NumericEditedDeEditing,

    /// <summary>NUMERIC-EDITED with usage NATIONAL — ISO §2023:8.5.2.1 Table 2 class NATIONAL ("National | National,
    /// National-edited, Numeric-edited (if usage is national)"), the national twin of
    /// <see cref="NumericEditedDeEditing"/>. Reading the class off the CATEGORY
    /// alone cannot see the usage Table 2 splits the row on, so a national numeric-edited item would answer
    /// "alphanumeric" and INSPECT's §2023:14.9.22.3 SR4 would refuse the legal N" " operand beside it while admitting the
    /// illegal " ". Every CLASS-worded rule reads it as national through <see cref="ItemClass.TableTwoClass"/>.</summary>
    NumericEditedNational,
    Boolean,
    National,
    Numeric,
    Object,
    Pointer,

    /// <summary>Class INDEX (§2023:8.5.2.1 Table 2 — a distinct class, never numeric; §2023:13.18.60's index data items
    /// and INDEXED BY index-names both present it). No §15 argument rule admits it, so classifying it is what
    /// REJECTS an index argument (kb/Work R27 — the lattice previously could not express it: an index DATA
    /// item's <see cref="PicInfo.IndexItem"/> carries category Numeric for storage, so it passed every Numeric
    /// screen, and an index-NAME fell into the computed-operand-is-numeric arm).</summary>
    Index,

    /// <summary>Class MESSAGE-TAG (§2023:8.5.2.1 Table 2; §2023:13.18.60.4 GR9 — "The class and category of a message-tag data item
    /// are message-tag"). No §15 argument rule admits it, so classifying it is what REJECTS a message-tag
    /// argument, where an unclassified operand would fail open. The disposition is recorded in
    /// <c>IntrinsicArgumentClassDriftTests.EveryUsageMember_HasATable2ClassDisposition</c>.</summary>
    MessageTag,
}
