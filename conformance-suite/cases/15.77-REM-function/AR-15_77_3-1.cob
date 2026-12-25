      *>--- conformance-case
      *> id: AR-15_77_3-1
      *> rules: [AR-15.77.3-1, RV-15.6-T21.71, 2014-RV-15.6-T22.66,
      *>    2014-AR-15.72.2-1, 2014-RV-15.72.3-1, RV-15.77.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.77.3 AR1 (REM function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S99 VALUE -11.
       01 B PIC 99 VALUE 5.
       01 R PIC -9.
       01 P PIC 9.
       01 D PIC 9.9.
       01  P-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE P = FUNCTION REM(11, 5)
           MOVE P TO P-E
           DISPLAY P-E
           COMPUTE R = FUNCTION REM(A, B)
           DISPLAY R
           COMPUTE D = FUNCTION REM(7.5, 2)
           DISPLAY D
           STOP RUN.
