// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE MIGRATION-FLAG PASS RESOLVES NOTHING (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)).
/// <c>FlagConformancePass</c> runs after binding and reads what the procedure binder resolved each operand node to, and each
/// source element's procedure state, from <c>DataBindState.ResolvedOperands</c>. It does not rebuild the binder's unit and
/// method scopes (a unit map, a method map, <c>ActiveMethodScope</c> entered, the method's OPTIONS pushed, the declaratives
/// re-selected) nor resolve every operand a second time: each scope rule it missed would be a defect of its own
/// (a method body resolving nothing; names matched across programs; a second silent lookup;
/// an OBJECT or FACTORY half's files invisible). The C# types cannot say that the pass does not grow a lookup back, so
/// this scan of its three files says it: none names a binder, a resolver's lookup or a scope cursor, and the pass reads the
/// binder's record.
/// </summary>
public sealed class FlagPassResolutionDriftTests
{
    private static readonly string[] PassFiles =
        ["FlagConformancePass.cs", "FlagConformancePass.Flag85.cs", "FlagConformancePass.FileStatus.cs"];

    private static IEnumerable<(string File, string Text)> PassSources() =>
        PassFiles.Select(f => (f, File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Validation", f))));

    [Theory]
    [InlineData(@"\bActiveMethodScope\b", "the binder's method-scope cursor")]
    [InlineData(@"\.Options\.Push\(", "a pushed OPTIONS scope")]
    [InlineData(@"\bDataBinder\b", "an element's binder")]
    [InlineData(@"\bElementBinders\b|\.Binders\.", "the session's element binders")]
    [InlineData(@"\.(Resolve|Probe|ProbeDeclaration|DescribesOwnItem)\(", "a reference resolution")]
    [InlineData(@"\b(DataItemNamed|IdentifyFile|IdentifyReport|IdentifyConditionName|IdentifyIndexName|IdentifyDataName)\b|\.Identify\(",
        "a symbol-table identification")]
    [InlineData(@"\b(FileWhoseRecordIs|NamesConstant)\b", "a name-table question about an operand")]
    // The subject an abbreviated relation omits is the one the condition binder inserted (InsertedSubjectOf);
    // the pass keeps no copy of its own (a RelationSubject threaded through the condition walk, `subject.Operand = left`).
    [InlineData(@"\bRelationSubject\b|\.Operand\s*=\s*\w", "a carried abbreviation subject")]
    // An entry's category, length, usage and level are the bound item's (DescriptionDemand.ItemOf), never re-derived from
    // the clauses written on the entry, which a TYPE clause, a group's USAGE and an implied PICTURE all leave behind.
    [InlineData(@"\.(pictureClause|usageClause|blankWhenZeroClause|levelNumber)\(\)|\bPictureAnalyzer\.",
        "a data-description fact re-derived from the written clauses")]
    public void ThePass_ResolvesNoName(string pattern, string what)
    {
        var rx = new Regex(pattern);
        foreach (var (file, text) in PassSources())
            Assert.False(rx.IsMatch(text),
                $"{file} asks {what} (`{rx.Match(text).Value}`): the flag pass reads what the procedure binder resolved "
                + "(ResolvedOperands), and never resolves an operand or enters a binder scope (kb/Work PB6388)");
    }

    [Fact]
    public void ThePass_ReadsTheBindersRecord()
    {
        string main = PassSources().Single(s => s.File == "FlagConformancePass.cs").Text;
        Assert.Contains("ResolvedOperands.Union(", main, StringComparison.Ordinal);
        Assert.Contains("_resolved.ElementOf(", main, StringComparison.Ordinal);
    }
}
