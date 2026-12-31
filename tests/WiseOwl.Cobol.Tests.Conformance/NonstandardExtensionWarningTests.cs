// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ISO/IEC 1989:2023 §2023:4.2.10's warning mechanism, end to end: "An implementation shall provide a
/// warning mechanism that optionally may be invoked by the user at compile time to indicate use of a nonstandard
/// extension in a compilation group. This warning mechanism shall flag only extensions that are syntactically
/// distinguishable." Each leg below can fail on its own: the flag ON names the extension (COBOL2894) at every
/// edition that accepts it; the flag OFF compiles byte-identically to a compiler that never had the option; and the
/// STANDARD spelling beside each extension is never named, which is what "flag only extensions" means. The register
/// itself, its documentation and its use sites are held equal by <c>NonstandardExtensionRegisterDriftTests</c> (Unit).
/// </summary>
public sealed class NonstandardExtensionWarningTests
{
    private const string Code = "COBOL2894";

    private static string Prog(string data, string procedure) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. NSXPROG.\n"
        + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n" + data
        + "       PROCEDURE DIVISION.\n       MAIN-P.\n" + procedure + "           STOP RUN.\n";

    private static IReadOnlyList<Diagnostic> Warnings(string source, int edition, bool flag)
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, flagExtensions: flag);
        Assert.True(ok, $"--std {edition}: {string.Join("\n", errors)}");
        return warnings;
    }

    /// <summary>Every usage spelling of the register, at all four editions (the COMP-n family is a vendor spelling at
    /// every one of them): named with the flag, silent without it.</summary>
    [Theory]
    [InlineData("COMP-1", "", "USAGE COMP-1")]                       // a floating-point usage takes no PICTURE (COBOL1521)
    [InlineData("COMPUTATIONAL-2", "", "USAGE COMPUTATIONAL-2")]
    [InlineData("COMP-3", "PIC S9(4)", "USAGE COMP-3")]
    [InlineData("COMPUTATIONAL-4", "PIC S9(4)", "USAGE COMPUTATIONAL-4")]
    [InlineData("COMP-5", "PIC S9(4)", "USAGE COMP-5")]
    [InlineData("COMP-X", "PIC X(4)", "USAGE COMP-X")]
    [InlineData("USAGE COMPUTATIONAL-X", "PIC 9(4)", "USAGE COMPUTATIONAL-X")]
    [InlineData("SIGNED-SHORT", "", "USAGE SIGNED-SHORT")]
    [InlineData("UNSIGNED-SHORT", "", "USAGE UNSIGNED-SHORT")]
    [InlineData("SIGNED-INT", "", "USAGE SIGNED-INT")]
    [InlineData("USAGE IS UNSIGNED-INT", "", "USAGE UNSIGNED-INT")]
    [InlineData("SIGNED-LONG", "", "USAGE SIGNED-LONG")]
    [InlineData("UNSIGNED-LONG", "", "USAGE UNSIGNED-LONG")]
    [InlineData("BINARY-INT UNSIGNED", "", "USAGE BINARY-INT")]
    [InlineData("BINARY-LONG-LONG", "", "USAGE BINARY-LONG-LONG")]
    [InlineData("BINARY-C-LONG", "", "USAGE BINARY-C-LONG")]
    public void AVendorUsageSpelling_IsNamedWithTheFlagAndSilentWithout(string spelling, string picture, string named)
    {
        string source = Prog($"       01 X {picture} {spelling}.\n", "           CONTINUE.\n");
        foreach (int edition in EditionHarness.Editions)
        {
            var flagged = Warnings(source, edition, flag: true);
            Assert.True(flagged.Any(w => w.Code == Code && w.ToString().Contains(named)),
                $"--std {edition} --flag-extensions: {named} must draw {Code}; got [{string.Join(" | ", flagged)}]");
            Assert.DoesNotContain(Warnings(source, edition, flag: false), w => w.Code == Code);
        }
    }

    /// <summary>"Flag only extensions": the STANDARD spelling of each usage the vendor words stand for, and the bare
    /// COMP / COMPUTATIONAL ISO §2023:13.18.60.3 SR6 defines, are never named — even with the flag on.</summary>
    [Theory]
    [InlineData("COMP", 85)]
    [InlineData("COMPUTATIONAL", 85)]
    [InlineData("DISPLAY", 85)]
    [InlineData("BINARY", 2002)]
    [InlineData("PACKED-DECIMAL", 2002)]
    public void AStandardUsageSpelling_IsNeverNamed(string spelling, int introducedIn)
    {
        string source = Prog($"       01 X PIC S9(4) {spelling} VALUE 5.\n", "           DISPLAY X.\n");
        foreach (int edition in EditionHarness.Editions.Where(e => e >= introducedIn))
            Assert.DoesNotContain(Warnings(source, edition, flag: true), w => w.Code == Code);
    }

    /// <summary><c>GOBACK RETURNING</c> (§2023:14.9.18.2 has no such phrase) and <c>SET program-pointer TO ENTRY</c> (the
    /// words occur nowhere in the standard) are accepted from COBOL-2002, the edition that introduced the statements
    /// they extend; each is named at the ONE binder site that accepts it, program and method arm alike.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnExtendedPhraseOrStatement_IsNamedAtTheOneSiteThatAcceptsIt(int edition)
    {
        string gobackReturning = Prog("       77 RC PIC 99 VALUE 7.\n", "           GOBACK RETURNING RC.\n");
        Assert.Contains(Warnings(gobackReturning, edition, flag: true), w => w.Code == Code && w.Message.Contains("GOBACK RETURNING"));
        Assert.DoesNotContain(Warnings(gobackReturning, edition, flag: false), w => w.Code == Code);

        string setToEntry = Prog("       01 PP USAGE PROGRAM-POINTER.\n", "           SET PP TO ENTRY \"X\".\n");
        var flaggedSetToEntry = Warnings(setToEntry, edition, flag: true);
        Assert.Contains(flaggedSetToEntry, w => w.Code == Code && w.Message.Contains("SET 'PP' TO ENTRY"));
        // ⛔ The rendered half of the net sees WARNINGS too: the extension seam writes the caller's
        // string as the HEAD of COBOL2894, so an elided `SET … TO ENTRY` there is the failure that net exists to refuse.
        Assert.DoesNotContain(flaggedSetToEntry, w => ElidedMessageOpening.Rendered.IsMatch(w.ToString()));
        Assert.DoesNotContain(Warnings(setToEntry, edition, flag: false), w => w.Code == Code);

        // The standard forms of the same two jobs are not extensions.
        string standard = Prog("       01 PP USAGE PROGRAM-POINTER.\n", "           SET PP TO NULL.\n           GOBACK.\n");
        Assert.DoesNotContain(Warnings(standard, edition, flag: true), w => w.Code == Code);
    }

    /// <summary>The features with run-time behavior, at all four editions: each use is named once with the flag and is silent without it.</summary>
    [Theory]
    [InlineData("MOVE 4 TO RETURN-CODE.", "RETURN-CODE")]
    [InlineData("STOP RUN 0.", "STOP RUN")]
    [InlineData("EXIT PROGRAM RETURNING 4.", "EXIT PROGRAM RETURNING")]
    [InlineData("MOVE LENGTH OF X TO N.", "LENGTH OF X")]
    [InlineData("DISPLAY X UPON SYSERR.", "SYSERR")]
    [InlineData("ACCEPT X FROM ARGUMENT-VALUE.", "ARGUMENT-VALUE")]
    [InlineData("ACCEPT X FROM ENVIRONMENT \"X\".", "ACCEPT FROM ENVIRONMENT")]
    [InlineData("ACCEPT N FROM OWN-COUNT ON EXCEPTION DISPLAY X.", "ON EXCEPTION")]
    [InlineData("ADD 1 TO TALLY.", "TALLY")]
    [InlineData("INITIALISE X.", "INITIALISE")]
    [InlineData("COMPUTE N = FUNCTION STORED-CHAR-LENGTH (X).", "FUNCTION STORED-CHAR-LENGTH")]
    [InlineData("MOVE FUNCTION CONCATENATE (X X) TO X.", "FUNCTION CONCATENATE")]
    [InlineData("MOVE FUNCTION SUBSTITUTE-CASE (X \"A\" \"B\") TO X.", "FUNCTION SUBSTITUTE-CASE")]
    [InlineData("MOVE FUNCTION HEX-OF (X) TO X.", "FUNCTION HEX-OF")]
    [InlineData("MOVE FUNCTION HEX-TO-CHAR (\"41\") TO X.", "FUNCTION HEX-TO-CHAR")]
    [InlineData("MOVE FUNCTION MODULE-ID TO X.", "FUNCTION MODULE-ID")]
    [InlineData("MOVE FUNCTION MODULE-CALLER-ID TO X.", "FUNCTION MODULE-CALLER-ID")]
    [InlineData("MOVE FUNCTION MODULE-DATE TO X.", "FUNCTION MODULE-DATE")]
    [InlineData("MOVE FUNCTION MODULE-TIME TO X.", "FUNCTION MODULE-TIME")]
    [InlineData("MOVE FUNCTION MODULE-FORMATTED-DATE TO X.", "FUNCTION MODULE-FORMATTED-DATE")]
    [InlineData("MOVE FUNCTION MODULE-SOURCE TO X.", "FUNCTION MODULE-SOURCE")]
    public void AVendorFeature_IsNamedWithTheFlagAndSilentWithout(string statement, string named)
    {
        string source = ProgWithNames("           " + statement + "\n");
        foreach (int edition in EditionHarness.Editions)
        {
            var flagged = Warnings(source, edition, flag: true).Where(w => w.Code == Code).ToList();
            Assert.Contains(named, Assert.Single(flagged).Message, StringComparison.Ordinal);
            Assert.DoesNotContain(Warnings(source, edition, flag: false), w => w.Code == Code);
        }
    }

    /// <summary>The same words as the program's own names, and the standard's statements of the same kind, are never named.</summary>
    [Theory]
    [InlineData("DISPLAY X UPON OWN-ERROR.")]
    [InlineData("ACCEPT N FROM OWN-COUNT.")]
    [InlineData("DISPLAY X UPON SYSOUT.")]
    [InlineData("DISPLAY ENVIRONMENT-NAME.")]
    [InlineData("COMPUTE N = FUNCTION LENGTH (X).")]
    [InlineData("ACCEPT X.")]
    public void AStandardFormOrTheProgramsOwnName_IsNeverNamed(string statement)
    {
        string source = ProgWithNames("           " + statement + "\n");
        foreach (int edition in EditionHarness.Editions)
            Assert.DoesNotContain(Warnings(source, edition, flag: true), w => w.Code == Code);
    }

    private static string ProgWithNames(string procedure) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. NSVPROG.\n"
        + "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n"
        + "           SYSERR IS OWN-ERROR ARGUMENT-NUMBER IS OWN-COUNT\n           CONSOLE IS SYSOUT.\n"
        + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 X PIC X(4).\n       01 N PIC 9(4).\n"
        + "       01 ENVIRONMENT-NAME PIC X VALUE \"E\".\n"
        + "       PROCEDURE DIVISION.\n       MAIN-P.\n" + procedure;

    /// <summary>⛔ THE WARNING CITES THE STANDARD OF THE EDITION IN FORCE: the warning mechanism of COBOL-85 is
    /// §1985:I.1.5.2.5.2's, and the standard that does not define the extension is ANSI X3.23-1985; from COBOL-2002 on it is
    /// ISO/IEC 1989 and that edition's clause on nonstandard extensions (§2002:3.1.8, §2014:3.2.9, §2023:4.2.10). Asked of the one seam every extension passes (<c>EditionContext.Extension</c>).</summary>
    [Theory]
    [InlineData(85, "ANSI X3.23-1985 does not define it (§1985:I.1.5.2.5.2)", "§2023:4.2.10")]
    [InlineData(2002, "ISO/IEC 1989 does not define it (§2002:3.1.8)", "§1985:")]
    [InlineData(2014, "ISO/IEC 1989 does not define it (§2014:3.2.9)", "§1985:")]
    [InlineData(2023, "ISO/IEC 1989 does not define it (§2023:4.2.10)", "§1985:")]
    public void TheWarning_CitesTheEditionInForce(int edition, string cites, string other)
    {
        string source = Prog("       01 X PIC S9(4) COMP-3.\n", "           CONTINUE.\n");
        var warning = Assert.Single(Warnings(source, edition, flag: true), w => w.Code == Code);
        Assert.Contains(cites, warning.ToString(), StringComparison.Ordinal);
        Assert.DoesNotContain(other, warning.ToString(), StringComparison.Ordinal);
    }

    private static string FileProg(string assign, string clauses) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. NSXPROG.\n"
        + "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT F ASSIGN TO " + assign + ".\n"
        + "       DATA DIVISION.\n       FILE SECTION.\n       FD  F" + clauses + ".\n       01  R PIC X(4).\n"
        + "       WORKING-STORAGE SECTION.\n       01  N PIC X(8) VALUE \"x.dat\".\n"
        + "       PROCEDURE DIVISION.\n       MAIN-P.\n           DISPLAY N.\n           STOP RUN.\n";

    /// <summary>The clauses, statements and source lines of other compilers that every edition accepts: each is named with the flag, as it is
    /// written, and draws no COBOL2894 without it.</summary>
    public static TheoryData<string, string> AcceptedAtEveryEdition => new()
    {
        { "RECORDING MODE IS F", FileProg("\"x.dat\"", " RECORDING MODE IS F") },
        { "RECORDING V", FileProg("\"x.dat\"", " RECORDING V") },
        { "BLOCK CONTAINS 0 RECORDS", FileProg("\"x.dat\"", " BLOCK CONTAINS 0 RECORDS") },
        { "ASSIGN TO DYNAMIC N", FileProg("DYNAMIC N", "") },
        { "ASSIGN TO EXTERNAL N", FileProg("EXTERNAL N", "") },
        { "level-number 78 entry 'K'", Prog("       78 K VALUE 5.\n", "           DISPLAY K.\n") },
        { "ID DIVISION", Prog("", "           CONTINUE.\n").Replace("IDENTIFICATION", "ID", StringComparison.Ordinal) },
        { "ACCEPT OMITTED", Prog("       01 X PIC X.\n", "           ACCEPT OMITTED.\n") },
        { "EJECT", Prog("       01 X PIC X.\n           EJECT\n", "           CONTINUE.\n") },
        { "SKIP2", Prog("       01 X PIC X.\n           SKIP2.\n", "           CONTINUE.\n") },
        { "TITLE \"T\"", Prog("       01 X PIC X.\n           TITLE \"T\".\n", "           CONTINUE.\n") },
        { "ORGANISATION", FileProg("\"x.dat\" ORGANISATION SEQUENTIAL", "") },
        { "SYNCHRONISED", Prog("       01 X PIC 9(4) BINARY SYNCHRONISED.\n", "           CONTINUE.\n") },
        { "compiler option line", "       CBL LIST\n" + Prog("", "           CONTINUE.\n") },
    };

    /// <summary>See <see cref="AcceptedAtEveryEdition"/>.</summary>
    [Theory]
    [MemberData(nameof(AcceptedAtEveryEdition))]
    public void AnExtensionOfEveryEdition_IsNamedWithTheFlagAndSilentWithout(string named, string source)
    {
        foreach (int edition in EditionHarness.Editions)
        {
            var flagged = Warnings(source, edition, flag: true).Where(w => w.Code == Code).ToList();
            Assert.True(flagged.Count == 1 && flagged[0].ToString().Contains(named, StringComparison.Ordinal),
                $"--std {edition} --flag-extensions: {named} must draw one {Code}; got [{string.Join(" | ", flagged)}]");
            Assert.DoesNotContain(Warnings(source, edition, flag: false), w => w.Code == Code);
        }
    }

    /// <summary>A standard form of the same clauses and entries is no extension, and neither is a word of the source lines that the program
    /// uses as a name of its own.</summary>
    [Fact]
    public void TheStandardFormsAndTheUsersOwnNames_AreNeverNamed()
    {
        string own = Prog("       01 ID PIC X VALUE \"I\".\n       01 TITLE PIC X VALUE \"T\".\n       01 CBL PIC X VALUE \"C\".\n",
            "           PERFORM EJECT.\n           DISPLAY\n           TITLE\n           ID CBL.\n           STOP RUN.\n       EJECT.\n           CONTINUE.\n");
        foreach (string source in new[] { own, FileProg("\"x.dat\"", " BLOCK CONTAINS 1 RECORDS RECORD CONTAINS 4 CHARACTERS") })
            foreach (int edition in EditionHarness.Editions)
                Assert.DoesNotContain(Warnings(source, edition, flag: true), w => w.Code is Code or "COBOL9843");
        Assert.DoesNotContain(Warnings(Prog("       01 K CONSTANT AS 5.\n", "           DISPLAY K.\n"), 2002, flag: true), w => w.Code == Code);
    }

    /// <summary>The warning about a CBL or PROCESS line names the options that change what a program does or how it is read apart from those
    /// that concern the listing, the object program or debugging, and there is one for all the lines of a source.</summary>
    [Fact]
    public void TheOptionsThatChangeResults_AreNamedFirst()
    {
        string source = "       CBL LIST,TRUNC(BIN)\n       PROCESS MAP ARITH(EXTEND)\n" + Prog("", "           CONTINUE.\n");
        foreach (int edition in EditionHarness.Editions)
        {
            string text = Assert.Single(Warnings(source, edition, flag: false), w => w.Code == "COBOL9842").ToString();
            int results = Math.Max(text.IndexOf("TRUNC(BIN)", StringComparison.Ordinal), text.IndexOf("ARITH(EXTEND)", StringComparison.Ordinal));
            int others = Math.Min(text.IndexOf("LIST", StringComparison.Ordinal), text.IndexOf("MAP", StringComparison.Ordinal));
            Assert.True(results > 0 && others > results, text);
        }
    }

    /// <summary>A fault in a level-number 78 entry, or in the use of its constant-name, is refused at every edition by a message that cites a rule of
    /// the edition in force: COBOL-85, which defines no constant entry, has the rule on language elements an implementation adds.</summary>
    [Theory]
    [InlineData("       78 K VALUE 5 + NOSUCH.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE 5 / 0.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE \"A\" + 1.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE K + 1.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE 5.\n       78 K VALUE 6.\n", "           DISPLAY K.\n")]
    [InlineData("       78 VALUE 6.\n", "           CONTINUE.\n")]
    [InlineData("       78 K VALUE NEXT.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE \"A\".\n       01 X PIC X(K).\n", "           DISPLAY X.\n")]
    [InlineData("       78 K VALUE 5.\n", "           ADD 1 TO K.\n")]
    [InlineData("       78 K VALUE HIGH-VALUES.\n", "           MOVE 1 TO K.\n")]
    [InlineData("       78 K VALUE HIGH-VALUES.\n       01 N PIC 9.\n", "           ADD K TO N.\n")]
    [InlineData("       78 K VALUE ALL \"A\".\n       01 X PIC X.\n", "           INSPECT X REPLACING ALL \"B\" BY K.\n")]
    [InlineData("       78 K VALUE ALL 5.\n", "           DISPLAY K.\n")]
    [InlineData("       78 K VALUE LENGTH OF NOSUCH.\n", "           DISPLAY K.\n")]
    public void AFaultOfALevel78Entry_IsRefusedByARuleOfTheEditionInForce(string data, string procedure)
    {
        string source = Prog(data, procedure);
        foreach (int edition in EditionHarness.Editions)
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
            Assert.False(ok, $"--std {edition}");
            EditionCitationNet.AssertCitesTheEditionInForce([.. errors.Select(e => e.ToString())], $"{edition}", $"--std {edition}");
        }
    }
}
