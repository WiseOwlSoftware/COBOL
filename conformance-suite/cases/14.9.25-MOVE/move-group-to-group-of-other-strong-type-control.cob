      *>--- conformance-case
      *> id: move-group-to-group-of-other-strong-type-control
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-group-to-group-of-other-strong-type:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVOTHT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 A1 PIC X(3).
          05 A2 PIC 9(2).
       01 T2 TYPEDEF STRONG.
          05 B1 PIC X(3).
          05 B2 PIC 9(2).
       01 V1 TYPE T1.
       01 V2 TYPE T2.
       01 V3 TYPE T1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO A1 OF V3 B1 OF V2.
           MOVE 12 TO A2 OF V3 B2 OF V2.
           MOVE V3 TO V1.
           DISPLAY "DONE".
           STOP RUN.
