// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A PARENTHESIZED ITEM AT A CHARACTER POSITION OF A STRING FUNCTION RUNS UNDER <c>--permissive</c> AS THE ITEM DOES.
/// Strict conformance refuses it: <c>(X9)</c> is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1), whose operand
/// must reference a numeric data item (COBOL0844), and an arithmetic expression is class numeric where LOWER-CASE and UPPER-CASE require a
/// character class (§2023:15.57.3 AR1, §2023:15.97.3 AR1; COBOL1627). <c>--permissive</c> demotes both to warnings and coerces, and the coercion every
/// other operand that holds characters gets is its own image, so the enclosed item is rendered. The binder wraps the item as a computed
/// operand to make it an expression; the string-argument visitor reads the item back out of the wrapper, so the coercion does not reach the
/// visitor's loud arm (which would end the program at run time with <c>NotImplementedCobolFeatureException</c>).
/// <para>It is not a conformance golden because the shape is a refusal in every strict edition, so the only mode in which it runs is
/// <c>--permissive</c> (as <c>FunctionValueLanePermissiveTests</c> is not one). The expected text is the bare spelling's: the same call with the
/// parentheses removed, compiled in the same program.</para>
/// </summary>
public sealed class ParenthesizedIntrinsicArgumentPermissiveTests : WiseOwlCobolTestBase
{
    [Fact]
    public void AParenthesizedItemAtACharacterPosition_RendersAsTheBareItemDoes()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4635PERM.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X9 PIC X(9) VALUE "123456789".
            01 XL PIC X(5) VALUE " abc ".
            01 I2 PIC 9 VALUE 2.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "LOWER=" FUNCTION LOWER-CASE(X9) "|" FUNCTION LOWER-CASE((X9)) "|"
                DISPLAY "UPPER=" FUNCTION UPPER-CASE(XL) "|" FUNCTION UPPER-CASE((XL)) "|"
                DISPLAY "NUMERIC=" FUNCTION LOWER-CASE(I2) "|" FUNCTION LOWER-CASE((I2)) "|"
                STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, "pb4635perm.cob");
        string dllPath = Path.Combine(TempDir, "pb4635perm.dll");
        File.WriteAllText(srcPath, source);
        var compiled = CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, EditionInfo.Of(2023, true), dllPath, SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        Assert.True(compiled.Success, $"({compiled.Status}):\n  {string.Join("\n  ", compiled.Diagnostics.Errors())}");

        var (ran, stdout, detail) = RunAssembly(dllPath);
        Assert.True(ran, detail);
        Assert.Equal(
            ["LOWER=123456789|123456789|", "UPPER= ABC | ABC |", "NUMERIC=2|2|"],
            stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'));
    }

    /// <summary>A comparison of a character operand with a parenthesized numeric item or literal, which is an arithmetic expression (§2023:8.8.1.1) and refused
    /// in every strict edition (COBOL2532), compares under <c>--permissive</c> as the item or literal without its parentheses does.</summary>
    [Fact]
    public void AParenthesizedNumericOperandOfACharacterComparison_ComparesAsTheBareOneDoes()
    {
        string[] relations = ["X1 = {0}", "{0} = X1", "X1 < {0}", "X1 NOT > {0}", "X3 = {0}", "X3 > {0}"];
        string[] operands = ["C", "3", "D"];
        string body = string.Concat(from r in relations from o in operands from w in (string[])[o, "(" + o + ")"]
                                    select $"IF {r.Replace("{0}", w)} DISPLAY \"T\" ELSE DISPLAY \"F\" END-IF\n");
        string srcPath = Path.Combine(TempDir, "parenrel.cob"), dllPath = Path.Combine(TempDir, "parenrel.dll");
        File.WriteAllText(srcPath, "IDENTIFICATION DIVISION.\nPROGRAM-ID. PARENREL.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 C PIC 9 VALUE 3.\n01 D PIC 99 VALUE 12.\n"
            + "01 X1 PIC X VALUE \"3\".\n01 X3 PIC X(3) VALUE \"12\".\nPROCEDURE DIVISION.\nMAIN-P.\n" + body + "STOP RUN.\n");
        var compiled = CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, EditionInfo.Of(2023, true), dllPath, SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        Assert.True(compiled.Success, $"({compiled.Status}):\n  {string.Join("\n  ", compiled.Diagnostics.Errors())}");

        var (ran, stdout, detail) = RunAssembly(dllPath);
        Assert.True(ran, detail);
        string[] shown = stdout.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
        Assert.Equal(2 * relations.Length * operands.Length, shown.Length);
        Assert.Equal(shown.Where((_, i) => i % 2 == 0), shown.Where((_, i) => i % 2 == 1));
        Assert.Contains("T", shown);
        Assert.Contains("F", shown);
    }

    /// <summary>
    /// ⛔ THE SHAPE RULE OF A CHARACTER-READING POSITION HAS NO <c>--permissive</c> COERCION.
    /// CONCAT's arguments are "data items or literals" (§2023:15.18.3 AR1) and BASECONVERT's argument-1 "a usage display or national data item
    /// or literal" (§2023:15.12.3 AR1), and TRIM's argument-1 "a data item" (§2023:15.96.3 AR1); a parenthesized item is an arithmetic expression (§2023:8.8.1.1) and a parenthesized boolean item "a boolean
    /// expression enclosed in parentheses" (§2023:8.8.2), neither of them either. The coercion <c>--permissive</c> offers an operand that holds
    /// characters is its image, and an expression has none, so the violation stays an error in the mode that demotes the class rules
    /// (FIND-STRING argument-3, an INTEGER position, reads the expression's value and keeps its coercion:
    /// <see cref="WiseOwl.Cobol.Compiler.Binding.Bound.Rules.IntrinsicArgumentRules.IsCoercible"/>).
    /// </summary>
    [Theory]
    [InlineData("FUNCTION CONCAT((U2) \"A\")")]
    [InlineData("FUNCTION CONCAT(\"A\" (U2))")]
    [InlineData("FUNCTION BASECONVERT((U2) 10 16)")]
    [InlineData("FUNCTION LENGTH((BB))")]
    [InlineData("FUNCTION TRIM((U2))")]
    public void AParenthesizedItemAtACharacterReadingPosition_IsAnErrorEvenUnderPermissive(string call)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4635SHAPE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 U2 PIC 99 VALUE 12.
            01 BB PIC 1(4) VALUE B"1010".
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY {call}
                STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, "pb4635shape.cob");
        File.WriteAllText(srcPath, source);
        var compiled = CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, EditionInfo.Of(2023, true), Path.Combine(TempDir, "pb4635shape.dll"), SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        Assert.False(compiled.Success, $"{call} compiled under --permissive");
        Assert.Contains("COBOL1627", string.Join("\n", compiled.Diagnostics.Errors()));
    }
    /// <summary>
    /// ⛔ A COMPOUND ARITHMETIC EXPRESSION AT A CHARACTER POSITION RUNS UNDER <c>--permissive</c> AS ITS VALUE'S TEXT.
    /// <c>FUNCTION LOWER-CASE (I2 + 1)</c> is refused in every strict mode (class numeric where §2023:15.57.3 AR1 requires a character class,
    /// COBOL1627); <c>--permissive</c> demotes the refusal and coerces. An expression has no characters, so its image is the value's
    /// text, the form a numeric function's returned value has at a character position (DOC-A.1-92): "3" for I2 = 2. It reached the
    /// string-argument visitor's loud arm and died at run time with <c>NotImplementedCobolFeatureException</c>. The negation and the
    /// power are the same shape; the expected text is the value's, computed by hand.
    /// </summary>
    [Fact]
    public void ACompoundArithmeticExpressionAtACharacterPosition_RendersItsValueText()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB4710PERM.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 I2 PIC 9 VALUE 2.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "SUM=" FUNCTION LOWER-CASE(I2 + 1) "|" FUNCTION UPPER-CASE(I2 * 5) "|"
                DISPLAY "NEG=" FUNCTION LOWER-CASE(- I2) "|" FUNCTION LOWER-CASE(I2 ** 3) "|"
                STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, "pb4710perm.cob");
        string dllPath = Path.Combine(TempDir, "pb4710perm.dll");
        File.WriteAllText(srcPath, source);
        var compiled = CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, EditionInfo.Of(2023, true), dllPath, SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        Assert.True(compiled.Success, $"({compiled.Status}):\n  {string.Join("\n  ", compiled.Diagnostics.Errors())}");

        var (ran, stdout, detail) = RunAssembly(dllPath);
        Assert.True(ran, detail);
        Assert.Equal(["SUM=3|10|", "NEG=-2|8|"], stdout.Replace("\r\n", "\n").TrimEnd((char)10).Split((char)10));
    }
}
