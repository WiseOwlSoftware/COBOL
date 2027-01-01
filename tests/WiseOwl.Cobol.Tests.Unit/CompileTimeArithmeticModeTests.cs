// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The compile-time arithmetic MODE is the edition's: 2002 PRESCRIBES standard arithmetic
/// (§2002:7.2.5.2 GR1), a 32-digit standard intermediate data item whose every result is TRUNCATED to 32 significant
/// digits (§2002:8.8.1.3.2, §2002:8.8.1.3.4, §2002:8.8.1.3.5) in the range 10^-999 through 10^1000 - 10^968
/// (§2002:8.8.1.3.1.1); 2014 says "as if ARITHMETIC IS STANDARD-DECIMAL were in effect at compile time"
/// (§2014:7.3.5.2 GR1), the SDIDI decimal engine (34 digits, §2014:8.8.1.5) with the standard-decimal default intermediate
/// rounding NEAREST-AWAY-FROM-ZERO (§2014:11.9.9.2 GR4a), and holds each result to the 2002 range (§2014:7.3.5.1 SR1c); from 2023 the mode is the documented
/// System.Decimal one (§2023:7.3.6.3 GR2; docs/CONFORMANCE.md DOC-A.1-29). Every expected value below is derived from
/// those rules by hand, then §2023:7.3.6.3 GR3 (truncate the final result to its integer part), never read off the
/// compiler.
/// </summary>
public sealed class CompileTimeArithmeticModeTests
{
    private static (CompileTimeExpressionEvaluator.CtNumber? Result, CompileTimeExpressionEvaluatorTests.CollectingDiag Diag)
        Eval(string text, int edition, Acceptance acceptance = Acceptance.Default) =>
        CompileTimeExpressionEvaluatorTests.Eval(text, edition: edition, acceptance: acceptance);

    /// <summary>The ONE selection, read through the ONE per-edition behaviour register.</summary>
    [Theory]
    [InlineData(2002, false, false)]
    [InlineData(2014, false, true)]
    [InlineData(2023, true, true)]
    public void Selection_IsTheEditionsMode(int edition, bool implementorDefined, bool standardDecimal)
    {
        Assert.Equal(implementorDefined,
            DialectBehaviors.IsActive(DialectBehavior.CompileTimeArithmeticImplementorDefined, edition));
        Assert.Equal(standardDecimal,
            DialectBehaviors.IsActive(DialectBehavior.CompileTimeArithmeticIsStandardDecimal, edition));
        Assert.Same(implementorDefined ? CompileTimeArithmetic.SystemDecimal
                : standardDecimal ? CompileTimeArithmetic.StandardDecimal : CompileTimeArithmetic.Standard2002,
            CompileTimeArithmetic.For(EditionInfo.Of(edition)));
    }

    /// <summary>Expressions whose value DIFFERS between the two modes, each derived from its mode's rule:
    /// <list type="bullet">
    /// <item><c>9999999999999999999999999999 * 10</c> — the exact product 99999999999999999999999999990 has 29
    /// digits: within the SDIDI's 34 (2002/2014), beyond System.Decimal's 7.9E28 (2023: refused, SR2).</item>
    /// <item><c>0.0000000000000000000000000015 / 2 * 10000000000000000000000000000</c> — 1.5E-27 / 2 = 7.5E-28 is
    /// exact in the SDIDI, ×1E28 = 7.5, GR3 → 7; System.Decimal holds 28 places, so 7.5E-28 is a tie that rounds
    /// to the even digit, 8E-28, ×1E28 = 8.</item>
    /// <item><c>.000000000000000000000000000006 * 1000000000000000 * 1000000000000000</c> — 6E-30 × 1E15 × 1E15 = 6 in the SDIDI; System.Decimal's
    /// 28 places round the operand itself to 0 as it enters the expression.</item>
    /// </list></summary>
    [Theory]
    [InlineData("9999999999999999999999999999 * 10", 2002, "99999999999999999999999999990")]
    [InlineData("9999999999999999999999999999 * 10", 2014, "99999999999999999999999999990")]
    [InlineData("9999999999999999999999999999 * 10", 2023, null)]
    [InlineData("0.0000000000000000000000000015 / 2 * 10000000000000000000000000000", 2002, "7")]
    [InlineData("0.0000000000000000000000000015 / 2 * 10000000000000000000000000000", 2014, "7")]
    [InlineData("0.0000000000000000000000000015 / 2 * 10000000000000000000000000000", 2023, "8")]
    [InlineData(".000000000000000000000000000006 * 1000000000000000 * 1000000000000000", 2002, "6")]
    [InlineData(".000000000000000000000000000006 * 1000000000000000 * 1000000000000000", 2014, "6")]
    [InlineData(".000000000000000000000000000006 * 1000000000000000 * 1000000000000000", 2023, "0")]
    public void ModeDependentValues_FollowTheEditionsMode(string expr, int edition, string? expected)
    {
        var (r, diag) = Eval(expr, edition);
        if (expected is null)
        {
            Assert.Null(r);
            Assert.Contains(diag.Reports, x => x.Code == CtDiagCode.ArithmeticRule
                                               && x.Message.Contains(".NET decimal evaluation range", StringComparison.Ordinal)
                                               && x.Message.Contains("SR2", StringComparison.Ordinal));
            return;
        }
        Assert.Empty(diag.Reports);
        Assert.Equal(expected, r!.Value.Literal);
        Assert.True(r.Value.IsInteger);
    }

    /// <summary>Expressions every mode agrees on. 1/3 = 0.333…3 (32 digits truncated; 34 rounded) x3 = 0.999…9 → 0;
    /// -7/2 = -3.5 exactly → -3.</summary>
    [Theory]
    [InlineData("1 / 3 * 3", "0")]
    [InlineData("-7 / 2", "-3")]
    public void ModeIndependentValues_AgreeAtEveryEdition(string expr, string expected)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var (r, diag) = Eval(expr, edition);
            Assert.Empty(diag.Reports);
            Assert.Equal(expected, r!.Value.Literal);
        }
    }

    /// <summary>Division TRUNCATES to 32 digits at 2002 (§2002:8.8.1.3.5) and ROUNDS to 34 from 2014. 2/3 = 0.66…6 (32 sixes)
    /// x3 = 1.99…98 (33 digits) → 1.99…9 (32 digits) → 1 at 2002; 0.66…67 (34 digits) x3 = 2.000…01 → 2.000…0 → 2 at 2014 and
    /// 2023. 100/7 = 14.28…14 (32 digits) x7 = 99.99…98 → 99 at 2002; 14.28…1429 x7 = 100.000…03 → 100 later.</summary>
    [Theory]
    [InlineData("2 / 3 * 3", 2002, "1")]
    [InlineData("2 / 3 * 3", 2014, "2")]
    [InlineData("2 / 3 * 3", 2023, "2")]
    [InlineData("100 / 7 * 7", 2002, "99")]
    [InlineData("100 / 7 * 7", 2014, "100")]
    [InlineData("100 / 7 * 7", 2023, "100")]
    public void Division_TruncatesAt2002AndRoundsAfter(string expr, int edition, string expected)
    {
        var (r, diag) = Eval(expr, edition);
        Assert.Empty(diag.Reports);
        Assert.Equal(expected, r!.Value.Literal);
    }

    /// <summary>§2002:8.8.1.3.2 / §2002:8.8.1.3.4: each result is cut to 32 digits, so a value one digit past them is lost.
    /// 10^30 x 100 + 9 = 10^32 + 9 has 33 digits, truncated to 10^32; less 10^32 is 0 at 2002 where the
    /// 34-digit engines keep the 9 (the repro).</summary>
    [Theory]
    [InlineData(2002, "0")]
    [InlineData(2014, "9")]
    public void SumPastThirtyTwoDigits_IsTruncatedAt2002(int edition, string expected)
    {
        var (r, diag) = Eval("1000000000000000000000000000000 * 100 + 9 - 1000000000000000000000000000000 * 100", edition);
        Assert.Empty(diag.Reports);
        Assert.Equal(expected, r!.Value.Literal);
    }

    /// <summary>A difference that borrows past the 32nd digit is still TRUNCATED toward zero (§2002:8.8.1.3.3 via §2002:8.8.1.3.2):
    /// 10^30 x 10^30 - 1 is 60 nines exactly, cut to 32 nines, and 32 nines x 10^28 / 10^30 has the integer part 30 nines. A
    /// rounding engine, or a truncation that forgot the borrow, reaches 10^60 and 10^30 (31 digits), as 2014's 34-digit
    /// away-from-zero engine does.</summary>
    [Theory]
    [InlineData(2002, "999999999999999999999999999999")]
    [InlineData(2014, "1000000000000000000000000000000")]
    public void DifferenceBorrowingPastThirtyTwoDigits_IsTruncatedTowardZero(int edition, string expected)
    {
        const string e = "(1000000000000000000000000000000 * 1000000000000000000000000000000 - 1) / 1000000000000000000000000000000";
        var (r, diag) = Eval(e, edition);
        Assert.Empty(diag.Reports);
        Assert.Equal(expected, r!.Value.Literal);
    }

    /// <summary>The standard-decimal default intermediate rounding is NEAREST-AWAY-FROM-ZERO (§2023:11.9.11.2 GR3a),
    /// observed at a TIE. 1000000000000000000000000000001 x 10005 = 10005000000000000000000000000010005 exactly -
    /// 35 digits, so the 34-digit SDIDI drops a final 5 with nothing after it: away from zero keeps
    /// …0010010, nearest-even would keep …0010000. Subtracting the exact 10^30 x 10005 exposes the choice:
    /// 10010 (away) where nearest-even gives 10000. At 2002 the 35-digit product is truncated to 32 digits, dropping
    /// "005": 10000 (§2002:8.8.1.3.4). (At 2023 the 31-digit operand is outside System.Decimal.)</summary>
    [Theory]
    [InlineData(2002, "10000")]
    [InlineData(2014, "10010")]
    public void IntermediateRounding_IsTruncationAt2002AndAwayFromZeroAfter(int edition, string expected)
    {
        const string expr = "1000000000000000000000000000001 * 10005 - 1000000000000000000000000000000 * 10005";
        var (r, diag) = Eval(expr, edition);
        Assert.Empty(diag.Reports);
        Assert.Equal(expected, r!.Value.Literal);
    }

    /// <summary>§2002:8.8.1.3.1.1: the magnitude is at most 10^1000 - 10^968, and "Underflow is treated as a SIZE ERROR and is
    /// not rounded to zero" (§2002:8.8.1.3.1 GR2). Thirty-three 31-digit factors give about 10^1023: refused with the
    /// 2002 range named; thirty-one give about 10^961 and stay in range. Thirty-three divisors give about 10^-1023.</summary>
    [Theory]
    [InlineData(33, '*', false)]
    [InlineData(31, '*', true)]
    [InlineData(33, '/', false)]
    [InlineData(31, '/', true)]
    public void Range_At2002_IsTen999Through10To1000(int operands, char op, bool inRange)
    {
        const string Nines = "9999999999999999999999999999999";
        string expr = op == '*' ? string.Join(" * ", Enumerable.Repeat(Nines, operands))
            : "1 " + string.Concat(Enumerable.Repeat(" / " + Nines, operands));
        var (r, diag) = Eval(expr, 2002);
        bool rangeRefused = diag.Reports.Any(x => x.Message.Contains("10^1000 - 10^968", StringComparison.Ordinal));
        Assert.Equal(!inRange, rangeRefused);
        if (rangeRefused)
        {
            Assert.Null(r);
            Assert.Contains(diag.Reports, x => x.Code == CtDiagCode.ArithmeticRule
                                               && x.Message.Contains("§2002:8.8.1.3.1.1", StringComparison.Ordinal));
        }
    }

    /// <summary>⛔ BOTH EDGES OF THE RANGE, AT BOTH EDITIONS THAT HAVE IT: zero, or a magnitude 10^-999 through 10^1000 - 10^968
    /// (§2002:8.8.1.3.1.1, §2014:8.8.1.3.1.1), asked of "the value of the standard intermediate data item after each operation"
    /// (§2002:7.2.5.1 SR1c, §2014:7.3.5.1 SR1c). 10^1000 - 10^968 is 32 nines and 968 zeros. 33 nines and 967 zeros lie above it: at 2002
    /// the result is first truncated to 32 digits and is the bound; at 2014 it keeps 34 digits and is refused. Each expression is
    /// multiplied by 0 at the end, so only the range can refuse it.</summary>
    [Theory]
    [InlineData("32 nines", 968, true, true)]
    [InlineData("33 nines", 967, true, false)]
    [InlineData("1", 999, true, true)]
    [InlineData("1", 1000, false, false)]
    [InlineData("1", 6144, false, false)]
    [InlineData("1", 6145, false, false)]
    [InlineData("1", -999, true, true)]
    [InlineData("5", -1000, false, false)]
    [InlineData("1", -6176, false, false)]
    [InlineData("1", -6177, false, false)]
    public void RangeEdges_AreThoseOf88131AtBothEditions(string significand, int exponent, bool legalAt2002, bool legalAt2014)
    {
        const string Ten30 = "1000000000000000000000000000000", Nines31 = "9999999999999999999999999999999";
        string text = significand switch
        {
            "32 nines" => $"({Nines31} * 10 + 9)",
            "33 nines" => $"({Nines31} * 100 + 99)",
            _ => significand,
        };
        string op = exponent < 0 ? " / " : " * ";
        int left = Math.Abs(exponent);
        for (; left >= 30; left -= 30) text += op + Ten30;
        if (left > 0) text += op + "1" + new string('0', left);
        foreach (var (edition, legal, clause) in new[] { (2002, legalAt2002, "§2002:8.8.1.3.1.1"), (2014, legalAt2014, "§2014:8.8.1.3.1.1") })
            foreach (string sign in new[] { "", "-1 * " })
            {
                var (r, diag) = Eval("0 * (" + sign + text + ")", edition);
                if (legal)
                {
                    Assert.Empty(diag.Reports);
                    Assert.Equal("0", r!.Value.Literal);
                    continue;
                }
                Assert.Null(r);
                var report = Assert.Single(diag.Reports);
                Assert.Equal(CtDiagCode.ArithmeticRule, report.Code);
                Assert.Contains("10^1000 - 10^968", report.Message, StringComparison.Ordinal);
                Assert.Contains(clause, report.Message, StringComparison.Ordinal);
            }
    }

    /// <summary>§2023:7.3.6.3 GR3 makes the final result "an integer numeric literal", and a fixed-point numeric literal
    /// has at most 31 digits (§2023:8.3.3.3.2). Standard arithmetic's 34-digit intermediates can carry a product no
    /// literal can spell — two 31-digit operands give about 1E62 — so the result is refused LOUDLY, never stored as a
    /// 62-digit "literal". At 2023 the same operands never enter System.Decimal's range (SR2).</summary>
    [Fact]
    public void FinalResult_BeyondTheLiteralCapacity_IsRefused()
    {
        const string expr = "9999999999999999999999999999999 * 9999999999999999999999999999999";
        var (r, diag) = Eval(expr, 2002);
        Assert.Null(r);
        Assert.Contains(diag.Reports, x => x.Code == CtDiagCode.ArithmeticRule
                                           && x.Message.Contains("62 digits", StringComparison.Ordinal)
                                           && x.Message.Contains("§2002:7.2.5.2 GR2", StringComparison.Ordinal)
                                           && x.Message.Contains("§2002:8.3.1.2.2.1", StringComparison.Ordinal));

        var (r23, diag23) = Eval(expr, 2023);
        Assert.Null(r23);
        Assert.Contains(diag23.Reports, x => x.Message.Contains("SR2", StringComparison.Ordinal)
                                             && !x.Message.Contains("SR1b", StringComparison.Ordinal));
    }

    /// <summary>The capacity's own edge: a 31-digit final result IS a valid integer literal and is kept (the refusal
    /// above starts at 32, where the limit is enforced; <see cref="RelaxedRules.MoreThan31Digits"/> keeps every digit otherwise).</summary>
    [Fact]
    public void FinalResult_AtTheLiteralCapacity_IsKept()
    {
        var (r, diag) = Eval("9999999999999999999999999999999 + 0", 2002);
        Assert.Empty(diag.Reports);
        Assert.Equal("9999999999999999999999999999999", r!.Value.Literal);

        var (r32, diag32) = Eval("9999999999999999999999999999999 + 1", 2002, Acceptance.Strict);   // 10^31: 32 digits
        Assert.Null(r32);
        Assert.Contains(diag32.Reports, x => x.Message.Contains("32 digits", StringComparison.Ordinal));
        Assert.Equal("10000000000000000000000000000000", Eval("9999999999999999999999999999999 + 1", 2002).Result!.Value.Literal);
    }

    /// <summary>A SINGLE numeric literal is a literal, not an arithmetic expression (§2023:7.3.11.4 GR5), so no arithmetic
    /// mode bounds it: a legal 30-digit fixed-point literal (§2023:8.3.3.3.2 allows 31) keeps its value at 2023 too: the
    /// "exceeding the .NET decimal evaluation range" refusal belongs to an arithmetic mode that never applies to it.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void SoleLiteral_IsNotBoundByTheArithmeticMode(int edition)
    {
        var (r, diag) = Eval("123456789012345678901234567890", edition);
        Assert.Empty(diag.Reports);
        Assert.Equal("123456789012345678901234567890", r!.Value.Literal);
    }

    /// <summary>An operand the mode cannot hold is the §2023:7.3.6.2 SR2 limit, reported as SR2 — not as an SR1 b)
    /// "shall be fixed-point numeric literals" violation it is not (the operand IS a fixed-point literal).</summary>
    [Fact]
    public void OperandBeyondTheModesRange_IsReportedAsSr2()
    {
        var (r, diag) = Eval("123456789012345678901234567890 + 1", 2023);
        Assert.Null(r);
        Assert.Contains(diag.Reports, x => x.Message.Contains("SR2", StringComparison.Ordinal)
                                           && !x.Message.Contains("SR1b", StringComparison.Ordinal));

        var (r02, diag02) = Eval("123456789012345678901234567890 + 1", 2002);
        Assert.Empty(diag02.Reports);
        Assert.Equal("123456789012345678901234567891", r02!.Value.Literal);
    }

    /// <summary>An operand literal past the §2023:8.3.3.3.2 digit capacity has no value, in every mode, and the evaluator
    /// reports nothing: the literal screen reports the literal where it is written (<c>RefusedOperandSecondMessageTests</c>).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void OperandLiteral_BeyondTheLiteralCapacity_HasNoValue(int edition)
    {
        var (r, diag) = Eval("12345678901234567890123456789012 + 1", edition, Acceptance.Strict);
        Assert.Null(r);
        Assert.Empty(diag.Reports);
    }

    /// <summary>A literal's carrier value is exact at every length an edition admits — 31 digits fixed-point (§2023:8.3.3.3.2), 36 in a
    /// floating-point significand (§2023:8.3.3.3.3 SR2) — so two literals that differ in the last digit order by it, and one value written
    /// in both notations is equal (§2023:8.3.3.3.3 GR5: the significand times ten to the exponent).</summary>
    [Theory]
    [InlineData("1234567890123456789012345678901", "1234567890123456789012345678902", -1)]
    [InlineData(".1234567890123456789012345678901", ".1234567890123456789012345678902", -1)]
    [InlineData("-.1234567890123456789012345678901", "-.1234567890123456789012345678902", 1)]
    [InlineData(".0000000000000000000000000000001", "0", 1)]
    [InlineData("1.00000000000000000000000000000000001E1", "1.00000000000000000000000000000000002E1", -1)]
    [InlineData("9.99999999999999999999999999999999999E-1", "1", -1)]
    [InlineData("5.0E1", "50", 0)]
    [InlineData("1.0E-31", ".0000000000000000000000000000001", 0)]
    [InlineData("0.0E0", "0", 0)]
    public void CarrierValueOfALiteral_IsExact(string left, string right, int order)
    {
        Assert.True(CtNumeric.TryParseLiteral(left, out var a));
        Assert.True(CtNumeric.TryParseLiteral(right, out var b));
        Assert.Equal(order, Math.Sign(CobolDec.Compare(a, b)));
    }

    /// <summary>Numeric value equality is by VALUE (§2023:7.3.11.3 SR2 redefinition / §2023:7.3.8 relation), so two carrier
    /// spellings of one value — 1 and 1.0 — are equal and hash alike.</summary>
    [Fact]
    public void CarrierEquality_IsByValue()
    {
        Assert.True(CtNumeric.TryParseLiteral("1", out var one));
        Assert.True(CtNumeric.TryParseLiteral("1.0", out var onePointZero));
        var a = CtValue.Numeric(one, "1");
        var b = CtValue.Numeric(onePointZero, "1.0");
        Assert.Equal(a, b);
        Assert.True(a.RelationalEquals(b));
        Assert.Equal(a.GetHashCode(), b.GetHashCode());
        Assert.NotEqual(a, CtValue.Numeric(new CobolDec(2, 0), "2"));
    }
}
