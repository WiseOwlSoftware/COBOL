// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ A MNEMONIC-NAME OPERAND IS A WORD — THE ONE STATEMENT OF THAT RULE'S DIAGNOSTIC.
///
/// <para>Four procedure statements print a mnemonic-name-1 operand: ACCEPT Format 1 (<c>FROM mnemonic-name-1</c>,
/// ISO §2023:14.9.1.2), DISPLAY Format 1 (<c>UPON mnemonic-name-1</c>, §2023:14.9.11.2), SET Format 3
/// (<c>{ mnemonic-name-1 } … TO { ON | OFF }</c>, §2023:14.9.39.2) and WRITE Format 1 (<c>ADVANCING mnemonic-name-1</c>,
/// §2023:14.9.51.2).
/// ISO §2023:8.3.2.2.16: a mnemonic-name "identifies an implementor-defined device-name, feature-name, or switch-name" —
/// it is a word with no data description, so it has nothing to subscript or reference-modify, and
/// no format of §2023:8.4.2.2.2 qualifies one. The first three slots are spelled <c>cobolWord</c> in the grammar, so a
/// suffix there is a syntax error that <see cref="CobolErrorStrategy"/> names with this text; WRITE's slot shares
/// identifier-2's <c>dataReference</c> (only the SPECIAL-NAMES registry tells the two apart), so its binder
/// refuses the suffix with the same text. Before the ACCEPT and SET slots were
/// <c>dataReference</c>, their binders read only the word, and <c>ACCEPT X FROM MYIN (1)</c> /
/// <c>SET MYSW (1) TO ON</c> compiled clean with the suffix discarded.</para>
/// </summary>
public static class MnemonicNameSlot
{
    /// <summary>The COBOL2269 (statement-format-shape) message for a subscript, reference modification or
    /// qualifier written on the word <paramref name="name"/> in the mnemonic-name-1 slot of <paramref name="statement"/>
    /// (for example <c>ACCEPT … FROM</c>), whose general format is <paramref name="format"/> (for example
    /// <c>§2023:14.9.1.2 Format 1</c>). Worded by POSITION ("stands in the mnemonic-name-1 position"), not by the
    /// word's declaration, because the parse layer cannot know what the word was declared as — only that a
    /// mnemonic-name is what the slot takes.</summary>
    /// <param name="format">The statement's general format in each edition (<see cref="SlotFormat"/>).</param>
    /// <param name="cite">Chooses a citation or its words by the edition in force (kb/Work PB4950, PB6488): its arguments are
    /// <c>EditionInfo.Cite</c>'s (y1985, later, y2002, y2014), and each caller binds it to that one decider.</param>
    public static string SuffixMessage(string statement, string name, SlotFormat format,
        Func<string, string, string, string, string> cite)
        => $"'{name}' stands in the mnemonic-name-1 position of {statement}, and a mnemonic-name "
           + cite("is associated with an implementor-name in the SPECIAL-NAMES paragraph (§1985:VI.4.5.3 SR2)",
                "\"identifies an implementor-defined device-name, feature-name, or switch-name\" (ISO §2023:8.3.2.2.16)",
                "\"identifies an implementor-named device-name, feature-name, or switch-name\" (ISO §2002:8.3.1.1.1.16)",
                "\"identifies an implementor-defined device-name, feature-name, or switch-name\" (ISO §2014:8.3.1.1.1.16)")
           + " — a word with no data "
           + "description, so it takes no subscript or reference modification, and no qualified format of "
           + cite("§1985:IV.4.3.8.1", "§2023:8.4.2.2.2", "§2002:8.4.1.1.1", "§2014:8.4.1.1.1") + " names one. "
           + $"{WiseOwl.Cobol.Editions.EditionInfo.Designated(cite(format.Y1985, format.Y2023, format.Y2002, format.Y2014))} "
           + $"writes mnemonic-name-1 alone; write '{name}'.";

    /// <summary>The general format of a statement that prints mnemonic-name-1, as each edition numbers it.</summary>
    public readonly record struct SlotFormat(string Y1985, string Y2023, string Y2002, string Y2014)
    {
        /// <summary>ACCEPT Format 1: §2023:14.9.1.2, §2014:14.9.1.1, §2002:14.8.1.1, §1985:VI.6.5.2.</summary>
        public static SlotFormat Accept { get; } =
            new("§1985:VI.6.5.2 Format 1", "§2023:14.9.1.2 Format 1", "§2002:14.8.1.1 Format 1", "§2014:14.9.1.1 Format 1");

        /// <summary>DISPLAY Format 1: §2023:14.9.11.2, §2014:14.9.10.1, §2002:14.8.10.1, §1985:VI.6.10.2.</summary>
        public static SlotFormat Display { get; } =
            new("§1985:VI.6.10.2", "§2023:14.9.11.2 Format 1", "§2002:14.8.10.1 Format 1", "§2014:14.9.10.1 Format 1");

        /// <summary>SET Format 3: §2023:14.9.39.2, §2014:14.9.35.1, §2002:14.8.35.1, §1985:VI.6.23.2.</summary>
        public static SlotFormat Set { get; } =
            new("§1985:VI.6.23.2 Format 3", "§2023:14.9.39.2 Format 3", "§2002:14.8.35.1 Format 3", "§2014:14.9.35.1 Format 3");

        /// <summary>WRITE Format 1: §2023:14.9.51.2, §2014:14.9.47.1, §2002:14.8.47.1, §1985:VII.4.7.2.</summary>
        public static SlotFormat Write { get; } =
            new("§1985:VII.4.7.2", "§2023:14.9.51.2 Format 1", "§2002:14.8.47.1 Format 1", "§2014:14.9.47.1 Format 1");
    }
}
