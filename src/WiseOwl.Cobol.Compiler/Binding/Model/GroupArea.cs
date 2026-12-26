// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE §2023:13.18.63.4 GR5 GROUP-VALUE AREA, <b>IN THE UNIT THE GROUP'S OWN STORAGE IS MEASURED IN</b> —
/// <paramref name="Text"/> is the area's contents and <paramref name="Bits"/> says whether those are BOOLEAN
/// POSITIONS (a bit group, §2023:13.18.29.4 GR1b) or CHARACTER positions (every other group).
///
/// <para>The unit travels WITH the area rather than being re-derived by each consumer, because the two consumers
/// — the record-struct lane (<c>FieldInitializer.ComposedInit</c>) and the character-image lane
/// (<c>ImageInitializer.ImageInitOf</c>) — must never disagree about it. Restating "is this a bit group?"
/// at a call site is how <c>ImageInitializer.ImageInitOfOne</c> came to carry a NARROWER copy of the previous
/// exclusion; one producer, one answer.</para>
/// <para>⛔ <b>The area is never materialized at its full width</b>: it is
/// <paramref name="Head"/> (the literal's own positions) followed by <paramref name="Unit"/> repeated to
/// <paramref name="Width"/> — the figurative's one character, the ALL literal, or the GR7 pad — so a group VALUE
/// over a table of a hundred million positions is a few characters at compile time, its windows are compared by
/// phase (<see cref="SameWindow"/>), and the image lane repeats the unit at run time (<c>GroupValueSlicer.Expression</c>).
/// <paramref name="Unit"/> is reduced to its minimal period, so two windows of the repeated part are equal exactly
/// when their phases are.</para></summary>
internal readonly record struct GroupArea(string Head, string Unit, int Width, bool Bits)
{
    /// <summary>The area whose positions are <paramref name="head"/> (truncated to <paramref name="width"/>)
    /// followed by <paramref name="unit"/> repeated.</summary>
    public static GroupArea Of(string head, string unit, int width, bool bits) =>
        new(head.Length > width ? head[..width] : head, MinimalPeriod(unit), width, bits);

    /// <summary>The position at <paramref name="i"/> (0-based).</summary>
    public char At(int i) => i < Head.Length ? Head[i] : Unit[(i - Head.Length) % Unit.Length];

    /// <summary>The <paramref name="count"/> positions from <paramref name="at"/> as an area of their own;
    /// positions past <see cref="Width"/> read <paramref name="pad"/> (a bit member's implicit filler, §2023:8.5.1.6.3).</summary>
    public GroupArea Window(int at, int count, char pad)
    {
        if (at + count > Width)
        {
            var chars = new char[count];
            for (int i = 0; i < count; i++) chars[i] = at + i < Width ? At(at + i) : pad;
            return Of(new string(chars), pad.ToString(), count, Bits);
        }
        if (at < Head.Length) return Of(Head.Substring(at, Math.Min(Head.Length - at, count)), Unit, count, Bits);
        int phase = (at - Head.Length) % Unit.Length;
        return Of("", Unit[phase..] + Unit[..phase], count, Bits);
    }

    /// <summary>Whether the windows of <paramref name="count"/> positions at <paramref name="a"/> and
    /// <paramref name="b"/> hold the same positions. Two windows wholly inside the repeated part are equal exactly
    /// when their phases agree (or, shorter than the unit, when their characters do); anything else is compared
    /// position by position, which only a window reaching into <see cref="Head"/> needs.</summary>
    public bool SameWindow(int a, int b, int count)
    {
        char pad = Bits ? '0' : ' ';
        if (a + count > Width || b + count > Width) return Window(a, count, pad).Text == Window(b, count, pad).Text;
        if (a >= Head.Length && b >= Head.Length && count >= Unit.Length)
            return (a - Head.Length) % Unit.Length == (b - Head.Length) % Unit.Length;
        for (int i = 0; i < count; i++)
            if (At(a + i) != At(b + i)) return false;
        return true;
    }

    /// <summary>How many occurrences of a <paramref name="stride"/>-position element it takes the repeated part to
    /// come back to the same phase — the period a table's windows repeat with there.</summary>
    public int PeriodFor(int stride) => Unit.Length / (int)TableValuePlan.Gcd(Unit.Length, stride);

    /// <summary>The positions, materialized — for a LEAF's window, whose width its PICTURE bounds.</summary>
    public string Text
    {
        get
        {
            if (Width <= Head.Length) return Head[..Width];
            var sb = new System.Text.StringBuilder(Head, Width);
            while (sb.Length < Width) sb.Append(Unit, 0, Math.Min(Unit.Length, Width - sb.Length));
            return sb.ToString();
        }
    }

    private static string MinimalPeriod(string unit)
    {
        for (int p = 1; p < unit.Length; p++)
        {
            if (unit.Length % p != 0) continue;
            bool periodic = true;
            for (int i = p; i < unit.Length && periodic; i++) periodic = unit[i] == unit[i - p];
            if (periodic) return unit[..p];
        }
        return unit;
    }

    /// <summary>⛔ THE §2023:13.18.63.4 GR5 GROUP-VALUE AREA RULE — the one place that says what a group-level VALUE
    /// puts in the group's storage, ridden by BOTH initializer lanes — <c>GroupValueSlicer</c> (the typed-native record-struct
    /// fields) and <c>ImageInitializer.ImageInitOf</c> (the character-image backings: Tier-B REDEFINES,
    /// EXTERNAL cells, BASED records, OO cells) — and by the storage-form decision, which asks what the area leaves in each
    /// leaf (<see cref="GroupValueLeaves"/>). Returns the area's contents PLUS its unit
    /// (<see cref="GroupArea"/>), padded / right-truncated to the group's own width per GR7, or null when the
    /// entry carries no VALUE or an operand form that is not an area fill.
    ///
    /// <para>GR5 is "the group area is initialized without consideration for the individual elementary or group
    /// items contained within this group" — so the deposit is positional and the members are whatever their own
    /// descriptions make of the positions underneath them. For an ALPHANUMERIC group that reading needs no
    /// character/byte reconciliation, because §2023:13.18.63.3 SR14 requires every data item subordinate to an
    /// alphanumeric group item carrying a VALUE to be usage DISPLAY (screened by
    /// <c>CheckGroupValueDeclarationsPass</c>, COBOL1702): the character image IS the byte image for
    /// that whole population.</para>
    ///
    /// <para><b>⛔ TWO UNITS, because a BIT GROUP's area is not made of characters.</b> §2023:13.18.29.4 GR1a makes a
    /// GROUP-USAGE BIT group "a bit group and also a bit data item; its class and category are boolean", and GR1b
    /// describes it "as though it were an elementary data item of usage bit and class and category boolean
    /// described with PICTURE 1(m), where m is the bit length of the group" — so its area is <b>m boolean
    /// positions</b> laid out by the §2023:8.5.1.6.3 walk, NOT the <c>ceil(m/8)</c> characters
    /// <see cref="DataItemLayout.extension(DataItem).ImageWidth"/> reports. The two are different numbers and the members do not tile the
    /// character count: <c>01 BG GROUP-USAGE BIT VALUE B"1010". 05 B1 PIC 1(2). 05 B2 PIC 1(2).</c> is 4 bits =
    /// ONE character while B1 and B2 occupy <c>ceil(2/8)</c> = one character EACH. A positional CHARACTER slice
    /// over that group ran off the end of the area (an unhandled <c>ArgumentOutOfRangeException</c> out of
    /// <c>GroupValueSlicer.SliceInit</c>) and its single-member twin stored ONE boolean position where the literal has
    /// four, which this method now answers instead of refusing.</para>
    ///
    /// <para><b>THREE operand forms, all of them area fills</b> (a figurative operand is an area fill too: `01 GZ VALUE
    /// ZEROS. 05 Z1 PIC X(2). 05 Z2 PIC X(2).` is four '0' characters, as GR5 requires, not four SPACES from the
    /// member-wise default, where each member takes its own category default). §2023:8.3.3.6.4 GR2 is the ONE rule for
    /// the repeat: it is the branch for the case "the length of the string is specified in the rules for the
    /// context", it names the VALUE clause explicitly, and it gives both the repeat-to-width and the
    /// truncate-from-the-right this method implements. (GR3 is the complementary branch — the length NOT
    /// specified — and its sub-rule a is scoped to a concatenation expression; neither governs here, because
    /// §2023:13.18.63.4 GR5 makes the group area the receiving field and so specifies the length.)</para>
    /// <list type="number">
    ///   <item>a FIGURATIVE constant word, with or without ALL — its one character repeated to the group's width
    ///     (§2023:8.3.3.6.4 GR2; the character itself is GR1's, with the per-format GR4–GR8 identities; SR13 admits
    ///     the operand as "a figurative constant that is permitted in a MOVE statement to a receiving item of
    ///     that category"). The fill character comes from the ONE figurative service, with the group's own
    ///     category so a national / bit group reads ITS anchor rather than the alphanumeric PCS.</item>
    ///   <item><c>ALL "literal"</c> — literal-1 repeated to the width (§2023:8.3.3.6.4 GR2, the same rule).</item>
    ///   <item>a quoted literal — its characters (or, for a bit group, its BOOLEAN POSITIONS — <c>B"1010"</c> /
    ///     <c>BX"A"</c>, §2023:8.3.3.4), decoded.</item>
    /// </list></summary>
    public static GroupArea? Of(DataItem group, AlphabetDef? collating, AlphabetDef? nationalCollating, Subscripts subs = default)
    {
        // ⛔ BOTH VALUE CARRIERS, through the ONE reader (DataItem.ValueAt): a group entry may carry a FORMAT 2
        // (table) VALUE just as it may carry a format 1 — §2023:13.18.63.3 SR16 pulls SR13 onto it and §2023:13.18.63.4 GR5
        // still says the GROUP AREA is what gets initialized, per occurrence. Reading RawValue alone silently
        // discarded `05 GT OCCURS 2 VALUE "ABCD" FROM (1) TO (2).` at every edition.
        if (group.ValueAt(subs) is not { } raw) return null;
        // ⛔ THE UNIT AND THE WIDTH, in one place. A GROUP-USAGE BIT group's area is its §2023:13.18.29.4 GR1b
        // as-if PICTURE 1(m) — m BOOLEAN POSITIONS from the §2023:8.5.1.6.3 walk; every other group's is its
        // ImageWidth CHARACTER positions.
        bool bits = group.GroupUsage is GroupUsage.Bit;
        // ⛔ A group that is NOT a bit group but carries a USAGE BIT descendant is measured by the bit walk
        // (DataItem.ImageWidth switches on HasBitDescendant, D19) while its AREA is a character run, so
        // neither unit describes it — and no such entry is conforming source: §2023:13.18.63.3 SR14 requires every
        // data item subordinate to an ALPHANUMERIC group item carrying a VALUE to be explicitly or implicitly
        // usage DISPLAY, and a USAGE BIT leaf (or a nested GROUP-USAGE BIT group) is not
        // (CheckGroupValueDeclarationsPass rejects it, COBOL1702); under a NATIONAL group
        // §2023:13.18.29.3 SR3 requires usage national of every subordinate elementary item. Returning null keeps
        // BOTH lanes total over that non-conforming residue rather than slicing a width the members do not
        // tile — never a substitute for the diagnostic, which is stated where the rule is.
        if (!bits && group.HasBitDescendant) return null;
        int width = bits ? group.AsIfPic!.Length : group.ImageWidth;
        if (width <= 0) return null;
        // THE one §2023:8.3.3.6.2 operand classifier decides which format this text is: Formats 1-5
        // (ALL optional) fill the area, Format 6 (ALL literal-1) repeats literal-1 into it — both by §2023:8.3.3.6.4
        // GR2, and both spellings the parse tree can produce.
        // GR7 sends the literal through §2023:14.6.8, whose arm is chosen by the RECEIVING item's category: a
        // category-boolean area is filled "into the corresponding boolean positions … with ZERO fill or
        // truncation to the right" (§2023:14.6.8.6 — the boolean zero, not the space that would not be a boolean
        // position at all), every other category with space fill (§2023:14.6.8.5). GR7's own exception applies to
        // both: initialization is not affected by JUSTIFIED and no editing takes place. The repeat is the area's
        // UNIT, never a full-width string.
        string pad = bits ? "0" : " ";
        var op = FigurativeConstants.Classify(raw);
        if (op.Kind is { } kind)
            return Of("", FigurativeConstants.FillChar(kind, collating,
                IntrinsicArgumentRules.CharacterContext(IntrinsicArgumentRules.ClassOfItem(group)), nationalCollating).ToString(), width, bits);
        if (op.AllLiteral is { } all && CobolLiteral.Decode(all) is { Length: > 0 } unit)
            return Of("", unit, width, bits);
        return CobolLiteral.IsStringLiteral(raw) ? Of(CobolLiteral.Decode(raw), pad, width, bits) : null;
    }
}
