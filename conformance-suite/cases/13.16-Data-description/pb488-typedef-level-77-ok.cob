*>--- conformance-case
*> id: pb488-typedef-level-77-ok
*> rules: [SR-13.16.3-15, 2014-SR-13.16.2-15, 2002-SR-13.14.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb488-typedef-level-77: the type declaration has the
*> level-number 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-LEVEL-77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
