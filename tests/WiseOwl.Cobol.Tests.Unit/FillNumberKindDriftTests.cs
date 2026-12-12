// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ <b>WHETHER A FILL SENDS A NUMBER IS DECIDED ONCE, AT BIND</b>. A HIGH-VALUE or LOW-VALUE whose character
/// a PROGRAM COLLATING SEQUENCE makes a digit, and a digit-only <c>ALL "literal"</c>, send a NUMBER to a numeric or
/// numeric-edited MOVE receiver. A binder that classified such a store
/// <c>FigurativeToNumericImage</c> (so <c>MoveBinder.MarkFillImageStorage</c> forced the receiver into image storage) while the
/// code generator re-asked the classifier, re-derived the fill character from the collating sequence and converted instead:
/// the bound tree said fill and the generated code converted. The digit is a fact of the bound figurative
/// (<c>BoundFigurative.AlphanumericDigit</c>, from its one producer <c>ExpressionBinder.FigurativeOperand</c>), the question is
/// one predicate (<c>MoveClassifier.SendsNumber</c>) and the answer one kind (<c>MoveKind.FillNumber</c>). These pin the shape.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class FillNumberKindDriftTests
{
    private static string Code(params string[] path) => StripComments(File.ReadAllText(TestRepo.Src(path)));

    /// <summary>The code generator reads the bound kind of a store: it neither re-derives a figurative's fill character to decide
    /// whether the fill is a number nor re-asks the classifier for the kind of a store the binder already classified. The one
    /// classifier call left is the zero-length-item arm (§2023:14.9.25.4 GR1), whose sender exists only at run time.</summary>
    [Fact]
    public void MoveEmitter_ReadsTheBoundKind_AndNeverReDerivesTheFillDigit()
    {
        string emitter = Code("WiseOwl.Cobol.Lowering", "Verbs", "MoveEmitter.cs");
        string converter = Code("WiseOwl.Cobol.Lowering", "Verbs", "ElementaryMoveConverter.cs");
        Assert.DoesNotMatch(@"\bFillChar\s*\(", emitter);
        Assert.DoesNotMatch(@"\bFillChar\s*\(", converter);
        int kindCalls = Regex.Matches(emitter, @"\bMoveClassifier\s*\.\s*Kind\s*\(").Count;
        Assert.True(kindCalls == 1,
            $"MoveEmitter asks MoveClassifier.Kind {kindCalls} time(s); only the zero-length-item route (§2023:14.9.25.4 GR1) may, "
            + "because every other store carries its kind on BoundMove.Stores (kb/Work PB6322)");
        Assert.Matches(@"\bMoveClassifier\s*\.\s*SendsNumber\s*\(", converter);
    }

    /// <summary>The classifier answers FillNumber through the one predicate, and the binder's storage marking keys on the kind,
    /// so a digit fill never forces its receiver into image storage.</summary>
    [Fact]
    public void MoveClassifier_Kind_AsksSendsNumber_BeforeTheImageFill()
    {
        string src = Code("WiseOwl.Cobol.Compiler", "Binding", "Bound", "MoveClassifier.cs");
        var kind = Regex.Match(src, @"public\s+static\s+MoveKind\s+Kind\s*\([^)]*\)(?<b>.*?)\n    \}", RegexOptions.Singleline);
        Assert.True(kind.Success, "MoveClassifier.Kind is no longer recognizable");
        string body = kind.Groups["b"].Value;
        int fill = body.IndexOf("MoveKind.FillNumber", System.StringComparison.Ordinal);
        int image = body.IndexOf("MoveKind.FigurativeToNumericImage", System.StringComparison.Ordinal);
        Assert.True(fill >= 0 && image > fill,
            "MoveClassifier.Kind must answer MoveKind.FillNumber (through SendsNumber) before the image-fill arm (kb/Work PB6322)");
        Assert.Contains("SendsNumber(source", body);
    }

    /// <summary>A written HIGH-VALUE, LOW-VALUE or QUOTE operand is built by the one producer that records its digit: a
    /// <c>new BoundFigurative('H')</c> anywhere else would carry no digit, and its MOVE would classify as the image fill.</summary>
    [Fact]
    public void OnlyFigurativeOperand_BuildsAHighLowOrQuoteFigurative()
    {
        var bad = new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => Regex.IsMatch(StripComments(File.ReadAllText(f)), @"new\s+BoundFigurative\s*\(\s*'[HLQ]'"))
            .Select(Path.GetFileName)
            .ToList();
        Assert.True(bad.Count == 0,
            $"these files build a HIGH-VALUE, LOW-VALUE or QUOTE figurative without ExpressionBinder.FigurativeOperand: {string.Join(", ", bad)}");
    }

    /// <summary>Comment-stripped source, so a mechanism DISCUSSED in prose is never mistaken for one performed in code.</summary>
    private static string StripComments(string src) =>
        Regex.Replace(Regex.Replace(src, @"/\*.*?\*/", "", RegexOptions.Singleline), @"//[^\n]*", "");
}
