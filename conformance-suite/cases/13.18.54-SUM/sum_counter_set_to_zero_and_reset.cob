*>--- conformance-case
*> id: sum_counter_set_to_zero_and_reset
*> rules: [2002-GR-13.16.52.3-2, 2014-GR-13.18.54.3-2, GR-13.18.54.4-2, SR-13.18.54.3-8,
*>    2002-SR-13.16.52.2-7, 2014-SR-13.18.54.2-8]
*> accept: {from: 2002}
*> requires: [A.4.11, A.1-159]
*> source-format: free
*>---
*> §2023:13.18.54.4 GR2: "The sum counter is set to zero and its associated
*> size error indicator is unset when the INITIATE statement for the
*> current report is executed. Subsequently, the sum counter is reset to
*> zero and the size error indicator is unset at the end of the processing
*> of the report group in which it is printed or, if the RESET phrase is
*> specified, at the end of the processing of the control footing for the
*> specified level of control. If no such control footing is defined, it is
*> assumed to be present". The rule is GR2 of §2014:13.18.54.3 and
*> §2002:13.16.52.3.
*> K is 60, 60 and 5, and the control C changes before the third GENERATE.
*> The first counter of D is reset after each D: 60 60 05. The two others
*> reset on C, which has no control footing: 060, 120 and then 005. The
*> second has two digits, so 120 sets its size error indicator and it
*> prints spaces; the 05 shows that the indicator is unset again. The
*> footing prints its counter only when SW is 1 (an absent item is not
*> reset, §2023:13.18.54.4 GR10): the 007 after the second INITIATE
*> statement shows that this statement set it to zero; without it the
*> counter has 132.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUMZERO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SUMZERO.TXT".
    SELECT CHK ASSIGN TO "SUMZERO.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  C PIC 9.
01  K PIC 99.
01  SW PIC 9 VALUE 0.
01  WS-EOF PIC X VALUE "N".
01  WS-I PIC 999 VALUE 0.
01  WS-LINE PIC X(20) VALUE SPACES.
REPORT SECTION.
RD  R CONTROLS ARE FINAL C.
01  D TYPE DETAIL LINE PLUS 1.
    03  COLUMN 1 PIC 99 SUM K.
    03  COLUMN 4 PIC 99 SUM K RESET ON C.
    03  COLUMN 7 PIC 999 SUM K RESET ON C.
01  F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
    03  COLUMN 1 PIC X VALUE "F".
    03  COLUMN 3 PIC 999 SUM K PRESENT WHEN SW = 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT PRT
    INITIATE R
    MOVE 1 TO C
    MOVE 60 TO K
    GENERATE D
    GENERATE D
    MOVE 2 TO C
    MOVE 5 TO K
    GENERATE D
    TERMINATE R
    MOVE 1 TO SW
    INITIATE R
    MOVE 7 TO K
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
