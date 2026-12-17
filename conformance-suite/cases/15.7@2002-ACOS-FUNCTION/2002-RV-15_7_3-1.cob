      *>--- conformance-case
      *> id: 2002-RV-15_7_3-1
      *> rules: [2002-RV-15.7.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.7.3 RV1 (ACOS function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACOSRNG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION ACOS (-1) >= 0
              AND FUNCTION ACOS (-1) <= 3.1416
              AND FUNCTION ACOS (-1) > 3.1415
               DISPLAY "MINUS ONE OK"
           ELSE
               DISPLAY "MINUS ONE BAD"
           END-IF
           IF FUNCTION ACOS (1) >= 0
              AND FUNCTION ACOS (1) <= 3.1416
               DISPLAY "PLUS ONE OK"
           ELSE
               DISPLAY "PLUS ONE BAD"
           END-IF
           IF FUNCTION ACOS (0) >= 0
              AND FUNCTION ACOS (0) <= 3.1416
               DISPLAY "ZERO OK"
           ELSE
               DISPLAY "ZERO BAD"
           END-IF
           IF FUNCTION ACOS (-0.5) >= 0
              AND FUNCTION ACOS (-0.5) <= 3.1416
               DISPLAY "MINUS HALF OK"
           ELSE
               DISPLAY "MINUS HALF BAD"
           END-IF
           STOP RUN.
