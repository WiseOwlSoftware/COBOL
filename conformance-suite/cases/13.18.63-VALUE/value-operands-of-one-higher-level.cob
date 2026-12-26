*>--- conformance-case
*> id: value-operands-of-one-higher-level
*> rules: [SR-13.18.63.3-35, 2014-SR-13.18.63.2-29,
*>    2002-SR-13.16.61.2-26]
*> accept: {from: 2002}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*>---
*> §2023:13.18.63.3 SR35: "The number of operands of the VALUE clause shall be equal to the number of repetitions of
*> the repeating entry or the same number multiplied by the number of repetitions of any number of successive repeating
*> entries at higher levels than the repeating entry." (§2002:13.16.61.2 SR26 and §2014:13.18.63.2 SR29 say the same.)
*> The entry has 3 repetitions, in 4 groups on 2 lines: 3, 3 times 4 and 3 times 4 times 2 operands are allowed. It has
*> 12, the product with the next higher level alone. They fill the 12 items of a line, and assignment begins again from
*> the first operand for the second line (§2023:13.18.63.4 GR23), so both lines show A to L.
*> A compiler that allows only the entry's own repetitions, or only the product over all higher levels, refuses it.
IDENTIFICATION DIVISION.
PROGRAM-ID. VOPONE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "vopone.rpt".
    SELECT CHK ASSIGN TO "vopone.rpt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R-OL.
FD  CHK.
01  CHK-REC PIC X.
WORKING-STORAGE SECTION.
01  WS-EOF  PIC X     VALUE "N".
01  WS-I    PIC 99    VALUE 0.
01  WS-LINE PIC X(40) VALUE SPACES.
REPORT SECTION.
RD  R-OL PAGE LIMIT 20 LINES.
01  DET TYPE DE.
    02  LINE PLUS 1 OCCURS 2 TIMES.
        03  OCCURS 4 TIMES STEP 6.
            04  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2 VALUES "A" "B" "C" "D" "E" "F" "G" "H" "I" "J" "K" "L".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT PRT.
    INITIATE R-OL.
    GENERATE DET.
    TERMINATE R-OL.
    CLOSE PRT.
    OPEN INPUT CHK.
    PERFORM UNTIL WS-EOF = "Y"
        READ CHK
            AT END MOVE "Y" TO WS-EOF
            NOT AT END PERFORM TAKE-BYTE
        END-READ
    END-PERFORM.
    CLOSE CHK.
    PERFORM SHOW-LINE.
    STOP RUN.
TAKE-BYTE.
    IF CHK-REC = SYM-X0A
        PERFORM SHOW-LINE
    ELSE
        IF CHK-REC NOT = SYM-X0D
            ADD 1 TO WS-I
            MOVE CHK-REC TO WS-LINE(WS-I:1)
        END-IF
    END-IF.
SHOW-LINE.
    IF WS-I > 0
        DISPLAY "[" WS-LINE(1:WS-I) "]"
        MOVE SPACES TO WS-LINE
        MOVE 0 TO WS-I
    END-IF.
