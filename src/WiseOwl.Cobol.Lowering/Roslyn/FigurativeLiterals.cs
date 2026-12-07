// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>A figurative constant's fill character as C# literal text: <see cref="FigurativeConstants.FillChar"/>, the one fill
/// rule (the binder asks it too), rendered through Roslyn's literal formatter.</summary>
internal static class FigurativeLiterals
{
    /// <summary>The fill CHARACTER of a figurative kind, <see cref="FigurativeConstants.FillChar"/> reached through this one lowering helper so a
    /// converted node builds its constant from the same rule the text twins render (the node carries the character, never the rule).</summary>
    public static char FillCharacter(char kind, AlphabetDef? collate, PicCategory? cat = null, AlphabetDef? natCollate = null) =>
        FigurativeConstants.FillChar(kind, collate, cat, natCollate);

    /// <summary>The C# <c>char</c>-literal FRAGMENT a figurative kind fills with — <see cref="FigurativeConstants.FillChar"/> rendered through
    /// Roslyn's <see cref="CSharpLiteral.Format(char, bool)"/>, which escapes the control and noncharacter
    /// code units the HIGH-/LOW-VALUE extremes are. ONE fill rule: this used to be a second switch that kept the
    /// retired U+00FF pin's historical escape texts byte-identical, which is exactly a rule written twice.</summary>
    public static string Fill(char kind, AlphabetDef? collate, PicCategory? cat = null,
        AlphabetDef? natCollate = null) =>
        CSharpLiteral.Format(FigurativeConstants.FillChar(kind, collate, cat, natCollate), quote: true);

    /// <summary>The C# <c>string</c>-literal FRAGMENT holding ONE occurrence of a figurative kind's fill
    /// character — the SEED a §2023:8.3.3.6.4 GR2 sizing repeats (kb/Work PB297). Same fill computation as
    /// <see cref="FigurativeConstants.FillChar"/>, rendered as a string rather than a char, so the relation renderer can hand the
    /// figurative to <c>CobolString.CompareFig</c> without knowing its length: GR3 b) already makes ONE
    /// character the figurative's own length wherever no associated data item sizes it, so this fragment is
    /// both the seed and the length-unspecified value. Rendered through
    /// <see cref="CSharpLiteral.Format(string, bool)"/>, which escapes the control characters the
    /// HIGH-/LOW-VALUE pins are (a raw NUL in emitted C# is the DEVLOG 788/790 hazard).</summary>
    public static string FillText(char kind, AlphabetDef? collate, PicCategory? cat = null,
        AlphabetDef? natCollate = null) =>
        CSharpLiteral.Format(FigurativeConstants.FillChar(kind, collate, cat, natCollate).ToString(), quote: true);
}
