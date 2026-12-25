      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p3-2
      *> rules: [2002-RV-15.3.1-p3, 2014-RV-15.4.1-p3,
      *>    2002-GR-11.8.4.2-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.3.1 p3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRSTD3.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9 VALUE 2.0.
       01 S PIC 9 VALUE 5.
       01 R1 PIC 9V9(9).
       01 R2 PIC 9V9(9).
       PROCEDURE DIVISION.
           IF FUNCTION SQRT (2) = 1.414213562373095048801688724210
               DISPLAY "SQRT 32 DIGITS"
           ELSE
               DISPLAY "SQRT NOT 32 DIGITS"
           END-IF
           IF FUNCTION SQRT (2) = 1.414213562373095
               DISPLAY "SQRT SHORT EQUAL"
           ELSE
               DISPLAY "SQRT SHORT DIFFERENT"
           END-IF
           IF FUNCTION SQRT (2) = FUNCTION SQRT (W)
               DISPLAY "SQRT SAME"
           ELSE
               DISPLAY "SQRT DIFFERENT"
           END-IF
           COMPUTE R1 = FUNCTION RANDOM (5)
           COMPUTE R2 = FUNCTION RANDOM (S)
           IF R1 = R2
               DISPLAY "RANDOM SAME"
           ELSE
               DISPLAY "RANDOM DIFFERENT"
           END-IF
           STOP RUN.
