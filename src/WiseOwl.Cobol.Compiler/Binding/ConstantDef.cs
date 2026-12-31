// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One folded compile-time constant (ISO §2023:13.10). <paramref name="Text"/> is the substitution
/// value: for class numeric the literal as written, literal-1 with its own sign and decimal separator
/// (§2023:13.10.4 GR1, "as if literal-1 … were written where constant-name-1 is written"), or the GR3 integer
/// literal of an expression / LENGTH OF form; for the string classes the decoded character value.
/// <para>A NUMERIC <paramref name="Text"/> is source text, never a normalized VALUE. A
/// consumer that re-binds it takes it through its literal chokepoint in the active DECIMAL-POINT mode, exactly
/// as the written literal would go, which is why <c>AS 1,5</c> under DECIMAL-POINT IS COMMA substitutes
/// cleanly and <c>AS +5</c> displays '+5'. It does not hold the evaluator's normalized text ('1.5', '5'):
/// every reference would re-check that as a literal, and '1.5' is refused under the comma mode.</para>
/// <paramref name="IntegerText"/> is the constant's value as a canonical integer (no '+', no separator) when the
/// constant is an integer (an integer literal-1, §2023:13.10.4 GR1, or GR3-GR6), else null: the form the integer
/// positions read (an OCCURS bound, a PICTURE repetition, a subscript). <paramref name="RawText"/> is the
/// equivalent literal as raw source text (re-quoted per class): the currency of the text-plumbed paths (the
/// DATA-division VALUE capture), mirroring <c>ConcatFolder.Folded.RawText</c>. <paramref name="Specification"/>
/// is the AS operand as written, which §2023:13.10.3 SR9 compares when the name is duplicated.
/// <para><paramref name="WrittenLiteral"/> is literal-1 as written when it is one nonnumeric literal token (an
/// alphanumeric, hexadecimal, national or boolean literal), written in the entry, or reached through a
/// constant-name the entry is written AS (it inherits that entry's), or the literal a FROM compilation variable
/// was defined as (§2023:13.10.4 GR1, "as if literal-1 or the text represented by compilation-variable-name-1 were
/// written"), and null for every other operand (a concatenation, an arithmetic expression, a length phrase). It
/// is the subject of every rule that asks literal-1's form, which <paramref name="Text"/> (decoded) and
/// <paramref name="RawText"/> (re-quoted: X'2A' is "*") do not carry: OPTIONS INITIALIZE's one-byte
/// hexadecimal-alphanumeric fill (§2023:11.9.10.3 SR1) and CURRENCY SIGN's no-hexadecimal operands (§2023:12.3.7.3 SR26).
/// It is NOT <paramref name="Specification"/>: <c>AS KX</c> specifies the word KX,
/// what SR9 compares, and writes KX's literal-1, what the form rules ask. A single field for both would make
/// <c>INITIALIZE … TO KY</c> (KY AS KX AS X'2A') ask the form of the word "KX" and refuse it, and
/// <c>PICTURE SYMBOL KY</c> (KY AS KX AS X'23') miss the hexadecimal literal.</para></summary>
public sealed record ConstantDef(
    string Name, PicCategory Category, string Text, string? IntegerText, bool IsGlobal, string RawText,
    string Specification, string? WrittenLiteral)
{
    /// <summary>Literal-1, or a literal its concatenation expression writes, breaks its own format (<see cref="WiseOwl.Cobol.Frontend.Common.CobolLiteral.HasNoValue"/>), so the
    /// constant has no value: <c>LiteralScreen</c> reports it at the entry, and no reference judges its length.</summary>
    public bool NoValue { get; init; }

    /// <summary>The figurative constant a level-number 78 entry (an extension) writes as its value, null for every other constant: a constant entry
    /// admits none (§2023:13.10.3 SR6). A reference is that figurative constant, as if it were written there, so it is repeated to the size of the
    /// operand it is associated with. <see cref="Text"/> is the string it stands for where nothing gives it a size (one character, or literal-1 of
    /// <c>ALL literal-1</c>), and <see cref="Category"/> is numeric for ZERO, which is a number where a number is asked for.</summary>
    internal WiseOwl.Cobol.Frontend.Parsing.CobolParserCore.FigurativeConstantContext? Figurative { get; init; }

    /// <summary>The nonnumeric literal the constant stands for (§2023:13.10.4 GR1), as a written one reads; the figurative constant ZERO is the
    /// character 0 there.</summary>
    internal ConcatFolder.Folded Literal =>
        new(Figurative is not null && Category is PicCategory.Numeric ? PicCategory.Alphanumeric : Category, Text) { NoValue = NoValue };

    /// <summary>The constant stands for a zero-length literal.</summary>
    public bool IsZeroLength => Category is not PicCategory.Numeric && Text.Length == 0 && !NoValue;

    /// <summary>What a diagnostic names as the literal the constant stands for: literal-1 as written when it is one
    /// literal token, else the entry's specification.</summary>
    public string StandsFor => WrittenLiteral ?? Specification;

    /// <summary>The numeric literal the constant stands for is written with a sign, <c>AS +5</c> as well as <c>AS -5</c>. Where a format says
    /// integer-n, which "shall be unsigned" (§2023:5.5 1)), such a constant is refused as its literal is (§2023:13.10.4 GR1);
    /// <see cref="IntegerText"/>, the value, does not tell +5 from 5.</summary>
    public bool IsSigned => Category is PicCategory.Numeric && Text is ['+' or '-', ..];
}
