// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>
/// ⛔ THE FAILURE CONTRACT OF LOCALE-COLLATION RESOLUTION (kb/Work PB2773), one test per throw site. Every data problem
/// on the resolution path — a malformed site CLDR file (a negated UnicodeSet, broken XML), a malformed or stale site
/// <c>.tailor</c>, a collation the builder cannot number — is ONE type, <see cref="LocaleCollationException"/>, naming
/// its file; a problem with one RULE (a circular <c>[import]</c>, a <c>[before n]</c> with nothing before it) is listed
/// in <see cref="ResolvedLocaleCollation.Unsupported"/> and the rest of the collation is built. And every consumer
/// reaches its defined outcome instead of dying: <see cref="LocaleCollationResolver.ResolveLocale"/> records the failure over the
/// root order, <see cref="LocaleCollationResolver.TryGetOrderingTable"/> answers false, <see cref="LocaleCollationResolver.IsKnownLocale"/>
/// answers false, <see cref="CollationRuntime.Warmup"/> reports a Warning, and the compiler warns COBOL1662 naming the
/// file. Before, a malformed site <c>hu.xml</c> crashed the COMPILE of a legal ORDER TABLE program (FormatException) and a
/// stale <c>de.tailor</c> killed the first run unit at start-up under WISEOWL_COBOL_COLLATION_WARMUP (InvalidOperationException).
/// <para>The site files use the private-use language codes qaa–qad (BCP 47), which no CLDR file and no other test names,
/// so a test class running beside this one never resolves a real locale through a broken file of this one.</para>
/// </summary>
[Collection("process-globals")]   // sets WISEOWL_COBOL_CLDR_DIR / WISEOWL_COBOL_COLLATION_DIR and clears the process-global caches
public sealed class LocaleCollationFailureTests
{
    private static readonly string PrivateUse = char.ConvertFromUtf32(0xE000);

    [Fact]
    public void AMalformedSiteCldrFile_IsTheResolutionFailure_NamingTheFile()
    {
        using var site = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        string file = site.Write("qaa.xml", Ldml("qaa", "[suppressContractions [^a]]"));

        var resolved = LocaleCollationResolver.ResolveLocale("qaa");
        Assert.NotNull(resolved.Failure);
        Assert.Equal(file, resolved.Failure!.DataSource);
        Assert.Contains("negated UnicodeSets", resolved.Failure.Reason);
        Assert.Same(CollationTable.Root, resolved.Table);                   // the nearest available order
        Assert.Contains(resolved.Failure.Message, resolved.Unsupported);
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("qaa", out var table));
        Assert.Same(CollationTable.Root, table);
        Assert.False(LocaleCollationResolver.IsKnownLocale("qaa"));                 // not available in this environment
        Assert.Equal(file, Assert.Throws<LocaleCollationException>(() => LocaleManager.GetLocale("qaa")).DataSource);
        Assert.False(LocaleManager.TryGetLocale("qaa", out _));
    }

    [Fact]
    public void ASiteCldrFileThatIsNotXml_IsTheResolutionFailure_WithItsLine()
    {
        using var site = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        string file = site.Write("qaa.xml", "<ldml>\n<collations>\n<collation type=\"standard\">\n</ldml>\n");

        var failure = LocaleCollationResolver.ResolveLocale("qaa").Failure;
        Assert.NotNull(failure);
        Assert.Equal(file, failure!.DataSource);
        Assert.NotNull(failure.Line);
        Assert.IsType<System.Xml.XmlException>(failure.InnerException);
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("qaa", out _));
    }

    /// <summary>⛔ THE PARSER'S ONE CONTRACT IS <see cref="FormatException"/> (kb/Work PB6426): every malformed value a site
    /// file can hold — an escape past U+10FFFF or naming a surrogate, a hexadecimal escape too long for any code point, a
    /// starred range across the surrogates, a lone surrogate in a JSON string, a JSON property of the wrong kind — is the
    /// resolution failure naming the file. Each used to escape <c>CldrLocaleLoader.ReadFile</c>'s closed catch as an
    /// ArgumentOutOfRangeException, ArgumentException, OverflowException or InvalidOperationException and crash the compile
    /// of a legal ORDER TABLE program.</summary>
    [Theory]
    [InlineData("qaa.xml", "&a<\\UFFFFFFFF", "not a Unicode scalar value")]
    [InlineData("qaa.xml", "&a<\\uD800", "not a Unicode scalar value")]
    [InlineData("qaa.xml", "&a<'\\U00110000'", "not a Unicode scalar value")]
    [InlineData("qaa.xml", "&a<\\x{123456789ABCDEF01}", "not hexadecimal")]
    [InlineData("qaa.xml", "&a<*\\uD7FF-\\uE000", "spans the surrogates")]
    [InlineData("qaa.json", "{\"language\": \"qaa\", \"collations\": {\"standard\": \"&a<\\ud800\"}}", "lone surrogate")]
    [InlineData("qaa.json", "{\"language\": \"qaa\", \"collations\": {\"defaultCollation\": 5, \"standard\": \"&a<z\"}}", "'defaultCollation' must be a string")]
    [InlineData("qaa.json", "{\"language\": \"qaa\", \"collations\": [7]}", "must be an object")]
    public void AMalformedValueInASiteCldrFile_IsTheResolutionFailure(string name, string text, string reason)
    {
        using var site = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        string file = site.Write(name, name.EndsWith(".xml", StringComparison.Ordinal) ? Ldml("qaa", text) : text);

        var resolved = LocaleCollationResolver.ResolveLocale("qaa");
        Assert.NotNull(resolved.Failure);
        Assert.Equal(file, resolved.Failure!.DataSource);
        Assert.Contains(reason, resolved.Failure.Reason);
        Assert.IsType<FormatException>(resolved.Failure.InnerException);
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("qaa", out _));
    }

    [Fact]
    public void AStaleSiteTailoring_IsTheResolutionFailure_AndWarmupWarns()
    {
        using var site = new SiteDirectory(TailoringRules.EnvDirectory);
        string file = site.Write("qab.tailor", "@version 16.0.0\n");

        var failure = LocaleCollationResolver.ResolveLocale("qab").Failure;
        Assert.NotNull(failure);
        Assert.Equal(file, failure!.DataSource);
        Assert.Contains("UCA 16.0.0", failure.Reason);
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("qab", out _));
        Assert.Throws<LocaleCollationException>(() => CollationTable.Root.WithTailoring(TailoringRules.Load(file)));

        var status = CollationRuntime.Warmup("qab");                         // used to throw InvalidOperationException
        Assert.False(status.DefaultLocaleResolved);
        Assert.Contains("UCA 16.0.0", status.Warning);
    }

    [Fact]
    public void AMalformedSiteTailoring_IsTheResolutionFailure_WithItsLine()
    {
        using var site = new SiteDirectory(TailoringRules.EnvDirectory);
        string file = site.Write("qad.tailor", "@locale qad\nU+00F1 [25718 0020 0002\n");

        Assert.False(LocaleCollationResolver.IsKnownLocale("qad"));
        var failure = LocaleCollationResolver.ResolveLocale("qad").Failure;
        Assert.NotNull(failure);
        Assert.Equal(file, failure!.DataSource);
        Assert.Equal(2, failure.Line);
        Assert.Contains("unterminated", failure.Reason);
        Assert.Equal(2, Assert.Throws<LocaleCollationException>(() => TailoringRules.Load(file)).Line);
    }

    /// <summary>A locale with a SOUND collation file of its own and a stale site <c>.tailor</c> over it: the file made
    /// the tag known before the tailoring was ever read, so the locale answered available and every comparison under it
    /// ran in the root order the failed resolution carries, silently (train 1055 review, kb/Work PB2773).</summary>
    [Fact]
    public void ASoundCollationFile_UnderAStaleSiteTailoring_IsNotAvailable()
    {
        using var cldr = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        cldr.Write("qac.xml", Ldml("qac", "&a<z"));
        using var site = new SiteDirectory(TailoringRules.EnvDirectory);
        site.Write("qac.tailor", "@version 16.0.0\n");

        Assert.NotNull(LocaleCollationResolver.ResolveLocale("qac").Failure);
        Assert.False(LocaleCollationResolver.IsKnownLocale("qac"));
        Assert.False(LocaleCollationResolver.TryGetOrderingTable("qac", out _));
        Assert.False(LocaleManager.TryGetLocale("qac", out _));
    }

    [Fact]
    public void ACircularImport_IsARuleProblem_ListedAndSkipped()
    {
        using var site = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        site.Write("qac.xml", Ldml("qac", "&a<z [import qac-u-co-standard]"));

        var resolved = LocaleCollationResolver.ResolveLocale("qac");
        Assert.Null(resolved.Failure);
        Assert.Contains(resolved.Unsupported, u => u.Contains("circular [import]") && u.Contains("nothing imported"));
        Assert.True(resolved.Collator.Compare("z", "b") < 0);                // the rest of the collation is built: &a<z
        Assert.True(LocaleCollationResolver.TryGetOrderingTable("qac", out _));
    }

    [Fact]
    public void ABeforeResetWithNothingBeforeIt_IsARuleProblem_ListedAndSkipped()
    {
        // [first secondary ignorable] has tertiary weight 0, the lowest of its line: nothing is before it at level 3.
        var result = Build("&[before 3][first secondary ignorable]<<<" + PrivateUse + " &a<z");
        Assert.Contains(result.Unsupported, u => u.Contains("[before 3] has no position before"));
        Assert.True(new Collator(result.Table, result.Options).Compare("z", "b") < 0);   // the other rule applied
    }

    [Fact]
    public void ACollationTheBuilderCannotNumber_IsTheResolutionFailure()
    {
        // More relations after an implicit-weight position (a Han character's second element) than the fixed room
        // between two implicit weights: the line cannot be numbered, so there is no table to build.
        int room = (1 << CollationTable.Root.PrimaryShift) - 1;
        var rules = new StringBuilder("&").Append(char.ConvertFromUtf32(0x4E00));
        for (int i = 0; i <= room; i++) rules.Append('<').Append(char.ConvertFromUtf32(0xF0000 + i));
        var ex = Assert.Throws<LocaleCollationException>(() => Build(rules.ToString()));
        Assert.Contains("implicit-weight position", ex.Reason);
        Assert.IsType<NotSupportedException>(ex.InnerException);
    }

    [Fact]
    public void TheCompiler_WarnsCobol1662_NamingTheSiteFile_InsteadOfCrashing()
    {
        using var site = new SiteDirectory(CldrLocaleLoader.EnvDirectory);
        string file = site.Write("qaa.xml", Ldml("qaa", "[suppressContractions [^a]]"));
        string src = site.Write("ot.cob",
            "       IDENTIFICATION DIVISION.\n"
            + "       PROGRAM-ID. PB2773OT.\n"
            + "       ENVIRONMENT DIVISION.\n"
            + "       CONFIGURATION SECTION.\n"
            + "       SPECIAL-NAMES.\n"
            + "           ORDER TABLE QAAORD IS \"qaa\".\n"
            + "       PROCEDURE DIVISION.\n"
            + "           DISPLAY \"OK\"\n"
            + "           STOP RUN.\n");
        var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(site.Path, "ot.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(r.Success, string.Join("; ", r.Errors));
        Assert.Contains(r.Warnings, w => w.Contains("COBOL1662") && w.Contains(file) && w.Contains("negated UnicodeSets"));
    }

    /// <summary>A rule that places the digit zero after a letter (or after a tailored character) must not put
    /// <see cref="CollationTable.NumericLead"/> (the zero's primary - 1) on a character: the builder leaves the value
    /// below the zero's inserted primary slot unused (<c>Slot.ReservesValueBelow</c>, kb/Work PB4264). Under numeric
    /// ordering a number then sorts as the digit zero does, after every word of the letter it follows, never inside
    /// them.</summary>
    [Theory]
    [InlineData("&a < 0")]
    [InlineData("&a <  < 0")]
    [InlineData("&a <  << 0")]
    public void ADigitZeroTailoredAfterALetter_KeepsTheNumericLeadFree(string rules)
    {
        var table = Build(rules).Table;
        int a = CollationTable.Root.Lookup('a').Primary;
        Assert.True(table.Lookup('0').Primary > a);                       // the rule took effect: zero is after 'a'
        Assert.NotEqual(a, table.NumericLead.Primary);                    // … and the lead is not 'a''s primary
        var plain = new Collator(table);
        var numeric = plain.With(numericOrdering: true);
        foreach (var collator in new[] { plain, numeric })
        {
            Assert.True(collator.Compare("a", "0") < 0);
            Assert.True(collator.Compare("ab", "0") < 0);
            Assert.True(collator.Compare("0", "b") < 0);
        }
        Assert.True(numeric.Compare("ab", "1") < 0);                      // the PB4264 harm: '1' sorted inside the a-words
        Assert.True(numeric.Compare("1", "b") < 0);
        Assert.True(numeric.Compare("a", "1") < 0);
    }

    private static string Ldml(string language, string rules) =>
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?><ldml><identity><version number=\"1\"/><language type=\"" + language
        + "\"/></identity><collations><collation type=\"standard\"><cr><![CDATA[" + rules
        + "]]></cr></collation></collations></ldml>";

    private static CldrBuildResult Build(string rules)
    {
        var data = CldrParser.ParseXml(new MemoryStream(Encoding.UTF8.GetBytes(Ldml("qac", rules))), "test rules");
        var selection = new CldrCollationSelection(CldrLocaleTag.Parse("qac"), data, data, data.Find("standard"), "standard", []);
        return CldrTailoringBuilder.Build(selection, "qac");
    }

    /// <summary>A temporary site directory named by the environment variable it is created for, with every
    /// process-global locale and collation cache cleared on entry, after each write and on exit, so no test sees
    /// another's site files.</summary>
    private sealed class SiteDirectory : IDisposable
    {
        private readonly string _variable;
        private readonly string? _saved;

        public SiteDirectory(string variable)
        {
            _variable = variable;
            _saved = Environment.GetEnvironmentVariable(variable);
            Path = ScratchDirectory.Create("wiseowl-cobol-pb2773-");
            Environment.SetEnvironmentVariable(variable, Path);
            LocaleCollationResolver.ClearLocaleCache();
        }

        public string Path { get; }

        public string Write(string name, string content)
        {
            string file = System.IO.Path.Combine(Path, name);
            File.WriteAllText(file, content);
            LocaleCollationResolver.ClearLocaleCache();
            return file;
        }

        public void Dispose()
        {
            Environment.SetEnvironmentVariable(_variable, _saved);
            LocaleCollationResolver.ClearLocaleCache();
            ScratchDirectory.Remove(Path);
        }
    }
}
