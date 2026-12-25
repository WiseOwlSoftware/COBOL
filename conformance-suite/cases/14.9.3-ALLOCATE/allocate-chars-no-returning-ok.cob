*>--- conformance-case
*> id: allocate-chars-no-returning-ok
*> rules: [2002-SR-14.8.3.2-2, 2014-SR-14.9.3.2-2, SR-14.9.3.3-2,
*>    FMT-14.9.3.2, SR-14.9.3.3-4, 2014-SR-14.9.3.2-4,
*>    2002-SR-14.8.3.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of allocate-chars-no-returning:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT02-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE 10 CHARACTERS RETURNING P.
    STOP RUN.
