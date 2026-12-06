// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY OPERAND YIELDS TO THE NEXT ENTRY OR THE NEXT PROCEDURE HEADER, AND NO OPERAND RULE ASKS (kb/Work PB6011, PB6018,
/// PB6811). In the COBOL-85 reference format a sentence or entry is continued in area B (§1985:IV.7.2.2: "Any sentence, entry,
/// phrase, or clause may be continued by starting subsequent line(s) in area B"), so a token that begins its fixed-form line in
/// area A is no more of what stands before it: in the data division an integer there is the next entry's level-number
/// (§1985:IV.7.4), and in a sentence of the procedure division a word or integer there that writes a header is the next
/// paragraph's or section's name (§1985:IV.7.3.3, §1985:IV.7.3.2). The rule used to be a left-edge predicate on every grammar
/// alternative that begins with an operand token, which made every decision whose alternatives can begin with a name adaptive (a
/// third of the cold parse CPU, kb/Work PB6811). It is now a fact of the TOKEN STREAM (<see cref="MissingPeriodStream"/>): one
/// virtual separator period before such a token. Two things hold it: no grammar rule asks the area again (a predicate at an
/// operand rule's left edge would bring the cost back), and the stream pass reaches every token an operand position can take (a
/// token the pass misses would be read as an operand of the sentence before it again: <c>VALUE "A" 01 B</c>,
/// <c>MOVE "B" TO A P1.</c>).
/// </summary>
public sealed class AreaAOpeningDriftTests
{
    private static string Body(string path) =>
        Regex.Replace(File.ReadAllText(path), @"//[^\r\n]*", string.Empty);

    [Fact]
    public void NoGrammarRuleAsksTheAreaAPredicate()
    {
        var asking = new List<string>();
        foreach (string file in Directory.GetFiles(TestRepo.Src("WiseOwl.Cobol.Frontend", "Grammar"), "*.g4", SearchOption.AllDirectories))
            if (Body(file).Contains("nextEntryOpensHere", StringComparison.Ordinal)) asking.Add(Path.GetFileName(file));
        Assert.True(asking.Count == 0,
            "a left-edge area-A predicate makes every decision whose alternatives can begin with a name adaptive again "
            + $"(kb/Work PB6811); the token stream owns the rule (MissingPeriodStream): {string.Join(", ", asking)}");
        string baseSource = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Frontend", "Parsing", "CobolParserCoreBase.cs"));
        Assert.DoesNotContain("protected bool nextEntryOpensHere", baseSource, StringComparison.Ordinal);
    }

    /// <summary>The stream pass asks <see cref="ParserGrammarFacts.IsProcedureNameToken"/> of a token that begins its line in area A,
    /// and the INTEGERLIT arm of the data division asks the integer alone. Every token a word or integer operand position can take
    /// is therefore a procedure-name token: the user-defined words (IDENTIFIER and the context-sensitive words of
    /// <c>cobolWord</c>), the reservation-gated words, and the integer.</summary>
    [Fact]
    public void TheStreamPassReachesEveryTokenAnOperandPositionTakes()
    {
        var operands = new List<int>();
        foreach (int rule in new[] { CobolParserCore.RULE_cobolWord, CobolParserCore.RULE_reservedGatedWord })
            operands.AddRange(ParserGrammarFacts.FirstOf(rule).ToList().Where(t => t > 0));
        operands.Add(CobolLexer.INTEGERLIT);
        var vocabulary = CobolParserCore.DefaultVocabulary;
        var missed = operands.Distinct().Where(t => !ParserGrammarFacts.IsProcedureNameToken(t))
            .Select(t => vocabulary.GetDisplayName(t)).ToList();
        Assert.True(missed.Count == 0, "operand token(s) the area-A stream pass would not see: " + string.Join(", ", missed));
        Assert.True(operands.Count > 100, $"only {operands.Count} operand tokens read — the ATN reading broke");
    }
}
