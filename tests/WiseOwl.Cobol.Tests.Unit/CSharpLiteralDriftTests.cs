// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Lowering;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ <see cref="CSharpLiteral"/> IS ROSLYN'S LITERAL FORMATTER, FOR EVERY CHARACTER (kb/Work PB6839; the plan's §2.5). The lowering references no
/// Roslyn package, so the one rule that <c>SymbolDisplay.FormatLiteral(value, quote: true)</c> implemented for the emitters (which characters of a
/// COBOL literal reach the generated C# as themselves, which as a letter escape, which as <c>\u</c> and four hexadecimal digits) is stated in
/// <c>CSharpLiteral</c>; this class holds the two equal over every UTF-16 code unit, as a character and as a string, over every shape of surrogate
/// pair and unpaired surrogate in context, and over a corpus of the literals the emitters write, so the generated C# is the text it has always been.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CSharpLiteralDriftTests
{
    [Fact]
    public void EveryCodeUnit_AsACharacter_IsRoslyns()
    {
        var bad = new List<string>();
        for (int i = char.MinValue; i <= char.MaxValue; i++)
        {
            char c = (char)i;
            if (CSharpLiteral.Format(c, quote: true) != SymbolDisplay.FormatLiteral(c, quote: true)) bad.Add($"quoted U+{i:X4}");
            if (CSharpLiteral.Format(c, quote: false) != SymbolDisplay.FormatLiteral(c, quote: false)) bad.Add($"bare U+{i:X4}");
        }
        Assert.True(bad.Count == 0, $"{bad.Count} code unit(s) differ from Roslyn's character literal: " + string.Join(", ", bad.Take(40)));
    }

    [Fact]
    public void EveryCodeUnit_AsAString_IsRoslyns()
    {
        var bad = new List<string>();
        for (int i = char.MinValue; i <= char.MaxValue; i++)
        {
            string s = ((char)i).ToString(), around = "a" + s + "b";
            foreach (string text in new[] { s, around })
            {
                if (CSharpLiteral.Format(text, quote: true) != SymbolDisplay.FormatLiteral(text, quote: true)) bad.Add($"quoted U+{i:X4}");
                if (CSharpLiteral.Format(text, quote: false) != SymbolDisplay.FormatLiteral(text, quote: false)) bad.Add($"bare U+{i:X4}");
            }
        }
        Assert.True(bad.Count == 0, $"{bad.Count} code unit(s) differ from Roslyn's string literal: " + string.Join(", ", bad.Take(40)));
    }

    /// <summary>Every pairing of a high and a low surrogate (a well-formed pair), and each surrogate with a non-surrogate partner or none: the
    /// pair is written as the two characters, an unpaired surrogate is escaped.</summary>
    [Fact]
    public void EverySurrogateShape_IsRoslyns()
    {
        var bad = new List<string>();
        for (int high = 0xD800; high <= 0xDBFF; high++)
            for (int low = 0xDC00; low <= 0xDFFF; low += 0x3F)
                Check($"{(char)high}{(char)low}", bad);
        for (int low = 0xDC00; low <= 0xDFFF; low++)
            foreach (string s in new[] { $"{(char)low}", $"{(char)low}\ud800", $"x{(char)low}y", $"\ud800{(char)low}\ud800{(char)low}", $"{(char)low}{(char)low}" })
                Check(s, bad);
        for (int high = 0xD800; high <= 0xDBFF; high++)
            foreach (string s in new[] { $"{(char)high}", $"{(char)high}x", $"x{(char)high}", $"{(char)high}{(char)high}", $"{(char)high}\"{(char)high}" })
                Check(s, bad);
        Assert.True(bad.Count == 0, $"{bad.Count} surrogate shape(s) differ from Roslyn's string literal: " + string.Join(", ", bad.Take(20)));

        static void Check(string s, List<string> bad)
        {
            if (CSharpLiteral.Format(s, quote: true) != SymbolDisplay.FormatLiteral(s, quote: true))
                bad.Add(string.Concat(s.Select(c => $"U+{(int)c:X4} ")));
        }
    }

    /// <summary>The literals the emitters write: HIGH-VALUE, LOW-VALUE and the figurative fills, quotes, apostrophes, backslashes, every control
    /// character and the line separators in running text, national text, and the empty string.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("HELLO, WORLD")]
    [InlineData("say \"hi\" and 'bye'")]
    [InlineData("C:\\temp\\new\\table")]
    [InlineData("a\0b\a\b\f\n\r\t\vz")]
    [InlineData("\uFFFF\uFFFE\u0000\u0001\u001F\u007F\u0080\u009F")]
    [InlineData("line\u2028sep\u2029para\u0085next")]
    [InlineData("\u00FF\u00A0\u00AD\u200B\uFEFF\uE000\uF8FF")]
    [InlineData("日本語のテキスト and Ünïcödé 𝄞 \U0001F600")]
    [InlineData("\u0378\u0379\uFDD0\uFDEF unassigned")]
    [InlineData("\U0001007E unassigned beyond the plane 0 \U000E0001 \U0010FFFF")]
    public void TheEmittedLiterals_AreRoslyns(string value)
    {
        Assert.Equal(SymbolDisplay.FormatLiteral(value, quote: true), CSharpLiteral.Format(value, quote: true));
        Assert.Equal(SymbolDisplay.FormatLiteral(value, quote: false), CSharpLiteral.Format(value, quote: false));
        foreach (char c in value)
            Assert.Equal(SymbolDisplay.FormatLiteral(c, quote: true), CSharpLiteral.Format(c, quote: true));
    }
}
