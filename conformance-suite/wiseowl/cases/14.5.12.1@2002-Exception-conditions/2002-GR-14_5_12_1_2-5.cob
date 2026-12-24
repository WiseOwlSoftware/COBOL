*>--- conformance-case
*> id: 2002-GR-14_5_12_1_2-5
*> rules: [2002-GR-14.5.12.1.2-5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1.2 GR5: "the implementor defines whether or not execution will continue, how it will continue, and how
*> any receiving operands are affected". WiseOwl COBOL's determination (docs/CONFORMANCE.md 2002-DOC-B.1-51): for a size
*> error without a SIZE ERROR phrase, execution goes on with the next statement and the receiving item gets the
*> low-order digits of the result. The row is ruled implementor-only (conformance-suite/implementor-only.json); this
*> test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. UNCHKSIZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-N PIC 99 VALUE 95.
01 WS-E PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
    ADD 17 TO WS-N
    DISPLAY "GOES ON"
    MOVE WS-N TO WS-E
    DISPLAY "N=" WS-E
    STOP RUN.
