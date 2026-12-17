      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_72
      *> rules: [2002-RV-15.5-T22.72]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 72 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVF.
       PROCEDURE DIVISION.
           IF FUNCTION TEST-NUMVAL-F ("15") = 0
               DISPLAY "VALID"
           ELSE
               DISPLAY "BAD"
           END-IF
           IF FUNCTION TEST-NUMVAL-F ("1A") > 0
               DISPLAY "ERROR FOUND"
           ELSE
               DISPLAY "NO ERROR"
           END-IF
           STOP RUN.
