      *>--- conformance-case
      *> id: relation-of-a-pointer-with-a-numeric-item
      *> rules: [2002-SR-8.8.4.1.1.2-2, 2014-SR-8.8.4.1.1.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: relation-of-a-pointer-with-a-numeric-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 NUM PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF PTR = NUM DISPLAY "EQUAL" END-IF
           DISPLAY "DONE"
           STOP RUN.
