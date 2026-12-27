// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using DialectBehavior = WiseOwl.Cobol.Runtime.Control.DialectBehavior;
using DialectBehaviors = WiseOwl.Cobol.Runtime.Control.DialectBehaviors;

/// <summary>The syntax rules of the INSPECT statement (§2023:14.9.22.3).</summary>
internal sealed class InspectRules(EditionContext edition, ProcedureBindState procedure)
{
    /// <summary>SR5 (§1985:VI.6.18.3 SR6 at --std 85), a TALLYING counter shall be an elementary numeric data item, as
    /// referenced (<see cref="ItemCategory.IsElementaryNumericReference"/>): a reference-modified counter is class and category
    /// alphanumeric, so <c>N1 (1:2)</c> is refused here and never reaches the generated C# (a check of the
    /// base item's PICTURE would let it through, and Roslyn would refuse the program with CS1503).</summary>
    public bool CheckInspectTallyCounter(Place counter)
    {
        using var atOperand = edition.On(counter);
        if (ItemCategory.IsElementaryNumericReference(counter)) return true;
        // A counter whose description was refused at its entry has no category to ask SR5 of: that refusal is the one
        // diagnostic, and the statement is not bound.
        if (counter.DenotedItem?.Pic is { IsRecovery: true }) return false;
        string why = counter is RefModPlace
            ? ": a reference-modified item is class and category alphanumeric ("
              + edition.Edition.Cite("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6", "§2002:8.4.2.3.3 GR6", "§2014:8.4.2.3.3 GR6") + ")"
            : "";
        edition.Error(DiagnosticArms.InspectOperandRule.InspectTallyingCounterElementaryNumericData, counter.Item.DisplayName, why);
        procedure.WithdrawReceiver(counter);
        return false;
    }

    /// <summary>The edition that makes INSPECT's size rules syntax rules over data items. §1985:VI.6.18.3
    /// SR7, SR8 and SR9 say "the size of literal-3 or the data item referenced by identifier-5 must be equal to the size
    /// of literal-1 or the data item referenced by identifier-3" (and CHARACTERS and CONVERTING likewise), so at --std 85
    /// a mis-sized identifier is a program the standard does not allow. From 2002 the same words are general rules
    /// (§2023:14.9.22.4 GR14, GR15 and GR22) that set EC-RANGE-INSPECT-SIZE at run time, so only literals are asked at
    /// compile time there. The one predicate, so the three rules read the same edition boundary.</summary>
    private bool InspectSizeRulesCoverDataItems => !DialectBehaviors.IsActive(DialectBehavior.InspectSizeRulesAreGeneralRules, edition.DialectLevel);

    /// <summary>The rule's citation in the edition being compiled: the 2023 number, or the 1985 number at --std 85, where
    /// the REPLACING pair is SR7 and the CHARACTERS rule SR8 (CONVERTING's is SR9 in both).</summary>
    private string InspectRuleCitation(string rule2023, string rule1985) =>
        edition.Edition.Cite($"§1985:VI.6.18.3 {rule1985}", $"§2023:14.9.22.3 {rule2023}",
            y2002: $"§2002:14.8.21.2 {rule2023}", y2014: $"§2014:14.9.21.2 {rule2023}");

    /// <summary>SR7, with REPLACING CHARACTERS, literal-3 shall be one character (§1985:VI.6.18.3 SR8 at --std 85, which
    /// asks a data item's size too, being a syntax rule there; from 2002 an identifier-5 of another size is the
    /// run-time GR15 case, the runtime uses its first character, deterministic).</summary>
    public bool CheckInspectCharactersReplacement(BoundOperand rep)
    {
        using var atOperand = edition.On(rep);
        var size = rep is BoundStringLiteral literal ? literal.Value.Length
            : InspectSizeRulesCoverDataItems && rep is BoundFieldOperand or BoundComputedOperand ? InspectedWidth(rep)
            : null;
        if (size is null or 1) return true;
        edition.Error(DiagnosticArms.InspectLiteralSize.InspectReplacingCharactersReplacementOneCharacter,
            InspectOperandImage(rep, size.Value, "literal-3", "identifier-5"));
        return false;
    }

    /// <summary>One size rule for both INSPECT operand pairs. ISO §2023:14.9.22.3 SR6 ("When both
    /// literal-1 and literal-3 are specified, they shall be the same size except when literal-3 is a figurative
    /// constant") and SR9 ("When both literal-4 and literal-5 are specified they shall be the same size except when
    /// literal-5 is a figurative constant") are one rule over two pairs, so both pairs are asked here. Each operand
    /// arrives as the binder's <c>(Op, Figurative)</c> answer, and its size is <see cref="InspectOperandSize"/>'s:
    /// a figurative pattern (literal-1 / literal-4, a bare symbolic-character included) is the "implicit one character
    /// data item" of SR3, never skipped as "not a literal". Only a figurative replacement is exempt, because GR14 /
    /// GR22 size it to the pattern at run time. An identifier on either side is no literal, so from 2002 the size check
    /// is GR14 / GR22's run-time EC-RANGE-INSPECT-SIZE; at --std 85 it is the syntax rule it is there
    /// (§1985:VI.6.18.3 SR7 and SR9), asked of the data item's static size.</summary>
    /// <param name="pattern">Literal-1 or literal-4, the characters searched for, and whether it is a figurative
    /// constant.</param>
    /// <param name="replacement">Literal-3 or literal-5, the characters put in their place, and whether it is a figurative
    /// constant.</param>
    /// <param name="converting">False for a REPLACING pair (SR6; SR7 at --std 85), true for the CONVERTING pair (SR9).</param>
    public bool CheckInspectLiteralSizes((BoundOperand Op, bool Figurative) pattern,
        (BoundOperand Op, bool Figurative) replacement, bool converting)
    {
        using var atOperand = edition.On(pattern.Op);
        if (replacement.Figurative || InspectOperandSize(pattern) is not { } patternSize
            || InspectOperandSize(replacement) is not { } replacementSize || patternSize == replacementSize) return true;
        // Each operand is named by what it IS: the standard's literal slot for a literal, its identifier slot
        // for a data item (§1985:VI.6.18.3 Formats 2 and 4: literal-1 / identifier-3 BY literal-3 / identifier-5;
        // literal-4 / identifier-6 TO literal-5 / identifier-7), never a data item called a literal.
        var (rule, phrase, patternSlots, replacementSlots) = converting
            ? (InspectRuleCitation("SR9", "SR9"), "CONVERTING", ("literal-4", "identifier-6"), ("literal-5", "identifier-7"))
            : (InspectRuleCitation("SR6", "SR7"), "REPLACING", ("literal-1", "identifier-3"), ("literal-3", "identifier-5"));
        edition.Error(DiagnosticArms.InspectLiteralSize.DifferSizeSameSizeUnlessFigurative, phrase,
            InspectOperandImage(pattern.Op, patternSize, patternSlots.Item1, patternSlots.Item2),
            InspectOperandImage(replacement.Op, replacementSize, replacementSlots.Item1, replacementSlots.Item2), rule,
            replacementSlots.Item1);
        return false;
    }

    /// <summary>§1985:VI.6.18.3 SR10: "The same character must not appear more than once either in literal-4 or in the data
    /// item referenced by identifier-6". A syntax rule of the 1985 edition only: §2023:14.9.22.4 GR23
    /// ("the first occurrence of the character is used for replacement") replaces it, so from 2002 a repeated character
    /// is legal. Only literal-4 can be asked at compile time: the content of an identifier-6 is a run-time fact.</summary>
    public bool CheckInspectConvertingRepeatedCharacter(BoundOperand from)
    {
        using var atOperand = edition.On(from);
        if (!InspectSizeRulesCoverDataItems || from is not BoundStringLiteral literal) return true;
        var seen = new HashSet<char>();
        foreach (var ch in literal.Value)
        {
            if (seen.Add(ch)) continue;
            edition.Error(DiagnosticArms.InspectConvertingRepeatedCharacter.InspectConvertingLiteral4HoldsCharacter, literal.Value, ch);
            return false;
        }
        return true;
    }

    /// <summary>The size of an INSPECT operand for the size rules: its literal size (<see cref="InspectLiteralSize"/>), or
    /// (where <see cref="InspectSizeRulesCoverDataItems"/>) a data item's static size (<see cref="InspectedWidth"/>); null when it is a
    /// run-time quantity.</summary>
    private int? InspectOperandSize((BoundOperand Op, bool Figurative) operand) =>
        InspectLiteralSize(operand)
        ?? (InspectSizeRulesCoverDataItems && operand.Op is BoundFieldOperand or BoundComputedOperand ? InspectedWidth(operand.Op) : null);

    /// <summary>The number of characters of a data item that INSPECT uses, as far as the compiler can know it (the one reader of an operand's
    /// compile-time width, <see cref="OperandWidth.KnownWidth"/>: a reference modification with no length over an item of static size, and a
    /// function-identifier whose definition fixes its length, included). A signed numeric item is used "as though it had been
    /// moved to an unsigned numeric data item with length equal to the length of the signed item excluding any separate sign position"
    /// (§1985:VI.6.18.4 GR3c, of every identifier of the statement), so a separate sign is no part of the size that the size rules compare:
    /// counted, it would leave no replacement for the item, the size the rules admit being one the inspection never has. A reference
    /// modification of the item is of its characters, the sign's among them.</summary>
    private static int? InspectedWidth(BoundOperand op) =>
        OperandWidth.KnownWidth(op) - (op is BoundFieldOperand { Place: not RefModPlace, Place.Item: { IsGroup: false, Pic.HasSeparateSign: true } } ? 1 : 0);

    /// <summary>The statically known size of an INSPECT literal operand, for SR6 / SR9: a figurative constant is one
    /// character (ISO §2023:14.9.22.3 SR3: "If literal-1, literal-2, or literal-4 is a figurative constant, it refers to an
    /// implicit one character data item"), a nonnumeric literal its character count; null for an identifier, a
    /// function-identifier or an operand already refused, none of which is a literal.</summary>
    private static int? InspectLiteralSize((BoundOperand Op, bool Figurative) operand) =>
        operand.Op is BoundOperandError ? null
        : operand.Figurative ? 1
        : operand.Op is BoundStringLiteral literal ? literal.Value.Length
        : null;

    /// <summary>How a diagnostic names an INSPECT operand: its slot in the general format by what it is
    /// (<paramref name="literalSlot"/> for a literal or a figurative constant, <paramref name="identifierSlot"/> for a data
    /// item) then the operand itself.</summary>
    private static string InspectOperandImage(BoundOperand operand, int size, string literalSlot, string identifierSlot) =>
        operand switch
        {
            BoundStringLiteral literal => $"{literalSlot} '{literal.Value}' ({size} character{(size == 1 ? "" : "s")})",
            BoundFieldOperand field => $"{identifierSlot} (the data item '{field.Place.Item.DisplayName}', {size} character{(size == 1 ? "" : "s")})",
            BoundComputedOperand { Expr: BoundIntrinsicCall call } => $"{identifierSlot} (FUNCTION {call.Sig.Name}, {size} character{(size == 1 ? "" : "s")})",
            _ => $"{literalSlot} (a figurative constant, an implicit one-character item by SR3)",
        };

    /// <summary>The one elementary arm of INSPECT's usage rules. ISO §2023:14.9.22.3 SR1 and SR2 end in
    /// the same words ("an elementary item described implicitly or explicitly as usage display or national") and
    /// SR2 is read as both its DISPLAY and its NATIONAL half, so a national identifier operand is admitted and no
    /// diagnostic quotes a rule that admits it. Both rules read this predicate; the usage half is the one
    /// "described implicitly or explicitly as usage display or national" predicate
    /// (<see cref="ItemCategory.IsDisplayOrNationalUsage"/>, which STRING SR1 asks too), so an item
    /// inside a GROUP-USAGE NATIONAL group answers its implicit usage.
    /// <para>It is asked of the reference, not of its base item: a reference-modified group
    /// (<c>G (1:2)</c>) is the elementary item reference modification creates (§1985:IV.4.3.8.4.4 GR5;
    /// <see cref="ItemCategory.IsElementaryReference"/>), of the base item's usage; asked of the base item it would be
    /// refused COBOL0847 as the group its base is.</para></summary>
    internal static bool IsInspectElementaryCharacterItem(Place place) =>
        ItemCategory.IsElementaryOrBitNationalGroupReference(place) && ItemCategory.IsDisplayOrNationalUsage(place.Item);

    /// <summary>ISO §2023:14.9.22.3 SR1: identifier-1 "shall reference either an alphanumeric or national group item or
    /// an elementary item described implicitly or explicitly as usage display or national": the group kinds by
    /// the one group classifier (a bit, strongly-typed or variable-length group is none of the two named), the
    /// elementary arm shared with SR2.</summary>
    internal static bool IsInspectIdentifier1(Place place) =>
        (ItemCategory.GroupKindsOf(place.Item) & (GroupKinds.Alphanumeric | GroupKinds.National)) != 0
        || IsInspectElementaryCharacterItem(place);

    /// <summary>SR2: identifier-3 … identifier-n (every TALLYING / REPLACING / BEFORE / AFTER / CONVERTING
    /// identifier) shall reference an elementary item of usage display or national.</summary>
    public bool CheckInspectOperandUsage(Place p, string refText)
    {
        using var atOperand = edition.On(p);
        if (IsInspectElementaryCharacterItem(p)) return true;
        edition.Error(DiagnosticArms.InspectOperandRule.InspectOperandReferenceElementaryItem, refText, InspectOperandUsageWords,
            InspectOperandUsageCitation);
        return false;
    }

    /// <summary>SR2's words for the usage: COBOL-85 has usage display alone ("described, implicitly or explicitly, as USAGE IS DISPLAY").</summary>
    private string InspectOperandUsageWords => edition.Edition.Choose("described, implicitly or explicitly, as USAGE IS DISPLAY",
        "described implicitly or explicitly as usage display or national");

    /// <summary>What keeps a counter register out of a position that admits "an elementary item described implicitly or explicitly as usage display or
    /// national" (INSPECT SR1 and SR2, STRING SR1): the usage of the register's implicit description, PAGE-COUNTER's and LINE-COUNTER's binary integer
    /// (determination D-COUNTER-REGISTERS, docs/conformance/3). The usage is named from COBOL-2002, whose word BINARY-LONG is. Null for LINAGE-COUNTER, which is
    /// usage display, and for any other operand.</summary>
    internal static string? CounterOutsideDisplay(BoundOperand operand, EditionInfo edition) =>
        operand is BoundComputedOperand { Expr: var register } && AlgebraicRanges.CounterRegisterIsUsageDisplay(register) is false
            ? "is a counter register, an unsigned integer item of "
                + edition.Choose("a binary usage", $"USAGE {UsageFamilies.UsageWord(AlgebraicRanges.CounterRegisterUsage(register)!.Value)}")
                + ", which has no character image"
            : null;

    /// <summary>SR2's counter-register half (<see cref="CounterOutsideDisplay"/>).</summary>
    public bool CheckInspectCounterUsage(BoundOperand register, string refText)
    {
        using var atOperand = edition.On(register);
        if (CounterOutsideDisplay(register, edition.Edition) is not { } reason) return true;
        edition.Error(DiagnosticArms.InspectOperandRule.InspectOperandReferenceElementaryItem2, refText, reason, InspectOperandUsageWords,
            InspectOperandUsageCitation);
        return false;
    }

    /// <summary>SR2's function-identifier half: identifier-3 … identifier-n "shall reference an
    /// elementary item described implicitly or explicitly as usage display or national", and a function-identifier is
    /// described by its §2023:15.2 type, so a numeric, integer, index or boolean function (the folded FUNCTION LENGTH
    /// included) is refused beside the data item that is not display or national, through the one function
    /// reader (<see cref="OperandUsage.FunctionIsNotDisplayOrNational"/>) STRING SR1 asks.</summary>
    public bool CheckInspectFunctionUsage(BoundOperand function, string refText)
    {
        using var atOperand = edition.On(function);
        if (!OperandUsage.FunctionIsNotDisplayOrNational(function, out var category)) return true;
        edition.Error(DiagnosticArms.InspectOperandRule.InspectOperandNotElementaryItem, refText,
            OperandUsage.FunctionUsageReason(category, edition.Edition), InspectOperandUsageWords, InspectOperandUsageCitation);
        return false;
    }

    /// <summary>The citation of the rule that an INSPECT operand reference an elementary item of usage display (or, from 2002,
    /// national): §1985:VI.6.18.3 SR2 ("must reference an elementary item described, implicitly or explicitly, as USAGE IS
    /// DISPLAY") at --std 85, §2023:14.9.22.3 SR2 from 2002.</summary>
    private string InspectOperandUsageCitation => "(" + edition.Edition.CiteRuleByChain("§2023:14.9.22.3 SR2", y2002: "§2002:14.8.21.2 SR2", y2014: "§2014:14.9.21.2 SR2") + ")";

    /// <summary>SR1's function-identifier half: identifier-1 "shall reference either an alphanumeric or
    /// national group item or an elementary item described implicitly or explicitly as usage display or national", and
    /// a Format 1 (TALLYING only) function-identifier is described by its §2023:15.2 type, so the numeric, integer, index
    /// and boolean ones are refused through the same reader as <see cref="CheckInspectFunctionUsage"/> (SR2).</summary>
    public bool CheckInspectIdentifier1FunctionUsage(BoundOperand function, string refText)
    {
        using var atOperand = edition.On(function);
        if (!OperandUsage.FunctionIsNotDisplayOrNational(function, out var category)) return true;
        edition.Error(DiagnosticArms.CharacterOperandUsage.InspectIdentifier1NotElementaryItem, refText,
            OperandUsage.FunctionUsageReason(category, edition.Edition));
        return false;
    }
}
