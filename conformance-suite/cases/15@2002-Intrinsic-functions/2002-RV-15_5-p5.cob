      *>--- conformance-case
      *> id: 2002-RV-15_5-p5
      *> rules: [2002-RV-15.5-p5, 2014-RV-15.6-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p5 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PAIR TYPEDEF STRONG.
          05 T-A PIC X.
          05 T-B PIC X(2).
       01 P TYPE T-PAIR.
       01 R PIC X(3).
       PROCEDURE DIVISION.
           MOVE "A" TO T-A OF P
           MOVE "BC" TO T-B OF P
           DISPLAY FUNCTION REVERSE(P)
           MOVE FUNCTION REVERSE(P) TO R
           IF R = "CBA"
               DISPLAY "ALNUM CBA"
           ELSE
               DISPLAY "WRONG"
           END-IF
           IF FUNCTION LENGTH(FUNCTION REVERSE(P)) = 3
               DISPLAY "LEN 3"
           ELSE
               DISPLAY "LEN WRONG"
           END-IF
           STOP RUN.
