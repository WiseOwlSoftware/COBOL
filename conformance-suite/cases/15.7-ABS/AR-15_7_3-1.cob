      *>--- conformance-case
      *> id: AR-15_7_3-1
      *> rules: [AR-15.7.3-1, RV-15.6-T21.1, RV-15.7.1-T1.2,
      *>    GR-8.5.2.1-T2.7, 2014-RV-15.6-T22.1, 2014-GR-8.5.2-T3.6,
      *>    2014-AR-15.7.2-1,
      *>    2014-RV-15.7-T1.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.7.3 AR1 (ABS function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(3) VALUE -42.
       01 Q   PIC S9(3) VALUE 7.
       01 P   PIC S9(3)V9 VALUE -3.5.
       01 R   PIC 9(3).
       01 R2  PIC 9.9.
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ABS(N)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION ABS(Q)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R2 = FUNCTION ABS(P)
           DISPLAY R2
           STOP RUN.
