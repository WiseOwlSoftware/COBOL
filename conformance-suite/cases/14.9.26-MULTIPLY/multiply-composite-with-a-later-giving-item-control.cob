      *>--- conformance-case
      *> id: multiply-composite-with-a-later-giving-item-control
      *> rules: [2002-SR-14.8.25.2-4, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of multiply-composite-with-a-later-giving-item: R2
      *> has 19 digits, and the composite 19 + 12 = 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031MGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE 0.5.
       01 B PIC 9(10) VALUE 4.
       01 R1 PIC 9(19).
       01 R2 PIC 9(19).
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY A BY B GIVING R1 R2
           IF R1 = 2 AND R2 = 2 DISPLAY "TWO TWO" END-IF
           STOP RUN.
