*>--- conformance-case
*> id: program-pointer-with-picture-ok
*> rules: [2014-SR-13.16.2-8, SR-13.16.3-8,
*>    2002-SR-13.14.2-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of program-pointer-with-picture:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPP03-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
