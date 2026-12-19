      *>--- conformance-case
      *> id: FMT-14_9_25_2
      *> rules: [FMT-14.9.25.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.2 (MOVE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC X(3).
       01  B        PIC X(3).
       01  G1.
           05  F1   PIC X(2) VALUE "AB".
           05  F2   PIC 9(2) VALUE 12.
           05  F3   PIC X(2) VALUE "ZZ".
       01  G2.
           05  F2   PIC 9(2) VALUE 0.
           05  F1   PIC X(2) VALUE SPACES.
           05  F4   PIC X(2) VALUE "QQ".
       01  F2-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XYZ" TO A B.
           DISPLAY A.
           DISPLAY B.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY F1 OF G2.
           MOVE F2 OF G2 TO F2-E1
           DISPLAY F2-E1.
           DISPLAY F4 OF G2.
           MOVE "CD" TO F1 OF G1.
           MOVE CORR G1 TO G2.
           DISPLAY F1 OF G2.
           STOP RUN.
