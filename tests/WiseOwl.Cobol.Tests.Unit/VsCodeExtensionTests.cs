// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.IO.Compression;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Listing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The Visual Studio Code extension the compiler ships (editors/vscode/), read from the package file the build makes, which is
/// what a user installs: its grammar colors a word as the compiler's tables class it and a program as the compiler reads it.
/// </summary>
public sealed class VsCodeExtensionTests : WiseOwlCobolTestBase
{
    private const string GrammarPath = "extension/syntaxes/cobol.tmLanguage.json";

    private static readonly Dictionary<string, string> Package = ReadPackage();

    private static Dictionary<string, string> ReadPackage()
    {
        using var zip = ZipFile.OpenRead(VsCodeCommand.ExtensionFile);
        return zip.Entries.ToDictionary(e => e.FullName, e =>
        {
            using var reader = new StreamReader(e.Open(), Encoding.UTF8);
            return reader.ReadToEnd();
        });
    }

    // ── the package ──────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ThePackage_HoldsTheExtension_OfTheCompilersVersion_AndNoProgram()
    {
        Assert.Equal(["[Content_Types].xml", "extension.vsixmanifest", "extension/LICENSE.txt", "extension/README.md", "extension/icon.png",
            "extension/language-configuration.json", "extension/package.json", GrammarPath], Package.Keys.Order(StringComparer.Ordinal));
        var package = JsonDocument.Parse(Package["extension/package.json"]).RootElement;
        string version = package.GetProperty("version").GetString()!;
        string compiler = System.Diagnostics.FileVersionInfo.GetVersionInfo(typeof(VsCodeCommand).Assembly.Location).ProductVersion!;
        // The last number is the patch times 1000 plus the number of the preview, or plus 999 for a release.
        var product = Regex.Match(compiler, @"^(\d+)\.(\d+)\.(\d+)(?:-preview\.(\d+))?(?:\+|$)");
        int last = int.Parse(product.Groups[3].Value, CultureInfo.InvariantCulture) * 1000
            + (product.Groups[4].Success ? int.Parse(product.Groups[4].Value, CultureInfo.InvariantCulture) : 999);
        Assert.Equal($"{product.Groups[1]}.{product.Groups[2]}.{last}", version);
        Assert.Equal(product.Groups[4].Success,
            Package["extension.vsixmanifest"].Contains("Microsoft.VisualStudio.Code.PreRelease", StringComparison.Ordinal));
        Assert.Equal(VsCodeCommand.ExtensionId, $"{package.GetProperty("publisher").GetString()}.{package.GetProperty("name").GetString()}");
        Assert.False(package.TryGetProperty("main", out _) || package.TryGetProperty("browser", out _), "the extension is declarative");
        Assert.Contains($"Id=\"wiseowl-cobol\" Version=\"{version}\" Publisher=\"wiseowlsoftware\"", Package["extension.vsixmanifest"], StringComparison.Ordinal);
        Assert.Contains("Apache License", Package["extension/LICENSE.txt"], StringComparison.Ordinal);
        Assert.Contains("extension/" + package.GetProperty("icon").GetString(), Package.Keys);

        // Every file package.json names is in the package, and the language it declares is the one the grammar is for.
        var contributes = package.GetProperty("contributes");
        var language = Assert.Single(contributes.GetProperty("languages").EnumerateArray().ToList());
        var grammar = Assert.Single(contributes.GetProperty("grammars").EnumerateArray().ToList());
        Assert.Equal([".cob", ".cbl", ".cobol", ".cpy"], language.GetProperty("extensions").EnumerateArray().Select(e => e.GetString()));
        Assert.Equal(("cobol", "cobol"), (language.GetProperty("id").GetString(), grammar.GetProperty("language").GetString()));
        Assert.Contains("extension/" + language.GetProperty("configuration").GetString()![2..], Package.Keys);
        Assert.Contains("extension/" + grammar.GetProperty("path").GetString()![2..], Package.Keys);
        Assert.Equal(grammar.GetProperty("scopeName").GetString(), JsonDocument.Parse(Package[GrammarPath]).RootElement.GetProperty("scopeName").GetString());
    }

    [Fact]
    public void ADoubleClick_TakesACobolWordWhole()
    {
        var pattern = JsonDocument.Parse(Package["extension/language-configuration.json"]).RootElement.GetProperty("wordPattern").GetProperty("pattern").GetString()!;
        Assert.Equal(["MOVE", "END-DATE", "TO", "größe", "2"], Regex.Matches("MOVE END-DATE TO größe(2).", pattern).Select(m => m.Value));
    }

    // ── the words ────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static string ScopeOf(TextMateTokenizer grammar, string line, string word)
    {
        var scopes = grammar.Line(line);
        int at = line.LastIndexOf(word, StringComparison.Ordinal);
        var all = Enumerable.Range(at, word.Length).Select(i => scopes[i][^1]).Distinct().ToList();
        return all.Count == 1 ? all[0] : string.Join(" + ", all);
    }

    /// <summary>The word lists of the grammar are the compiler's tables, both ways: each word of a table has the scope of its kind, and
    /// the same word with a hyphen and a letter more, which no table holds, that of a name.</summary>
    [Fact]
    public void EveryWordOfTheTables_IsColored_AndALongerWordIsAName()
    {
        var wrong = new List<string>();
        var grammar = new TextMateTokenizer(Package[GrammarPath]);
        void Expect(string line, string word, params string[] scopes)
        {
            if (ScopeOf(grammar, line, word) is var scope && !scopes.Contains(scope)) wrong.Add($"{word}: {scope}");
        }

        string[] keyword = ["keyword.control.statement.cobol", "keyword.other.clause.cobol", "constant.language.figurative.cobol"];
        foreach (string word in ReservedWords.Entries.Select(e => e.Word)) Expect($"           TO {word}", word, keyword);
        foreach (string word in ContextSensitiveWords.Entries.Select(e => e.Word)) Expect($"           TO {word}", word, [.. keyword, "keyword.other.context.cobol"]);
        foreach (string word in FunctionTable<string>.Functions.Select(IntrinsicFunctionNames.NameOf))
            Expect($"           TO FUNCTION {word}", word, "support.function.intrinsic.cobol");
        foreach (string word in CompilerDirectiveCatalog.Words) Expect($"       >>{word}", word, "keyword.control.directive.cobol");
        foreach (string word in ReservedWords.Entries.Select(e => e.Word + "-X").Concat(ReservedWords.Entries.Select(e => "X-" + e.Word)))
            Expect($"           TO {word}", word, "variable.other.cobol");
        Assert.Empty(wrong);
    }

    // ── programs, against the compiler's own reading ─────────────────────────────────────────────────────────────────────

    /// <summary>What the compiler reads a stretch of text as, and the scopes that say the same.</summary>
    private static string[] Said(ListingSpanClass read) => read switch
    {
        ListingSpanClass.SequenceArea => ["comment.line.sequence-area"],
        ListingSpanClass.IdentificationArea => ["comment.line.identification-area"],
        ListingSpanClass.Indicator => ["comment.line.indicator", "keyword.control.indicator"],
        ListingSpanClass.Comment => ["comment.line.indicator", "comment.line.floating"],
        ListingSpanClass.CommentEntry => ["comment.block.comment-entry"],
        ListingSpanClass.Directive => ["meta.preprocessor"],
        ListingSpanClass.ReservedWord or ListingSpanClass.ContextWord => ["keyword.control.statement", "keyword.other", "storage.type.usage", "constant.language"],
        ListingSpanClass.FunctionName => ["support.function.intrinsic", "entity.name.function.user"],
        ListingSpanClass.UserWord => ["variable.other", "entity.name"],
        ListingSpanClass.LevelNumber => ["constant.numeric.level-number"],
        ListingSpanClass.AlphanumericLiteral => ["string.quoted.double.cobol", "string.quoted.single.cobol", "string.quoted.double.hexadecimal"],
        ListingSpanClass.NationalLiteral => ["string.quoted.double.national"],
        ListingSpanClass.BooleanLiteral => ["string.quoted.double.boolean"],
        ListingSpanClass.NumericLiteral => ["constant.numeric.cobol"],
        ListingSpanClass.FigurativeConstant => ["constant.language.figurative"],
        ListingSpanClass.Picture => ["support.type.picture"],
        ListingSpanClass.Separator => ["punctuation."],
        ListingSpanClass.Operator => ["keyword.operator", "constant.numeric.cobol"],   // the sign of a literal is a token of its own to the lexer
        ListingSpanClass.PseudoText => [""],
        _ => throw new ArgumentOutOfRangeException(nameof(read), read, "no program here has it"),
    };

    private const string Fixed85 = """
        000100 IDENTIFICATION DIVISION.                                         PAYR0001
        000200 PROGRAM-ID. PAYROLL.                                             PAYR0001
        000300 AUTHOR. WISE OWL SOFTWARE, A COMMENT-ENTRY                       PAYR0001
        000400     THAT GOES ON HERE; MOVE IS NO STATEMENT IN IT.               PAYR0001
        000500* A comment line with a "quote                                    MOVE0001
        000600 DATA DIVISION.                                                   PAYR0001
        000700 WORKING-STORAGE SECTION.                                         PAYR0001
        000800 01  END-DATE             PIC X(8)     VALUE "20261231".          PAYR0001
        000900 01  WS-MOVE.                                                     PAYR0001
        001000     05  GROSS-PAY        PIC S9(7)V99 COMP   VALUE ZERO.         PAYR0001
        001100     05  NET-PAY          PICTURE IS $$$,$$9.99-.                 PAYR0001
        001200     05  RATE             PIC 9(7)V99.                            PAYR0001
        001300         88  IS-RICH      VALUE 1000000.00 THRU 9999999.99.       PAYR0001
        001400 01  LONG-TEXT            PIC X(90)    VALUE "A literal that goes PAYR0001
        001500-    "on ""in the next line"" with doubled quotes".               PAYR0001
        001600 PROCEDURE DIVISION.                                              PAYR0001
        001700 MAIN-LINE SECTION.                                               PAYR0001
        001800 START-UP.                                                        PAYR0001
        001900     MOVE FUNCTION CURRENT-DATE TO LONG-TEXT                      PAYR0001
        002000     PERFORM ADD-UP UNTIL GROSS-PAY > 12.50 OR END-DATE = SPACES  PAYR0001
        002100/ A page eject                                                    PAYR0001
        002200     MOVE ALL "*" TO END-DATE                                     PAYR0001
        002300     STOP RUN.                                                    PAYR0001
        002400 ADD-UP.                                                          PAYR0001
        002500     COMPUTE GROSS-PAY ROUNDED = GROSS-PAY * -1.07 + 1.5          PAYR0001
        002600     IF IS-RICH DISPLAY "It""s so" ELSE ADD 1 TO RATE.            PAYR0001
        """;

    private const string Free2023 = """
        *> Free form, begun without a directive
        identification division.
        program-id. shapes.
        environment division.
        configuration section.
        repository.
            function all intrinsic.
        data division.
        working-storage section.
        >>define with-hex as 1
        >>if with-hex is defined
        01  hex-text        pic x(4)   value x"41424344".
        >>end-if
        01  national-text   pic n(5)   value n"héllo".
        01  bits            pic 1(8)   usage bit value b"10100101".
        01  move-count      usage binary-long unsigned.
        01  größe           pic s9(3)v9 value -12.5.
        01  shown           usage display pic zz9.9-.
        procedure division.
        main.
            move function max (1, 2.5, function length(hex-text)) to move-count
            evaluate true
                when move-count >= 4 and größe not = zero   *> a floating "comment
                    display "ok" space shown(1:2) with no advancing
                when other
                    perform end-date 2 times
            end-evaluate
            goback.
        end-date.
            display quote 'it''s' high-values & x"00".
        >>source format is fixed
        000100 later.
        000200* the form changed                                                COMMENT
        000300     display "bye".                                               MOVE
               end program shapes.
        """;

    [Theory]
    [InlineData(Fixed85, 85, InitialReferenceFormat.Fixed)]
    [InlineData(Free2023, 2023, InitialReferenceFormat.Free)]
    public void AProgram_IsColoredAsTheCompilerReadsIt(string source, int edition, InitialReferenceFormat format)
    {
        string path = Path.Combine(TempDir, "colored.cob");
        File.WriteAllText(path, source);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(TempDir, "colored.dll"),
            SourceFormat: format, Listing: new ListingRequest(Path.Combine(TempDir, "colored"))), new RoslynBackend());
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));

        var grammar = new TextMateTokenizer(Package[GrammarPath]);
        var wrong = new List<string>();
        int judged = 0;
        foreach (var line in result.Listing!.Lines)
        {
            var scopes = grammar.Line(line.Text);
            foreach (var span in line.Spans)
            {
                string[] said = Said(span.Class);
                var differs = Enumerable.Range(span.Column - 1, span.Length)
                    .Where(i => !char.IsWhiteSpace(line.Text[i]) && !scopes[i].Exists(s => Array.Exists(said, p => s.StartsWith(p, StringComparison.Ordinal)))).ToList();
                judged++;
                if (differs.Count > 0)
                    wrong.Add($"line {line.Number}, {line.Text.Substring(span.Column - 1, span.Length)}: {span.Class} to the compiler, {string.Join(" ", scopes[differs[0]])} to the grammar");
            }
        }
        Assert.True(judged > 100, $"{judged} stretches of text were judged");
        Assert.Empty(wrong);
    }

    /// <summary>The form of a source nobody states: the first line that is not blank decides, and a line fixed form cannot hold corrects it.
    /// Free form can hold every line, so nothing but a directive ends it.</summary>
    [Theory]
    [InlineData("\n000100 MOVE A TO B.\n000200*NOTE", "NOTE", "comment.line.indicator.cobol")]
    [InlineData("       MOVE A TO B.\n      *NOTE", "NOTE", "comment.line.indicator.cobol")]
    [InlineData("MOVE A TO B\n    * NOTE", "NOTE", "variable.other.cobol")]
    [InlineData("          MOVE A TO B\nCOMPUTE A = NOTE", "NOTE", "variable.other.cobol")]
    [InlineData("       >>SOURCE FREE\nCOMPUTE A = B\n* NOTE", "NOTE", "variable.other.cobol")]
    [InlineData("*> free\n>>SOURCE FORMAT IS FIXED\nNOTED  MOVE A TO B.", "NOTED", "comment.line.sequence-area.cobol")]
    [InlineData("compute a = b\n      * NOTE", "NOTE", "variable.other.cobol")]
    [InlineData("*> free\n000200 * NOTE", "NOTE", "variable.other.cobol")]
    public void TheFirstLine_OrADirective_DecidesTheForm(string source, string word, string scope)
    {
        var grammar = new TextMateTokenizer(Package[GrammarPath]);
        string last = "";
        List<string>[] scopes = [];
        foreach (string line in source.Split('\n')) scopes = grammar.Line(last = line);
        Assert.Equal(scope, scopes[last.IndexOf(word, StringComparison.Ordinal)][^1]);
    }

    /// <summary>A literal that goes on in the next lines keeps its kind there, across comment lines and blank lines, and no line longer:
    /// the literal after it is one of its own (§2023:6.2.3.2 SR6, §2023:6.3.5).</summary>
    [Theory]
    [InlineData("move n\"ab\"-\n*> \"note\n\n  \"cd\"-\n  \"ef\" to x", "ef", "string.quoted.double.national.cobol")]
    [InlineData("move bx\"ab\"-\n  \"cd\" & \"ef\"", "ef", "string.quoted.double.cobol")]
    [InlineData("display n\"ab\"-\n  \"cd\"\n  \"ef\"", "ef", "string.quoted.double.cobol")]
    [InlineData("000100     MOVE N'AB'-\n000200* 'NOTE\n000300         'CD'-\n000400         'EF' TO X.", "EF", "string.quoted.double.national.cobol")]
    [InlineData("000100     DISPLAY N\"AB\"-\n000200         \"CD\"\n000300         \"EF\"", "EF", "string.quoted.double.cobol")]
    [InlineData("000100     MOVE B\"01\n000200/\n000300-    \"10\n000400-    \"11\" TO X.", "11", "string.quoted.double.boolean.cobol")]
    [InlineData("000100     MOVE \"01\n000200-    \"11\" TO X.", "11", "string.quoted.double.cobol")]
    [InlineData("000100     MOVE B\"01\" TO \"X\n000200-    \"11\" TO X.", "11", "string.quoted.double.cobol")]
    public void AContinuedLiteral_KeepsItsKind(string source, string piece, string scope)
    {
        var grammar = new TextMateTokenizer(Package[GrammarPath]);
        string last = "";
        List<string>[] scopes = [];
        foreach (string line in source.Split('\n')) scopes = grammar.Line(last = line);
        Assert.Equal(scope, scopes[last.LastIndexOf(piece, StringComparison.Ordinal)][^1]);
    }
}
