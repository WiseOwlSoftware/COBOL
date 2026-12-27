// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>Why a literal-1 operand cannot name a program, or <see cref="None"/> when it can.</summary>
internal enum ProgramNameFault
{
    /// <summary>The literal forms a program-name.</summary>
    None,

    /// <summary>The operand is not an alphanumeric or national literal: a numeric or boolean literal, <c>ALL</c> of a boolean
    /// literal, NULL, or a constant-name that substitutes one of them.</summary>
    NotAlphanumericOrNational,

    /// <summary>The literal is zero-length.</summary>
    ZeroLength,

    /// <summary>The literal is one its edition gate refuses (<see cref="BoundStringLiteral.IsRefused"/>), one that breaks its own
    /// format (<see cref="BoundStringLiteral.NoValue"/>), or one its own binder refused: that is its one report, and no program-name rule judges it.</summary>
    RefusedLiteral,
}

/// <summary>A literal-1 that names a program, as written: the operand it binds to and its spelling for a diagnostic.
/// <paramref name="Spelling"/> is the literal as the program wrote it, or the constant-name's word.</summary>
internal readonly record struct ProgramNameOperand(BoundOperand? Operand, string Spelling)
{
    /// <summary>The name <see cref="Operand"/> forms, in the edition <paramref name="editionYear"/>, or the reason it
    /// forms none.</summary>
    public (string? Name, ProgramNameFault Fault) Form(int editionYear) =>
        ProgramNameLiteral.Form(Operand, editionYear);
}

/// <summary>The one reader of a literal that names a program. Four positions write one:
/// CALL's literal-1 (§2023:14.9.4.3 SR2), the CALL … AS NESTED literal-1 (SR15), CANCEL's literal-1 (§2023:14.9.5.3 SR2) and
/// the program-address-identifier's literal-1 (§2023:8.4.3.13.3 SR2), plus the vendor <c>SET … TO ENTRY</c> spelling of
/// the last. Each rule admits an alphanumeric or national literal whose length is not zero, and each names the
/// program "as described in 8.3.2.2", so the literal's content is formed by the one rule the run time applies
/// (<see cref="ExternalizedNames.FormInEdition"/>: spaces trimmed, and the edition's spelling).
/// <para>A constant-name stands in every one of them: "constant-name-1 may be used anywhere that a format specifies
/// a literal of the class and category of constant-name-1" (ISO §2023:13.10.3 SR2), and its effect "is as if literal-1 …
/// were written where constant-name-1 is written" (§2023:13.10.4 GR1). The grammar spells each position
/// <c>literal | dataReference</c>, so the word arrives as a data reference and is
/// recognized by the one literal-alias resolution, <see cref="LiteralOperandBinder.LiteralAliasOf(WrittenReference)"/>, before the data
/// reference is resolved as an identifier or read as a program-prototype-name. Going straight
/// to the identifier resolver would refuse <c>CALL K</c> as "'K' is not defined".</para></summary>
internal static class ProgramNameLiteral
{
    /// <summary>The literal-1 a written literal is.</summary>
    public static ProgramNameOperand Of(LiteralOperandBinder literals, Core.LiteralContext literal) =>
        new(literals.NonNumericLiteralOperand(literal.nonNumericLiteral()), WrittenSource.Of(literal));

    /// <summary>The literal-1 a data reference spells when the word is a constant-name or a symbolic-character
    /// (§2023:13.10.3 SR2; §2023:8.3.3.6.3 SR1), or <see langword="null"/> when it is neither and the reference is an
    /// identifier or a program-prototype-name.</summary>
    public static ProgramNameOperand? Of(LiteralOperandBinder literals, Core.DataReferenceContext reference) =>
        literals.LiteralAliasOf(reference) is { } alias ? new(literals.AliasOperand(alias), alias.Word) : null;

    /// <summary>The program-name <paramref name="operand"/> forms, or the fault that keeps it from naming one. A
    /// boolean or numeric operand is not "an alphanumeric or national literal"; a hexadecimal literal is
    /// §2023:8.3.3.2 Format 2 of an alphanumeric one and a concatenation expression has already folded (§2023:8.8.3.3 GR3).
    /// A figurative constant stands for a literal here (§2023:8.3.3.6.3 SR1), since none of the rules prohibits one, and names
    /// the program its characters spell (<see cref="LiteralCharacters"/>): <c>ALL "SUB"</c> is the program SUB.
    /// A literal of spaces only is not zero-length and stays legal: it forms the empty name, which the run-time
    /// locate reports as EC-PROGRAM-NOT-FOUND.</summary>
    public static (string? Name, ProgramNameFault Fault) Form(BoundOperand? operand, int editionYear) =>
        operand is BoundStringLiteral { IsRefused: true } or BoundStringLiteral { NoValue: true } or BoundAllLiteral { IsRefused: true }
            or BoundAllLiteral { NoValue: true } or BoundOperandError
            ? (null, ProgramNameFault.RefusedLiteral)
        : LiteralCharacters.OfCharacterClass(operand) is not { } characters ? (null, ProgramNameFault.NotAlphanumericOrNational)
        : characters.Length == 0 ? (null, ProgramNameFault.ZeroLength)
        : (ExternalizedNames.FormInEdition(characters, editionYear), ProgramNameFault.None);
}
