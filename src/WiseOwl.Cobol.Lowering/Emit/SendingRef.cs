// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// <b>ISO §2023:14.6.13.2's exemption table, as a structure.</b> The clause states five sibling conditions over one
/// subject (the content of a sending operand that is not valid) and each carries its own list of contexts in
/// which the reference is exempt from raising. This value names the context once at the reference site; every
/// rule then reads its own list off it.
///
/// <para><b>Why this is not a boolean.</b> A boolean can carry exactly one rule's list: a flag for rule 3 would leave
/// rule 2 either inheriting the wrong exemptions or needing a second parallel flag that would drift from the
/// first. The lists genuinely differ:</para>
/// <list type="bullet">
/// <item><b>Rule 2</b> (a fixed-point numeric sending item that would evaluate false in a numeric class condition
/// → EC-DATA-INCOMPATIBLE) exempts <b>two</b> contexts: "a sending item is referenced in a class condition, or …
/// a sending item is processed in a VALIDATE statement".</item>
/// <item><b>Rule 3</b> (a standard-float sending operand that is ±Inf/NaN → EC-DATA-NOT-FINITE) exempts
/// <b>four</b>: those two, plus "a sending item is referenced in a sign condition" and "the sending and receiving
/// items in a MOVE statement are defined with the same standard floating-point usage specification".</item>
/// </list>
/// <para>So a sign condition and a same-usage MOVE are exempt for a float operand and <b>not</b> for a
/// fixed-point one, a distinction no single flag can express, and the exact distinction the standard draws
/// deliberately: §2023:8.8.4.7.4 GR2 gives a float sign test a well-defined answer for NaN (it reads the IEEE sign
/// bit), and §2023:14.9.25.4 GR6c makes a same-usage MOVE a verbatim transfer with no conversion. Fixed-point has
/// neither special rule, so neither exemption.</para>
/// <para>Rule 1 (a boolean sending item) shares rule 2's two-entry list, so its reading
/// (<see cref="SendingRefRules.BooleanChecked"/>) and rule 2's (<see cref="SendingRefRules.FixedPointChecked"/>) ask one predicate.</para>
/// <para><b>Each rule names its subject as well as its exemptions</b>, and the clause's opening sentence closes the set: "Incompatible data exists
/// when the content of a sending operand is not valid only in the following cases". A reading that depends on the item therefore takes the item's
/// description: rule 2 is about a NUMERIC sending item, so an index data item, whose class is index (§2023:13.18.60.4 GR10) and whose profile is
/// numeric for the storage model alone, is never checked, whatever its content and whatever storage holds it.</para>
/// <para><b>And one rule that is not §2023:14.6.13.2's at all.</b> §2023:14.9.25.4 GR6d 1's closing sentence raises
/// EC-DATA-INCOMPATIBLE for an ALPHANUMERIC sending operand whose content is not numeric, a rule §2023:14.6.13.2
/// cannot state, because such content is perfectly valid for the sender's own data description; it is the MOVE
/// into a numeric receiver that asks a numeric question of it. That makes it the one rule here whose list is an
/// opt-IN of a single context rather than an opt-OUT of several (<see cref="SendingRef.MoveToNumeric"/> /
/// <see cref="SendingRefRules.AlphanumericChecked"/>), which is why every other reading below is
/// written as an exclusion list: a context added to this enum must default to checked for the rules that raise
/// everywhere, not silently inherit an exemption it was never granted.</para>
/// </summary>
internal enum SendingRef
{
    /// <summary>An ordinary sending reference: no exemption applies and every rule's raise is emitted.</summary>
    Normal = 0,

    /// <summary>The operand of a CLASS condition (§2023:8.8.4.4). Exempt from rules 1, 2 AND 3: the first dash of
    /// each list. The class test inspects the content precisely in order to CATEGORIZE it, so raising on the
    /// very content it was asked to report would make the test unable to answer.</summary>
    ClassCondition,

    /// <summary>The operand of a SIGN condition (§2023:8.8.4.7). Exempt from rule 3 ONLY (its second dash).</summary>
    SignCondition,

    /// <summary>The source of a MOVE whose sending and receiving items share one standard floating-point usage
    /// specification, endianness aside (§2023:14.9.25.4 GR6c, a verbatim transfer). Exempt from rule 3 ONLY (its
    /// third dash); it is unreachable for a fixed-point sender, which never takes this path.</summary>
    SameUsageMove,

    /// <summary><see cref="MoveToNumeric"/> into a receiver of more than 31 digits, which a compatibility mode accepts: an alphanumeric operand is read over 38
    /// character positions and not 31, and every other rule is <see cref="MoveToNumeric"/>'s (<see cref="SendingRefRules.MoveTo"/>).</summary>
    MoveToWideNumeric,

    /// <summary>An operand processed by a VALIDATE statement (§2023:14.9.50). Exempt from rules 1, 2 AND 3: the last
    /// dash of each list; §2023:14.6.13.2 GR1 instead sets the condition "when invalid data is detected during item
    /// identification", which is VALIDATE's own stage discipline (§2023:14.9.50.4 GR6).</summary>
    Validate,

    /// <summary>A read that takes an item's characters without referencing its content as a sending operand, so no rule of §2023:14.6.13.2 checks it: a receiving
    /// operand's present characters (its NOTE 2: "The content of a data item is not referenced when the data item is a receiving operand"), and a sending operand
    /// read at its identification, whose own turn in the statement checks the content or never comes ("If the content of a sending operand is not referenced by a given
    /// execution of a statement, any incompatible data in that operand is not detected"), and an unsigned numeric item that INSPECT reads "as though it had been redefined
    /// as alphanumeric" (§2023:14.9.22.4 GR4 b), where the item read is the redefinition. Exempt from rules 1, 2 AND 3.</summary>
    NotReferenced,

    /// <summary>A sending operand read under the MOVE rules with a NUMERIC or NUMERIC-EDITED receiving item and
    /// §2023:14.9.25.4 GR6c not applying: the scope of GR6 d), and therefore the one context in which GR6 d) 1's
    /// closing sentence can raise EC-DATA-INCOMPATIBLE for an alphanumeric or national sender. Exempt from
    /// nothing: §2023:14.6.13.2's five conditions all apply to a MOVE sender exactly as to any other reference. Set by
    /// MOVE itself and by every statement whose own rules transfer "according to the rules for the MOVE
    /// statement" with such a receiver (§2023:14.9.48.4 GR11c, UNSTRING INTO).</summary>
    MoveToNumeric,

    /// <summary>The identifier-1 of a GO TO … DEPENDING. Exempt from nothing, and the one reference whose result §2023:14.6.13.2 does not leave undefined when checking for
    /// EC-DATA-INCOMPATIBLE is off: §2023:14.9.17.4 GR2 states it ("no transfer occurs"; <see cref="SendingRefRules.IncompatibleSelectsNothing"/>).</summary>
    GoToSelector,
}

/// <summary>The per-rule readings of <see cref="SendingRef"/>: each one is its rule's exemption list, written
/// once, next to the other. A rule added here states its list beside these two rather than growing a flag.</summary>
internal static class SendingRefRules
{
    /// <summary>§2023:14.6.13.2 <b>rule 2</b>: emit the EC-DATA-INCOMPATIBLE checked read of the FIXED-POINT numeric
    /// sending operand <paramref name="pic"/> describes? Exempt in a class condition and in VALIDATE, and in nothing else that
    /// references the content (<see cref="SendingRef.NotReferenced"/> does not).
    /// <para>And only an item of class numeric (<see cref="PicInfo.IsClassNumeric"/>, never the storage category): "the content of a numeric
    /// sending item". An index data item is read through the same windowed decode where its record is held as characters, and
    /// §2023:14.9.39.4 GR2b places its content "unchanged".</para></summary>
    public static bool FixedPointChecked(this SendingRef r, PicInfo pic) =>
        pic is { IsClassNumeric: true, IsFloat: false } && r.ReferencesContent();

    /// <summary>§2023:14.6.13.2 <b>rule 1</b>: emit the EC-DATA-INCOMPATIBLE checked read of a BOOLEAN sending operand? The list is rule 2's, word for
    /// word.</summary>
    public static bool BooleanChecked(this SendingRef r) => r.ReferencesContent();

    /// <summary>The exemption list rules 1 and 2 both state: a class condition and VALIDATE, and a read that references no content.</summary>
    private static bool ReferencesContent(this SendingRef r) =>
        r is not (SendingRef.ClassCondition or SendingRef.Validate or SendingRef.NotReferenced);

    /// <summary>§2023:14.9.17.4 <b>GR2</b> (§2002:14.8.16.3 GR2 and §2014:14.9.16.3 GR2 the same): does unchecked content that is not numeric read as a value that selects no
    /// procedure-name, rather than as the tolerant decode the "undefined" of §2023:14.6.13.2 GR2 permits? True for the selector of a GO TO … DEPENDING only.</summary>
    public static bool IncompatibleSelectsNothing(this SendingRef r) => r is SendingRef.GoToSelector;

    /// <summary>§2023:14.6.13.2 <b>rule 3</b>: emit the EC-DATA-NOT-FINITE checked read of a STANDARD-FLOAT sending
    /// operand? Exempt in a class condition, a sign condition, a same-usage MOVE and VALIDATE, and in nothing
    /// else that references the content (<see cref="SendingRef.NotReferenced"/> does not).
    /// <para>Written as the exclusion list the STANDARD writes, not as <c>r is Normal</c>. The two are equal
    /// only while the exempt contexts are the whole enum: the equality reading silently exempts every context added
    /// later, so <see cref="SendingRef.MoveToNumeric"/> would have turned off the float check for
    /// <c>MOVE &lt;FLOAT-BINARY-64&gt; TO &lt;PIC 9(5)&gt;</c>, a raise the standard requires, lost to a new enum member
    /// that never mentioned floats. <c>SendingRefDriftTests</c> holds both lists to their clause text.</para>
    /// <para>And only a standard floating-point usage: the clause scopes the condition to "a
    /// sending operand … described with a standard floating-point usage" (FLOAT-BINARY-n / FLOAT-DECIMAL-n,
    /// <see cref="UsageFamilies.IsStandardFloat"/>), so an implementor float (COMP-1/COMP-2, FLOAT-SHORT / -long /
    /// -extended) holding +Inf is not a sending-operand error. <c>PicInfo.IsFloat</c> is the storage question and
    /// answers true for both.</para></summary>
    public static bool FloatChecked(this SendingRef r, PicInfo pic) =>
        UsageFamilies.IsStandardFloat(pic.Usage)
        && r is not (SendingRef.ClassCondition or SendingRef.SignCondition or SendingRef.SameUsageMove or SendingRef.Validate
            or SendingRef.NotReferenced);

    /// <summary>§2023:14.9.25.4 <b>GR6 d) 1</b>: emit the EC-DATA-INCOMPATIBLE checked read of an ALPHANUMERIC or
    /// NATIONAL sending operand? The rule lives inside GR6 d), whose scope IS "when a numeric or numeric-edited
    /// item is the receiving item, and General rule 6c does not apply", so it is true in that one context and
    /// false everywhere else: an arithmetic operand, a subscript, a ref-mod position and a comparison are not
    /// MOVEs and the standard asks nothing of their content here.</summary>
    public static bool AlphanumericChecked(this SendingRef r) => r.IsMoveToNumeric();

    /// <summary>Is the reference the sending operand of a MOVE to a numeric or numeric-edited item, of whatever size?</summary>
    public static bool IsMoveToNumeric(this SendingRef r) => r is SendingRef.MoveToNumeric or SendingRef.MoveToWideNumeric;

    /// <summary>The sending context of a MOVE to the item <paramref name="receiver"/> describes.</summary>
    public static SendingRef MoveTo(PicInfo? receiver) =>
        receiver is { DigitPositions: > NumericText.MaxSendingCharacterPositions } ? SendingRef.MoveToWideNumeric : SendingRef.MoveToNumeric;
}
