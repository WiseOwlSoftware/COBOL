*>--- conformance-case
*> id: sum_addition_times
*> rules: [2002-GR-13.16.52.3-7, 2014-GR-13.18.54.3-7, GR-13.18.54.4-7,
*>    SR-13.18.54.3-4, 2014-SR-13.18.54.2-4, 2002-SR-13.16.52.2-3, 2014-SR-8.4.1.2.2-5, 2002-GR-13.16.52.3-6, 2014-GR-13.18.54.3-6, GR-13.18.54.4-6]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> SUM ROWT ROWT: data-name-1 is named twice in the clause, so each ROWT (6 and 7) is
*> added twice: 26.
*> §2023:13.18.54.4 GR7 says when an addend is added. a) An entry of
*> another report group: "when the report group description containing
*> data-name-1 is processed". b) An entry of the same group: "during the
*> processing of the current report group before any of the report group's
*> lines are printed". c) An identifier: 1. "if no UPON phrase is
*> specified, whenever any GENERATE statement is executed for the current
*> report", 2. with UPON, for each GENERATE of the detail named, "as many
*> times as data-name-2 appears". The rule is GR7 of §2014:13.18.54.3 and
*> §2002:13.16.52.3. The SUM entries are legal under §2023:13.18.54.3 SR4
*> (§2014:13.18.54.2 SR4, §2002:13.16.52.2 SR3).
*> D prints its three items and their total: 6 and 7 (b; a compiler that
*> adds later prints 0 and 6). In G the total stands on the line above its
*> addends, 2 3 4, and has all three: 09, as the adding is before any line. E has the sum of A over all GENERATE
*> statements so far, 1 + 4 (c 1). The footing has the total of ROWT, 6 + 7
*> (a), the sum of A, 1 + 4 + 5 + 2 (c 1), of A upon E, 4 (c 2), and the same
*> twice, 8.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMTIME.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMTIME.TXT".
    SELECT CHK ASSIGN TO "SUMTIME.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  A PIC 9.
01  B PIC 9.
01  C PIC 9.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  D TYPE DETAIL LINE PLUS 1.
    03  CELL COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2 SOURCES ARE A B C.
    03  ROWT COLUMN 8 PIC 99 SUM CELL.
01  E TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X VALUE "E".
    03  COLUMN 8 PIC 99 SUM A.
01  G TYPE DETAIL.
    03  LINE PLUS 1.
        05  COLUMN 8 PIC 99 SUM CELL2.
    03  LINE PLUS 1.
        05  CELL2 COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2 SOURCES ARE A B C.
01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    03  COLUMN 1 PIC 99 SUM ROWT.
    03  COLUMN 4 PIC 99 SUM A.
    03  COLUMN 7 PIC 99 SUM A UPON E.
    03  COLUMN 10 PIC 99 SUM A UPON E E.
    03  COLUMN 13 PIC 99 SUM ROWT ROWT.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 1 TO A
    MOVE 2 TO B
    MOVE 3 TO C
    GENERATE D
    MOVE 4 TO A
    GENERATE E
    MOVE 5 TO A
    MOVE 1 TO B C
    GENERATE D
    MOVE 2 TO A
    MOVE 3 TO B
    MOVE 4 TO C
    GENERATE G
    TERMINATE R
    CLOSE PRT
    OPEN INPUT CHK
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM
    CLOSE CHK
    PERFORM SHOW-LINE
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
        PERFORM SHOW-LINE
    ELSE
        ADD 1 TO WS-I
        IF WS-I NOT > 20 MOVE CHK-REC TO WS-LINE (WS-I:1) END-IF
    END-IF.
SHOW-LINE.
    IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
    MOVE SPACES TO WS-LINE
    MOVE 0 TO WS-I.
