*>--- conformance-case
*> id: sum_of_an_addend_with_more_levels_of_repetition
*> rules: [2002-GR-13.16.52.3-8, 2014-GR-13.18.54.3-8, GR-13.18.54.4-8,
*>    2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4, SR-13.18.54.3-4,
*>    SR-8.4.2.3.3-5]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.54.4 GR8 b): "If the addend is subject to a greater number
*> of levels of repetition than the sum counter, the number of levels of
*> repetition of the addend is effectively reduced to that of the sum
*> counter by forming the total of a complete table of occurrences of the
*> addend at one or more levels into each occurrence of the sum counter.
*> The levels at which these totals are formed are those of the highest
*> level of repetition of the addend" The rule is §2014:13.18.54.3 GR8 and
*> §2002:13.16.52.3 GR8.
*> The addend has two lines of three items: 1 2 3 and 4 5 6. The highest
*> level, the lines, is totalled: a counter with three occurrences gets 1 +
*> 4, 2 + 5 and 3 + 6, and a counter without repetition gets 21. Counters with
*> the same two levels get one occurrence each (GR8 a). A compiler
*> that totals the lowest level gets 6 and 15, and one that adds the first
*> line alone 1 2 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMLEV2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMLEV2.TXT".
    SELECT CHK ASSIGN TO "SUMLEV2.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  W-V.
    05  W-1 PIC 9 VALUE 1.
    05  W-2 PIC 9 VALUE 2.
    05  W-3 PIC 9 VALUE 3.
    05  W-4 PIC 9 VALUE 4.
    05  W-5 PIC 9 VALUE 5.
    05  W-6 PIC 9 VALUE 6.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R CONTROL IS FINAL PAGE LIMIT IS 10 LINES.
01  D TYPE DETAIL.
    03  LINE PLUS 1 OCCURS 2 TIMES.
        05  AD COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 2 SOURCES ARE W-1 W-2 W-3 W-4 W-5 W-6.
01  F TYPE CONTROL FOOTING FINAL.
    03  LINE PLUS 1.
        05  COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SUM AD.
        05  COLUMN 12 PIC 99 SUM AD.
    03  LINE PLUS 1 OCCURS 2 TIMES.
        05  COLUMN 1 PIC 99 OCCURS 3 TIMES STEP 3 SUM AD.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    GENERATE D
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
