      *>--- conformance-case
      *> id: 2002-FMT-15_53_1
      *> rules: [2002-FMT-15.53.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53.1 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       PROCEDURE DIVISION.
           IF FUNCTION NATIONAL-OF ("ABC") = N"ABC"
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           IF FUNCTION LENGTH (FUNCTION NATIONAL-OF ("ABC")) = 3
              DISPLAY "LEN 3"
           ELSE
              DISPLAY "LEN OTHER"
           END-IF
           DISPLAY FUNCTION DISPLAY-OF (FUNCTION NATIONAL-OF ("ABC"))
           STOP RUN.
