*>--- conformance-case
*> id: report_value_of_occurs_depending
*> rules: [2014-GR-13.18.63.3-19, GR-13.18.63.4-22, 2002-GR-13.16.61.3-19,
*>    2014-GR-13.18.63.3-20, GR-13.18.63.4-23]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.63.4 GR22: "The value of literal-1 is used for the content
*> of the printable item whenever it is printed, except that a GROUP
*> INDICATE, PRESENT WHEN, or OCCURS clause with the DEPENDING phrase may
*> suppress the appearance of the item". The rule is §2014:13.18.63.3 GR19.
*> The item with VALUE "o" has up to three occurrences, as many as N: one
*> in the first line and three in the second. The item in column 1 is
*> printed in both.
*> §2023:13.18.63.4 GR23 (§2002:13.16.61.3 GR19, §2014:13.18.63.3 GR20): "If
*> any of the printable items are suppressed as a result of a PRESENT WHEN
*> clause or an OCCURS clause with a DEPENDING phrase, VALUE operands are
*> nevertheless assigned to them, even though they are not printed." D2 has
*> two lines of up to three items and six operands. With N = 2 the third item
*> of each line is suppressed, and 3 and 6 are its operands: the lines are 1 2
*> and 4 5. A compiler that gives operands to the printed items only prints 1
*> 2 and 3 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALDEP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "VALDEP.TXT".
    SELECT CHK ASSIGN TO "VALDEP.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  N PIC 9.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R.
01  D TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "all".
    03  COLUMN 6 PIC X VALUE "o" OCCURS 1 TO 3 TIMES DEPENDING ON N STEP 2.
01  D2 TYPE DETAIL.
    03  LINES ARE PLUS 1 PLUS 1.
        05  COLUMN 1 PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N STEP 2
            VALUES "1" "2" "3" "4" "5" "6".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 1 TO N
    GENERATE D
    MOVE 3 TO N
    GENERATE D
    MOVE 2 TO N
    GENERATE D2
    MOVE 3 TO N
    GENERATE D2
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
