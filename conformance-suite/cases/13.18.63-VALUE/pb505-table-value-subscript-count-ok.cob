*>--- conformance-case
*> id: pb505-table-value-subscript-count-ok
*> rules: [2002-SR-13.16.61.2-16, 2014-SR-13.18.63.2-17,
*>    SR-13.18.63.3-20]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb505-table-value-subscript-count: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C23EA640F1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 R OCCURS 2.
               10 C PIC X OCCURS 3 VALUE "A" FROM (1 1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
