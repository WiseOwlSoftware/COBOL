*>--- conformance-case
*> id: 2002-GR-14_8_5_3-10
*> rules: [2002-GR-14.8.5.3-10]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.5.3 GR10: "the effects of the CANCEL statement are implementor-defined". WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-19): none. The CANCEL of a name no COBOL program of the run unit has does nothing,
*> raises nothing, and leaves the COBOL program beside it in its last-used state. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
>>TURN EC-PROGRAM CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. MAINPROG.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SUBPROG"
    CANCEL "SUITE-FOREIGN-ELEMENT"
    DISPLAY "STATUS [" FUNCTION EXCEPTION-STATUS (1:1) "]"
    CALL "SUBPROG"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBPROG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 0.
01 CNT-E PIC Z.
PROCEDURE DIVISION.
SUB-PARA.
    ADD 1 TO CNT
    MOVE CNT TO CNT-E
    DISPLAY "CNT=" CNT-E
    EXIT PROGRAM.
END PROGRAM SUBPROG.
END PROGRAM MAINPROG.
