*>--- conformance-case
*> id: pb1391-abbrev-after-boolean-expression-relation-control
*> rules: [SR-8.8.4.12.3-1, 2002-SR-8.8.4.2.4.2-1,
*>    2014-SR-8.8.4.2.4.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1391-abbrev-after-boolean-expression-relation:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391NEG3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       01 B3 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 B-AND B2 = B"0"
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
