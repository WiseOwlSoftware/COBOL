      *>--- conformance-case
      *> id: 2002-AR-15_76_2-4
      *> rules: [2002-AR-15.76.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.76.2 AR4 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> With ANYCASE the capitals stand in argument-1 in one line and
      *> in the currency string in the other: a compiler that folds
      *> one of the two alone fails one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVCANY.
       PROCEDURE DIVISION.
           IF FUNCTION TEST-NUMVAL-C ("usd123" "USD" ANYCASE) = 0
               DISPLAY "ANYCASE MATCH"
           ELSE
               DISPLAY "ANYCASE NO MATCH"
           END-IF
           IF FUNCTION TEST-NUMVAL-C ("USD123" "usd" ANYCASE) = 0
               DISPLAY "CAPITALS MATCH"
           ELSE
               DISPLAY "CAPITALS NO MATCH"
           END-IF
           IF FUNCTION TEST-NUMVAL-C ("usd123" "USD") = 0
               DISPLAY "EXACT MATCH"
           ELSE
               DISPLAY "EXACT NO MATCH"
           END-IF
           IF FUNCTION TEST-NUMVAL-C ("USD123" "USD") = 0
               DISPLAY "SAME CASE MATCH"
           ELSE
               DISPLAY "SAME CASE NO MATCH"
           END-IF
           STOP RUN.
