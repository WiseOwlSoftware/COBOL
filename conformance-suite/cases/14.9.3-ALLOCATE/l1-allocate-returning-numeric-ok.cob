*>--- conformance-case
*> id: l1-allocate-returning-numeric-ok
*> rules: [2002-SR-14.8.3.2-3, 2014-SR-14.9.3.2-3, SR-14.9.3.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of l1-allocate-returning-numeric:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. L1ALC01-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1N USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE 10 CHARACTERS RETURNING L1N.
    STOP RUN.
