      *>--- conformance-case
      *> id: l1c04-bwz-not-numeric-operand-control
      *> rules: [GR-8.5.2.12-1, SR-8.8.1.1-p1, GR-13.18.8.4-2,
      *>    2014-GR-13.18.8.3-2, 2014-SR-8.8.1-p1,
      *>    2002-GR-13.16.8.3-2, 2002-SR-8.8.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c04-bwz-not-numeric-operand: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(3).
       01  R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO B
           COMPUTE R = B + 1
           IF R = 6
               DISPLAY "R IS 6"
           END-IF
           STOP RUN.
