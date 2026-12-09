// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A WORD THAT STANDS FOR A LITERAL IS RESOLVED IN ONE PLACE (kb/Work PB1544). A constant-name ("as if literal-1 …
/// were written where constant-name-1 is written", ISO §2023:13.10.4 GR1) and a symbolic-character ("defines a figurative
/// constant", §2023:12.3.7.4 GR11a) both stand where a format specifies a literal, and every procedure-division position
/// asks <c>ExpressionBinder.LiteralAliasOf</c> for them. The chain used to be written separately in six binders, and the
/// positions that lacked a half refused conforming source: CALL Format 2's BY CONTENT and BY VALUE literal-2 and INVOKE
/// had no symbolic-character arm (COBOL1639 "not defined"), and BY CONTENT of an alphanumeric constant-name drew the
/// arithmetic refusal COBOL0844. So no procedure binder reads the constant table or the symbolic-character table
/// itself; the next literal position calls the one resolution and gets both kinds.
/// </summary>
public sealed class LiteralAliasResolutionDriftTests
{
    private static string Procedure(params string[] path) =>
        TestRepo.Src(["WiseOwl.Cobol.Compiler", "Binding", "Procedure", .. path]);

    /// <summary>A read of either table: the constant-name through the symbol table's one lookup (<c>Identify</c> with
    /// <c>NameClasses.Constant</c>, since listing step 6b slice 3, kb/Work PB5932) or a bare constant reader, and the
    /// symbolic-character readers.</summary>
    private const string ConstantOrSymbolicRead = @"\.(ConstantOf|NamesSymbolic|SymbolicOf)\(|\bNameClasses\.Constant\b";

    [Fact]
    public void NoProcedureBinder_ReadsTheAliasTables_OutsideTheOneResolution()
    {
        string home = Procedure("ExpressionBinder.cs");
        var elsewhere = Directory.EnumerateFiles(Procedure(), "*.cs", SearchOption.AllDirectories)
            .Where(f => f != home && Regex.IsMatch(File.ReadAllText(f), ConstantOrSymbolicRead))
            .Select(Path.GetFileName).ToList();
        Assert.True(elsewhere.Count == 0,
            "a procedure binder reads the constant-name or symbolic-character table itself (" + string.Join(", ", elsewhere)
            + "): ask ExpressionBinder.LiteralAliasOf, the one resolution of a literal-alias word (kb/Work PB1544)");

        string src = File.ReadAllText(home);
        // The resolution reads each table once per spelling of the word: the data-reference overload and the bare-word
        // overload (a `literal | cobolWord` position, kb/Work PB780). The one other read is FigurativeOperand's Format 7
        // `ALL symbolic-character-1`, whose operand is a cobolWord the grammar already placed in a figurative constant.
        // The data-reference overload reads the constant through DataBinder.ConstantOfIdentifierPosition, which counts it with the data items
        // of its spelling (kb/Work PB5301): a bare reference to a name a constant-name and a data item share is not unique.
        Assert.Single(Regex.Matches(src, @"\.ConstantOfIdentifierPosition\("));
        Assert.Empty(Regex.Matches(src, @"\.ConstantOf\("));
        Assert.Single(Regex.Matches(src, @"\bNameClasses\.Constant\b"));
        Assert.Equal(3, Regex.Matches(src, @"\.SymbolicOf\(").Count);
        int wordResolution = src.IndexOf("internal LiteralAlias? LiteralAliasOf(Core.CobolWordContext word) =>", StringComparison.Ordinal);
        Assert.True(wordResolution >= 0, "ExpressionBinder.LiteralAliasOf(CobolWordContext) is gone");
        string wordBody = src[wordResolution..src.IndexOf(';', wordResolution)];
        Assert.Contains("ctx.Symbols.Identify(word, NameClasses.Constant, report: true)", wordBody);
        Assert.Contains("ctx.Data.SpecialNames.SymbolicOf(word)", wordBody);
        int resolution = src.IndexOf("internal LiteralAlias? LiteralAliasOf(Core.DataReferenceContext dref) =>", StringComparison.Ordinal);
        Assert.True(resolution >= 0, "ExpressionBinder.LiteralAliasOf is gone");
        string body = src[resolution..src.IndexOf(';', resolution)];
        Assert.Contains("ctx.Data.ConstantOfIdentifierPosition(dref)", body);
        Assert.Contains("ctx.Data.SpecialNames.SymbolicOf(dref)", body);
    }
}
