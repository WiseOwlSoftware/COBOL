// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.CommandLine;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The <c>cobol</c> CLI argument grammar (Program.BuildParser over System.CommandLine). These lock the behaviour
/// the old hand-rolled <c>switch</c> got WRONG: a value option must never consume a following flag as its value
/// (e.g. <c>--nist --run</c> once ate <c>--run</c> as the NIST name, so the program never ran), both the
/// <c>--opt value</c> and <c>--opt=value</c> spellings must work, and <c>--nist</c>'s test name is optional
/// (derived from the source file). Parsing is exercised through the pure resolver, never a spawned process.
/// </summary>
public sealed class CliParserTests
{
    /// <summary>No environment variable is set: a test states the one it reads (<see cref="Under"/>), so the host's own environment never decides a case.</summary>
    private static string? Unset(string name) => null;

    private static CliOptions Resolve(params string[] args) => ResolveUnder(Unset, args);

    private static CliOptions ResolveUnder(Func<string, string?> environment, params string[] args)
    {
        var (command, resolve) = Program.BuildParser(environment);
        var parse = command.Parse(args);
        Assert.True(parse.Errors.Count == 0, string.Join("; ", parse.Errors.Select(e => e.Message)));
        return resolve(parse);
    }

    private static IReadOnlyList<string> Errors(params string[] args) => ErrorsUnder(Unset, args);

    private static IReadOnlyList<string> ErrorsUnder(Func<string, string?> environment, params string[] args)
        => Program.BuildParser(environment).Command.Parse(args).Errors.Select(e => e.Message).ToList();

    /// <summary>An environment in which <c>WISEOWL_COBOL_BACKEND</c> is <paramref name="value"/> and nothing else is set.</summary>
    private static Func<string, string?> Under(string value) => name => name == BackendSelection.EnvironmentVariable ? value : null;

    private static string HelpOf(params string[] args)
    {
        var output = new StringWriter();
        Assert.Equal(0, Program.Parse(args).Invoke(new InvocationConfiguration { Output = output, Error = new StringWriter() }));
        return output.ToString();
    }

    /// <summary>Check-batch takes only its manifest, so its help names no <c>&lt;source&gt;</c> and its
    /// usage line is <c>cobol check-batch &lt;manifest&gt;</c>; the compile's help still names its source and points at
    /// the batch check.</summary>
    [Fact]
    public void CheckBatchHelp_NamesOnlyTheManifest_AndTheCompileHelpNamesTheSource()
    {
        string batch = HelpOf(Program.CheckBatchName, "--help");
        Assert.Contains($" {Program.CheckBatchName} <manifest>", batch);
        Assert.DoesNotContain("<source>", batch);

        string compile = HelpOf("--help");
        Assert.Contains("<source>", compile);
        Assert.Contains($"cobol {Program.CheckBatchName} <manifest>", compile);
    }

    /// <summary>The grammar half: a source written before check-batch is not a command line of either
    /// verb, so it is a usage error, never a batch run that ignores the source.</summary>
    [Fact]
    public void ASourceBeforeCheckBatch_IsAUsageError()
    {
        Assert.NotEmpty(Program.Parse(["a.cob", Program.CheckBatchName, "m.tsv"]).Errors);
        Assert.Empty(Program.Parse([Program.CheckBatchName, "m.tsv"]).Errors);
    }

    [Theory]
    [InlineData("-o", "out.dll")]         // space form
    [InlineData("-o=out.dll")]            // inline form (the old parser rejected this as "unknown option")
    [InlineData("--output", "out.dll")]   // the long alias
    [InlineData("--output=out.dll")]
    public void OutputOption_BothForms(params string[] outputArgs)
    {
        var opts = Resolve(["a.cob", .. outputArgs]);
        Assert.Equal("out.dll", opts.OutputPath);
        Assert.Equal("a.cob", opts.SourcePath);
    }

    [Fact]
    public void ValueOption_DoesNotConsumeFollowingFlag()
    {
        // The regression that motivated the rewrite: `--nist --run` must NOT bind "--run" as the NIST name.
        var opts = Resolve("a.cob", "--nist", "--run");
        Assert.True(opts.Run);                                 // --run took effect
        Assert.Equal("a", opts.NistTestName);                 // NIST enabled, name derived from the file
    }

    [Fact]
    public void Nist_OptionalName_DerivedFromSource()
    {
        Assert.Equal("NC101A", Resolve("dir/NC101A.cob", "--nist").NistTestName);   // no name → the file base name
        Assert.Equal("XYZ", Resolve("dir/NC101A.cob", "--nist", "XYZ").NistTestName); // explicit name wins
        Assert.Null(Resolve("a.cob").NistTestName);                                  // no --nist → NIST off
    }

    [Fact]
    public void Std_Defaulting()
    {
        Assert.Equal(2023, Resolve("a.cob").Edition.Year);                 // no --std ⇒ latest
        Assert.Equal(85, Resolve("a.cob", "--nist").Edition.Year);        // --nist ⇒ COBOL-85 (DEVLOG 519)
        Assert.Equal(2002, Resolve("a.cob", "--nist", "--std", "2002").Edition.Year);   // explicit --std wins over --nist
        Assert.Equal(2014, Resolve("a.cob", "--std=2014").Edition.Year);   // inline form
    }

    [Fact]
    public void Std_RejectsUnknownYear()
        => Assert.Contains(Errors("a.cob", "--std", "99"), m => m.Contains("--std must be one of"));

    /// <summary>A <c>--std</c> value that is not an edition year (<c>COBOL-2002</c>, a word, an empty value, a
    /// signed or padded year) is a usage error naming the accepted values, never an exception out of the parser — the
    /// validator once read the token as an <c>int?</c> and threw <see cref="InvalidOperationException"/> on any it could not convert.
    /// Each is parsed AND invoked, because the throw was in the parse itself.</summary>
    [Theory]
    [InlineData("COBOL-2002")]
    [InlineData("abc")]
    [InlineData("1999")]
    [InlineData("")]
    [InlineData("+85")]
    [InlineData(" 85")]
    [InlineData("2002.0")]
    public void Std_RejectsAnyNonEditionValue_AsAUsageError_NeverThrows(string value)
    {
        var (command, _) = Program.BuildParser();
        var parse = command.Parse(["a.cob", "--std", value]);
        Assert.Contains(parse.Errors, e => e.Message.Contains("--std must be one of 85, 2002, 2014, 2023"));
        var output = new StringWriter();
        var error = new StringWriter();
        Assert.NotEqual(0, parse.Invoke(new InvocationConfiguration { Output = output, Error = error }));
        Assert.Contains("--std must be one of 85, 2002, 2014, 2023", error.ToString());
    }

    [Theory]
    [InlineData("85", 85)]
    [InlineData("2002", 2002)]
    [InlineData("2014", 2014)]
    [InlineData("2023", 2023)]
    public void TryParseStd_AcceptsExactlyTheFourEditions(string value, int year)
    {
        Assert.True(Program.TryParseStd(value, out int parsed));
        Assert.Equal(year, parsed);
        Assert.False(Program.TryParseStd(null, out _));
    }

    /// <summary>Sibling arm: a check-batch manifest entry whose std field is present but is not an edition is a
    /// FAIL verdict naming the field as written, and compiles nothing. The source EXISTS and is valid (the 2023 control row passes
    /// it), so the old reading, which fell back to 2023 on text and compiled at any integer such as 1999, cannot also produce the
    /// FAIL: a regression to either arm turns this red.</summary>
    [Theory]
    [InlineData("COBOL-2002")]
    [InlineData("1999")]
    [InlineData("+85")]
    public void CheckBatch_PresentButInvalidStd_IsAFailEntry_ForAValidSource(string std)
    {
        string dir = ScratchDirectory.Create("pb4126batch");
        try
        {
            string src = Path.Combine(dir, "OK.cob");
            File.WriteAllText(src, "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4126OK.\n       PROCEDURE DIVISION.\n           STOP RUN.\n");
            Assert.Equal($"{src}\t2023\tPASS", Program.CheckBatchVerdict($"{src}\t2023"));
            Assert.Equal($"{src}\t{std}\tFAIL\t\t0", Program.CheckBatchVerdict($"{src}\t{std}\t\t0"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The CLI's accepted <c>--std</c> spellings are the years of <see cref="EditionInfo.All"/>, the one list of
    /// editions, never a second copy of it.</summary>
    [Fact]
    public void StdSpellings_AreExactlyTheEditionInfoYears()
    {
        string[] years = EditionInfo.All.ToArray().Select(y => y.ToString(System.Globalization.CultureInfo.InvariantCulture)).ToArray();
        Assert.Equal(years, Program.StdSpellings);
        foreach (string spelling in years)
            Assert.True(Program.TryParseStd(spelling, out int parsed) && parsed.ToString(System.Globalization.CultureInfo.InvariantCulture) == spelling);
    }

    [Fact]
    public void Source_AtLeastOne_InTheOrderGiven()
    {
        var (command, resolve) = Program.BuildParser();
        Assert.NotEmpty(command.Parse([]).Errors);
        var one = resolve(command.Parse(["a.cob"]));
        Assert.Equal(("a.cob", null), (one.SourcePath, one.AdditionalSourcePaths));
        var several = resolve(command.Parse(["a.cob", "--run", "b.cob", "c.cob", "-o", "x.dll"]));
        Assert.Equal("a.cob", several.SourcePath);
        Assert.Equal(["b.cob", "c.cob"], several.AdditionalSourcePaths);
    }

    [Fact]
    public void Copy_Repeatable()
    {
        var opts = Resolve("a.cob", "--copy", "d1", "--copy", "d2");
        Assert.Equal(["d1", "d2"], opts.CopyPaths);
    }

    /// <summary>⛔ <c>--sign-encoding</c> — the DISPLAY over-punch
    /// convention, Annex A.1 items 177/178. Both spellings, the documented IBM default when the option is absent,
    /// and a REFUSAL for an unrecognized value: it is refused by the parser exactly as <c>--std</c>'s year is,
    /// because nothing about the SOURCE is wrong — a bad option is a CLI argument error, never a COBOL####
    /// diagnostic. `ebcdic` is the value most likely to be tried (it is GnuCOBOL's spelling of the default
    /// convention), so it is the one asserted refused rather than a nonsense string.</summary>
    [Fact]
    public void SignEncoding_BothValues_AbsentIsTheDriversDefault_AndRejectsAnythingElse()
    {
        Assert.Null(Resolve("a.cob").SignEncoding);
        Assert.Equal(WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ibm, Resolve("a.cob", "--sign-encoding", "ibm").SignEncoding);
        Assert.Equal(WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ascii, Resolve("a.cob", "--sign-encoding=ascii").SignEncoding);
        Assert.Equal(WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ascii, Resolve("a.cob", "--sign-encoding", "ASCII").SignEncoding);
        Assert.Contains(Errors("a.cob", "--sign-encoding", "ebcdic"),
            m => m.Contains("--sign-encoding must be one of"));
        // The option must not swallow a following flag, the defect the whole file exists for.
        Assert.NotEmpty(Errors("a.cob", "--sign-encoding", "--run"));
    }

    /// <summary><c>--compat</c>: no mode is in force unless one is named, a mode includes <c>--permissive</c>, the edition does not change it, and a name that is no mode is an argument error.</summary>
    [Fact]
    public void Compat_DefaultsToNone_SelectsGnuCobol_AndRejectsAnythingElse()
    {
        Assert.Equal(CompatibilityMode.None, Resolve("a.cob").Edition.Compatibility);
        Assert.False(Resolve("a.cob", "--compat", "none").Edition.Permissive);
        Assert.Equal(CompatibilityMode.None, Resolve("a.cob", "--permissive").Edition.Compatibility);
        Assert.Equal(CompatibilityMode.GnuCobol, Resolve("a.cob", "--compat", "gnucobol").Edition.Compatibility);
        Assert.True(Resolve("a.cob", "--compat=GnuCOBOL").Edition.Permissive);
        Assert.Equal(85, Resolve("a.cob", "--compat", "gnucobol", "--std", "85").Edition.Year);
        Assert.Contains(Errors("a.cob", "--compat", "ibm"), m => m.Contains("--compat must be one of none, gnucobol"));
        Assert.NotEmpty(Errors("a.cob", "--compat", "--run"));
    }

    /// <summary><c>--strict</c> is the other end of the scale from <c>--permissive</c>: together, or with a compatibility mode, which includes
    /// <c>--permissive</c>, they are an argument error.</summary>
    [Fact]
    public void Strict_IsOneStepOfAcceptance_AndNotBesideTheOther()
    {
        Assert.Equal(Acceptance.Default, Resolve("a.cob").Edition.Acceptance);
        Assert.Equal(Acceptance.Strict, Resolve("a.cob", "--strict").Edition.Acceptance);
        Assert.Equal(Acceptance.Strict, Resolve("a.cob", "--strict", "--compat", "none", "--flag-extensions").Edition.Acceptance);
        Assert.Equal(Acceptance.Permissive, Resolve("a.cob", "--permissive").Edition.Acceptance);
        Assert.Contains("--strict refuses what --permissive accepts: give one of them.", Errors("a.cob", "--strict", "--permissive"));
        Assert.Contains("--strict refuses what --compat accepts: give one of them.", Errors("a.cob", "--strict", "--compat", "gnucobol"));
    }

    /// <summary>⛔ <c>--numeric-display</c> (owner decision PB3467) — the form DISPLAY gives a numeric
    /// operand, ISO §2023:14.9.11.4 GR1 / Annex A.1 item 56. An ABSENT option is the decimal form (GnuCOBOL 3.2.0's default),
    /// <c>digits</c> keeps the digit image, and anything else is a CLI argument error, as for <c>--sign-encoding</c>;
    /// the option must not swallow a following flag.</summary>
    [Fact]
    public void NumericDisplay_DefaultsToDecimal_SelectsDigits_AndRejectsAnythingElse()
    {
        Assert.Equal(WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Decimal, Resolve("a.cob").NumericDisplay);
        Assert.Equal(WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Decimal, Resolve("a.cob", "--numeric-display", "decimal").NumericDisplay);
        Assert.Equal(WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Digits, Resolve("a.cob", "--numeric-display=digits").NumericDisplay);
        Assert.Equal(WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm.Digits, Resolve("a.cob", "--numeric-display", "DIGITS").NumericDisplay);
        Assert.Contains(Errors("a.cob", "--numeric-display", "1"), m => m.Contains("--numeric-display must be one of"));
        Assert.Contains(Errors("a.cob", "--numeric-display", "ebcdic"), m => m.Contains("--numeric-display must be one of"));
        Assert.NotEmpty(Errors("a.cob", "--numeric-display", "--run"));
    }

    /// <summary>⛔ <c>--repository-update</c> (DESIGN-external-repository §9.1, §7.1, REPO-8) — whether the module
    /// carries its units' signatures for a later compilation's REPOSITORY paragraph to bind against. An ABSENT option is
    /// <c>on</c>, <c>off</c> writes a module with no signature, and anything else is a CLI argument error, as for
    /// <c>--sign-encoding</c>; the option must not swallow a following flag. It is the mechanism of §2014:8.13 p3 ("a mechanism that
    /// allows the user to specify whether to update the external repository"), so the driver options carry it.</summary>
    [Fact]
    public void RepositoryUpdate_DefaultsToOn_SelectsOff_AndRejectsAnythingElse()
    {
        Assert.True(Resolve("a.cob").RepositoryUpdate);
        Assert.True(Resolve("a.cob", "--repository-update", "on").RepositoryUpdate);
        Assert.False(Resolve("a.cob", "--repository-update", "off").RepositoryUpdate);
        Assert.False(Resolve("a.cob", "--repository-update=off").RepositoryUpdate);
        Assert.True(Resolve("a.cob", "--repository-update=ON").RepositoryUpdate);
        Assert.False(Resolve("a.cob", "--repository-update", "OFF").RepositoryUpdate);
        Assert.Contains(Errors("a.cob", "--repository-update", "yes"), m => m.Contains("--repository-update must be one of"));
        Assert.Contains(Errors("a.cob", "--repository-update", "1"), m => m.Contains("--repository-update must be one of"));
        Assert.NotEmpty(Errors("a.cob", "--repository-update", "--run"));
        Assert.True(Program.ToDriverOptions(Resolve("a.cob")).RepositoryUpdate);
        Assert.False(Program.ToDriverOptions(Resolve("a.cob", "--repository-update", "off")).RepositoryUpdate);
        Assert.True(Program.ToDriverOptions(Resolve("a.cob", "--repository-update", "off")).RepositoryCheck);
    }

    /// <summary><c>--repository-check</c>: §2014:8.13 p4, "The implementor shall provide a mechanism that allows the user to specify whether to flag differences in
    /// prototypes and definitions" (§2002:8.13 p5 and §2023:8.13 say the same). On unless the user says off, on/off in any case, anything else a CLI argument error;
    /// the driver options carry what the command line says.</summary>
    [Fact]
    public void RepositoryCheck_DefaultsToOn_SelectsOff_AndRejectsAnythingElse()
    {
        Assert.True(Program.ToDriverOptions(Resolve("a.cob")).RepositoryCheck);
        Assert.True(Program.ToDriverOptions(Resolve("a.cob", "--repository-check", "on")).RepositoryCheck);
        Assert.False(Program.ToDriverOptions(Resolve("a.cob", "--repository-check", "off")).RepositoryCheck);
        Assert.False(Program.ToDriverOptions(Resolve("a.cob", "--repository-check=OFF")).RepositoryCheck);
        Assert.True(Program.ToDriverOptions(Resolve("a.cob", "--repository-check", "off")).RepositoryUpdate);
        Assert.Contains(Errors("a.cob", "--repository-check", "yes"), m => m.Contains("--repository-check must be one of"));
        Assert.NotEmpty(Errors("a.cob", "--repository-check", "--run"));
    }

    /// <summary><c>--repository-definitions</c>: off unless the publisher asks (docs/OO_DESIGN.md, "A copy of an imported class", R1), on/off in any case, anything
    /// else a CLI argument error; the driver options carry what the command line says.</summary>
    [Fact]
    public void RepositoryDefinitions_DefaultsToOff_SelectsOn_AndRejectsAnythingElse()
    {
        Assert.False(Resolve("a.cob").RepositoryDefinitions);
        Assert.True(Resolve("a.cob", "--repository-definitions", "on").RepositoryDefinitions);
        Assert.True(Resolve("a.cob", "--repository-definitions=ON").RepositoryDefinitions);
        Assert.False(Resolve("a.cob", "--repository-definitions", "off").RepositoryDefinitions);
        Assert.True(Program.ToDriverOptions(Resolve("a.cob", "--repository-definitions", "on")).RepositoryDefinitions);
        Assert.Contains(Errors("a.cob", "--repository-definitions", "yes"), m => m.Contains("--repository-definitions must be one of"));
    }

    /// <summary><c>--source-format</c>: ISO §2023:7.3.24.3 GR2 "The default reference format of a
    /// compilation group is fixed form", so an ABSENT option is fixed form; <c>free</c> and <c>auto</c> are the
    /// §2023:4.2.10 GR3 selection of the nonstandard behavior; anything else is a CLI argument error.</summary>
    [Fact]
    public void SourceFormat_DefaultsToFixed_SelectsFreeOrAuto_AndRejectsAnythingElse()
    {
        const WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat Fixed = WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Fixed;
        Assert.Equal(Fixed, Resolve("a.cob").SourceFormat);
        Assert.Equal(Fixed, Resolve("a.cob", "--source-format", "fixed").SourceFormat);
        Assert.Equal(WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Free,
            Resolve("a.cob", "--source-format=FREE").SourceFormat);
        Assert.Equal(WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Auto,
            Resolve("a.cob", "--source-format", "auto").SourceFormat);
        Assert.Contains(Errors("a.cob", "--source-format", "variable"), m => m.Contains("--source-format must be one of"));
        Assert.NotEmpty(Errors("a.cob", "--source-format", "--run"));
    }

    /// <summary>kb/Work PB6834 — <c>--backend</c>: absent is the default, which <c>auto</c> also selects (the variable <c>WISEOWL_COBOL_BACKEND</c> is read only when it is set); each name <see cref="BackendNames"/> spells selects
    /// its back end, and <see cref="Backends.Create"/> constructs that one and no other; any other spelling (a wrong case, an
    /// enum member's name, an option token) is a CLI argument error naming every shipped back end. The help names the option
    /// and every back end.</summary>
    [Fact]
    public void Backend_HasOneDefaultThatAutoSelects_SelectsEachNamedBackEnd_AndRejectsAnythingElse()
    {
        Assert.Equal(BackendId.CSharp, Resolve("a.cob").Backend);
        Assert.Equal(BackendId.CSharp, Resolve("a.cob", "--backend", "auto").Backend);
        Assert.Equal(["auto", "csharp", "srm", "cecil"], BackendNames.All);
        foreach (BackendId id in Enum.GetValues<BackendId>())
        {
            CliOptions options = Resolve("a.cob", "--backend", BackendNames.Of(id));
            Assert.Equal(id, options.Backend);
            Assert.Equal(id, Backends.Create(options.Backend).Id);
        }

        Assert.Equal(BackendId.CilCecil, Resolve("a.cob", "--backend=cecil").Backend);
        foreach (string wrong in new[] { "SRM", "CilSrm", "roslyn", "" })
        {
            Assert.Contains(Errors("a.cob", "--backend", wrong),
                m => m.Contains("--backend must be one of auto, csharp, srm, cecil", StringComparison.Ordinal));
        }

        Assert.NotEmpty(Errors("a.cob", "--backend", "--run"));
        Assert.NotEmpty(Errors("a.cob", "--backend"));
        Assert.Throws<ArgumentOutOfRangeException>(() => Backends.Create((BackendId)99));
        string help = HelpOf("--help");
        Assert.Contains("--backend <auto|csharp|srm|cecil>", help);
    }

    /// <summary>kb/Work PB6855 — the variable <c>WISEOWL_COBOL_BACKEND</c>: without <c>--backend</c> it selects each back end <see cref="BackendNames"/> spells; a value that is no
    /// back end is a CLI argument error naming the VARIABLE (never a silent default), with or without another option that reads the selection; <c>--backend</c> wins over it, a valid
    /// option over an invalid variable too, and an empty variable is unset.</summary>
    [Fact]
    public void BackendVariable_SelectsWithoutTheOption_FailsLoudlyWhenInvalid_AndTheOptionWins()
    {
        foreach (BackendId id in Enum.GetValues<BackendId>())
            Assert.Equal(id, ResolveUnder(Under(BackendNames.Of(id)), "a.cob").Backend);
        Assert.Equal(BackendId.CSharp, ResolveUnder(Under(""), "a.cob").Backend);
        Assert.Equal(BackendId.CSharp, ResolveUnder(Under("auto"), "a.cob").Backend);

        foreach (string[] args in new[] { new[] { "a.cob" }, ["a.cob", "--emit-csharp"], ["a.cob", "--run"] })
        {
            Assert.Contains(ErrorsUnder(Under("bogus"), args),
                m => m.Contains("WISEOWL_COBOL_BACKEND must be one of auto, csharp, srm, cecil (got bogus)", StringComparison.Ordinal));
        }
        Assert.Throws<InvalidOperationException>(() => Program.BuildParser(Under("bogus")).Resolve(Program.BuildParser(Under("bogus")).Command.Parse(["a.cob"])));

        Assert.Equal(BackendId.CSharp, ResolveUnder(Under("cecil"), "a.cob", "--backend", "csharp").Backend);
        Assert.Equal(BackendId.CilSrm, ResolveUnder(Under("bogus"), "a.cob", "--backend", "srm").Backend);
        Assert.Contains(ErrorsUnder(Under("csharp"), "a.cob", "--backend", "bogus"),
            m => m.Contains("--backend must be one of auto, csharp, srm, cecil (got bogus)", StringComparison.Ordinal));
        Assert.DoesNotContain(ErrorsUnder(Under("csharp"), "a.cob", "--backend", "bogus"), m => m.Contains("WISEOWL_COBOL_BACKEND", StringComparison.Ordinal));
        // The variable's selection is judged as the option's is: --emit-csharp needs auto or csharp, whichever names the back end.
        Assert.NotEmpty(ErrorsUnder(Under("cecil"), "a.cob", "--emit-csharp"));
        Assert.Empty(ErrorsUnder(Under("cecil"), "a.cob", "--emit-csharp", "--backend", "auto"));
    }

    /// <summary>ISO §2023:4.2.10's warning mechanism is an OPT-IN: absent, a compile asks for nothing new; present
    /// (<c>--flag-extensions</c>, a bare switch that never swallows the token after it) it is carried to the driver
    ///.</summary>
    [Fact]
    public void FlagExtensions_IsAnOptIn_SwitchThatSwallowsNothing()
    {
        Assert.False(Resolve("a.cob").FlagExtensions);
        var on = Resolve("a.cob", "--flag-extensions", "--run");
        Assert.True(on.FlagExtensions);
        Assert.True(on.Run);
        Assert.Equal("a.cob", on.SourcePath);
    }

    /// <summary><c>--suppress NAME</c> (owner decision D20) is repeatable, takes one name per occurrence so it never
    /// swallows the source, and refuses a name no diagnostic answers to as an argument error.</summary>
    [Fact]
    public void Suppress_IsRepeatable_AndRefusesAnUnknownName()
    {
        Assert.Null(Resolve("a.cob").Suppress);
        var named = Resolve("--suppress", "COBOL2187", "--suppress", "recognized-not-implemented", "a.cob");
        Assert.Equal(["COBOL2187", "recognized-not-implemented"], named.Suppress);
        Assert.Equal("a.cob", named.SourcePath);
        Assert.Contains(Errors("a.cob", "--suppress", "COBOL9999X"), m => m.Contains("--suppress: 'COBOL9999X' is not a diagnostic"));
    }

    /// <summary><c>--conformance-checking on|off</c> (ISO §2023:4.2.2's suboption for the conformance rules) is on by
    /// default, takes one value, and refuses any other as an argument error.</summary>
    [Fact]
    public void ConformanceChecking_IsOnByDefault_AndTakesOnOrOff()
    {
        Assert.True(Resolve("a.cob").ConformanceChecking);
        Assert.True(Resolve("a.cob", "--conformance-checking", "on").ConformanceChecking);
        var off = Resolve("--conformance-checking", "off", "a.cob");
        Assert.False(off.ConformanceChecking);
        Assert.Equal("a.cob", off.SourcePath);
        Assert.Contains(Errors("a.cob", "--conformance-checking", "maybe"), m => m.Contains("--conformance-checking must be one of on, off"));
    }

    [Fact]
    public void Flags_And_Full_Sweep_Pattern()
    {
        // The version-continuity-sweep.sh invocation: SRC -o OUT --nist NAME --std 85 --permissive.
        var opts = Resolve("prog.cob", "-o", "p.dll", "--nist", "PROG", "--std", "85", "--permissive");
        Assert.Equal("prog.cob", opts.SourcePath);
        Assert.Equal("p.dll", opts.OutputPath);
        Assert.Equal("PROG", opts.NistTestName);
        Assert.Equal(EditionInfo.Of(85, permissive: true), opts.Edition);
        Assert.False(opts.Run);
    }

    /// <summary>The exit code says WHOSE error it is. A source the binding phase refuses (an edition
    /// diagnostic, a syntax rule the binder checks — COBOL1675 on an alphanumeric COMPUTE receiver) is a data/format
    /// error of the program, 65 like a parse error, never 70, the code of the compiler's own failure (the backend
    /// refusing its generated C#), which a conformance harness's adapter reads as the compiler having failed.</summary>
    [Theory]
    [InlineData(CompilerDriver.Outcome.Success, 0)]
    [InlineData(CompilerDriver.Outcome.SourceNotFound, 66)]
    [InlineData(CompilerDriver.Outcome.OutputNotWritable, 73)]
    [InlineData(CompilerDriver.Outcome.FrontendError, 65)]
    [InlineData(CompilerDriver.Outcome.BindError, 65)]
    [InlineData(CompilerDriver.Outcome.BackendError, 70)]
    [InlineData(CompilerDriver.Outcome.BackendRefused, 69)]
    public void EveryCompileOutcome_HasItsSysexitsCode(CompilerDriver.Outcome outcome, int code)
        => Assert.Equal(code, Program.ExitCode(outcome));

    /// <summary>Every outcome the driver can report has a code: a new one is named in <see cref="Program.ExitCode"/>
    /// before it ships, never left to a default.</summary>
    [Fact]
    public void NoCompileOutcome_IsLeftWithoutAnExitCode()
    {
        foreach (var outcome in Enum.GetValues<CompilerDriver.Outcome>())
            Assert.InRange(Program.ExitCode(outcome), 0, 73);
    }

    /// <summary>An exception a compiler pass throws reaches the user as a named internal error with the whole exception
    /// text and status 70, never the runtime's raw unhandled-exception output, and never the 65 of a refused program. The throw
    /// is made inside a command's action, the route <c>Parse(args).Invoke()</c> takes, so the test also holds that
    /// <c>System.CommandLine</c> does not swallow it first.</summary>
    [Fact]
    public void AnExceptionInsideACommand_IsReportedAsAnInternalCompilerError_WithStatus70()
    {
        var root = new RootCommand("probe");
        root.SetAction(new Func<ParseResult, int>(_ => throw new InvalidOperationException("the pass fell over")));
        var error = new StringWriter();

        int status = Program.RunGuarded(["x.cob", "--std", "2023"], () => root.Parse([]).Invoke(Program.InvocationWithoutDefaultHandler), error);

        Assert.Equal(70, status);
        Assert.Equal(Program.InternalErrorExitCode, status);
        string text = error.ToString();
        Assert.Contains("internal compiler error", text);
        Assert.Contains("cobol x.cob --std 2023", text);
        Assert.Contains("WiseOwl.Cobol.Tests.Unit.CliParserTests", text);   // the pass: the innermost compiler type that threw
        Assert.Contains("InvalidOperationException: the pass fell over", text);
        Assert.Contains(" at ", text);   // the stack is printed, not hidden
        Assert.Contains("https://github.com/WiseOwlSoftware/COBOL/issues/new/choose", text);   // where to report it
    }

    /// <summary>The batch verbs run their entries in a parallel loop, which wraps a throw in an
    /// <see cref="AggregateException"/>; the pass named is the one that threw, not the loop's wrapper.</summary>
    [Fact]
    public void AnExceptionInAParallelEntry_NamesThePassThatThrew()
    {
        var error = new StringWriter();

        int status = Program.RunGuarded(["check-batch", "m.tsv"], () =>
        {
            Parallel.For(0, 1, _ => FaultingEntry.Run());
            return 0;
        }, error);

        Assert.Equal(70, status);
        Assert.Contains($"internal compiler error: {typeof(FaultingEntry).FullName} threw AggregateException", error.ToString());
    }

    /// <summary>The pass that throws, a type of its own, so its name in the report is the inner exception's and not that of the caller
    /// of the loop.</summary>
    private static class FaultingEntry
    {
        [System.Runtime.CompilerServices.MethodImpl(System.Runtime.CompilerServices.MethodImplOptions.NoInlining)]
        internal static void Run() => throw new InvalidOperationException("entry fault");
    }

    /// <summary>A file of the compiler's own deployment that is missing or not whole (a runtime a stopped build leaves empty) is no
    /// defect of a pass: the user reads one line, the fault's own message naming the file and what replaces it, with status 72
    /// (EX_OSFILE), never an internal compiler error and its stack. A batch whose every entry met it reads the same line once.</summary>
    [Fact]
    public void ADeploymentFault_IsReportedAsItsOwnOneLine_WithStatus72()
    {
        const string message = "The Wise Owl COBOL compiler's runtime X:/r/WiseOwl.Cobol.Runtime.dll is not a whole assembly: the file is 0 bytes.";
        foreach (Func<int> invoke in (Func<int>[])[
                     () => throw new CompilerDeploymentException(message),
                     () => throw new AggregateException(new CompilerDeploymentException(message), new CompilerDeploymentException(message))])
        {
            var error = new StringWriter();

            int status = Program.RunGuarded(["x.cob"], invoke, error);

            Assert.Equal(72, status);
            Assert.Equal(Program.DeploymentFaultExitCode, status);
            Assert.Equal($"cobol: {message}{Environment.NewLine}", error.ToString());
        }
    }

    /// <summary>A batch in which another fault rode beside a deployment fault is an internal error, printed whole: the deployment
    /// line would hide the other.</summary>
    [Fact]
    public void ABatchWithAnotherFaultBesideADeploymentFault_IsAnInternalCompilerError()
    {
        var error = new StringWriter();

        int status = Program.RunGuarded(["check-batch", "m.tsv"], () => throw new AggregateException(
            new CompilerDeploymentException("torn"), new InvalidOperationException("the pass fell over")), error);

        Assert.Equal(Program.InternalErrorExitCode, status);
        Assert.Contains("internal compiler error", error.ToString());
        Assert.Contains("the pass fell over", error.ToString());
    }

    /// <summary>Memory the host did not give is no defect of the pass that asked for it: the user reads one line that says so, with status 71 (EX_OSERR), whatever wraps the failure: a type
    /// initializer that ran out of memory, a task, a system call that names it.</summary>
    [Fact]
    public void MemoryTheHostDidNotGive_IsReportedAsItself_WithStatus71()
    {
        var none = new OutOfMemoryException();
        foreach (Exception fault in (Exception[])[
                     none, new InsufficientMemoryException(), new TypeInitializationException("System.Threading.Tasks.Task", none), new AggregateException(none, none),
                     new IOException("The paging file is too small for this operation to complete.", unchecked((int)0x800705AF)),
                     new FileLoadException("Not enough memory resources are available to process this command.") { HResult = unchecked((int)0x80070008) }])
        {
            var error = new StringWriter();

            int status = Program.RunGuarded(["x.cob"], () => throw fault, error);

            Assert.Equal(71, status);
            Assert.StartsWith("cobol: out of memory: ", error.ToString(), StringComparison.Ordinal);
            Assert.DoesNotContain("internal compiler error", error.ToString(), StringComparison.Ordinal);
            Assert.Single(error.ToString().Split(Environment.NewLine, StringSplitOptions.RemoveEmptyEntries));
        }
    }

    /// <summary>A batch in which another fault rode beside a failed allocation is an internal error, printed whole.</summary>
    [Fact]
    public void ABatchWithAnotherFaultBesideAFailedAllocation_IsAnInternalCompilerError()
    {
        var error = new StringWriter();

        int status = Program.RunGuarded(["check-batch", "m.tsv"], () => throw new AggregateException(
            new OutOfMemoryException(), new InvalidOperationException("the pass fell over")), error);

        Assert.Equal(Program.InternalErrorExitCode, status);
        Assert.Contains("the pass fell over", error.ToString(), StringComparison.Ordinal);
    }

    /// <summary>A command that finishes passes its own status through the guard unchanged.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(65)]
    [InlineData(73)]
    public void ACommandThatReturns_KeepsItsStatus(int status)
    {
        var error = new StringWriter();

        Assert.Equal(status, Program.RunGuarded(["x.cob"], () => status, error));
        Assert.Equal("", error.ToString());
    }
}
