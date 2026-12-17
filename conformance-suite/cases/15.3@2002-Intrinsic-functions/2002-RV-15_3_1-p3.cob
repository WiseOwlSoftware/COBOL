      *>--- conformance-case
      *> id: 2002-RV-15_3_1-p3
      *> rules: [2002-RV-15.3.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.3.1 p3 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9V9 VALUE 2.0.
       01 S PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF FUNCTION SQRT (2) = FUNCTION SQRT (W)
               DISPLAY "SQRT SAME"
           ELSE
               DISPLAY "SQRT DIFFERENT"
           END-IF
           IF FUNCTION RANDOM (5) = FUNCTION RANDOM (S)
               DISPLAY "RANDOM SAME"
           ELSE
               DISPLAY "RANDOM DIFFERENT"
           END-IF
           STOP RUN.
