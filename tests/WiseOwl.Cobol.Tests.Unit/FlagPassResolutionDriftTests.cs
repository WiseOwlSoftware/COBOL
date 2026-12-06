// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE MIGRATION-FLAG PASS RESOLVES NOTHING (kb/Work PB6388; docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)).
/// <c>FlagConformancePass</c> runs after binding and reads what the procedure binder resolved each operand node to, and each
/// source element's procedure state, from <c>DataBindState.ResolvedOperands</c>. It used to rebuild the binder's unit and
/// method scopes (a unit map, a method map, <c>ActiveMethodScope</c> entered, the method's OPTIONS pushed, the declaratives
/// re-selected) and resolve every operand a second time, and each scope rule it missed was a landed defect of its own
/// (PB1952: a method body resolved nothing; PB3288: names matched across programs; PB4119: a second silent lookup; PB5932:
/// an OBJECT or FACTORY half's files were invisible). The C# types cannot say that the pass does not grow a lookup back, so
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
    // kb/Work PB6679: the subject an abbreviated relation omits is the one the condition binder inserted (InsertedSubjectOf);
    // the pass carried its own (a RelationSubject threaded through the condition walk, `subject.Operand = left`).
    [InlineData(@"\bRelationSubject\b|\.Operand\s*=\s*\w", "a carried abbreviation subject")]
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
