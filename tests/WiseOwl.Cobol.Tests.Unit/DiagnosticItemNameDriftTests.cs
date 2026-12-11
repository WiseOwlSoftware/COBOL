// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A DIAGNOSTIC NAMES A DATA ITEM, FILE OR REDEFINES TARGET AS THE PROGRAM WROTE IT. <c>CobolName</c> is the lexer's edition
/// spelling, the comparison key, which at 2002 holds a private-use stand-in for a letter Annex D does not fold; a message
/// reads <c>DataItem.DisplayName</c> / <c>DisplayNameOrClrName</c>, <c>FileModel.DisplayName</c> and
/// <c>DataItem.RedefinesTargetDisplayName</c>. An interpolation of <c>CobolName</c> or <c>RedefinesTargetName</c> in an
/// interpolated string of the binder is refused, but for the receivers that are not a data item or file (a paragraph, a
/// compiler temporary).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class DiagnosticItemNameDriftTests
{
    private static readonly Regex Interpolated = new(@"\{[^{}]*\b(CobolName|RedefinesTargetName)\b[^{}]*\}", RegexOptions.Compiled);

    /// <summary>Each exemption names its file and the text that identifies the one line: the receiver is not a data item or file.</summary>
    private static readonly (string File, string Text)[] Exempt =
    [
        ("Validation/ProcedureRangeRules.cs", "prog.Paragraphs[pc].CobolName"),
        ("Binding/Procedure/Verbs/ConditionBinder.cs", "probe.Item.CobolName ?? text"),
        ("Binding/Procedure/Verbs/KeyedIoBinder.cs", "RelativeKeyItem?.CobolName"),
        ("Binding/Procedure/Verbs/ExceptionPerformBinder.cs", "CobolNames.UpperFold"),
        ("Binding/Procedure/Verbs/MoveBinder.cs", "t.Item.CobolName)"),
        ("Validation/VersionConformancePass.cs", "phrase.Where(t.Item.CobolName)"),
    ];

    [Fact]
    public void NoMessageInterpolatesTheComparisonSpellingOfAnItem()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var offenders = new System.Collections.Generic.List<string>();
        foreach (string path in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, path).Replace('\\', '/');
            int n = 0;
            foreach (string line in File.ReadLines(path))
            {
                n++;
                string trimmed = line.TrimStart();
                if (trimmed.StartsWith("//") || !line.Contains("$\"") || !Interpolated.IsMatch(line)) continue;
                if (Exempt.Any(e => rel.EndsWith(e.File, System.StringComparison.Ordinal) && line.Contains(e.Text, System.StringComparison.Ordinal))) continue;
                offenders.Add($"{rel}:{n}: {trimmed}");
            }
        }
        Assert.True(offenders.Count == 0,
            "a diagnostic interpolates CobolName / RedefinesTargetName, which at 2002 may print the stand-in; use DisplayName, "
            + "DisplayNameOrClrName or RedefinesTargetDisplayName:\n" + string.Join("\n", offenders));
    }
}
