      *>--- conformance-case
      *> id: 2002-SR-6_3_3-p2
      *> rules: [2002-SR-6.3.3-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3 p2 (Free-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREECMT.
       >>SOURCE FORMAT IS FREE
PROCEDURE DIVISION.
*> ~!@#$%^&()_+{}[]|\:;"'<>,.?/` lower case END PROGRAM X. DISPLAY "NO"
DISPLAY "OK" *> "unbalanced ' quote ; . DISPLAY "BAD" STOP RUN.
STOP RUN.
END PROGRAM FREECMT.
