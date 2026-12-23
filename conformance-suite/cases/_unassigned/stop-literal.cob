*>--- conformance-case
*> id: stop-literal
*> rules: [2014-FMT-14.9.38.1]
*> source-format: free
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSP01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9 VALUE 5.
PROCEDURE DIVISION.
MAIN.
    STOP "OPERATOR MESSAGE".
    DISPLAY W.
    STOP RUN.
