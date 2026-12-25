*>--- conformance-case
*> id: free-non-pointer-ok
*> rules: [2002-SR-14.8.14.2-1, 2014-SR-14.9.14.2-1, SR-14.9.15.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of free-non-pointer:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT04-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    FREE W.
    STOP RUN.
