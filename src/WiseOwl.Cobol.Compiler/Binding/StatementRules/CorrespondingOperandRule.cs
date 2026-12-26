// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>
/// ⭐ ONE ROW PER CORRESPONDING VERB — the operand rule §2023:14.9.25.3 SR12, §2023:14.9.2.3 SR6 and §2023:14.9.44.3 SR6 each
/// state, AS DATA, so <see cref="CorrespondingRules.CheckCorrespondingGroupOperand"/> can ask each caller's own
/// rule instead of the intersection of the three.
/// <para>The three rules differ on two axes and agreed on neither before this: ADD and SUBTRACT enumerate FOUR
/// group kinds and exclude level-66 by name; MOVE says only "group data items" and never mentions level-66. A
/// shared screen therefore has to carry the difference as a row, not as a comment — a fourth CORRESPONDING verb
/// would be a row here and no edit anywhere else.</para>
/// </summary>
/// <param name="Verb">MOVE | ADD | SUBTRACT — the statement the programmer wrote, for the message.</param>
/// <param name="Clause">The caller's own rule, e.g. "§2023:14.9.2.3 SR6".</param>
/// <param name="Clause1985">The 1985 rule of the same effect.</param>
/// <param name="Clause2002">The 2002 rule of the same effect.</param>
/// <param name="Clause2014">The 2014 rule of the same effect.</param>
/// <param name="Admitted">The group kinds the rule's own text admits.</param>
/// <param name="ExcludesLevel66">True when the rule's text names level-number 66 (the arithmetic spellings), so
/// the diagnostic may quote it. MOVE's SR12 does not, and quoting it there was a miscitation.</param>
internal readonly record struct CorrespondingOperandRule(
    string Verb, string Clause, string Clause1985, string Clause2002, string Clause2014, GroupKinds Admitted, bool ExcludesLevel66)
{
    /// <summary>The syntax rule of the edition in force that makes the CORRESPONDING operands group items, without the "ISO " lead-in:
    /// §1985:VI.6.19.3 SR3 (MOVE), §1985:VI.6.6.3 SR1 (ADD) and §1985:VI.6.26.3 SR1 (SUBTRACT) at COBOL-85 (kb/Work PB4950), and
    /// each edition's own number from COBOL-2002 on (<see cref="Clause2002"/>, <see cref="Clause2014"/>).</summary>
    public string ClauseAt(EditionInfo edition) => edition.Cite(Clause1985, Clause, Clause2002, Clause2014);

    /// <summary>ISO §2023:14.9.25.3 SR12 — "Identifier-3 and identifier-4 shall specify group data items and shall
    /// not be reference-modified." Every group kind is a group data item, and NOTE 5 under §2023:14.9.25.4 GR11 puts
    /// it beyond doubt for the two the other verbs exclude: "For purposes of MOVE CORRESPONDING, bit group items
    /// and national group items are processed as group items, rather than as elementary items."</summary>
    public static readonly CorrespondingOperandRule Move =
        new("MOVE", "§2023:14.9.25.3 SR12", "§1985:VI.6.19.3 SR3", "§2002:14.8.24.2 SR10", "§2014:14.9.24.2 SR12", GroupKinds.Any,
            ExcludesLevel66: false);

    /// <summary>ISO §2023:14.9.2.3 SR6 — "Identifier-4 and identifier-5 shall be alphanumeric group items, national
    /// group items, variable-length groups, or strongly-typed group items and shall not be described with
    /// level-number 66."</summary>
    public static readonly CorrespondingOperandRule Add =
        new("ADD", "§2023:14.9.2.3 SR6", "§1985:VI.6.6.3 SR1", "§2002:14.8.2.2 SR6", "§2014:14.9.2.2 SR6", ArithmeticKinds, true);

    /// <summary>ISO §2023:14.9.44.3 SR6 — word for word ADD's SR6, with identifier-4 the subtrahend group.</summary>
    public static readonly CorrespondingOperandRule Subtract =
        new("SUBTRACT", "§2023:14.9.44.3 SR6", "§1985:VI.6.26.3 SR1", "§2002:14.8.40.2 SR6", "§2014:14.9.40.2 SR6", ArithmeticKinds, true);

    /// <summary>SR6's four admitted kinds, written ONCE because the two rules are the same sentence: a bit group
    /// is the one kind left out, and §2023:14.7.6 GR3 is why — "In an ADD or SUBTRACT statement, both of the data
    /// items are numeric data items", which no child of a bit group (category boolean, §2023:13.18.29.4 GR1) can be,
    /// so every implied pair would silently fail to correspond.</summary>
    private const GroupKinds ArithmeticKinds =
        GroupKinds.Alphanumeric | GroupKinds.National | GroupKinds.VariableLength | GroupKinds.StronglyTyped;
}
