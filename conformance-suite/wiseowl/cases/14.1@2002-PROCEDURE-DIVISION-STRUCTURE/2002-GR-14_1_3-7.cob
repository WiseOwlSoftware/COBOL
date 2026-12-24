*>--- conformance-case
*> id: 2002-GR-14_1_3-7
*> rules: [2002-GR-14.1.3-7]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.1.3 GR7: "The initial value of the returning item, data-name-2, is undefined". WiseOwl COBOL's choice: the
*> returning item starts with the value its description gives an item without a VALUE clause, a numeric item zero and an
*> alphanumeric item spaces, and not with the content of the item of the activating element. The row is ruled
*> implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAINPROG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-R PIC 9(4) VALUE 9999.
01 WS-X PIC X(4) VALUE "ZZZZ".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SUBNUM" RETURNING WS-R
    CALL "SUBALN" RETURNING WS-X
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBNUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-E PIC ZZZ9.
LINKAGE SECTION.
01 LS-R PIC 9(4).
PROCEDURE DIVISION RETURNING LS-R.
SUB-PARA.
    MOVE LS-R TO WS-E
    DISPLAY "NUM [" WS-E "]"
    MOVE 7 TO LS-R
    GOBACK.
END PROGRAM SUBNUM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBALN.
DATA DIVISION.
LINKAGE SECTION.
01 LS-X PIC X(4).
PROCEDURE DIVISION RETURNING LS-X.
SUB-PARA.
    DISPLAY "ALN [" LS-X "]"
    MOVE "DONE" TO LS-X
    GOBACK.
END PROGRAM SUBALN.
END PROGRAM MAINPROG.
