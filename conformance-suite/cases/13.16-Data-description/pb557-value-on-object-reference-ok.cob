*>--- conformance-case
*> id: pb557-value-on-object-reference-ok
*> rules: [2002-SR-13.14.2-10, 2014-SR-13.16.2-10, SR-13.16.3-10,
*>    SR-13.18.63.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb557-value-on-object-reference:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB557OBJVAL-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
