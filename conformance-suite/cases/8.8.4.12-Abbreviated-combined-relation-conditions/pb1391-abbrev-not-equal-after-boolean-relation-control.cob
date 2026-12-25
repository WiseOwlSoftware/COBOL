      *>--- conformance-case
      *> id: pb1391-abbrev-not-equal-after-boolean-relation-control
      *> rules: [2002-SR-8.8.4.2.4.2-1, 2014-SR-8.8.4.2.4.2-1,
      *>    SR-8.8.4.12.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb1391-abbrev-not-equal-after-boolean-relation: the same
      *> program with both relations stated in full. B1 is 0 and B3 is
      *> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLABB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1 VALUE B"0".
       01  B2 PIC 1 VALUE B"1".
       01  B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF B1 = B2 OR B1 NOT = B3
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
