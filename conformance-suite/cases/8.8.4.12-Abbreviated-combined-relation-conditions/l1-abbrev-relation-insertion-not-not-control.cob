*>--- conformance-case
*> id: l1-abbrev-relation-insertion-not-not-control
*> rules: [SR-8.8.4.12.3-2, 2002-SR-8.8.4.2.4.2-2,
*>    2014-SR-8.8.4.2.4.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> l1-abbrev-relation-insertion-not-not:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ABNN01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       01 C PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = B AND NOT C
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           STOP RUN.
