*>--- conformance-case
*> id: perform-until-exit-in-a-paragraph-performed-varying-control
*> rules: [SR-14.9.28.3-8]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of perform-until-exit-in-a-paragraph-performed-varying: a condition in place of EXIT. P1 is executed for
*> N = 1 and for N = 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFUXPVC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM P1 VARYING N FROM 1 BY 1 UNTIL N > 2
    DISPLAY "DONE"
    STOP RUN.
P1.
    PERFORM UNTIL N = 9
        DISPLAY "P"
        EXIT PERFORM
    END-PERFORM.
