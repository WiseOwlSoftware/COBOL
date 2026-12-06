// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ <b>ISO §2023:14.9.25.4 GR4 IS ONE RULE OVER BOTH OPERANDS, AND ONE CODEC IN BOTH DIRECTIONS</b> (kb/Work PB430).
/// The two defects this pins had the same shape — a question answered in two places, and the two answers drifted:
/// the elementary-vs-group decision was asked structurally on the receiving side and through
/// <c>IsGroupPlace</c> on the sending side (so a level-66 THROUGH alias was a group SENDER and an elementary
/// RECEIVER), and the sender's image was taken from the representation codec in the group-sender arm and from
/// the operand TEXT in the group-receiver arm (so a COMP-3 item deposited BCD bytes one way and DISPLAY digits
/// the other). Neither is a shape a behavioural test can hold on its own: the wrong answer is silent, legal
/// source produces it, and the next arm added to either switch would inherit it. These assert the SHAPE
/// (feedback_two_arm_dispatch; CLAUDE.md rule 5 — pair the structure with a drift test).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class Gr4GroupDecisionDriftTests
{
    private static string Classifier() => StripComments(File.ReadAllText(
        TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Bound", "MoveClassifier.cs")));

    private static string MoveEmitter() => StripComments(File.ReadAllText(
        TestRepo.Src("WiseOwl.Cobol.Backend.CSharp", "Verbs", "MoveEmitter.cs")));

    /// <summary>The RECEIVING half of GR4's test goes through the SAME predicate the sending half does. A second
    /// spelling of the structural test is the defect: §2023:13.18.45.4 GR2 and §2023:13.18.29.4 GR1b/GR2b both make the
    /// answer non-structural, and a re-spelling sees neither.</summary>
    [Fact]
    public void MoveClassifier_ReceivingHalfOfGr4_AsksIsGroupPlace_NotAReSpelling()
    {
        string src = Classifier();
        var kind = Regex.Match(src, @"public\s+static\s+MoveKind\s+Kind\s*\([^)]*\)(?<b>.*?)\n    \}",
            RegexOptions.Singleline);
        Assert.True(kind.Success, "MoveClassifier.Kind is no longer recognizable");
        Assert.Contains("IsGroupPlace(target)", kind.Groups["b"].Value);
        Assert.DoesNotMatch(@"target\s*\.\s*Item\s*\.\s*IsGroup\b", kind.Groups["b"].Value);
    }

    /// <summary>THE ONE PLACE the §2023:14.9.25.4 GR4 group designation is decided — so a shape the standard
    /// DESIGNATES a group item (a RENAMES … THROUGH alias, §2023:13.18.45.4 GR2) is one everywhere or nowhere.</summary>
    [Fact]
    public void MoveClassifier_IsGroupPlace_IsTheOnlySiteThatNamesRenamesPlace()
    {
        string src = Classifier();
        int mentions = Regex.Matches(src, @"\bRenamesPlace\b").Count;
        Assert.True(mentions == 1,
            $"MoveClassifier names RenamesPlace {mentions} time(s); IsGroupPlace is the ONE site that decides "
            + "the §2023:14.9.25.4 GR4 group designation, and a second test of the place kind is how the sending and "
            + "receiving halves came to disagree (kb/Work PB430)");
    }

    /// <summary>BOTH arms of the group move read the sender through the ONE representation codec. Reaching for
    /// <c>OperandText.AsString</c> in either of them re-introduces the conversion GR4 forbids for whichever arm
    /// made the slip — and it is silent, because for a DISPLAY sender the two readers agree.</summary>
    [Theory]
    [InlineData("EmitGroupMove")]
    [InlineData("EmitGroupToElementaryMove")]
    public void MoveEmitter_GroupArms_ReadTheSenderThroughTheOneRepresentationCodec(string method)
    {
        string src = MoveEmitter();
        var body = Regex.Match(src, @"private\s+(?:void|bool|string)\s+" + method + @"\s*\([^)]*\)(?<b>.*?)\n    \}",
            RegexOptions.Singleline);
        Assert.True(body.Success, $"MoveEmitter.{method} is no longer recognizable");
        Assert.Contains("OperandText.NonElementaryMoveSender", body.Groups["b"].Value);
        Assert.DoesNotContain("OperandText.AsString", body.Groups["b"].Value);
    }

    private static string Src(params string[] path) => StripComments(File.ReadAllText(TestRepo.Src(path)));

    /// <summary>⛔ A SENDER WHOSE USAGE HAS A REPRESENTATION OF ITS OWN SENDS THAT REPRESENTATION, NEVER ITS OPERAND TEXT
    /// (kb/Work PB3562). <c>NonElementaryMoveSender</c>'s non-field arm answers by the sender's usage, read through the one
    /// static-usage reader: national through <c>NatBytes</c> (UTF-16BE pairs), bit through <c>BitsPackAll</c> (packed bits) - the two usages whose storage image
    /// is not the '0'/'1' or one-character-a-position text <c>AsString</c> renders. A literal or function value that took the
    /// bare <c>AsString</c> arm deposited that text into a group (`MOVE FUNCTION BOOLEAN-OF-INTEGER(255 8) TO G` stored
    /// 00110001), and the failure is silent for every DISPLAY-form sender, where the two readers agree.</summary>
    [Fact]
    public void NonElementaryMoveSender_NationalAndBooleanValues_SendTheirRepresentation()
    {
        string src = Src("WiseOwl.Cobol.Backend.CSharp", "Emit", "OperandText.cs");
        var body = Regex.Match(src, @"public\s+static\s+string\s+NonElementaryMoveSender\s*\([^)]*\)(?<b>.*?)\n    \};",
            RegexOptions.Singleline);
        Assert.True(body.Success, "OperandText.NonElementaryMoveSender is no longer recognizable");
        // The usage-keyed codec (StaticUsageOf -> NatBytes / BitsPackAll) is OperandText.RepresentationOfText, which this arm
        // reads and GroupMoveSenderChannelDriftTests pins (kb/Work PB3587).
        Assert.Matches(@"_\s*=>\s*RepresentationOfText\(op,", body.Groups["b"].Value);
        var codec = Regex.Match(src, @"private\s+static\s+string\s+RepresentationOfText\s*\([^)]*\)(?<b>.*?)\n    \};",
            RegexOptions.Singleline);
        Assert.True(codec.Success, "OperandText.RepresentationOfText is no longer recognizable");
        Assert.Contains("IntrinsicArgumentRules.StaticUsageOf(op)", codec.Groups["b"].Value);
        Assert.Matches(@"Usage\.National\s*=>\s*RuntimeApi\.NatBytes\(", codec.Groups["b"].Value);
        Assert.Matches(@"Usage\.Bit\s*=>\s*RuntimeApi\.BitsPackAll\(", codec.Groups["b"].Value);
    }

    /// <summary>The temporary that stands for a boolean function's returned value has usage BIT (ISO §2023:15.13.4 RV1, §2023:15.2 GR2),
    /// so the storage image of a MOVE's sender (<c>OperandText.AsStorageImage</c>) is its packed bits (kb/Work PB3562).
    /// <c>CharacterUsage</c> answered DISPLAY for it, and the group move copied the carrier text.</summary>
    [Fact]
    public void SendingValueTemp_BooleanFunctionResult_HasUsageBit()
    {
        string src = Src("WiseOwl.Cobol.Compiler", "Binding", "Procedure", "SendingValueTemp.cs");
        var body = Regex.Match(src, @"private\s+static\s+Usage\s+CharacterUsage\s*\([^)]*\)(?<b>.*?)\n    \};",
            RegexOptions.Singleline);
        Assert.True(body.Success, "SendingValueTemp.CharacterUsage is no longer recognizable");
        Assert.Matches(@"PicCategory\.Boolean\s*=>\s*Usage\.Bit", body.Groups["b"].Value);
        Assert.Matches(@"PicCategory\.National\s*=>\s*Usage\.National", body.Groups["b"].Value);
    }

    /// <summary>The CALL and INVOKE boundaries into a KNOWN plain-group formal are the same unconverted move (kb/Work PB3562),
    /// so they read the sender through the one codec, <c>NonElementaryMoveSender</c>, not <c>AsString</c> /
    /// <c>CallContentRead</c> alone.</summary>
    [Theory]
    [InlineData("Verbs", "CallEmitter.cs", "GroupFormal(a)")]
    [InlineData("Verbs", "OoEmitter.cs", "a.Formal.IsPlainGroup")]
    public void GroupFormalCrossings_ReadTheSenderThroughTheOneRepresentationCodec(string dir, string file, string guard)
    {
        string src = Src("WiseOwl.Cobol.Backend.CSharp", dir, file);
        Assert.Contains(guard, src);
        Assert.Contains("OperandText.CarrierDiffersFromStorage", src);
        Assert.Contains("OperandText.NonElementaryMoveSender", src);
    }

    /// <summary>Comment-stripped source, so a mechanism DISCUSSED in prose (these files discuss this one at
    /// length) is never mistaken for one performed in code.</summary>
    private static string StripComments(string src) =>
        Regex.Replace(Regex.Replace(src, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
}
