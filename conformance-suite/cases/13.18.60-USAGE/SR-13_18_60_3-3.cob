      *>--- conformance-case
      *> id: SR-13_18_60_3-3
      *> rules: [SR-13.18.60.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR3 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP USAGE BINARY.
          05 A PIC S9(4).
          05 B PIC 9(3).
       01 P PIC S9(5) USAGE PACKED-DECIMAL.
       01 C PIC S9(5) USAGE COMPUTATIONAL.
       01 OUT PIC 9(5).
       01  OUT-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE -12 TO A
           MOVE 345 TO B
           COMPUTE P = A + B
           COMPUTE C = P * 2
           MOVE B TO OUT
           MOVE OUT TO OUT-E
           DISPLAY OUT-E
           MOVE P TO OUT
           MOVE OUT TO OUT-E
           DISPLAY OUT-E
           MOVE C TO OUT
           MOVE OUT TO OUT-E
           DISPLAY OUT-E
           STOP RUN.
