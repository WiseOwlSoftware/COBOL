// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One DECODED PICTURE EDITING literal — its content AND the literal CLASS the source wrote it in.
/// <para>⛔ The class is carried, not dropped, because ISO §2023:13.18.40.3 SR9 is a rule ABOUT it: "If USAGE IS
/// NATIONAL is specified for the subject of the entry or if character-string-1 contains the symbol 'N',
/// literal-1, literal-2, and literal-3 shall be national literals. Otherwise, literal1, literal-2, and literal-3
/// shall be alphanumeric literals." The decoded TEXT alone would leave neither half of that
/// sentence askable, so both would go unenforced — `PIC NNTNN EDITING T IS ":"` and
/// `PIC XXTXX EDITING T IS N":"` would both bind silently.</para>
/// <para>A literal position admits more than a written literal: a constant-name (§2023:13.10.3 SR2)
/// and a symbolic-character arrive here AS the literal they stand for, and a keyword figurative constant
/// (§2023:8.3.3.6.3 SR1) arrives as <see cref="EditLiteralClass.Figurative"/> — ONE character (§2023:8.3.3.6.4 GR3b)
/// whose class is the context's (GR1), carried in both representations because only the analyzer knows
/// whether the subject is national.</para></summary>
/// <param name="Text">The literal's decoded content (quotes stripped, doubled quotes folded, hex decoded); for
/// a figurative, its ALPHANUMERIC character; for <see cref="EditLiteralClass.NotAlphanumericOrNational"/>, the
/// operand as written.</param>
/// <param name="Class">The literal class the operand was written in.</param>
/// <param name="NationalText">A figurative's NATIONAL character (HIGH-/LOW-VALUE read the national collating
/// sequence); null for every other class.</param>
public readonly record struct EditLiteral(string Text, EditLiteralClass Class, string? NationalText = null)
{
    /// <summary>The literal as the subject uses it: a figurative takes the subject's class (§2023:8.3.3.6.4 GR1).</summary>
    public EditLiteral InContext(bool nationalSubject) =>
        Class is EditLiteralClass.Figurative
            ? new EditLiteral(nationalSubject ? NationalText ?? Text : Text,
                nationalSubject ? EditLiteralClass.National : EditLiteralClass.Alphanumeric)
            : this;
}

/// <summary>The class of a PICTURE EDITING literal operand, as §2023:13.18.40.3 SR9 asks it.</summary>
public enum EditLiteralClass
{
    /// <summary>An alphanumeric literal (incl. the X"…" hexadecimal format, §2023:8.3.3.2).</summary>
    Alphanumeric,
    /// <summary>A national literal (N"…" / NX"…").</summary>
    National,
    /// <summary>A keyword figurative constant — class from context (§2023:8.3.3.6.4 GR1).</summary>
    Figurative,
    /// <summary>Any other literal — numeric, boolean, or the NULL figurative: never a literal SR9 admits.</summary>
    NotAlphanumericOrNational,
}
