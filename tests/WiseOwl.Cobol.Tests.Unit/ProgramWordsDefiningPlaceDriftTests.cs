// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Unit.Listing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A vendor's word has the vendors' meaning only where the program names nothing with it (docs/conformance §3.2), and <c>ProgramWords</c> reads the program's names off the tokens, before the
/// parse. The grammar marks each place that defines a word with a <c>def</c> label (docs/rearchitecture/DESIGN-listing.md section 6.7.1), so the places come from the generated parser: each has a
/// program below that defines a word there (<see cref="EveryDefiningPlaceOfTheGrammar_HasItsProgram"/>), and one vendor word of each kind and each token type is written there
/// (<see cref="AVendorWordAProgramDefines_IsTheProgramsOwn"/>). The parse of the program is the oracle: the word is the program's own exactly where the parse defines it.
/// </summary>
public sealed class ProgramWordsDefiningPlaceDriftTests
{
    private const string Statement = "PROCEDURE DIVISION.\nMAIN-P.\n    DISPLAY \"A\" @.\n    STOP RUN.\n";

    private static string Program(string environment = "", string data = "", string procedure = Statement, string name = "PWDP") =>
        "IDENTIFICATION DIVISION.\nPROGRAM-ID. " + name + ".\n"
        + (environment.Length > 0 ? "ENVIRONMENT DIVISION.\n" + environment + "\n" : "") + (data.Length > 0 ? "DATA DIVISION.\n" + data + "\n" : "") + procedure;

    private static string Names(string clause) => Program("CONFIGURATION SECTION.\nSPECIAL-NAMES.\n    " + clause + ".");
    private static string Repository(string entry) => Program("CONFIGURATION SECTION.\nREPOSITORY.\n    " + entry + ".");
    private static string Storage(string entries) => Program(data: "WORKING-STORAGE SECTION.\n" + entries);
    private static string Communication(string clauses) => Program(data: "COMMUNICATION SECTION.\nCD CQ FOR " + clauses + ".");
    private static string Files(string select) =>
        Program("INPUT-OUTPUT SECTION.\nFILE-CONTROL.\n    SELECT " + select + ".", "FILE SECTION.\nFD F.\n01 R.\n   05 K PIC X.\n   05 L PIC X.");
    private static string Report(string entries) =>
        Program("INPUT-OUTPUT SECTION.\nFILE-CONTROL.\n    SELECT F ASSIGN TO \"F\".", "FILE SECTION.\nFD F REPORT IS RP.\nREPORT SECTION.\nRD RP.\n" + entries);

    /// <summary>What defines the word, the edition the program is of, and the program: @ stands for the word, and its last place is where the program refers to it.</summary>
    private static readonly (string Place, int Edition, string Program)[] Programs =
    [
        ("a program-name", 2023, Program(name: "@")),
        ("a function-name", 2023, "IDENTIFICATION DIVISION.\nFUNCTION-ID. @.\nDATA DIVISION.\nLINKAGE SECTION.\n01 R PIC X.\nPROCEDURE DIVISION RETURNING R.\n    DISPLAY @.\n    GOBACK.\n"),
        ("a class-name", 2023, "IDENTIFICATION DIVISION.\nCLASS-ID. @.\nEND CLASS @.\n"),
        ("a parameter of a class", 2023, "IDENTIFICATION DIVISION.\nCLASS-ID. C USING A @.\nEND CLASS C.\n"),
        ("an interface-name", 2023, "IDENTIFICATION DIVISION.\nINTERFACE-ID. @.\nEND INTERFACE @.\n"),
        ("a parameter of an interface", 2023, "IDENTIFICATION DIVISION.\nINTERFACE-ID. I USING @.\nEND INTERFACE I.\n"),
        ("a method-name", 2023, "IDENTIFICATION DIVISION.\nCLASS-ID. C.\nOBJECT.\nPROCEDURE DIVISION.\nMETHOD-ID. @.\nPROCEDURE DIVISION.\n    DISPLAY @.\nEND METHOD.\nEND OBJECT.\nEND CLASS C.\n"),
        ("a property of a method", 2023, "IDENTIFICATION DIVISION.\nCLASS-ID. C.\nOBJECT.\nPROCEDURE DIVISION.\nMETHOD-ID. GET PROPERTY @.\nDATA DIVISION.\nLINKAGE SECTION.\n01 R PIC X.\nPROCEDURE DIVISION RETURNING R.\n    DISPLAY @.\nEND METHOD.\nEND OBJECT.\nEND CLASS C.\n"),
        ("a mnemonic-name", 85, Names("CONSOLE IS @")),
        ("the condition-names of a switch", 85, Names("SWITCH-1 IS SW ON STATUS IS @")),
        ("the off condition-name of a switch", 85, Names("SWITCH-1 IS SW OFF STATUS IS @")),
        ("a class of characters", 85, Names("CLASS @ IS \"A\"")),
        ("an alphabet", 85, Names("ALPHABET @ IS STANDARD-1")),
        ("a symbolic character", 85, Names("SYMBOLIC CHARACTERS SC @ ARE 66 67")),
        ("a symbolic character with a constant ordinal", 2023, Names("SYMBOLIC CHARACTERS @ IS ORD-1")),
        ("a symbolic character among words alone", 2023, Names("SYMBOLIC CHARACTERS SC @")),
        ("a locale", 2002, Names("LOCALE @ IS \"fr-FR\"")),
        ("an ordering table", 2002, Names("ORDER TABLE @ IS \"T\"")),
        ("a dynamic-length structure", 2014, Names("DYNAMIC LENGTH STRUCTURE @ IS PREFIXED")),
        ("a function of the REPOSITORY", 2002, Repository("FUNCTION @ AS \"F\"")),
        ("a class of the REPOSITORY", 2002, Repository("CLASS @ AS \"C\"")),
        ("an interface of the REPOSITORY", 2002, Repository("INTERFACE @ AS \"I\"")),
        ("a program of the REPOSITORY", 2002, Repository("PROGRAM @ AS \"P\"")),
        ("a property of the REPOSITORY", 2002, Repository("PROPERTY @ AS \"Q\"")),
        ("a file", 85, Files("OPTIONAL @ ASSIGN TO \"F\"")),
        ("a record key", 2002, Files("F ASSIGN TO \"F\" ORGANIZATION IS INDEXED RECORD KEY IS @ SOURCE IS K L")),
        ("an alternate record key", 2002, Files("F ASSIGN TO \"F\" ORGANIZATION IS INDEXED RECORD KEY IS K ALTERNATE RECORD KEY IS @ SOURCE IS K L")),
        ("a data item", 85, Storage("01 @ PIC X.")),
        ("a subordinate item", 85, Storage("01 G.\n   05 A PIC X.\n   05 @ PIC X.")),
        ("a condition-name", 85, Storage("01 G PIC X.\n   88 @ VALUE \"A\".")),
        ("a constant", 2002, Storage("01 @ CONSTANT AS 5.")),
        ("a constant with no other name after it", 85, Storage("78 @ VALUE 5.")),
        ("a constant of the report section", 2002, Report("01 @ CONSTANT AS 5.\n01 TYPE DETAIL LINE 1.\n   05 COLUMN 1 PIC X VALUE \"A\".")),
        ("a constant of the screen section", 2002, Program(data: "SCREEN SECTION.\n01 @ CONSTANT AS 5.\n01 SC VALUE \"A\" LINE 1.")),
        ("an index", 85, Storage("01 G.\n   05 E PIC X OCCURS 3 INDEXED BY @.")),
        ("the second index of a list", 85, Storage("01 G.\n   05 E PIC X OCCURS 3 INDEXED BY IX @.")),
        ("an index after a comma", 85, Storage("01 G.\n   05 E PIC X OCCURS 3 INDEXED IX, @ VALUE \"A\".")),
        ("an index of a table of dynamic capacity", 2014, Storage("01 G.\n   05 E PIC X OCCURS DYNAMIC CAPACITY IN C1 INDEXED BY @.")),
        ("the capacity of a table", 2014, Storage("01 G.\n   05 E PIC X OCCURS DYNAMIC CAPACITY IN @ FROM 3 TO 9.")),
        ("the capacity of a table without IN", 2014, Storage("01 G.\n   05 E PIC X OCCURS DYNAMIC CAPACITY @ FROM 3 TO 9.")),
        ("a counter", 2002, Storage("01 G.\n   05 E PIC 9 OCCURS 3 VARYING @ FROM 1 BY 1.")),
        ("the second counter", 2002, Storage("01 G.\n   05 E PIC 9 OCCURS 3 VARYING A FROM 1 + 2 BY FUNCTION MAX (1 2) @ BY 2 PRESENT WHEN A = 1.")),
        ("a counter after a counter alone", 2002, Storage("01 G.\n   05 E PIC 9 OCCURS 3 VARYING A @.")),
        ("a counter of the report section", 2002, Report("01 TYPE DETAIL.\n   05 LINE 1 OCCURS 2 VARYING A FROM 1 @ BY 1.\n      10 COLUMN 1 PIC X VALUE \"A\".")),
        ("a report", 85, Program("INPUT-OUTPUT SECTION.\nFILE-CONTROL.\n    SELECT F ASSIGN TO \"F\".",
            "FILE SECTION.\nFD F REPORT IS @.\nREPORT SECTION.\nRD @.\n01 TYPE DETAIL LINE 1.\n   05 COLUMN 1 PIC X VALUE \"A\".")),
        ("a report group", 85, Report("01 @ TYPE DETAIL LINE 1.\n   05 COLUMN 1 PIC X VALUE \"A\".")),
        ("a sum counter", 85, Report("01 TYPE CONTROL FOOTING FINAL LINE 1.\n   05 @ COLUMN 1 PIC 99 SUM A.")),
        ("a screen item", 2002, Program(data: "SCREEN SECTION.\n01 SC.\n   05 @ LINE 1 VALUE \"A\".")),
        ("a paragraph", 85, Program(procedure: Statement + "@.\n    CONTINUE.\n").Replace("DISPLAY \"A\" @", "PERFORM @")),
        ("a section", 85, Program(procedure: "PROCEDURE DIVISION.\nS-1 SECTION.\nMAIN-P.\n    STOP RUN.\n@ SECTION.\nP-2.\n    PERFORM @.\n")),
        ("a cd-name", 85, Program(data: "COMMUNICATION SECTION.\nCD @ FOR INPUT.")),
        ("a data-name of a cd-name's series", 85, Communication("INITIAL INPUT A B @")),
        ("the queue of a cd-name", 85, Communication("INPUT SYMBOLIC QUEUE IS @")),
        ("the first sub-queue", 85, Communication("INPUT SYMBOLIC SUB-QUEUE-1 IS @")),
        ("the second sub-queue", 85, Communication("INPUT SYMBOLIC SUB-QUEUE-2 IS @")),
        ("the third sub-queue", 85, Communication("INPUT SYMBOLIC SUB-QUEUE-3 IS @")),
        ("the date of a message", 85, Communication("INPUT MESSAGE DATE IS @")),
        ("the time of a message", 85, Communication("INPUT MESSAGE TIME IS @")),
        ("the source of a message", 85, Communication("INPUT SYMBOLIC SOURCE IS @")),
        ("the terminal of a cd-name", 85, Communication("I-O SYMBOLIC TERMINAL IS @")),
        ("the length of a text", 85, Communication("INPUT TEXT LENGTH IS @")),
        ("the end key", 85, Communication("INPUT END KEY IS @")),
        ("the status key", 85, Communication("INPUT STATUS KEY IS @")),
        ("the count of the messages", 85, Communication("INPUT MESSAGE COUNT IS @")),
        ("the count of the destinations", 85, Communication("OUTPUT DESTINATION COUNT IS @")),
        ("an index of the destinations", 85, Communication("OUTPUT DESTINATION TABLE OCCURS 2 TIMES INDEXED BY @")),
        ("the error key", 85, Communication("OUTPUT ERROR KEY IS @")),
        ("the destination of a message", 85, Communication("OUTPUT SYMBOLIC DESTINATION IS @")),
    ];

    /// <summary>The defining places no program above has, each with why.</summary>
    private static readonly Dictionary<string, string> NoVendorWordStandsThere = new(StringComparer.Ordinal)
    {
        ["FileControlClauseGroupContext.defReservedGatedWord1"] = "a word the edition reserves, reported as one; no vendor word of these is reserved",
    };

    /// <summary>The vendors' words that <c>ProgramWords</c> is asked about, by kind.</summary>
    private static readonly (string Kind, IEnumerable<string> Words)[] VendorWords =
    [
        ("an option of a statement at a screen position", ScreenStatementOptions.Spellings),
        ("a spelling or a usage that stands for a keyword", VendorWordRewriter.Spellings),
        ("the register", [NonstandardExtensionRegister.TallyRegister]),
        ("the operator", ["EQUALS"]),
        ("a word of no vendor", ["W-X"]),
    ];

    /// <summary>One word of each kind for each token type the lexer gives the words of the kind, that the edition lets a program define.</summary>
    private static IEnumerable<string> WordsAt(EditionInfo edition) =>
        VendorWords.SelectMany(kind => kind.Words.Where(word => ReservedWordSet.Default.AdmitsAsUserWord(word, edition)).Order(StringComparer.Ordinal).DistinctBy(TypeOf)).Distinct();

    private static int TypeOf(string word) => new CobolLexer(new AntlrInputStream(word)).NextToken().Type;

    /// <summary>The tokens of <paramref name="text"/> as the parse is first given them.</summary>
    private static CommonTokenStream TokensOf(string text, EditionInfo edition) =>
        CobolTokenStream.Prepare(text, edition, TokenRetypes.None, () => new LexerErrorListener(), CobolTokenStream.NoDebuggingLines, rewriteZero: true, CobolTokenStream.Retype.WholeText).Tokens;

    /// <summary>The tree of <paramref name="text"/>, or null where it has a syntax error.</summary>
    private static CobolParserCore.CompilationGroupContext? Parse(string text, EditionInfo edition) => FragmentParse.ParseUnit(text, edition, CobolWordsMap.Empty);

    /// <summary>The fields of the generated contexts that label a defining place, as <c>Rule.label</c>.</summary>
    private static IEnumerable<(string Place, FieldInfo Field)> DefiningPlaces(Type context) =>
        context.GetFields(BindingFlags.Public | BindingFlags.Instance | BindingFlags.DeclaredOnly)
            .Where(field => GrammarNameSlots.IsClassified(field.Name) && field.Name.StartsWith("def", StringComparison.Ordinal)).Select(field => (context.Name + "." + field.Name, field));

    /// <summary>The defining places at which <paramref name="tree"/> has <paramref name="word"/>.</summary>
    private static HashSet<string> PlacesOf(IParseTree tree, string word)
    {
        HashSet<string> found = [];
        var open = new Stack<IParseTree>([tree]);
        while (open.TryPop(out var node))
        {
            if (node is ParserRuleContext context)
                foreach (var (place, field) in DefiningPlaces(context.GetType()))
                    if (field.GetValue(context) is { } defined && Words(defined).Contains(word, StringComparer.Ordinal)) found.Add(place);
            for (int i = 0; i < node.ChildCount; i++) open.Push(node.GetChild(i));
        }
        return found;

        static IEnumerable<string> Words(object defined) => defined switch
        {
            IToken token => [token.Text],
            ITerminalNode leaf => [leaf.Symbol.Text],
            ParserRuleContext rule => Enumerable.Range(0, rule.ChildCount).SelectMany(i => Words(rule.GetChild(i))),
            _ => [],
        };
    }

    [Fact]
    public void EveryDefiningPlaceOfTheGrammar_HasItsProgram()
    {
        var places = typeof(CobolParserCore).GetNestedTypes(BindingFlags.Public).Where(type => typeof(ParserRuleContext).IsAssignableFrom(type))
            .SelectMany(type => DefiningPlaces(type).Select(place => place.Place)).ToHashSet(StringComparer.Ordinal);
        Assert.NotEmpty(places);
        var written = Programs.SelectMany(program =>
        {
            var tree = Parse(program.Program.Replace("@", "W-X", StringComparison.Ordinal), EditionInfo.Of(program.Edition));
            Assert.True(tree is not null, $"{program.Place}: the program has a syntax error");
            var found = PlacesOf(tree, "W-X");
            Assert.True(found.Count > 0, $"{program.Place}: the parse defines the word nowhere");
            return found;
        }).ToHashSet(StringComparer.Ordinal);
        Assert.Equal([], places.Except(written).Except(NoVendorWordStandsThere.Keys).Order());
        Assert.Equal([], NoVendorWordStandsThere.Keys.Where(place => !places.Contains(place) || written.Contains(place)));
    }

    public static TheoryData<string> Places => [.. Programs.Select(program => program.Place)];

    [Theory]
    [MemberData(nameof(Places))]
    public void AVendorWordAProgramDefines_IsTheProgramsOwn(string place)
    {
        var (_, year, program) = Programs.Single(candidate => candidate.Place == place);
        var edition = EditionInfo.Of(year);
        List<string> wrong = [];
        foreach (string word in WordsAt(edition))
        {
            string text = program.Replace("@", word, StringComparison.Ordinal);
            var tokens = TokensOf(text, edition);
            if (Parse(text, edition) is not { } tree)
            {
                wrong.Add($"{word}: the program has a syntax error");
                continue;
            }
            bool defined = PlacesOf(tree, word).Count > 0, own = new ProgramWords(tokens, edition).Declares(text.LastIndexOf(word, StringComparison.Ordinal), word);
            // A context-sensitive word that begins a clause of a screen item is that clause (§2023:8.10); everywhere else the word is the name.
            if (!defined && place != "a screen item") wrong.Add($"{word}: the parse defines no such name");
            if (own != defined) wrong.Add($"{word}: {(own ? "the program's own, and the parse defines no such name" : "a vendor's, and the parse defines it")}");
            if (tokens.GetTokens().FirstOrDefault(token => token.Text == word && token.Type != TypeOf(word)) is { } retyped && own)
                wrong.Add($"{word}: the program's own, and the word of line {retyped.Line} became {CobolLexer.DefaultVocabulary.GetSymbolicName(retyped.Type)}");
        }
        Assert.True(wrong.Count == 0, $"{place}: {string.Join("; ", wrong)}");
    }
}
