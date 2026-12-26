// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The rules of ISO §2023:14.8.2 are asked at two times: by the compiler of a CALL whose program-prototype it knows, and by the run unit when the
/// CALL is executed (§2023:14.9.4.4 GR3d, EC-PROGRAM-ARG-MISMATCH). One program with every pair of the arguments and formal parameters below is compiled twice. With
/// the checking on, the compiler refuses a set of its CALL statements; with <c>--conformance-checking off</c> (§2023:4.2.2) the run unit raises the condition at a
/// set of them, and the two sets are the same. A statement that breaks a rule outside §2023:14.8.2 compiles in neither form and is left out.</summary>
public sealed class ArgumentConformanceLanesAgreeTests
{
    private static readonly (string Name, string Description, string Value)[] Items =
    [
        ("X4", "PIC X(4)", "VALUE \"abcd\""), ("N4", "PIC N(4)", "VALUE N\"nnnn\""), ("D4", "PIC 9(4)", "VALUE 12"), ("S4", "PIC S9(4)", "VALUE -12"),
        ("B4", "PIC 9(4) COMP", "VALUE 12"), ("E4", "PIC ZZZ9", "VALUE \"  12\""), ("FL", "USAGE FLOAT-SHORT", "VALUE 1.5"), ("IX", "USAGE INDEX", ""),
        ("PT", "USAGE POINTER", ""), ("PP", "USAGE PROGRAM-POINTER", ""), ("OB", "USAGE OBJECT REFERENCE", ""), ("V2", "PIC 9(2)V99", "VALUE 1.5"),
        ("B1", "PIC 1(4) USAGE BIT", "VALUE B\"1010\""), ("AB", "PIC A(4)", "VALUE \"abcd\""),
    ];

    private static readonly string[] Values =
    [
        "\"ab\"", "12", "-1.5", "ZERO", "SPACE", "HIGH-VALUE", "LOW-VALUE", "QUOTE", "ALL \"5\"", "ALL \"x\"", "ALL \"xy\"", "ALL \"10\"", "N\"xy\"", "B\"10\"", "1 + 2",
        "NULL", "ADDRESS OF AX4", "ADDRESS OF PROGRAM FX4",
    ];

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheCompilerRefusesExactlyTheCallsTheRunUnitFinds(int edition)
    {
        string dir = ScratchDirectory.Create("argument-lanes");
        try
        {
            var formals = Compile(dir, "FORMALS", Formals(), edition, checking: true);
            Assert.True(formals.Success, string.Join("\n", formals.Diagnostics));
            var pairs = Items.SelectMany(f => Items.SelectMany(a => new[] { $"F{f.Name} USING BY REFERENCE A{a.Name}", $"F{f.Name} USING BY CONTENT A{a.Name}" })
                .Concat(Values.Select(v => $"F{f.Name} USING BY CONTENT {v}"))).ToList();

            // The statements that no form of the compilation accepts are not of the conformance rules.
            var outside = Refused(Compile(dir, "CALLER", Caller(pairs, out int first), edition, checking: false), first, pairs);
            pairs = [.. pairs.Except(outside)];
            var compiler = Refused(Compile(dir, "CALLER", Caller(pairs, out first), edition, checking: true), first, pairs);
            var unchecked_ = Compile(dir, "CALLER", Caller(pairs, out _), edition, checking: false);
            Assert.True(unchecked_.Success, string.Join("\n", unchecked_.Diagnostics.Errors()));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "CALLER.dll"), dir);
            Assert.True(exit == 0, stderr);
            var runUnit = stdout.Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0).Select(l => pairs[int.Parse(l, System.Globalization.CultureInfo.InvariantCulture)]).ToHashSet();

            Assert.True(compiler.SetEquals(runUnit), $"only the compiler refuses:\n{string.Join("\n", compiler.Except(runUnit))}\n"
                + $"only the run unit finds:\n{string.Join("\n", runUnit.Except(compiler))}");
            Assert.True(pairs.Count > 500 && compiler.Count > 200 && pairs.Count - compiler.Count > 80,
                $"{pairs.Count} pairs, {compiler.Count} refused: the population no longer reaches both answers");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Formals()
    {
        var source = new StringBuilder(">>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON\n");
        foreach (var (name, description, _) in Items)
            source.Append($"IDENTIFICATION DIVISION.\nPROGRAM-ID. F{name}.\nDATA DIVISION.\nLINKAGE SECTION.\n01 P {description}.\nPROCEDURE DIVISION USING P.\n    GOBACK.\nEND PROGRAM F{name}.\n");
        return source.ToString();
    }

    /// <summary>The program with one CALL a line, from the zero-based line <paramref name="first"/>; a CALL that is not successful displays its ordinal.</summary>
    private static string Caller(IReadOnlyList<string> pairs, out int first)
    {
        var head = new StringBuilder(">>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON\nIDENTIFICATION DIVISION.\nPROGRAM-ID. LANES.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n");
        head.AppendJoin('\n', Items.Select(i => $"    PROGRAM F{i.Name}")).Append(".\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n");
        foreach (var (name, description, value) in Items) head.Append($"01 A{name} {description} {value}.\n");
        head.Append("PROCEDURE DIVISION.\n");
        first = head.ToString().Count(c => c == '\n');
        for (int i = 0; i < pairs.Count; i++) head.Append($"    CALL {pairs[i]} ON EXCEPTION DISPLAY \"{i}\" END-CALL\n");
        return head.Append("    STOP RUN.\nEND PROGRAM LANES.\n").ToString();
    }

    private static HashSet<string> Refused(CompilerDriver.Result result, int first, IReadOnlyList<string> pairs) =>
        [.. result.Diagnostics.Errors().Select(e => e.Location is { } at && at.Line >= first && at.Line < first + pairs.Count ? pairs[at.Line - first]
            : throw new InvalidOperationException($"not of a CALL: {e}"))];

    private static CompilerDriver.Result Compile(string dir, string name, string source, int edition, bool checking)
    {
        string path = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        return CompiledProgramCache.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"), SourceFormat: InitialReferenceFormat.Free,
            ConformanceChecking: checking));
    }
}
