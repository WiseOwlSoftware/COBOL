*>--- conformance-case
*> id: pb488-typedef-filler-ok
*> rules: [2002-SR-13.14.2-14, 2014-SR-13.16.2-15, SR-13.16.3-15,
*>    2014-SR-13.16.2-4,
*>    SR-13.16.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-typedef-filler:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-FILLER-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T3 IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
