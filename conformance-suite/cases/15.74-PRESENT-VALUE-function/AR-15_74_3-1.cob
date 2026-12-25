      *>--- conformance-case
      *> id: AR-15_74_3-1
      *> rules: [AR-15.74.3-1, RV-15.6-T21.68, 2014-RV-15.6-T22.63,
      *>    RV-15.74.1-p2, 2014-AR-15.69.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.74.3 AR1 (PRESENT-VALUE function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> WS-A has a decimal place: an amount need not be an integer
      *> (§2023:15.6 Table 21, Num2). In the last reference the rate
      *> and the amounts have a fraction that is not zero:
      *> 1.5 / 1.5 + 4.5 / 2.25 is 3 (§2023:15.74.4 RV1). A compiler
      *> that truncates the rate gives 6, and one that truncates the
      *> amounts 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RATE  PIC 9V9 VALUE 1.
       01 WS-ZERO  PIC 9V9 VALUE 0.
       01 WS-A     PIC 9(3)V9 VALUE 100.
       01 WS-B     PIC 9(3) VALUE 200.
       01 WS-R     PIC 9(5).
       01  WS-R-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE(WS-RATE WS-A WS-B)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE(WS-ZERO WS-A WS-B)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE(1 400)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-R ROUNDED =
               FUNCTION PRESENT-VALUE(0.5 1.5 4.5)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
