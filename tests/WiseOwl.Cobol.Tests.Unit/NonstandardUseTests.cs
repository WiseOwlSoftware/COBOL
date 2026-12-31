// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <c>--strict</c> refuses exactly what a compilation without it finds and names (<see cref="CompilerDriver.Result.NonstandardUses"/>): an option changes what is
/// made of a finding, never whether there is one. The conformance suite relies on it. It compiles each program once, without the option, and fails one
/// that draws a finding its expectation does not name.
/// </summary>
public sealed class NonstandardUseTests
{
    private const string Program = "identification division.\nprogram-id. nsu1.\n";
    private const string Data = Program + "data division.\nworking-storage section.\n01 a pic x(5).\n01 n pic 9(3).\n";
    private const string Code = "procedure division.\nmain-p.\n    ";
    private const string Stop = "\n    stop run.\n";
    private const string Files = Program + "environment division.\ninput-output section.\nfile-control.\n    select f assign to \"f.dat\" ";
    private const string Fd = ".\ndata division.\nfile section.\n";
    private const string Records = Fd + "fd f. 01 r. 02 k pic x(3). 02 b pic x.\n" + Code + "continue." + Stop;

    /// <summary>A program for each row that breaks its rule and no other, and the edition it is written for. Free form, or fixed form for one that begins with an empty line.</summary>
    private static readonly Dictionary<string, (int Std, string Source)> Samples = new(StringComparer.Ordinal)
    {
        ["separator-space-at-literal"] = (2023, Program + Code + "display\"a\"." + Stop),
        ["separator-space-at-operator"] = (2023, Data + Code + "compute n = n+1." + Stop),
        ["separator-space-after-comma"] = (2023, Data + Code + "display a,n." + Stop),
        ["separator-space-after-period"] = (2023, Data + Code + "display a.display n." + Stop),
        ["redundant-period"] = (2023, Data + Code + "display a. ." + Stop),
        ["label-record-are"] = (85, Files + Fd + "fd f label record are standard. 01 r pic x.\n" + Code + "continue." + Stop),
        ["program-name-literal"] = (2023, "identification division.\nprogram-id. \"nsu1\".\n" + Code + "continue." + Stop),
        ["program-name-reserved-word"] = (2023, "identification division.\nprogram-id. test.\n" + Code + "continue." + Stop),
        ["alternate-key-without-record"] = (2023, Files + "organization indexed record key k alternate key b" + Records),
        ["comment-without-space"] = (2023, Data + Code + "display a.*> said" + Stop),
        ["paragraph-before-program-id"] = (85, "identification division.\nauthor. me.\nprogram-id. nsu1.\n" + Code + "continue." + Stop),
        ["comment-entry-header-without-period"] = (85, string.Join("\n       ", (Program + "author me\n" + Code + "continue." + Stop).Split('\n').Prepend(""))),
        ["sort-file-organization"] = (2023, Files + "organization line sequential" + Fd + "sd f. 01 r pic x.\n" + Code + "continue." + Stop),
        ["record-depending-on-signed-item"] = (2023, Files + Fd + "fd f record varying from 1 to 9 depending on l. 01 r pic x(9).\nworking-storage section.\n01 l pic s9(4) comp.\n" + Code + "continue." + Stop),
        ["occurs-depending-without-to"] = (2023, Data + "01 g. 02 t pic x occurs 5 depending on n.\n" + Code + "continue." + Stop),
        ["record-key-category"] = (2023, Files + "organization indexed record key k" + Fd + "fd f. 01 r. 02 k pic 9(3). 02 b pic x.\n" + Code + "continue." + Stop),
        ["file-status-category"] = (2023, Files + "file status fs" + Fd + "fd f. 01 r pic x.\nworking-storage section.\n01 fs pic 99.\n" + Code + "continue." + Stop),
        ["line-sequential-record-contains"] = (2023, Files + "organization line sequential" + Fd + "fd f record contains 5. 01 r pic x(5).\n" + Code + "continue." + Stop),
        ["occurs-at-record-level"] = (2023, Data + "01 t pic x occurs 3.\n" + Code + "continue." + Stop),
        ["any-length-in-outermost-program"] = (2023, Program + "data division.\nlinkage section.\n01 p pic x any length.\nprocedure division using p.\nmain-p.\n    goback.\n"),
        ["any-length-argument"] = (2023, Program + Code + "stop run.\nprogram-id. nsu2.\ndata division.\nlinkage section.\n01 p pic x any length.\n"
            + "procedure division using p.\nmain-p.\n    call \"sub\" using p.\n    goback.\nend program nsu2.\nend program nsu1.\n"),
        ["program-name-reused"] = (2023, Program + "data division.\nworking-storage section.\n01 nsu1 pic x.\n" + Code + "continue." + Stop),
        ["call-argument-literal"] = (2023, Program + Code + "call \"sub\" using \"a\"." + Stop),
        ["call-by-value"] = (2023, Data + Code + "call \"sub\" using by value n." + Stop),
        ["call-argument-omitted"] = (2023, Program + Code + "call \"sub\" using omitted." + Stop),
        ["call-argument-function"] = (2023, Data + Code + "call \"sub\" using function trim(a)." + Stop),
        ["index-name-as-operand"] = (2023, Data + "01 g. 02 t pic x occurs 3 indexed by ix.\n" + Code + "display ix." + Stop),
        ["configuration-order"] = (2023, Program + "environment division.\nconfiguration section.\nspecial-names.\n    decimal-point is comma\n    class hexa is \"a\" thru \"f\".\n" + Code + "continue." + Stop),
        ["record-larger-than-record-clause"] = (2023, Files + Fd + "fd f record contains 5. 01 r pic x(8).\n" + Code + "continue." + Stop),
        ["value-longer-than-item"] = (2023, Data + "01 v pic x(3) value \"abcdef\".\n" + Code + "continue." + Stop),
        ["string-into-part-of-item"] = (2023, Data + Code + "string \"x\" delimited by size into a(2:3)." + Stop),
        ["string-sends-fraction"] = (2023, Data + "01 v pic 9v9.\n" + Code + "string v delimited by size into a." + Stop),
        ["unstring-edited-item"] = (2023, Data + "01 e pic z9.\n" + Code + "unstring e delimited by \" \" into a." + Stop),
        ["more-than-31-digits"] = (2023, Data + "01 d pic 9(35).\n" + Code + "continue." + Stop),
        ["pointer-in-group"] = (2023, Data + "01 g. 02 p pointer.\n" + Code + "continue." + Stop),
        ["exit-not-alone"] = (2023, Data + Code + "display a.\n    exit.\n    display n." + Stop),
        ["statement-after-transfer"] = (2023, Data + Code + "go to end-p display a.\nend-p." + Stop),
        ["conditional-as-imperative"] = (2023, Data + Code + "perform 2 times if n = 2 display a end-perform." + Stop),
        ["next-sentence-with-end-if"] = (2023, Data + Code + "if n = 2 next sentence end-if." + Stop),
        ["empty-perform"] = (2023, Program + Code + "perform 2 times end-perform." + Stop),
        ["paragraph-outside-section"] = (2023, Program + Code + "stop run.\ns1 section.\np2.\n    continue.\n"),
    };

    [Fact]
    public void EveryRelaxedRule_IsFoundByName_WhereverItIsAccepted_AndRefusedWhereItIsNot()
    {
        Assert.Equal(RelaxedRules.All.Select(r => r.Id).Order(StringComparer.Ordinal), Samples.Keys.Order(StringComparer.Ordinal));
        var wrong = new List<string>();
        foreach (var rule in RelaxedRules.All)
        {
            var (std, source) = Samples[rule.Id];
            foreach (var acceptance in Enum.GetValues<Acceptance>())
            {
                var edition = EditionInfo.Of(std, acceptance);
                var result = Check(source, edition);
                bool accepted = EditionSeverityPolicy.For(rule, edition) == DiagnosticSeverity.Warning;
                bool right = accepted
                    ? result.Success && result.NonstandardUses().SequenceEqual([rule.Id])
                    : !result.Success && result.Diagnostics.Errors().FirstOrDefault() is { } first && rule.Refusals.Contains(first.Code);
                if (!right) wrong.Add($"{rule.Id} {acceptance}: {result.Status} [{string.Join(", ", result.NonstandardUses())}] {string.Join(" / ", result.Diagnostics)}");
            }
        }
        Assert.True(wrong.Count == 0, string.Join('\n', wrong));
    }

    /// <summary>A vendor feature is found with no option, reported when <c>--flag-extensions</c> asks for it, and an error under <c>--strict</c>, for every row the
    /// warning mechanism can flag, at every edition where the row is an extension (§2023:4.2.10).</summary>
    [Fact]
    public void EveryVendorFeature_IsFoundWithoutAnOption_AndRefusedByStrict()
    {
        foreach (var row in NonstandardExtensionRegister.Entries.Where(r => r is { Support: ExtensionSupport.Accepted, Distinguishable: true }))
            foreach (int year in new[] { 85, 2002, 2014, 2023 }.Where(row.IsExtensionAt))
            {
                var unasked = new EditionContext(EditionInfo.Of(year));
                unasked.Extension(row, "this");
                Assert.Empty(unasked.Warnings);
                Assert.Equal([row.Id], unasked.UnreportedExtensions.Select(f => f.Construct));

                var strict = EditionInfo.Of(year, Acceptance.Strict);
                var refused = new EditionContext(strict);
                refused.Extension(row, "this");
                Assert.False(refused.HasErrors);   // judged when all else is known, so that it hides no other fault
                Assert.Equal(DiagnosticSeverity.Error, Assert.Single(WarningPromotion.Of(null, null, strict).Applied([.. refused.Records])).Severity);
            }
    }

    private const string Vendor = Program + "data division.\nworking-storage section.\n01 c pic 9(4) comp-3.\n" + Code + "continue." + Stop;

    [Fact]
    public void AVendorFeature_IsSilent_Flagged_OrRefused_ByTheOptions()
    {
        var silent = Check(Vendor, EditionInfo.Of(2023));
        Assert.True(silent.Success);
        Assert.Empty(silent.Diagnostics);
        Assert.Equal(["usage-comp-3"], silent.NonstandardUses());

        var flagged = Check(Vendor, EditionInfo.Of(2023), o => o with { FlagExtensions = true });
        Assert.True(flagged.Success);
        Assert.Equal(["COBOL2894"], flagged.Diagnostics.Select(d => d.Code));
        Assert.Equal(["usage-comp-3"], flagged.NonstandardUses());

        var strict = Check(Vendor, EditionInfo.Of(2023, Acceptance.Strict));
        Assert.False(strict.Success);
        Assert.Equal(["COBOL2894"], strict.Diagnostics.Errors().Select(d => d.Code));
    }

    /// <summary><c>--suppress</c> and <c>--warning-not-as-error</c> are about warnings; what <c>--strict</c> refuses is none.</summary>
    [Fact]
    public void NoWarningOption_WeakensStrict()
    {
        var strict = EditionInfo.Of(2023, Acceptance.Strict);
        Assert.False(Check(Vendor, strict, o => o with { Suppress = ["COBOL2894"] }).Success);
        Assert.False(Check(Vendor, strict, o => o with { WarningsNotAsErrors = ["COBOL2894"] }).Success);
        Assert.False(Check(Samples["empty-perform"].Source, strict, o => o with { Suppress = ["COBOL2072"] }).Success);
    }

    /// <summary>A form only <c>--permissive</c> accepts and no register names is named by its code.</summary>
    [Fact]
    public void AFormOnlyPermissiveAccepts_IsNamedByItsCode()
    {
        string source = Data + "01 raise pic x.\n" + Code + "continue." + Stop;   // a word COBOL 2002 reserved
        Assert.False(Check(source, EditionInfo.Of(2023)).Success);
        var permissive = Check(source, EditionInfo.Of(2023, Acceptance.Permissive));
        Assert.True(permissive.Success, string.Join('\n', permissive.Diagnostics));
        Assert.Equal(["COBOL0901"], permissive.NonstandardUses());
    }

    private static CompilerDriver.Result Check(string source, EditionInfo edition, Func<CompilerDriver.Options, CompilerDriver.Options>? with = null)
    {
        string dir = ScratchDirectory.Create("cobol-nonstandard-");
        try
        {
            string path = Path.Combine(dir, "p.cob");
            File.WriteAllText(path, source);
            var options = new CompilerDriver.Options(path, edition, Path.Combine(dir, "p.dll"), CheckOnly: true,
                SourceFormat: source.StartsWith('\n') ? Frontend.Preprocessor.InitialReferenceFormat.Fixed : Frontend.Preprocessor.InitialReferenceFormat.Free);
            return CompilerDriver.Compile(with is null ? options : with(options), new RoslynBackend());
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
