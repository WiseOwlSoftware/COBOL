      *>--- conformance-case
      *> id: pb1368-constant-from-defined-later-control
      *> rules: [GR-7.3.11.4-1, SR-13.10.3-8, 2014-GR-7.3.9.3-1,
      *>    2014-SR-13.10.2-8, 2014-SR-8.4.5.8-p1, 2002-SR-13.9.2-8,
      *>    2002-GR-7.2.9.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1368-constant-from-defined-later: the same
      *> program with the directive before the constant entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>DEFINE LATER AS 5
       01  K CONSTANT FROM LATER.
       01  C PIC 9 VALUE K.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C = 5
               DISPLAY "FIVE"
           ELSE
               DISPLAY "NOT FIVE"
           END-IF
           STOP RUN.
