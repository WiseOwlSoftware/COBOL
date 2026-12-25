      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5-p3
      *> rules: [2014-GR-8.8.1.5-p3]
      *> accept: [2014]
      *> requires: [A.3-3, A.3-22, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.5 p3: "the EC-DATA-INCOMPATIBLE exception condition
      *> is set to exist when an operand, or a combination of operands,
      *> results in the signaling of an 'invalid operation' state" of
      *> ISO/IEC 60559. The items are FLOAT-LONG and FLOAT-SHORT, whose
      *> bytes are that standard's in this implementation.
      *> - Infinity - infinity, infinity * 0, infinity / infinity and
      *>   -infinity * 0 signal it. It is no cause of the size error
      *>   condition (§2014:14.7.4), so in PHRASE neither phrase runs.
      *> - ADD is the control: infinity + 1 is infinity, an operation
      *>   that signals nothing (§2014:8.8.1.5.2). Its value has more
      *>   integer digits than R has, so the size error is that of the
      *>   store (§2014:14.7.4), EC-SIZE-TRUNCATION.
      *> R keeps 7 in each.
       >>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INFG.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H PIC X(8).
       01 GF REDEFINES G.
          05 J USAGE FLOAT-LONG.
       01 G4.
          05 H4 PIC X(4).
       01 GF4 REDEFINES G4.
          05 S USAGE FLOAT-SHORT.
       01 Z USAGE FLOAT-LONG VALUE 0.
       01 R PIC S9(4)V99 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE EC-SIZE.
       D1P.
           DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           MOVE X"7FF0000000000000" TO H
           DISPLAY "SUBTRACT"
           COMPUTE R = J - J
           DISPLAY "MULTIPLY"
           COMPUTE R = J * Z
           DISPLAY "ADD"
           COMPUTE R = J + 1
           DISPLAY "DIVIDE"
           COMPUTE R = J / J
           DISPLAY "PHRASE"
           COMPUTE R = J - J
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  STORED"
           END-COMPUTE
           MOVE X"FFF0000000000000" TO H
           DISPLAY "NEGATIVE"
           COMPUTE R = J * Z
           MOVE X"7F800000" TO H4
           DISPLAY "SHORT"
           COMPUTE R = S - S
           DISPLAY "R " R
           STOP RUN.
