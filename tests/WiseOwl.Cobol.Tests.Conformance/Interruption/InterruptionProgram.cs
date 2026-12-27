// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Tests.Conformance.Interruption;

/// <summary>
/// Writes the one COBOL source an edition's cells are packed into: the tracing function <c>TR</c>, the activated program and class, program units with a USE procedure for every
/// condition of the matrix (<c>IMXU1</c>, ...), and program units with none (<c>IMXN1</c>, ...). Each cell is a paragraph: it resets the items, executes its statement, and shows the items. The first
/// line of the standard input selects what runs: 0 executes every cell of <see cref="StatementForm.Cells"/>, and n the n-th cell of <see cref="StatementForm.EndingCells"/> alone.
/// </summary>
internal static class InterruptionProgram
{
    /// <summary>The items every cell shows, with the COBOL that displays each and the value <c>RESET-P</c> gives it.</summary>
    public static readonly IReadOnlyList<(string Name, string Display, string Initial)> Items =
    [
        ("A", "A", "10"), ("B1", "B(1)", "10"), ("B2", "B(2)", "10"), ("B3", "B(3)", "10"), ("C", "C", "10"), ("C3", "C3", "010"),
        ("S", "S", "--------"), ("P", "P", "01"), ("T", "T", "00"), ("U", "U", "ab,cd,ef"), ("X1", "X(1)", "x1"), ("X2", "X(2)", "x2"), ("X3", "X(3)", "x3"),
        ("FL", "FT", "NNN"),          // the conditional variables of CN
        ("ID", "IDS", "111"),         // the index data items ID1, as occurrence numbers
        ("G2", "G2T", "101010101010"),
        ("Q", "QS", "NNN"),           // the pointers PT: N null, S set
        ("R1", "RW(1)", "321"), ("R2", "RW(2)", "321"), ("R3", "RW(3)", "321"),
        ("FS", "SS", "--"),           // the FILE STATUS item after the statement
        ("HS", "HS", "--"),           // the FILE STATUS item as the handler saw it
        ("GS", "SG", "--"), ("MS", "SM", "--"),
        ("REC", "SR", "--"),          // the record area of F after the statement
        ("OUT", "OUTX", ""),          // the content of the file after the statement
        ("LC", "LC", "00"),           // LINE-COUNTER after the statement
    ];

    private const string Data = """
        01 TRIG PIC 9 EXTERNAL.
        01 FMODE PIC 9 EXTERNAL.
        01 SEL PIC 999 EXTERNAL.
        01 RSM PIC 9 VALUE 0.
        01 CELL-NO PIC 9(4) VALUE 0.
        01 FS PIC XX.
        01 GS PIC XX.
        01 MS PIC XX.
        01 RFS PIC XX.
        01 SS PIC XX.
        01 HS PIC XX.
        01 SG PIC XX.
        01 SM PIC XX.
        01 SR PIC XX.
        01 MN PIC X(12).
        01 RELK PIC 99.
        01 OUTX PIC X(12).
        01 OP PIC 99.
        01 EOF-SW PIC 9.
        01 LC PIC 99.
        01 A PIC 99.
        01 BT.
            05 B PIC 99 OCCURS 3.
        01 C PIC 99.
        01 C3 PIC 999.
        01 V PIC 999.
        01 Z PIC 9.
        01 PN PIC X(8).
        01 S PIC X(8).
        01 P PIC 99.
        01 T PIC 99.
        01 U PIC X(8).
        01 XT.
            05 X PIC X(2) OCCURS 3.
        01 YT.
            05 Y PIC X OCCURS 3.
        01 FT.
            05 FL PIC X OCCURS 3.
               88 CN VALUE "Y".
        01 IDT.
            05 ID1 USAGE INDEX OCCURS 3.
        01 IDS PIC X(3).
        01 ET.
            05 E PIC 9 OCCURS 3 INDEXED BY IX IY.
        01 G1T.
            05 G1 OCCURS 3.
               10 V1 PIC 99.
               10 V2 PIC 99.
        01 G2T.
            05 G2 OCCURS 3.
               10 V1 PIC 99.
               10 V2 PIC 99.
        01 PTY TYPEDEF STRONG.
            05 PT USAGE POINTER OCCURS 3.
        01 PTT TYPE PTY.
        01 QS PIC X(3).
        01 ST.
            05 RW OCCURS 3.
               10 CE PIC 9 OCCURS 3.
        01 J PIC 9.
        01 BX PIC X.
        01 BN REDEFINES BX USAGE BINARY-CHAR UNSIGNED.
        REPORT SECTION.
        RD RP PAGE LIMIT 60 LINES.
        01 DTL TYPE DETAIL LINE PLUS 1.
            05 COLUMN 1 PIC 99 SOURCE B(TR(1)).
            05 COLUMN 5 PIC 99 SOURCE B(TR(2)).
        RD RQ CONTROL FINAL PAGE LIMIT 60 LINES.
        01 DTQ TYPE DETAIL LINE PLUS 1.
            05 COLUMN 1 PIC 99 SOURCE A.
        01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
            05 COLUMN 1 PIC 99 SOURCE B(TR(1)).
            05 COLUMN 5 PIC 99 SOURCE B(TR(2)).
        RD RS CONTROL FINAL PAGE LIMIT 60 LINES.
        01 DTS TYPE DETAIL.
            05 LINE PLUS 1 PRESENT WHEN TR(TR(1) + 1) = 2.
                10 COLUMN 1 PIC X VALUE "P".
            05 LINE PLUS 1.
                10 COLUMN 1 PIC 9 SOURCE TR(TR(3) + 1).
                10 COLUMN 3 PIC 9 SOURCE TR(5).
        01 DTT TYPE DETAIL LINE PLUS 1.
            05 COLUMN 1 PIC X VALUE "D".
        01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
            05 CNT COLUMN 1 PIC 99 SUM TR(TR(1) + 1) A UPON DTT.

        """;

    private const string Files = """
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION TR
            CLASS CLS.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "f.dat" FILE STATUS FS.
            SELECT G ASSIGN TO "g.dat" FILE STATUS GS.
            SELECT M ASSIGN USING MN FILE STATUS MS.
            SELECT RELF ASSIGN TO "r.dat" ORGANIZATION RELATIVE ACCESS DYNAMIC RELATIVE KEY RELK FILE STATUS FS.
            SELECT SF ASSIGN TO "s.tmp".
            SELECT MF ASSIGN TO "t.tmp".
            SELECT RPF ASSIGN TO "rp.txt" FILE STATUS RFS.
            SELECT RQF ASSIGN TO "rq.txt" FILE STATUS RFS.
            SELECT RSF ASSIGN TO "rs.txt" FILE STATUS RFS.
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 REC PIC X(2).
        FD G.
        01 GREC PIC X(2).
        FD M.
        01 MREC PIC X(2).
        FD RELF.
        01 RELREC PIC X(2).
        SD SF.
        01 SREC PIC X(2).
        SD MF.
        01 TREC PIC X(2).
        FD RPF REPORT RP.
        FD RQF REPORT RQ.
        FD RSF REPORT RS.
        WORKING-STORAGE SECTION.

        """;

    /// <summary>The paragraphs both program units share: what the cells perform, and the input and output procedures.</summary>
    private const string Shared = """
        RESET-P.
            MOVE 10 TO A C C3
            MOVE 10 TO B(1) B(2) B(3)
            MOVE 50 TO V MOVE 5 TO Z MOVE "SUBP" TO PN
            MOVE "--------" TO S
            MOVE 1 TO P MOVE 0 TO T
            MOVE "ab,cd,ef" TO U
            MOVE "x1" TO X(1) MOVE "x2" TO X(2) MOVE "x3" TO X(3)
            MOVE "pqr" TO YT
            MOVE "NNN" TO FT
            SET IX TO 1 SET ID1(1) ID1(2) ID1(3) TO IX
            MOVE "123" TO ET
            MOVE "010101010101" TO G1T
            MOVE "101010101010" TO G2T
            MOVE "321321321" TO ST
            MOVE "--" TO FS GS MS SS HS SG SM SR
            MOVE SPACES TO OUTX MOVE 1 TO OP MOVE 0 TO LC
            MOVE "m.dat" TO MN
            MOVE X"02" TO BX.
        SHOW-P.
            SET IY TO ID1(1) SET J TO IY MOVE J TO IDS(1:1)
            SET IY TO ID1(2) SET J TO IY MOVE J TO IDS(2:1)
            SET IY TO ID1(3) SET J TO IY MOVE J TO IDS(3:1)
            MOVE "NNN" TO QS
            IF PT(1) NOT = NULL MOVE "S" TO QS(1:1) END-IF
            IF PT(2) NOT = NULL MOVE "S" TO QS(2:1) END-IF
            IF PT(3) NOT = NULL MOVE "S" TO QS(3:1) END-IF
            FREE PT(1) PT(2) PT(3)
        {SHOW}    CONTINUE.
        MAKE-F.
            OPEN OUTPUT F MOVE "r1" TO REC WRITE REC MOVE "r2" TO REC WRITE REC CLOSE F.
        MAKE-G.
            OPEN OUTPUT G MOVE "g1" TO GREC WRITE GREC CLOSE G.
        MAKE-M.
            OPEN OUTPUT M MOVE "m1" TO MREC WRITE MREC CLOSE M.
        MAKE-EMPTY.
            OPEN OUTPUT F CLOSE F.
        MAKE-R.
            OPEN OUTPUT RELF
            MOVE 1 TO RELK MOVE "r1" TO RELREC WRITE RELREC
            MOVE 2 TO RELK MOVE "r2" TO RELREC WRITE RELREC
            CLOSE RELF.
        LIST-F.
            OPEN INPUT F MOVE 0 TO EOF-SW
            PERFORM UNTIL EOF-SW = 1
                READ F AT END MOVE 1 TO EOF-SW NOT AT END MOVE REC TO OUTX(OP:2) ADD 2 TO OP END-READ
            END-PERFORM
            CLOSE F.
        LIST-R.
            OPEN INPUT RELF MOVE 0 TO EOF-SW
            PERFORM UNTIL EOF-SW = 1
                READ RELF NEXT AT END MOVE 1 TO EOF-SW NOT AT END MOVE RELREC TO OUTX(OP:2) ADD 2 TO OP END-READ
            END-PERFORM
            CLOSE RELF.
        IN-PLAIN.
            MOVE "s1" TO SREC RELEASE SREC
            MOVE "s2" TO SREC RELEASE SREC.
        OUT-LIST.
            MOVE 0 TO EOF-SW
            PERFORM UNTIL EOF-SW = 1
                RETURN SF AT END MOVE 1 TO EOF-SW NOT AT END MOVE SREC TO OUTX(OP:2) ADD 2 TO OP END-RETURN
            END-PERFORM.

        """;

    /// <summary>The input and output procedures with a statement that a cell interrupts.</summary>
    private const string CheckedProcedures = """
        IN-FROM.
            RELEASE SREC FROM X(TR(1))
            DISPLAY "in".
        OUT-INTO.
            RETURN SF INTO X(TR(1)) AT END DISPLAY "AE" NOT AT END DISPLAY "NAE" END-RETURN
            DISPLAY "out"
            RETURN SF AT END DISPLAY "AE" NOT AT END DISPLAY "NAE" END-RETURN
            MOVE SREC TO OUTX.
        OUT-MERGED.
            RETURN MF INTO X(TR(1)) AT END DISPLAY "AE" NOT AT END DISPLAY "NAE" END-RETURN
            DISPLAY "out"
            RETURN MF AT END DISPLAY "AE" NOT AT END DISPLAY "NAE" END-RETURN
            MOVE TREC TO OUTX.

        """;

    private const string Elements = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. TR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TRIG PIC 9 EXTERNAL.
        01 FMODE PIC 9 EXTERNAL.
        LINKAGE SECTION.
        01 K PIC 9.
        01 R PIC 9.
        PROCEDURE DIVISION USING K RETURNING R RAISING EC-USER-A.
        TR-P.
            DISPLAY "f" K
            MOVE K TO R
            IF K = TRIG
                IF FMODE = 1 MOVE 9 TO R
                ELSE GOBACK RAISING EXCEPTION EC-USER-A END-IF
            END-IF
            GOBACK.
        END FUNCTION TR.
        IDENTIFICATION DIVISION.
        CLASS-ID. CLS.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L1 PIC 9.
        01 L2 PIC 99.
        PROCEDURE DIVISION USING L1 L2.
        M-P.
            DISPLAY "in-M" L1
            ADD 1 TO L2
            GOBACK.
        END METHOD M.
        METHOD-ID. N.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L1 PIC 9.
        01 L2 PIC 9.
        PROCEDURE DIVISION USING L1 RETURNING L2.
        N-P.
            DISPLAY "in-N" L1
            MOVE L1 TO L2
            GOBACK.
        END METHOD N.
        END FACTORY.
        END CLASS CLS.

        """;

    private const string Rest = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SUBP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L1 PIC 9.
        01 L2 PIC 99.
        PROCEDURE DIVISION USING L1 L2.
        SUBP-P.
            DISPLAY "in-SUBP" L1
            ADD 1 TO L2
            GOBACK.
        END PROGRAM SUBP.

        """;

    /// <summary>The conditions of an interrupted operand.</summary>
    private const string OperandConditions = "EC-USER-A EC-BOUND-SUBSCRIPT";

    /// <summary>The conditions of the operations. Checking for them is enabled only in the units of the forms that have one, because every enabled name adds to the code of every statement.</summary>
    private const string OperationConditions = "EC-SIZE-ZERO-DIVIDE EC-SIZE-TRUNCATION EC-OVERFLOW EC-I-O EC-PROGRAM-NOT-FOUND EC-DATA-CONVERSION";

    /// <summary>Checking is enabled at the statements of the cells and nowhere else. The compiler looks through every directive before a statement, so a unit has few of them.</summary>
    private const string CheckingOff = ">>TURN EC-ALL CHECKING OFF\n";

    /// <summary>The cells of one program unit. A unit's paragraphs become one method, whose compile time grows faster than its size.</summary>
    private const int CellsInUnit = 60;

    /// <summary>The cells of one program unit whose cells end the run unit: small, because each of its cells is a run that compiles the unit's method again.</summary>
    private const int EndingCellsInUnit = 12;

    /// <summary>The source of the program, the same at every edition. A cell is announced as <c>## n</c>, its number in its list, from 1. The cells of <paramref name="cells"/> all run when the
    /// program reads 0, and the n-th of <paramref name="ending"/> runs alone when it reads n.</summary>
    public static string Write(IReadOnlyList<Cell> cells, IReadOnlyList<Cell> ending)
    {
        var units = new StringBuilder();
        var calls = new StringBuilder();
        foreach (bool ends in (bool[])[false, true])
            foreach (bool takes in (bool[])[true, false])
            {
                ILookup<bool, (int No, Cell Cell)> own = (ends ? ending : cells).Select((c, i) => (i + 1, c)).Where(p => p.c.Handler == Handler.None != takes).ToLookup(p => p.c.Form.Condition is not null);
                int size = ends ? EndingCellsInUnit : CellsInUnit;
                foreach (var (n, unit) in own[false].Chunk(size).Concat(own[true].Chunk(size)).Index())
                {
                    string name = $"IMX{(ends ? "E" : "")}{(takes ? "U" : "N")}{n + 1}";
                    string condition = ends ? $"IF {string.Join(" OR ", unit.Select(u => $"SEL = {u.No}"))} " : "IF SEL = 0 ";
                    calls.Append(CultureInfo.InvariantCulture, $"    {condition}CALL \"{name}\" END-IF\n");
                    Unit(units, name, unit, takes, ends);
                }
            }
        return $"""
            {Elements}IDENTIFICATION DIVISION.
            PROGRAM-ID. IMXMAIN.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TRIG PIC 9 EXTERNAL.
            01 FMODE PIC 9 EXTERNAL.
            01 SEL PIC 999 EXTERNAL.
            PROCEDURE DIVISION.
            MAIN-P.
                MOVE 0 TO TRIG FMODE
                ACCEPT SEL
            {calls}    STOP RUN.
            END PROGRAM IMXMAIN.
            {units}{Rest}
            """;
    }

    private static void Unit(StringBuilder text, string name, IReadOnlyList<(int No, Cell Cell)> cells, bool takes, bool ends)
    {
        text.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. {name}.\n").Append(Files).Append(Data).Append("PROCEDURE DIVISION.\n");
        if (takes)
            text.Append(CultureInfo.InvariantCulture, $"""
                DECLARATIVES.
                TAKE-S SECTION.
                    USE AFTER EXCEPTION CONDITION {OperandConditions} {OperationConditions}.
                TAKE-P.
                    MOVE FS TO HS
                    DISPLAY "D " FUNCTION EXCEPTION-STATUS
                    IF RSM = 1 RESUME AT NEXT STATEMENT END-IF
                    IF RSM = 2 RESUME AT JUMP-P END-IF.
                END DECLARATIVES.

                """);
        text.Append("MAIN-S SECTION.\nSTART-P.\n");
        foreach (var (no, _) in cells)
        {
            string perform = $"PERFORM C-{no}-B PERFORM C-{no} THRU C-{no}-E PERFORM C-{no}-A";
            text.Append(CultureInfo.InvariantCulture, $"    {(ends ? $"IF SEL = {no} {perform} END-IF" : perform)}\n");
        }
        text.Append("    GOBACK.\n");
        foreach (var (no, cell) in cells) Surroundings(text, no, cell);
        string conditions = OperandConditions + (cells[0].Cell.Form.Condition is null ? "" : " " + OperationConditions);
        text.Append(CultureInfo.InvariantCulture, $">>TURN {conditions} CHECKING ON\n").Append(CheckedProcedures);
        foreach (var (no, cell) in cells.Where(c => c.Cell.Handler != Handler.Unchecked)) Interrupted(text, no, cell);
        text.Append(">>TURN EC-USER-A CHECKING OFF\n");
        foreach (var (no, cell) in cells.Where(c => c.Cell.Handler == Handler.Unchecked)) Interrupted(text, no, cell);
        text.Append(CheckingOff);
        if (takes)
        {
            // RESUME names one procedure; this one goes to the end of the cell that is running.
            text.Append("JUMP-P.\n");
            foreach (var (no, _) in cells.Where(p => p.Cell.Handler == Handler.UseResumesAt))
                text.Append(CultureInfo.InvariantCulture, $"    IF CELL-NO = {no} GO TO C-{no}-E END-IF\n");
            text.Append("    DISPLAY \"no cell\" STOP RUN.\n");
        }
        string show = string.Concat(Items.Select(i => $"    DISPLAY \"={i.Name} \" {i.Display}\n"));
        text.Append(Shared.Replace("{SHOW}", show, StringComparison.Ordinal));
        text.Append(CultureInfo.InvariantCulture, $"END PROGRAM {name}.\n");
    }

    /// <summary>The cell's own paragraphs: the statement, and the end, to which a RESUME AT procedure-name goes.</summary>
    private static void Interrupted(StringBuilder text, int no, Cell cell)
    {
        bool when = cell.Handler is Handler.When or Handler.WhenResumes;
        text.Append(CultureInfo.InvariantCulture, $"C-{no}.\n");
        if (when) text.Append("    PERFORM\n");
        Line(text, cell.Form.Statement);
        text.Append("    DISPLAY \"next\"\n");
        if (when)
            text.Append(CultureInfo.InvariantCulture, $"    WHEN {(cell.Point.Kind switch { PointKind.Raises => "EC-USER-A", PointKind.OutOfRange => "EC-BOUND-SUBSCRIPT", _ => cell.Form.Condition!.Name })}\n")
                .Append("        MOVE FS TO HS DISPLAY \"W \" FUNCTION EXCEPTION-STATUS\n")
                .Append(cell.Handler == Handler.WhenResumes ? "        RESUME AT NEXT STATEMENT\n" : "")
                .Append("    END-PERFORM\n");
        text.Append(CultureInfo.InvariantCulture, $"    .\nC-{no}-E.\n    EXIT.\n");
    }

    /// <summary>What a cell performs before its statement and after it. Checking is not enabled here, so that nothing of it is a condition of the cell.</summary>
    private static void Surroundings(StringBuilder text, int no, Cell cell)
    {
        StatementForm form = cell.Form;
        int resume = cell.Handler switch { Handler.UseResumesNext => 1, Handler.UseResumesAt => 2, _ => 0 };
        text.Append(CultureInfo.InvariantCulture, $"C-{no}-B.\n    MOVE {no} TO CELL-NO MOVE 0 TO TRIG MOVE {resume} TO RSM PERFORM RESET-P\n");
        Line(text, form.Arrange.Text);
        Line(text, cell.Point.Kind == PointKind.Operation ? form.Provoke : form.Ordinary);
        text.Append(CultureInfo.InvariantCulture, $"    MOVE {(cell.Point.Kind == PointKind.OutOfRange ? 1 : 0)} TO FMODE MOVE {cell.Point.Position} TO TRIG\n    DISPLAY \"## {no}\".\n");
        text.Append(CultureInfo.InvariantCulture, $"C-{no}-A.\n    MOVE 0 TO TRIG\n");
        Line(text, form.Settle.Text);
        text.Append("    PERFORM SHOW-P.\n");
    }

    private static void Line(StringBuilder text, string statements)
    {
        if (statements.Length > 0) text.Append("    ").Append(statements).Append('\n');
    }
}
