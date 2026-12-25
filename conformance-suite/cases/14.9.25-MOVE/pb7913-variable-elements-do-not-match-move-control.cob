      *>--- conformance-case
      *> id: pb7913-variable-elements-do-not-match-move-control
      *> rules: [SR-14.9.25.3-9, 2014-SR-14.9.24.2-9]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb7913-variable-elements-do-not-match-move:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913D-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T1 OCCURS 2.
             10 F1 PIC XX.
             10 D1 PIC X DYNAMIC LENGTH.
       01 G2.
          05 T2 OCCURS DYNAMIC CAPACITY IN C2.
             10 F2 PIC X.
             10 D2 PIC X DYNAMIC LENGTH.
       01 G3.
          05 T3 OCCURS DYNAMIC CAPACITY IN C3.
             10 F3 PIC XX.
             10 D3 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE G1 TO G3
           DISPLAY "OK"
           STOP RUN.
