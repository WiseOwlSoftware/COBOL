      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p5
      *> rules: [2002-RV-15.3.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Under native arithmetic, must the implementor-defined
      *> approximation of MEAN(2 4) or SUM(1.5 2.50) lie within any
      *> tolerance, such as 0.01, of the exact value, or may it be
      *> arbitrarily far off? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARITH.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC S9(3)V9(2) VALUE 2.50.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ABS(FUNCTION MEAN(2 4) - 3) < 0.01
               DISPLAY "MEAN CLOSE TO 3"
           ELSE
               DISPLAY "MEAN WRONG"
           END-IF
           IF FUNCTION ABS(FUNCTION SUM(1.5 WS-X) - 4) < 0.01
               DISPLAY "SUM CLOSE TO 4"
           ELSE
               DISPLAY "SUM WRONG"
           END-IF
           STOP RUN.
