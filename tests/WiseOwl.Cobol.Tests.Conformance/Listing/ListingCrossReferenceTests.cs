// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Xml.Linq;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Listing.Html;
using WiseOwl.Cobol.Listing.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance.Listing;

/// <summary>
/// The cross-reference (docs/rearchitecture/DESIGN-listing.md sections 6.7 and 6.7.1, section 10 item 4), held on a planted program whose
/// every expected value is written from its source text: each reference's line and column is where the test's own line writes the name,
/// and each use is how the statement's general rules treat the position: an ADD's identifier-2 is an addend whose sum is stored back in
/// it (§2023:14.9.2.4 GR1: the sum of the initial evaluation and identifier-2), so it is MODIFIED; a MOVE's receiving operand is WRITTEN and its
/// sending operand and every subscript READ; SET condition-name TO TRUE stores into the conditional variable, so the condition-name is
/// WRITTEN; SET index-name UP BY and STRING's POINTER operand read the item and store into it (MODIFIED), and STRING's INTO operand is
/// WRITTEN. A name the program declares and never references is flagged; a PERFORM ... THRU is two
/// edges of the PERFORM graph. The source lines carry each reference (<see cref="ListingLine.Names"/>) and a statement line's margin the
/// lines that define the names it uses; the text and the page render exactly them.
/// </summary>
public sealed class ListingCrossReferenceTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("listingxref");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private static readonly string[] Source =
    [
        "       IDENTIFICATION DIVISION.",                                             // 1
        "       PROGRAM-ID. XREF.",                                                    // 2
        "       ENVIRONMENT DIVISION.",                                                // 3
        "       INPUT-OUTPUT SECTION.",                                                // 4
        "       FILE-CONTROL.",                                                        // 5
        "           SELECT F ASSIGN TO \"xref.dat\" ORGANIZATION SEQUENTIAL.",         // 6
        "       DATA DIVISION.",                                                       // 7
        "       FILE SECTION.",                                                        // 8
        "       FD F.",                                                                // 9
        "       01 F-REC PIC X(4).",                                                   // 10
        "       WORKING-STORAGE SECTION.",                                             // 11
        "       01 WS-A PIC 9(3) VALUE 1.",                                            // 12
        "       01 WS-B PIC 9(3) VALUE 2.",                                            // 13
        "       01 FLAG PIC X VALUE \"N\".",                                           // 14
        "          88 FLAG-ON VALUE \"Y\".",                                           // 15
        "       01 TBL.",                                                              // 16
        "          05 T-N PIC 9 OCCURS 9 INDEXED BY IX.",                              // 17
        "       01 S PIC X(10).",                                                      // 18
        "       01 P PIC 99 VALUE 1.",                                                 // 19
        "       01 NEVER PIC X.",                                                      // 20
        "       PROCEDURE DIVISION.",                                                  // 21
        "       MAIN-P.",                                                              // 22
        "           ADD WS-A",                                                         // 23
        "               TO WS-B.",                                                     // 24
        "           MOVE T-N (T-N (1)) TO T-N (2).",                                   // 25
        "           SET FLAG-ON TO TRUE.",                                             // 26
        "           IF FLAG-ON PERFORM P1 THRU P2 END-IF.",                            // 27
        "           SET IX UP BY 1.",                                                  // 28
        "           STRING \"AB\" DELIMITED BY SIZE INTO S WITH POINTER P.",           // 29
        "           OPEN INPUT F.",                                                    // 30
        "           READ F AT END CONTINUE END-READ.",                                  // 31
        "           CLOSE F.",                                                         // 32
        "           STOP RUN.",                                                        // 33
        "       P1.",                                                                  // 34
        "           DISPLAY WS-B.",                                                    // 35
        "       P2.",                                                                  // 36
        "           EXIT.",                                                            // 37
    ];

    private ListingDocument Compile()
    {
        string path = Path.Combine(_dir, "xref.cob");
        File.WriteAllText(path, string.Join("\n", Source));
        var result = CompiledProgramCache.CompileCold(new CompilerDriver.Options(path, EditionInfo.Of(2023), Path.Combine(_dir, "xref.dll"),
            Listing: new ListingRequest(Formats: ListingFormats.Text | ListingFormats.Html | ListingFormats.Json) { Sections = ListingSectionSet.All }));
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        ListingJsonContract.AssertHolds(listing);
        return listing;
    }

    /// <summary>The <paramref name="nth"/> (1-based) place <paramref name="name"/> is written on source line <paramref name="line"/>: its
    /// line and 1-based character position, read off the test's own text.</summary>
    private static (int? Line, int? Column) At(int line, string name, int nth = 1)
    {
        string text = Source[line - 1];
        int at = -1;
        for (int i = 0; i < nth; i++) at = text.IndexOf(name, at + 1, StringComparison.Ordinal);
        Assert.True(at >= 0, $"'{name}' is not written {nth} time(s) on line {line}");
        return (line, at + 1);
    }

    private static ListingSymbol Symbol(ListingCrossReference xref, string name) => Assert.Single(xref.Symbols, s => s.Name == name);

    /// <summary>The one symbol of <paramref name="name"/> defined on listing line <paramref name="line"/>.</summary>
    private static ListingSymbol SymbolAt(ListingCrossReference xref, string name, int? line) =>
        Assert.Single(xref.Symbols, s => s.Name == name && s.References.Any(r => r.Use == ListingUse.Defined && r.Line == line));

    private static List<(int? Line, int? Column, ListingUse Use)> Uses(ListingSymbol symbol) =>
        [.. symbol.References.Select(r => (r.Line, r.Column, r.Use))];

    private ListingCrossReference CrossReferenceOf(string name, string[] source, int edition, bool permissive = false)
        => Assert.IsType<ListingCrossReference>(CompileOf(name, source, edition, permissive).CrossReference);

    private ListingDocument CompileOf(string name, string[] source, int edition, bool permissive)
    {
        string path = Path.Combine(_dir, name + ".cob");
        File.WriteAllText(path, string.Join("\n", source));
        var result = CompiledProgramCache.CompileCold(new CompilerDriver.Options(path, EditionInfo.Of(edition, permissive), Path.Combine(_dir, name + ".dll"),
            Listing: new ListingRequest(Formats: ListingFormats.Text | ListingFormats.Html | ListingFormats.Json) { Sections = ListingSectionSet.All }));
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        var listing = Assert.IsType<ListingDocument>(result.Listing);
        ListingJsonContract.AssertHolds(listing);
        return listing;
    }

    private static readonly string[] Registers =
    [
        "       IDENTIFICATION DIVISION.",                                             // 1
        "       PROGRAM-ID. REGS.",                                                    // 2
        "       ENVIRONMENT DIVISION.",                                                // 3
        "       INPUT-OUTPUT SECTION.",                                                // 4
        "       FILE-CONTROL.",                                                        // 5
        "           SELECT PRT ASSIGN TO \"pf.dat\" ORGANIZATION SEQUENTIAL.",          // 6
        "           SELECT RPT ASSIGN TO \"rf.dat\" ORGANIZATION SEQUENTIAL.",          // 7
        "       DATA DIVISION.",                                                       // 8
        "       FILE SECTION.",                                                        // 9
        "       FD PRT",                                                                // 10
        "           LINAGE IS 10 LINES.",                                              // 11
        "       01 PRT-REC PIC X(4).",                                                  // 12
        "       FD RPT REPORT IS R1.",                                                  // 13
        "       WORKING-STORAGE SECTION.",                                             // 14
        "       01 N PIC 9(4).",                                                       // 15
        "       REPORT SECTION.",                                                      // 16
        "       RD R1 PAGE LIMIT IS 20 LINES.",                                        // 17
        "       01 D1 TYPE DETAIL LINE PLUS 1.",                                       // 18
        "          05 COLUMN 1 PIC 99 SOURCE LINE-COUNTER.",                           // 19
        "       PROCEDURE DIVISION.",                                                  // 20
        "           MOVE LINAGE-COUNTER TO N.",                                        // 21
        "           MOVE 5 TO PAGE-COUNTER.",                                          // 22
        "           ADD 1 TO PAGE-COUNTER OF R1.",                                     // 23
        "           IF EXCEPTION-OBJECT = NULL DISPLAY N END-IF.",                     // 24
        "           STOP RUN.",                                                        // 25
    ];

    [Fact]
    public void AReferenceToASpecialRegister_IsOneOfTheRegisterItsFileOrReportDescribes()
    {
        var xref = CrossReferenceOf("regs", Registers, 2023);
        int Column(int line, string word) => Registers[line - 1].IndexOf(word, StringComparison.Ordinal) + 1;
        // §2023:13.18.34.4 GR7: "A LINAGE-COUNTER is generated by the presence of a LINAGE clause."
        var linage = Symbol(xref, "LINAGE-COUNTER");
        Assert.Equal(ListingSymbolKind.SpecialRegister, linage.Kind);
        Assert.Equal([(11, Column(11, "LINAGE"), ListingUse.Defined), (21, Column(21, "LINAGE-COUNTER"), ListingUse.Read)], Uses(linage));
        // A report's counters stand at its report description entry; a MOVE stores into the receiving PAGE-COUNTER and an ADD's
        // identifier-2 is read and stored.
        var line = Symbol(xref, "LINE-COUNTER");
        Assert.Equal([(17, Column(17, "RD"), ListingUse.Defined), (19, Column(19, "LINE-COUNTER"), ListingUse.Read)], Uses(line));
        var page = Symbol(xref, "PAGE-COUNTER");
        Assert.Equal([(17, Column(17, "RD"), ListingUse.Defined), (22, Column(22, "PAGE-COUNTER"), ListingUse.Written),
            (23, Column(23, "PAGE-COUNTER"), ListingUse.Modified)], Uses(page));
        // §2023:8.4.3.6: the standard describes EXCEPTION-OBJECT, so it has no definition in the source.
        var thrown = Symbol(xref, "EXCEPTION-OBJECT");
        Assert.Equal(ListingSymbolKind.PredefinedObject, thrown.Kind);
        Assert.Equal([(24, Column(24, "EXCEPTION-OBJECT"), ListingUse.Read)], Uses(thrown));
        // A register the program names nowhere is no symbol.
        Assert.Equal(3, xref.Symbols.Count(s => s.Kind == ListingSymbolKind.SpecialRegister));
    }

    [Fact]
    public void TheNamesOfTheLaterClauses_AreReferencedWhereTheClausesWriteThem_AndAQualifiedReceiverIsWritten()
    {
        string[] later =
        [
            "       IDENTIFICATION DIVISION.",                                     // 1
            "       PROGRAM-ID. LATR.",                                            // 2
            "       ENVIRONMENT DIVISION.",                                        // 3
            "       INPUT-OUTPUT SECTION.",                                        // 4
            "       FILE-CONTROL.",                                                // 5
            "           SELECT F ASSIGN TO \"latr.dat\" ORGANIZATION INDEXED",     // 6
            "               ACCESS MODE DYNAMIC",                                  // 7
            "               RECORD KEY IS FULLKEY SOURCE IS KB KA.",               // 8
            "       DATA DIVISION.",                                               // 9
            "       FILE SECTION.",                                                // 10
            "       FD F.",                                                        // 11
            "       01 REC.",                                                      // 12
            "           05 KA PIC X(2).",                                          // 13
            "           05 KB PIC X(2).",                                          // 14
            "       WORKING-STORAGE SECTION.",                                     // 15
            "       01 SHAPE TYPEDEF STRONG.",                                     // 16
            "           05 SIDES PIC 9.",                                          // 17
            "       01 SQUARE TYPE SHAPE.",                                        // 18
            "       01 AT-SHAPE TYPEDEF USAGE POINTER TO SHAPE.",                  // 19
            "       01 G.",                                                        // 20
            "           05 NM PIC X(6).",                                          // 21
            "       PROCEDURE DIVISION.",                                          // 22
            "       MAIN-P.",                                                      // 23
            "           MOVE \"**\" TO NM OF G (1:2).",                            // 24
            "           STRING \"AB\" DELIMITED BY SIZE INTO NM OF G.",            // 25
            "           READ F KEY IS FULLKEY.",                                   // 26
            "           START F KEY IS > FULLKEY.",                                // 27
            "           STOP RUN.",                                                // 28
        ];
        var xref = CrossReferenceOf("later", later, 2023);
        int Column(int line, string word) => later[line - 1].IndexOf(word, StringComparison.Ordinal) + 1;
        // §2023:8.3.2.2.24: the SOURCE phrase defines the record-key-name; READ and START name it.
        var key = Symbol(xref, "FULLKEY");
        Assert.Equal(ListingSymbolKind.RecordKeyName, key.Kind);
        Assert.Equal([(8, Column(8, "FULLKEY"), ListingUse.Defined), (26, Column(26, "FULLKEY"), ListingUse.Read),
            (27, Column(27, "FULLKEY"), ListingUse.Read)], Uses(key));
        // The TYPE clause and a restricted pointer's TO phrase write the type-name.
        var type = xref.Symbols.Single(s => s.Name == "SHAPE");
        Assert.Equal([(18, Column(18, "SHAPE"), ListingUse.Read), (19, Column(19, "TO SHAPE") + 3, ListingUse.Read)],
            Uses(type).Where(u => u.Item3 != ListingUse.Defined));
        // §2023:14.9.25.4 GR1 moves the sending operand to the receiving one, and §2023:14.9.43.4 GR3a transfers the characters to
        // identifier-3: both store into the item, whole or in part.
        Assert.Equal([(21, ListingUse.Defined), (24, ListingUse.Written), (25, ListingUse.Written)],
            Uses(Symbol(xref, "NM")).Select(u => (u.Item1, u.Item3)));
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AScreenName_IsListedWhereItsEntryDefinesIt_AndEachClauseAndStatementSaysHowItUsesTheItem(int edition)
    {
        string[] screens =
        [
            "       IDENTIFICATION DIVISION.",                                         // 1
            "       PROGRAM-ID. SCRN.",                                                // 2
            "       ENVIRONMENT DIVISION.",                                            // 3
            "       CONFIGURATION SECTION.",                                           // 4
            "       SPECIAL-NAMES.",                                                   // 5
            edition == 2002 ? "           CURSOR IS WS-CUR CRT STATUS IS WS-CRT."                // 6: the order of the edition's general format
                : "           CRT STATUS IS WS-CRT CURSOR IS WS-CUR.",
            "",                                                                   // 7
            "       INPUT-OUTPUT SECTION.",                                            // 8
            "       FILE-CONTROL.",                                                    // 9
            "           SELECT F ASSIGN TO \"scrn.dat\" ORGANIZATION RELATIVE",        // 10
            "               ACCESS MODE DYNAMIC RELATIVE KEY IS WS-REL",               // 11
            "               FILE STATUS IS WS-FS.",                                    // 12
            "       DATA DIVISION.",                                                   // 13
            "       FILE SECTION.",                                                    // 14
            "       FD F.",                                                            // 15
            "       01 REC PIC X(4).",                                                 // 16
            "       WORKING-STORAGE SECTION.",                                         // 17
            "       01 WS-CUR PIC 9(6) GLOBAL.",                                       // 18
            "       01 WS-CRT PIC X(4) GLOBAL.",                                       // 19
            "       01 WS-REL PIC 9(4).",                                              // 20
            "       01 WS-FS PIC XX.",                                                 // 21
            "       01 WS-IN PIC X(3).",                                               // 22
            "       01 WS-OUT PIC X(3).",                                              // 23
            "       01 WS-BOTH PIC X(3).",                                             // 24
            "       01 WS-LN PIC 99.",                                                 // 25
            "       SCREEN SECTION.",                                                  // 26
            "       01 S1 GLOBAL.",                                                    // 27
            "           05 F-FROM LINE WS-LN COLUMN 1 PIC X(3) FROM WS-OUT.",          // 28
            "           05 F-TO LINE 2 COLUMN 1 PIC X(3) TO WS-IN.",                   // 29
            "       01 S2.",                                                           // 30
            "           05 F-TO LINE 3 COLUMN 1 PIC X(3) USING WS-BOTH.",              // 31
            "           05 F-NONE LINE 4 COLUMN 1 PIC X VALUE \"V\".",                 // 32
            "       PROCEDURE DIVISION.",                                              // 33
            "       MAIN-P.",                                                          // 34
            "           DISPLAY S1 AT LINE NUMBER WS-LN COLUMN NUMBER 1.",             // 35
            "           ACCEPT F-TO OF S2.",                                           // 36
            "           SET F-TO IN S1 ATTRIBUTE BLINK ON.",                           // 37
            "           STOP RUN.",                                                    // 38
            "       IDENTIFICATION DIVISION.",                                         // 39
            "       PROGRAM-ID. INNR.",                                                // 40
            "       PROCEDURE DIVISION.",                                              // 41
            "       INNER-P.",                                                         // 42
            "           ACCEPT S1.",                                                   // 43
            "       END PROGRAM INNR.",                                                // 44
            "       END PROGRAM SCRN.",                                                // 45
        ];
        var listing = CompileOf("screens", screens, edition, permissive: false);
        var xref = Assert.IsType<ListingCrossReference>(listing.CrossReference);
        (int?, int?, ListingUse) At(int line, string word, ListingUse use) =>
            (line, screens[line - 1].LastIndexOf(word, StringComparison.Ordinal) + 1, use);

        // DISPLAY shows the screen, and the ACCEPT of the contained program names the GLOBAL screen of its container
        // (§2023:13.18.27.4 GR1). ACCEPT transfers what the operator enters (§2023:14.9.1.4 GR22).
        var s1 = Symbol(xref, "S1");
        Assert.Equal(ListingSymbolKind.ScreenName, s1.Kind);
        Assert.Equal([At(27, "S1", ListingUse.Defined), At(35, "S1", ListingUse.Read), At(43, "S1", ListingUse.Written)], Uses(s1));
        // Two screen items have one name, and the qualifier says which is the referenced one (§2023:8.4.2.2.2 format 5): SET turns an
        // attribute of the one on (§2023:14.9.39.4 GR11), and ACCEPT stores into the other.
        var to = xref.Symbols.Where(s => s.Name == "F-TO").ToList();
        Assert.Equal(2, to.Count);
        Assert.Equal([At(29, "F-TO", ListingUse.Defined), At(37, "F-TO", ListingUse.Written)], Uses(Assert.Single(to, s => s.References[0].Line == 29)));
        Assert.Equal([At(31, "F-TO", ListingUse.Defined), At(36, "F-TO", ListingUse.Written)], Uses(Assert.Single(to, s => s.References[0].Line == 31)));
        Assert.True(Symbol(xref, "F-NONE").Unreferenced);

        // DISPLAY moves the FROM item to the screen item (§2023:14.9.11.4 GR13), ACCEPT moves the screen item to the TO item, and both
        // are done with the USING item. LINE reads its identifier.
        Assert.Equal([At(28, "WS-OUT", ListingUse.Read)], References("WS-OUT"));
        Assert.Equal([At(29, "WS-IN", ListingUse.Written)], References("WS-IN"));
        Assert.Equal([At(31, "WS-BOTH", ListingUse.Modified)], References("WS-BOTH"));
        Assert.Equal([At(28, "WS-LN", ListingUse.Read), At(35, "WS-LN", ListingUse.Read)], References("WS-LN"));
        // ACCEPT stores the CRT status, and reads and stores the cursor locator (§2023:14.9.1.4 GR18, GR23). A statement of the file stores
        // the I-O status (§2023:12.4.5.8.4 GR1), and READ reads the relative key or stores into it (§2023:14.9.30.4 GR25).
        Assert.Equal([At(6, "WS-CRT", ListingUse.Written)], References("WS-CRT"));
        Assert.Equal([At(6, "WS-CUR", ListingUse.Modified)], References("WS-CUR"));
        Assert.Equal([At(12, "WS-FS", ListingUse.Written)], References("WS-FS"));
        Assert.Equal([At(11, "WS-REL", ListingUse.Modified)], References("WS-REL"));

        // Every format lists the name: the JSON contract is held by CompileOf, and the text and the HTML page print the kind's word.
        Assert.Contains(File.ReadLines(Path.Combine(_dir, "screens.lst")), row => row.Contains("SCREEN     F-NONE", StringComparison.Ordinal));
        var page = XDocument.Parse(File.ReadAllText(Path.Combine(_dir, "screens.lst.html")));
        Assert.Contains(page.Descendants("tr"), row => row.Elements("td").Select(cell => cell.Value).ToList() is var cells
            && cells.Contains("SCREEN") && cells.Contains("F-NONE"));

        IEnumerable<(int?, int?, ListingUse)> References(string name) => Uses(Symbol(xref, name)).Where(u => u.Use != ListingUse.Defined);
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void MethodNames_PropertyNames_AndTheNamesOfAParameterizedClass_AreListedWithTheReferencesTheCompilationResolves(int edition)
    {
        string[] classes =
        [
            "       IDENTIFICATION DIVISION.",
            "       CLASS-ID. ITM INHERITS FROM BASE.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BASE.",
            "       IDENTIFICATION DIVISION.",
            "       OBJECT.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 QTY PIC 99 PROPERTY.",
            "       01 TAG PIC 99.",
            "       PROCEDURE DIVISION.",
            "       IDENTIFICATION DIVISION.",
            "       METHOD-ID. SETUP.",
            "       PROCEDURE DIVISION.",
            "           MOVE 7 TO QTY.",
            "       END METHOD SETUP.",
            "       IDENTIFICATION DIVISION.",
            "       METHOD-ID. GET PROPERTY TAGP.",
            "       DATA DIVISION.",
            "       LINKAGE SECTION.",
            "       01 G PIC 99.",
            "       PROCEDURE DIVISION RETURNING G.",
            "           MOVE TAG TO G.",
            "       END METHOD.",
            "       IDENTIFICATION DIVISION.",
            "       METHOD-ID. SET PROPERTY TAGP.",
            "       DATA DIVISION.",
            "       LINKAGE SECTION.",
            "       01 V PIC 99.",
            "       PROCEDURE DIVISION USING V.",
            "           MOVE V TO TAG.",
            "       END METHOD.",
            "       END OBJECT.",
            "       END CLASS ITM.",
            "       IDENTIFICATION DIVISION.",
            "       CLASS-ID. HOLDER INHERITS FROM BASE USING ELEM.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BASE",
            "           CLASS ELEM.",
            "       IDENTIFICATION DIVISION.",
            "       OBJECT.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 HELD OBJECT REFERENCE ELEM.",
            "       PROCEDURE DIVISION.",
            "       IDENTIFICATION DIVISION.",
            "       METHOD-ID. KEEP.",
            "       DATA DIVISION.",
            "       LINKAGE SECTION.",
            "       01 X OBJECT REFERENCE ELEM.",
            "       PROCEDURE DIVISION USING X.",
            "           SET HELD TO X.",
            "       END METHOD KEEP.",
            "       END OBJECT.",
            "       END CLASS HOLDER.",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. MAINP.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BASE",
            "           CLASS ITM",
            "           CLASS HOLDER",
            "           CLASS IHOLD EXPANDS HOLDER USING ITM",
            "           CLASS BHOLD EXPANDS HOLDER USING BASE",
            "           PROPERTY QTY",
            "           PROPERTY TAGP.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 O OBJECT REFERENCE ITM.",
            "       01 H OBJECT REFERENCE IHOLD.",
            "       01 J OBJECT REFERENCE BHOLD.",
            "       01 B OBJECT REFERENCE BASE.",
            "       01 U OBJECT REFERENCE.",
            "       01 N PIC 99.",
            "       PROCEDURE DIVISION.",
            "       MAIN-P.",
            "           INVOKE ITM \"NEW\" RETURNING O.",
            "           INVOKE O \"SETUP\".",
            "           MOVE QTY OF O TO N.",
            "           MOVE 3 TO TAGP OF O.",
            "           ADD TAGP OF O TO N.",
            "           SET U TO O.",
            "           INVOKE U \"SETUP\".",
            "           INVOKE IHOLD \"NEW\" RETURNING H.",
            "           INVOKE H \"KEEP\" USING O.",
            "           INVOKE BHOLD \"NEW\" RETURNING J.",
            "           INVOKE J \"KEEP\" USING B.",
            "           STOP RUN.",
            "       END PROGRAM MAINP.",
        ];
        var listing = CompileOf("classes", classes, edition, permissive: false);
        var xref = Assert.IsType<ListingCrossReference>(listing.CrossReference);

        // A METHOD-ID defines the method-name, and its END METHOD marker repeats it (§2023:10.7.3 SR5). The literal of an INVOKE through a
        // described object names it. Through a universal object reference the method is found when the statement runs, so that literal refers to
        // no name, and no method is called unreferenced.
        var setup = Symbol(xref, "SETUP");
        Assert.Equal(ListingSymbolKind.Method, setup.Kind);
        Assert.Equal([At("METHOD-ID. SETUP.", "SETUP", ListingUse.Defined), At("END METHOD SETUP.", "SETUP", ListingUse.Read),
            At("INVOKE O \"SETUP\".", "\"SETUP\"", ListingUse.Read)], Uses(setup));
        Assert.DoesNotContain(xref.Symbols, s => s.Kind is ListingSymbolKind.Method or ListingSymbolKind.Property && s.Unreferenced);
        // The method New is the standard class BASE's (§2023:16.2.1), which no line of the source defines.
        var created = Assert.Single(xref.Symbols, s => s.Kind == ListingSymbolKind.Method && s.References.All(r => r.Use != ListingUse.Defined));
        Assert.Equal([Line("INVOKE ITM"), Line("INVOKE IHOLD"), Line("INVOKE BHOLD")], created.References.Select(r => r.Line ?? 0));

        // The GET and the SET PROPERTY method of one property-name define one property (§2023:11.7.4 GR6, GR7). The property of a PROPERTY clause
        // is its data item. The property-specifier of the program is the property-name an object property writes (§2023:8.4.3.9.3 SR1), which as a
        // receiving operand is stored into; the specifier refers to the property of the one class of the paragraph that has it.
        (int? Line, int?, ListingUse) defined = At("METHOD-ID. GET PROPERTY TAGP.", "TAGP", ListingUse.Defined), specified = At("PROPERTY TAGP.", "TAGP", ListingUse.Defined);
        var property = SymbolAt(xref, "TAGP", defined.Line);
        Assert.Equal(ListingSymbolKind.Property, property.Kind);
        Assert.Equal([defined, At("METHOD-ID. SET PROPERTY TAGP.", "TAGP", ListingUse.Read), At("PROPERTY TAGP.", "TAGP", ListingUse.Read)], Uses(property));
        Assert.Equal([specified, At("MOVE 3 TO TAGP OF O.", "TAGP", ListingUse.Written), At("ADD TAGP OF O TO N.", "TAGP", ListingUse.Read)],
            Uses(SymbolAt(xref, "TAGP", specified.Line)));
        Assert.Equal([At("01 QTY PIC 99 PROPERTY.", "01 QTY", ListingUse.Defined), At("MOVE 7 TO QTY.", "QTY", ListingUse.Written), At("PROPERTY QTY", "QTY", ListingUse.Read)],
            Uses(SymbolAt(xref, "QTY", Line("01 QTY"))));
        Assert.Equal([At("PROPERTY QTY", "QTY", ListingUse.Defined), At("MOVE QTY OF O TO N.", "QTY", ListingUse.Read)],
            Uses(SymbolAt(xref, "QTY", At("PROPERTY QTY", "QTY", ListingUse.Defined).Item1)));

        // The parameterized class is defined by its CLASS-ID and named by its END CLASS marker and by the specifiers of its name, which the
        // EXPANDS phrases of the paragraph name (§2023:12.3.8.3 SR4); an expansion is defined by the specifier that creates it
        // (§2023:12.3.8.4 GR5), and an actual parameter is the specifier of its name. Within the definition the parameter-name is what the
        // source writes, so the references are the parameter-name's.
        Assert.Equal([At("CLASS-ID. HOLDER INHERITS FROM BASE USING ELEM.", "HOLDER", ListingUse.Defined), At("END CLASS HOLDER.", "HOLDER", ListingUse.Read),
            At("CLASS HOLDER", "HOLDER", ListingUse.Read)], Uses(SymbolAt(xref, "HOLDER", Line("CLASS-ID. HOLDER"))));
        Assert.Equal([At("CLASS HOLDER", "HOLDER", ListingUse.Defined), At("CLASS IHOLD EXPANDS HOLDER USING ITM", "HOLDER", ListingUse.Read),
            At("CLASS BHOLD EXPANDS HOLDER USING BASE", "HOLDER", ListingUse.Read)], Uses(SymbolAt(xref, "HOLDER", At("CLASS HOLDER", "HOLDER", ListingUse.Defined).Item1)));
        Assert.Equal([At("CLASS IHOLD EXPANDS HOLDER USING ITM", "IHOLD", ListingUse.Defined), At("01 H OBJECT REFERENCE IHOLD.", "IHOLD", ListingUse.Read),
            At("INVOKE IHOLD \"NEW\" RETURNING H.", "IHOLD", ListingUse.Read)], Uses(Symbol(xref, "IHOLD")));
        Assert.Equal([At("CLASS-ID. HOLDER INHERITS FROM BASE USING ELEM.", "ELEM", ListingUse.Defined), At("CLASS ELEM.", "ELEM", ListingUse.Read), At("01 HELD OBJECT REFERENCE ELEM.", "ELEM", ListingUse.Read),
            At("01 X OBJECT REFERENCE ELEM.", "ELEM", ListingUse.Read)], Uses(Symbol(xref, "ELEM")));
        Assert.Equal([At("CLASS-ID. ITM INHERITS FROM BASE.", "ITM", ListingUse.Defined), At("END CLASS ITM.", "ITM", ListingUse.Read),
            At("CLASS ITM", "ITM", ListingUse.Read)], Uses(SymbolAt(xref, "ITM", Line("CLASS-ID. ITM"))));
        Assert.Equal([At("CLASS ITM", "ITM", ListingUse.Defined), At("CLASS IHOLD EXPANDS HOLDER USING ITM", "ITM", ListingUse.Read),
            At("01 O OBJECT REFERENCE ITM.", "ITM", ListingUse.Read), At("INVOKE ITM \"NEW\" RETURNING O.", "ITM", ListingUse.Read)],
            Uses(SymbolAt(xref, "ITM", At("CLASS ITM", "ITM", ListingUse.Defined).Item1)));

        // The text of the parameterized class is written once, so each name it declares is one symbol, whichever expansion a reference is made
        // through. A data description entry stands at its level-number.
        Assert.Equal([At("METHOD-ID. KEEP.", "KEEP", ListingUse.Defined), At("END METHOD KEEP.", "KEEP", ListingUse.Read),
            At("INVOKE H \"KEEP\" USING O.", "\"KEEP\"", ListingUse.Read), At("INVOKE J \"KEEP\" USING B.", "\"KEEP\"", ListingUse.Read)], Uses(Symbol(xref, "KEEP")));
        Assert.Equal([At("01 HELD OBJECT REFERENCE ELEM.", "01 HELD", ListingUse.Defined), At("SET HELD TO X.", "HELD", ListingUse.Written)], Uses(Symbol(xref, "HELD")));
        Assert.Equal([At("01 X OBJECT REFERENCE ELEM.", "01 X", ListingUse.Defined), At("PROCEDURE DIVISION USING X.", "X", ListingUse.Read),
            At("SET HELD TO X.", "X", ListingUse.Read)], Uses(Symbol(xref, "X")));

        var text = File.ReadAllLines(Path.Combine(_dir, "classes.lst"));
        Assert.Contains(text, row => row.Contains("METHOD     SETUP", StringComparison.Ordinal));
        Assert.Contains(text, row => row.Contains("PROPERTY   TAGP", StringComparison.Ordinal));

        int Line(string content) => Array.FindIndex(classes, row => row.Contains(content, StringComparison.Ordinal)) + 1;
        (int?, int?, ListingUse) At(string content, string word, ListingUse use)
        {
            int line = Array.FindIndex(classes, row => row.Trim() == content) + 1;
            return (line, classes[line - 1].LastIndexOf(word, StringComparison.Ordinal) + 1, use);
        }
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheWordOfARepositorySpecifier_IsASymbolOfItsOwn_AndRefersToTheDefinitionItNames(int edition)
    {
        // The word a specifier declares can differ from the name of the definition: "literal-1, if specified, is the name of the class that is
        // externalized to the operating environment" (§2023:11.3.4 GR1), and the specifier's literal is that name (§2023:12.3.8.4 GR2).
        string[] source =
        [
            "       IDENTIFICATION DIVISION.",
            "       FUNCTION-ID. TWICE AS \"DOUBLE\".",
            "       DATA DIVISION.",
            "       LINKAGE SECTION.",
            "       01 V PIC 99.",
            "       01 R PIC 999.",
            "       PROCEDURE DIVISION USING V RETURNING R.",
            "           ADD V V GIVING R.",
            "       END FUNCTION TWICE.",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. SUBP AS \"SUBX\".",
            "       PROCEDURE DIVISION.",
            "           EXIT PROGRAM.",
            "       END PROGRAM SUBP.",
            "       IDENTIFICATION DIVISION.",
            "       INTERFACE-ID. SHOWS AS \"IFACE\".",
            "       PROCEDURE DIVISION.",
            "       END INTERFACE SHOWS.",
            "       IDENTIFICATION DIVISION.",
            "       CLASS-ID. CRATE AS \"BOX\" INHERITS FROM BASE.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BASE.",
            "       END CLASS CRATE.",
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. MAINP.",
            "       ENVIRONMENT DIVISION.",
            "       CONFIGURATION SECTION.",
            "       REPOSITORY.",
            "           CLASS BOXY AS \"BOX\"",
            "           INTERFACE FACE AS \"IFACE\"",
            "           PROGRAM CALLEE AS \"SUBX\"",
            "           FUNCTION DUO AS \"DOUBLE\".",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 O OBJECT REFERENCE BOXY.",
            "       01 F OBJECT REFERENCE FACE.",
            "       01 A PIC 99 VALUE 4.",
            "       01 N PIC 999.",
            "       PROCEDURE DIVISION.",
            "       MAIN-P.",
            "           CALL CALLEE.",
            "           COMPUTE N = FUNCTION DUO (A).",
            "           STOP RUN.",
            "       END PROGRAM MAINP.",
        ];
        var xref = CrossReferenceOf("words", source, edition);
        (string Word, string Specifier, string Reference, string Definition, string DefinedAt)[] specifiers =
        [
            ("BOXY", "CLASS BOXY", "REFERENCE BOXY", "CRATE", "CLASS-ID. CRATE"), ("FACE", "INTERFACE FACE", "REFERENCE FACE", "SHOWS", "INTERFACE-ID. SHOWS"),
            ("CALLEE", "PROGRAM CALLEE", "CALL CALLEE", "SUBP", "PROGRAM-ID. SUBP"), ("DUO", "FUNCTION DUO AS", "FUNCTION DUO (A)", "TWICE", "FUNCTION-ID. TWICE"),
        ];
        Assert.All(specifiers, s =>
        {
            Assert.Equal([(Line(s.Specifier), Column(s.Specifier, s.Word), ListingUse.Defined), (Line(s.Reference), Column(s.Reference, s.Word), ListingUse.Read)],
                Uses(Symbol(xref, s.Word)));
            Assert.Contains((Line(s.Specifier), Column(s.Specifier, s.Word), ListingUse.Read), Uses(Symbol(xref, s.Definition)));
            Assert.False(Symbol(xref, s.Definition).Unreferenced);
        });

        int? Line(string content) => Array.FindIndex(source, row => row.Contains(content, StringComparison.Ordinal)) + 1;
        int? Column(string content, string word) => source[Line(content)!.Value - 1].IndexOf(" " + word, StringComparison.Ordinal) + 2;
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnOperandThatNamesAnItemOfAnOpenDescription_AndTheOperandOfAnOmittedCondition_AreReferences(int edition)
    {
        string[] source =
        [
            "       IDENTIFICATION DIVISION.",
            "       PROGRAM-ID. OPENP.",
            "       DATA DIVISION.",
            "       WORKING-STORAGE SECTION.",
            "       01 R.",
            "          05 R-A PIC X(3).",
            "          05 R-B PIC X(4).",
            "          05 R-C PIC X(KL).",
            "       66 R-V RENAMES R-A THRU R-B.",
            "       01 KL CONSTANT AS LENGTH OF R-V.",
            "       01 KB CONSTANT AS BYTE-LENGTH OF R-B.",
            "       01 T TYPEDEF SELECT WHEN T-IS-A.",
            "          05 T-KEY PIC X(KB).",
            "             88 T-IS-A VALUE \"A\".",
            "       LINKAGE SECTION.",
            "       01 P PIC X.",
            "       PROCEDURE DIVISION USING OPTIONAL P.",
            "       MAIN-P.",
            "           IF P IS OMITTED DISPLAY R-C END-IF.",
            "           EXIT PROGRAM.",
            "       END PROGRAM OPENP.",
        ];
        var xref = CrossReferenceOf("open", source, edition);
        // Each is written where the name it refers to is not declared yet, or in a type declaration, which no statement refers into.
        Assert.Equal([(9, ListingUse.Defined), (10, ListingUse.Read)], Placed("R-V"));
        Assert.Equal([(7, ListingUse.Defined), (9, ListingUse.Read), (11, ListingUse.Read)], Placed("R-B"));
        Assert.Equal([(12, ListingUse.Read), (14, ListingUse.Defined)], Placed("T-IS-A"));
        Assert.Equal([(8, ListingUse.Read), (10, ListingUse.Defined)], Placed("KL"));
        Assert.Equal([(16, ListingUse.Defined), (17, ListingUse.Read), (19, ListingUse.Read)], Placed("P"));

        IEnumerable<(int, ListingUse)> Placed(string name) => Symbol(xref, name).References.Select(r => (r.Line ?? 0, r.Use));
    }

    [Fact]
    public void ARegisterOfAFileInAnotherProgram_IsTheRegisterThatFileDescribes()
    {
        string[] nested =
        [
            "       IDENTIFICATION DIVISION.",                                     // 1
            "       PROGRAM-ID. OUTR.",                                            // 2
            "       ENVIRONMENT DIVISION.",                                        // 3
            "       INPUT-OUTPUT SECTION.",                                        // 4
            "       FILE-CONTROL.",                                                // 5
            "           SELECT PRT ASSIGN TO \"pf.dat\" ORGANIZATION SEQUENTIAL.", // 6
            "       DATA DIVISION.",                                               // 7
            "       FILE SECTION.",                                                // 8
            "       FD PRT IS GLOBAL LINAGE IS 10 LINES.",                         // 9
            "       01 PRT-REC PIC X(4).",                                         // 10
            "       PROCEDURE DIVISION.",                                          // 11
            "       MAIN-P.",                                                      // 12
            "           DISPLAY LINAGE-COUNTER.",                                  // 13
            "           STOP RUN.",                                                // 14
            "       IDENTIFICATION DIVISION.",                                     // 15
            "       PROGRAM-ID. INNR.",                                            // 16
            "       PROCEDURE DIVISION.",                                          // 17
            "       MAIN-P.",                                                      // 18
            "           DISPLAY LINAGE-COUNTER.",                                  // 19
            "       END PROGRAM INNR.",                                            // 20
            "       END PROGRAM OUTR.",                                            // 21
        ];
        // §1985:X.4.2.4 GR1: the LINAGE-COUNTER of a file with the GLOBAL clause is a global name.
        var linage = Symbol(CrossReferenceOf("nested", nested, 85), "LINAGE-COUNTER");
        Assert.Equal([(9, ListingUse.Defined), (13, ListingUse.Read), (19, ListingUse.Read)], linage.References.Select(r => (r.Line ?? 0, r.Use)));
    }

    [Fact]
    public void AnAmbiguousReferenceUnderPermissive_IsOneOfTheFirstDeclaration()
    {
        string[] source =
        [
            "       IDENTIFICATION DIVISION.",                                         // 1
            "       PROGRAM-ID. AMBG.",                                                // 2
            "       DATA DIVISION.",                                                   // 3
            "       WORKING-STORAGE SECTION.",                                         // 4
            "       01 G1.",                                                           // 5
            "          05 A PIC 9 VALUE 1.",                                           // 6
            "          05 F PIC X.",                                                   // 7
            "             88 YES VALUE \"Y\".",                                        // 8
            "          05 T OCCURS 3 INDEXED BY IX PIC 9.",                            // 9
            "       01 G2.",                                                           // 10
            "          05 A PIC 9 VALUE 2.",                                           // 11
            "          05 F PIC X.",                                                   // 12
            "             88 YES VALUE \"Y\".",                                        // 13
            "          05 T OCCURS 3 INDEXED BY IX PIC 9.",                            // 14
            "       PROCEDURE DIVISION.",                                              // 15
            "           ADD 1 TO A.",                                                  // 16
            "           IF YES DISPLAY \"Y\" END-IF.",                                 // 17
            "           SET IX TO 1.",                                                 // 18
            "           STOP RUN.",                                                    // 19
        ];
        var xref = CrossReferenceOf("ambg", source, 2023, permissive: true);
        foreach (var (name, first, second, reference, use) in new[]
                 {
                     ("A", 6, 11, 16, ListingUse.Modified), ("YES", 8, 13, 17, ListingUse.Read), ("IX", 9, 14, 18, ListingUse.Written),
                 })
        {
            var symbols = xref.Symbols.Where(s => s.Name == name).ToList();
            Assert.Equal(2, symbols.Count);
            Assert.Equal([(first, ListingUse.Defined), (reference, use)],
                Assert.Single(symbols, s => s.References[0].Line == first).References.Select(r => (r.Line ?? 0, r.Use)));
            Assert.True(Assert.Single(symbols, s => s.References[0].Line == second).Unreferenced, name);
        }
    }

    /// <summary>The statistics count the cross-reference's names by class and their references by use; a listing without a cross-reference
    /// has nothing to count them from.</summary>
    [Fact]
    public void TheStatistics_CountTheNamesByClass_AndTheReferencesByUse()
    {
        var listing = CompileOf("regs2", Registers, 2023, permissive: false);
        var names = Assert.IsType<ListingNameStatistics>(listing.Statistics!.Names);
        // Read off the program: REGS; PRT and RPT; R1; the data entries PRT-REC, N and D1 (the entry of line 19 has no data-name); three
        // registers; EXCEPTION-OBJECT.
        int Of(ListingSymbolKind kind) => Assert.Single(names.Kinds, k => k.Kind == kind).Count;
        Assert.Equal((1, 2, 1, 3, 1), (Of(ListingSymbolKind.Program), Of(ListingSymbolKind.File), Of(ListingSymbolKind.Report),
            Of(ListingSymbolKind.SpecialRegister), Of(ListingSymbolKind.PredefinedObject)));
        Assert.Equal(listing.CrossReference!.Symbols.Count, names.Names);
        Assert.Equal(names.Names, names.Kinds.Sum(k => k.Count));
        // Written: N (line 21), PAGE-COUNTER (22). Modified: PAGE-COUNTER (23).
        int Used(ListingUse use) => Assert.Single(names.Uses, u => u.Use == use).Count;
        Assert.Equal((2, 1), (Used(ListingUse.Written), Used(ListingUse.Modified)));
        Assert.Equal(names.References, names.Uses.Sum(u => u.Count));
        Assert.Contains("REFERENCES", File.ReadAllText(Path.Combine(_dir, "regs2.lst")), StringComparison.Ordinal);
    }

    [Fact]
    public void EachReference_StandsWhereItIsWritten_WithTheUseItsPositionGives()
    {
        var xref = Assert.IsType<ListingCrossReference>(Compile().CrossReference);
        // The definition stands where its entry does: a data description entry at its level-number (section 6.6).
        Assert.Equal([(At(12, "01").Line, At(12, "01").Column, ListingUse.Defined), (At(23, "WS-A").Line, At(23, "WS-A").Column, ListingUse.Read)],
            Uses(Symbol(xref, "WS-A")));
        // ADD WS-A / TO WS-B on two lines: each use on its own line; identifier-2 is read and stored.
        Assert.Equal([(13, At(13, "01").Column, ListingUse.Defined), (24, At(24, "WS-B").Column, ListingUse.Modified),
            (35, At(35, "WS-B").Column, ListingUse.Read)], Uses(Symbol(xref, "WS-B")));
        // MOVE T-N (T-N (1)) TO T-N (2): the sending operand and its subscript are read, the receiving operand written.
        Assert.Equal([(17, At(17, "05").Column, ListingUse.Defined), (25, At(25, "T-N", 1).Column, ListingUse.Read),
            (25, At(25, "T-N", 2).Column, ListingUse.Read), (25, At(25, "T-N", 3).Column, ListingUse.Written)], Uses(Symbol(xref, "T-N")));
        Assert.Equal([(15, At(15, "88").Column, ListingUse.Defined), (26, At(26, "FLAG-ON").Column, ListingUse.Written),
            (27, At(27, "FLAG-ON").Column, ListingUse.Read)], Uses(Symbol(xref, "FLAG-ON")));
        // SET index-name UP BY changes the index-name by the increment (§2023:14.9.39.4 GR4b): the reference stands where it is written and
        // is MODIFIED, whatever holds the store (the index-name's cell is a field name, no place; section 6.7.1, "Store kind").
        Assert.Equal((28, At(28, "IX").Column, ListingUse.Modified), Uses(Symbol(xref, "IX"))[^1]);
        Assert.Equal((29, At(29, "INTO S").Column + 5, ListingUse.Written), Uses(Symbol(xref, "S"))[^1]);
        Assert.Equal((29, At(29, "POINTER P").Column + 8, ListingUse.Modified), Uses(Symbol(xref, "P"))[^1]);
        // A file's references carry their verb; a procedure's its transfer.
        // The FD's file-name is a reference to the file control entry's declaration (§2023:13.4.5.3 SR1), outside every statement.
        Assert.Equal([(9, (string?)null), (30, "OPEN"), (31, "READ"), (32, "CLOSE")],
            Symbol(xref, "F").References.Where(r => r.Use != ListingUse.Defined).Select(r => (r.Line ?? 0, r.Verb)));
        Assert.Equal([(27, (int?)At(27, "P1").Column, "PERFORM")],
            Symbol(xref, "P1").References.Where(r => r.Use != ListingUse.Defined).Select(r => (r.Line, r.Column, r.Verb)));
        Assert.True(Symbol(xref, "NEVER").Unreferenced);
        Assert.False(Symbol(xref, "WS-A").Unreferenced);
    }

    [Fact]
    public void ThePerformGraph_HasAnEdgePerProcedureAPerformNames_FromTheProcedureItIsWrittenIn()
    {
        var xref = Assert.IsType<ListingCrossReference>(Compile().CrossReference);
        int main = Symbol(xref, "MAIN-P").Id;
        Assert.Equal([(main, Symbol(xref, "P1").Id, 27), (main, Symbol(xref, "P2").Id, 27)],
            xref.Performs.Select(e => (e.From ?? 0, e.To, e.Line ?? 0)));
        Assert.Empty(xref.Calls);   // this program writes no CALL or CANCEL (ListingCallGraphTests holds the graph of one that does)
    }

    [Fact]
    public void ALinesNamesAndMargin_AreWhatTheCrossReferenceSaysOfIt_AndTheTextAndPageRenderThem()
    {
        var listing = Compile();
        var xref = listing.CrossReference!;
        foreach (var line in listing.Lines)
        {
            var expected = xref.Symbols.SelectMany(s => s.References.Where(r => r.Line == line.Number && r.Column is not null && r.Use != ListingUse.Defined)
                .Select(r => (r.Column!.Value, s.Id, r.Use))).OrderBy(n => n.Value).ToList();
            Assert.Equal(expected, line.Names.Select(n => (n.Column, n.Symbol, n.Use)).ToList());
        }
        // A statement line's margin: the lines that define the names it uses.
        Assert.Equal([12], listing.Lines[22].Margin!.Definitions);
        Assert.Equal([17], listing.Lines[24].Margin!.Definitions);
        Assert.Equal([15, 34, 36], listing.Lines[26].Margin!.Definitions.Order());
        string text = File.ReadAllText(Path.Combine(_dir, "xref.lst"));
        string row24 = Assert.Single(text.Split('\n'), r => r.StartsWith("    24 ", StringComparison.Ordinal));
        Assert.Equal(TextListingRenderer.DefinitionsMark + "13", row24[(TextListingRenderer.MarginColumn - 1)..]);
        // The page links each name on a source line to its definition's line.
        var page = XDocument.Parse(File.ReadAllText(Path.Combine(_dir, "xref.lst.html")));
        var row = page.Descendants().Single(e => (string?)e.Attribute("id") == HtmlAnchors.LineId(24));
        var link = Assert.Single(row.Descendants(), e => e.Name.LocalName == "a" && (string?)e.Attribute("class") == "nm");
        Assert.Equal("#" + HtmlAnchors.LineId(13), (string?)link.Attribute("href"));
        Assert.Equal("WS-B", link.Value);
        // The cross-reference section lists the symbol's references; its rows hold every symbol.
        Assert.Contains(page.Descendants(), e => (string?)e.Attribute("id") == HtmlAnchors.SymbolId(Symbol(xref, "WS-B").Id));
    }
}
