*>--- conformance-case
*> id: sum_counter_of_an_absent_occurrence_keeps_its_total
*> rules: [2002-GR-13.16.52.3-10, 2014-GR-13.18.54.3-10, GR-13.18.54.4-10]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.54.4 GR10: "If the entry is associated with an absent data
*> item as a result of a PRESENT WHEN clause or an OCCURS clause with the
*> DEPENDING phrase, the corresponding sum counter is not printed and is
*> not reset to zero for the current instance of the report group." The
*> rule is §2014:13.18.54.3 GR10 and §2002:13.16.52.3 GR10.
*> The footing is printed at the end of the group 1 with one occurrence
*> present and at the end of the group 2 with two. Each occurrence gets 3
*> in group 1 and 4 in group 2. The first is reset after it is printed: 03
*> and then 04. The second is not printed the first time and keeps its 3:
*> 07. A compiler that resets every occurrence prints 04 for it.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMODO2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMODO2.TXT".
    SELECT CHK ASSIGN TO "SUMODO2.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  K PIC 9.
01  N PIC 9.
01  W PIC 9.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R CONTROL IS K PAGE LIMIT IS 10 LINES.
01  D TYPE DETAIL LINE PLUS 1.
    03  AD COLUMN 1 PIC 9 OCCURS 2 TIMES STEP 2 SOURCE W.
01  F TYPE CONTROL FOOTING K LINE PLUS 1.
    03  COLUMN 1 PIC X(3) VALUE "SUM".
    03  COLUMN 5 PIC 99 OCCURS 1 TO 2 TIMES DEPENDING ON N STEP 3 SUM AD.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 1 TO K N
    MOVE 3 TO W
    GENERATE D
    MOVE 2 TO K
    MOVE 4 TO W
    GENERATE D
    MOVE 2 TO N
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
