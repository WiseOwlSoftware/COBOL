*>--- conformance-case
*> id: allocate-non-based-ok
*> rules: [2002-SR-14.8.3.2-1, 2014-SR-14.9.3.2-1, SR-14.9.3.3-1,
*>    FMT-14.9.3.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of allocate-non-based:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT01-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5) BASED.
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE W RETURNING P.
    STOP RUN.
