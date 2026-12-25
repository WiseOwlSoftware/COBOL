      *>--- conformance-case
      *> id: class-alphabetic-of-a-numeric-edited-item-control
      *> rules: [2002-SR-8.8.4.1.3.2-5, 2014-SR-8.8.4.1.3.2-4,
      *>    SR-8.8.4.4.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> class-alphabetic-of-a-numeric-edited-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSEDTA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO E
           IF E IS NUMERIC DISPLAY "T" END-IF
           STOP RUN.
