// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A REFUSAL CITES THE RULE OF THE EDITION BEING COMPILED, NOT THE 2023 LOCATOR. Each program is refused at
/// every edition for the same reason, and the message names that edition's clause and syntax-rule number: the RENAMES operand and
/// window rules (§2002:13.16.43.2, §2014:13.18.45.2, §2023:13.18.45.3) and the RECORD clause's DEPENDING item that is a table element
/// (§2002:8.4.1.2.2 SR5, §2014:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5).</summary>
public sealed class RefusalCitesItsEditionTests
{
    private const string Head =
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6072.\n";

    private const string Proc = "       PROCEDURE DIVISION.\n       MAIN.\n           STOP RUN.\n";

    /// <summary>RENAMES a level-01 record: <c>Neither data-name-2 nor data-name-3 shall refer to an entry that is described with
    /// level-number 1, 66, 77, or 88</c>, SR5 of the clause at each edition.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:13.16.43.2 SR5")]
    [InlineData(2014, "ISO §2014:13.18.45.2 SR5")]
    [InlineData(2023, "ISO §2023:13.18.45.3 SR5")]
    public void RenamesALevel1Entry_CitesTheEditionsSr5(int edition, string cite)
    {
        var errors = Compile(Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 REC.\n          05 A PIC X.\n"
            + "          66 AL RENAMES REC.\n" + Proc, edition);
        Assert.Contains(errors, e => e.Code.StartsWith("COBOL", StringComparison.Ordinal) && e.Message.Contains("(" + cite + ":"));
        Assert.DoesNotContain(edition < 2023 ? "§2023" : "§2002", string.Join("\n", errors));
    }

    /// <summary>RENAMES an item whose end does not follow data-name-2's end: the window rule is SR10 at 2002 (the clause has no
    /// CONSTANT RECORD rule), SR11 at 2014 and 2023.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:13.16.43.2 SR10")]
    [InlineData(2014, "ISO §2014:13.18.45.2 SR11")]
    [InlineData(2023, "ISO §2023:13.18.45.3 SR11")]
    public void RenamesWindowOrder_CitesTheEditionsRule(int edition, string cite)
    {
        var errors = Compile(Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 REC.\n          05 A PIC X.\n"
            + "          05 B PIC X.\n          66 AL RENAMES B THRU A.\n" + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("(" + cite + ":"));
        Assert.DoesNotContain(edition < 2023 ? "§2023" : "§2002", string.Join("\n", errors));
    }

    /// <summary>The RECORD clause's DEPENDING item is a table element: the unsubscripted table element reference is
    /// <c>Each table element reference shall be subscripted</c>, §2002:8.4.1.2.2 SR5, §2014:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.4.1.2.2 SR5")]
    [InlineData(2014, "ISO §2014:8.4.1.2.2 SR5")]
    [InlineData(2023, "ISO §2023:8.4.2.3.3 SR5")]
    public void RecordDependingOnATableElement_CitesTheEditionsTableElementRule(int edition, string cite)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F1 ASSIGN TO \"f.dat\".\n       DATA DIVISION.\n       FILE SECTION.\n"
            + "       FD F1 RECORD VARYING FROM 1 TO 10 DEPENDING ON LEN.\n       01 R1 PIC X(10).\n"
            + "       WORKING-STORAGE SECTION.\n       01 TBL.\n          05 LEN PIC 99 OCCURS 2.\n" + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("DEPENDING ON") && e.Message.Contains("(" + cite + ")"));
        Assert.DoesNotContain(edition < 2023 ? "§2023" : "§2002", string.Join("\n", errors));
    }

    /// <summary>A zero-length literal in an ALPHABET clause. §2023:12.3.7.3 SR11 and §2014:12.3.6.2 SR11 bar it there; COBOL-2002's
    /// SR11 names the symbolic-character figurative constant alone, so at 2002 the literal's own length rule, "greater than zero"
    /// (§2002:8.3.1.2.1.2 SR1, the national literal's §2002:8.3.1.2.4.2 SR1), refuses it.</summary>
    [Theory]
    [InlineData(2002, "\"\"", "ISO §2002:8.3.1.2.1.2 SR1")]
    [InlineData(2002, "N\"\"", "ISO §2002:8.3.1.2.4.2 SR1")]
    [InlineData(2014, "\"\"", "ISO §2014:12.3.6.2 SR11")]
    [InlineData(2023, "\"\"", "ISO §2023:12.3.7.3 SR11")]
    public void ZeroLengthAlphabetLiteral_CitesTheEditionsRule(int edition, string literal, string cite)
    {
        string clause = literal.StartsWith('N') ? "ALPHABET A1 FOR NATIONAL IS " : "ALPHABET A1 IS ";
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n           "
            + clause + literal + ".\n" + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("zero-length") && e.Message.Contains("(" + cite + ")"));
    }

    /// <summary>A clause operand that is no data-name. The general format's data-name-n is "a user-defined word including
    /// qualification and subscription if needed" (§2014:5.2.3; COBOL-2014 has no 5.2.4 for it, and its Annex E.2 is no rule).</summary>
    [Theory]
    [InlineData(2002, "(ISO §2002:5.1.3)")]
    [InlineData(2014, "(ISO §2014:5.2.3)")]
    [InlineData(2023, "(ISO §2023:5.2.4)")]
    public void ClauseOperandThatIsARegister_CitesTheEditionsOperandClause(int edition, string cite)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F1 ASSIGN TO \"f.dat\".\n       DATA DIVISION.\n       FILE SECTION.\n"
            + "       FD F1 RECORD VARYING FROM 1 TO 10 DEPENDING ON LINAGE-COUNTER.\n       01 R1 PIC X(10).\n" + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("LINAGE-COUNTER is a special register") && (edition == 2002 || e.ToString().Contains(cite)));
        Assert.DoesNotContain("E.2", string.Join("\n", errors));
    }

    /// <summary>A subscripted LINAGE operand, which the clause refuses: the message quotes what the edition's operand clause
    /// says a data-name-n includes (§2002:5.1.3, §2014:5.2.3, §2023:5.2.4).</summary>
    [Theory]
    [InlineData(2014, "including qualification and subscription if needed\" (ISO §2014:5.2.3)")]
    [InlineData(2023, "including qualification and subscripting if needed\" (ISO §2023:5.2.4)")]
    public void SubscriptedLinageOperand_QuotesTheEditionsOperandClause(int edition, string words)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F1 ASSIGN TO \"f.dat\".\n       DATA DIVISION.\n       FILE SECTION.\n"
            + "       FD F1 LINAGE IS L(1) LINES.\n       01 R1 PIC X(10).\n       WORKING-STORAGE SECTION.\n       01 T.\n"
            + "          05 L PIC 99 OCCURS 2.\n" + Proc, edition);
        Assert.Contains(errors, e => e.ToString().Contains(words));
        Assert.DoesNotContain("E.2", string.Join("\n", errors));
    }

    /// <summary>An intrinsic function the REPOSITORY paragraph names, declared as a data-name: the prohibition is syntax rule 5
    /// of the user-defined words clause at each edition.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.3.1.1 SR5")]
    [InlineData(2014, "ISO §2014:8.3.1.1 SR5")]
    [InlineData(2023, "ISO §2023:8.3.2.1 SR5")]
    public void RepositoryIntrinsicAsUserWord_CitesTheEditionsSr5(int edition, string cite)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       REPOSITORY.\n"
            + "           FUNCTION ABS INTRINSIC.\n       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 ABS PIC X.\n"
            + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("(" + cite + ";"));
    }

    /// <summary>A reserved word declared as a data-name: syntax rule 1 of the user-defined words clause.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.3.1.1 SR1")]
    [InlineData(2014, "ISO §2014:8.3.1.1 SR1")]
    public void ReservedWordAsUserWord_CitesTheEditionsSr1(int edition, string cite)
    {
        var errors = Compile(Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 MOVE PIC X.\n" + Proc, edition);
        Assert.Contains(errors, e => e.Message.Contains("(" + cite + ")"));
    }

    /// <summary>A GLOBAL item's name declared twice: COBOL-2002 states the sentence under Qualification, of a "data-name"
    /// (§2002:8.4.1.1); COBOL-2014 and 2023 of a "name", under Uniqueness of reference.</summary>
    [Theory]
    [InlineData(2002, "the same data-name shall not be used as the name of an item possessing the global attribute", "ISO §2002:8.4.1.1")]
    [InlineData(2014, "the same name shall not be used both as the name of an item possessing the global attribute", "ISO §2014:8.4.1")]
    [InlineData(2023, "the same name shall not be used both as the name of an item possessing the global attribute", "ISO §2023:8.4.2.1")]
    public void GlobalNameDeclaredTwice_CitesTheEditionsSentence(int edition, string words, string cite)
    {
        var errors = Compile(Head + "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 X PIC X GLOBAL.\n"
            + "       01 X PIC X.\n" + Proc, edition);
        Assert.Contains(errors, e => e.ToString().Contains(words) && e.Message.Contains("(" + cite + ")"));
    }

    /// <summary>A class-name written with no identifier before it: the class condition's general format.</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.8.4.1.3.1")]
    [InlineData(2014, "ISO §2014:8.8.4.1.3.1")]
    [InlineData(2023, "ISO §2023:8.8.4.4.2")]
    public void ClassNameAloneAsACondition_CitesTheEditionsGeneralFormat(int edition, string cite)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n"
            + "           CLASS HEXA IS \"0\" THRU \"9\".\n       PROCEDURE DIVISION.\n       MAIN.\n"
            + "           IF HEXA CONTINUE END-IF.\n           STOP RUN.\n", edition);
        Assert.Contains(errors, e => e.Message.Contains("identifier-1 IS [NOT] class-name-1 (" + cite + ")"));
    }

    /// <summary>A sending operand where Format 1 of an arithmetic statement prints receivers: every edition's citation names the
    /// format the sentence is about.</summary>
    [Theory]
    [InlineData(2002, "ADD 1 TO 2", "ISO §2002:14.8.2.1 Format 1")]
    [InlineData(2014, "SUBTRACT 1 FROM 2", "ISO §2014:14.9.40.1 Format 1")]
    [InlineData(2023, "MULTIPLY 1 BY 2", "ISO §2023:14.9.26.2 Format 1")]
    public void ArithmeticReceiverThatIsALiteral_CitesTheStatementsFormat1(int edition, string statement, string cite)
    {
        var errors = Compile(Head + "       PROCEDURE DIVISION.\n       MAIN.\n           " + statement + ".\n           STOP RUN.\n", edition);
        Assert.Contains(errors, e => e.Message.Contains("Format 1 prints receiving identifiers only (" + cite + ")"));
    }

    /// <summary>WRITE and REWRITE state the FILE phrase's rules in the same words under different numbers, and each statement
    /// cites its own alone (kb/Work PB8400): literal-1's class (WRITE SR7 b); REWRITE SR10 b), SR9 b) at 2014) and no USAGE OBJECT
    /// REFERENCE item in identifier-1 (WRITE SR8; REWRITE SR12, SR11 at 2014).</summary>
    [Theory]
    [InlineData(2002, "WRITE", "5", "ISO §2002:14.8.47.2 SR7b")]
    [InlineData(2014, "WRITE", "5", "ISO §2014:14.9.47.2 SR7b")]
    [InlineData(2023, "WRITE", "5", "ISO §2023:14.9.51.3 SR7b")]
    [InlineData(2002, "REWRITE", "5", "ISO §2002:14.8.33.2 SR10b")]
    [InlineData(2014, "REWRITE", "5", "ISO §2014:14.9.33.2 SR9b")]
    [InlineData(2023, "REWRITE", "5", "ISO §2023:14.9.35.3 SR10b")]
    [InlineData(2002, "WRITE", "OBJ", "ISO §2002:14.8.47.2 SR8")]
    [InlineData(2014, "WRITE", "OBJ", "ISO §2014:14.9.47.2 SR8")]
    [InlineData(2023, "WRITE", "OBJ", "ISO §2023:14.9.51.3 SR8")]
    [InlineData(2002, "REWRITE", "OBJ", "ISO §2002:14.8.33.2 SR12")]
    [InlineData(2014, "REWRITE", "OBJ", "ISO §2014:14.9.33.2 SR11")]
    [InlineData(2023, "REWRITE", "OBJ", "ISO §2023:14.9.35.3 SR12")]
    public void FilePhraseOperand_CitesTheStatementsOwnRule(int edition, string statement, string operand, string cite)
    {
        var errors = Compile(Head + "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
            + "           SELECT F1 ASSIGN TO \"f.dat\".\n       DATA DIVISION.\n       FILE SECTION.\n"
            + "       FD F1.\n       01 R1 PIC X(10).\n       WORKING-STORAGE SECTION.\n       01 OBJ USAGE OBJECT REFERENCE.\n"
            + "       PROCEDURE DIVISION.\n       MAIN.\n           OPEN I-O F1.\n           " + statement + " FILE F1 FROM "
            + operand + ".\n           STOP RUN.\n", edition);
        var line = Assert.Single(errors, e => e.Code == "COBOL7352");
        Assert.Contains("(" + cite + ")", line.Message);
        Assert.DoesNotContain(statement == "WRITE" ? ":14.9.35." : ":14.9.51.", line.ToString());
        Assert.Equal(1, line.ToString().Split("§" + edition).Length - 1);
    }

    private static IReadOnlyList<Diagnostic> Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB6072_");
        try
        {
            string src = Path.Combine(dir, "pb6072u.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "pb6072u.dll"), CheckOnly: true, SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
            Assert.False(r.Success, "the source is non-conforming and must be rejected");
            return r.Diagnostics.Errors();
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
