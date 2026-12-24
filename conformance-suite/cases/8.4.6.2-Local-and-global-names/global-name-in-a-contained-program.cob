*>--- conformance-case
*> id: global-name-in-a-contained-program
*> rules: [SR-8.4.6.2.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of local-name-in-a-contained-program: the data item of the containing program has the GLOBAL clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8LG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LOC IS GLOBAL PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23R8LI".
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8LI.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY LOC.
    GOBACK.
END PROGRAM S23R8LI.
END PROGRAM S23R8LG.
