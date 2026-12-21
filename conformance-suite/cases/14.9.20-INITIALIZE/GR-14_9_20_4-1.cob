      *>--- conformance-case
      *> id: GR-14_9_20_4-1
      *> rules: [GR-14.9.20.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.20.4 GR1 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(3) VALUE N"XYZ".
          05 NN PIC 9(3) VALUE 456.
       01 G2.
          05 T PIC N(6) VALUE N"QQQQQQ".
       PROCEDURE DIVISION.
           INITIALIZE NG
           IF NA = N"   "
              DISPLAY "NA SPACES"
           ELSE
              DISPLAY "NA NOT SPACES"
           END-IF
           IF NN IS NUMERIC
              IF NN = 0
                 DISPLAY "NN ZERO"
              ELSE
                 DISPLAY "NN NONZERO"
              END-IF
           ELSE
              DISPLAY "NN NOT NUMERIC"
           END-IF
           MOVE N"ABC" TO NA
           MOVE 123 TO NN
           INITIALIZE G2 REPLACING NATIONAL DATA BY NG
           IF T = N"ABC123"
              DISPLAY "T ABC123"
           ELSE
              DISPLAY "T OTHER"
           END-IF
           STOP RUN.
