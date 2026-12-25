*>--- conformance-case
*> id: sum_counter_printed_rounded
*> rules: [2014-GR-13.18.54.3-4, GR-13.18.54.4-4]
*> accept: {from: 2014}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.54.4 GR4: "If the ROUNDED phrase is specified in the SOURCE
*> clause, the content of the sum counter is computed according to the
*> general rules for the COMPUTE statement with the ROUNDED phrase" "the
*> content of the sum counter is moved, according to the general rules of
*> the MOVE statement, to the printable item for printing." The rule is
*> §2014:13.18.54.3 GR4.
*> A counter has the digits of its PICTURE clause, here one (GR1), and gets
*> 1.6: it holds and prints 2 with ROUNDED, 1 without.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMRND4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMRND4.TXT".
    SELECT CHK ASSIGN TO "SUMRND4.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  W PIC 9V9.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R CONTROL IS FINAL PAGE LIMIT IS 10 LINES.
01  D TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC X VALUE "D".
01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    03  COLUMN 1 PIC 9 SUM W ROUNDED.
    03  COLUMN 3 PIC 9 SUM W.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 1.6 TO W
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
