// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SOLE OPERAND'S SHAPE IS READ BY ONE REDUCTION, AND EVERY POSITION THAT TELLS ONE APART SWITCHES ON IT.
/// §2023:14.9.4.4 GR8 regards a CALL argument as an identifier or a literal only when it "consists merely of a single
/// identifier or literal", and the relation and EVALUATE operand, the SET sender and the INVOKE argument ask the same
/// question of an <c>arithmeticExpression</c>. <c>SoleOperand.Shape</c> answers it as the closed <c>SoleShape</c>
/// (function, OO identifier, data reference, numeric literal, compound), so a new sole identifier format is added once
/// and each consumer's exhaustive switch names it (kb/Work PB6316: each consumer kept a ladder of probes with its own set
/// of arms).
/// <para>This pins the wiring: each consumer asks <c>SoleOperand.Shape</c> and none re-asks the shape probes the
/// reduction is made of. It cannot see a consumer that asks the reduction and ignores an arm; the exhaustive switch does
/// that (CS8509), and the goldens of each verb cover the behaviour.</para>
/// </summary>
public sealed class SoleShapeDriftTests
{
    private static string Source(string file) => StripComments(File.ReadAllText(
        TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Procedure", "Verbs", file)));

    /// <summary>Drop line and block comments so a rule NAMED in prose is never mistaken for a rule APPLIED in code.</summary>
    private static string StripComments(string s) =>
        Regex.Replace(Regex.Replace(s, @"/\*.*?\*/", " ", RegexOptions.Singleline), @"//[^\n]*", " ");

    /// <summary>The text of the member whose declaration <paramref name="signature"/> matches, up to the next member
    /// declared at the same indentation (or, for a local function, the close of its switch expression).</summary>
    private static string Member(string code, string signature, string end)
    {
        var start = Regex.Match(code, signature);
        Assert.True(start.Success, $"the consumer '{signature}' is not declared any more; re-pin this test to its new home");
        var stop = Regex.Match(code[(start.Index + start.Length)..], end);
        return stop.Success ? code.Substring(start.Index, start.Length + stop.Index) : code[start.Index..];
    }

    private const string NextMember = @"\n    (?:public|internal|private|static)\b";

    public static TheoryData<string, string, string> Consumers => new()
    {
        { "CallBinder.cs", @"BoundOperand ExpressionOperand\(", @"\n\s*\};" },
        { "RelationConditionBinder.cs", @"internal BoundOperand ComparisonOperandOf\(", NextMember },
        { "SetSender.cs", @"public SetSender Classify\(", NextMember },
        { "OoBinder.cs", @"private BoundInvokeArg\? OoBindInvocationArg\(", NextMember },
    };

    [Theory]
    [MemberData(nameof(Consumers))]
    public void EverySoleOperandConsumer_SwitchesOnTheOneReduction(string file, string signature, string end)
    {
        string body = Member(Source(file), signature, end);
        Assert.True(Regex.IsMatch(body, @"\bSoleOperand\.Shape\s*\("),
            $"{file} ({signature}) tells a sole operand apart but does not ask SoleOperand.Shape (§2023:14.9.4.4 GR8; kb/Work PB6316).");
        foreach (var probe in new[] { "FunctionCall", "OoIdentifier", "PredefinedObject", "NumericLiteralOrZero", "DataRef" })
            Assert.False(Regex.IsMatch(body, $@"\bSoleOperand\.{probe}\s*\("),
                $"{file} ({signature}) re-asks SoleOperand.{probe} beside the one reduction: its arm belongs in the switch on "
                + "SoleOperand.Shape, or the consumer keeps a ladder with its own set of arms again (kb/Work PB6316).");
    }
}
