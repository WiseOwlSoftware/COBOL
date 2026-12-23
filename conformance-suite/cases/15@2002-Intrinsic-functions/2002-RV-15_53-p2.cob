      *>--- conformance-case
      *> id: 2002-RV-15_53-p2
      *> rules: [2002-RV-15.53-p2, 2014-RV-15.61-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO WS-N
           DISPLAY FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("ABC"))
           IF FUNCTION NATIONAL-OF("AB") = N"AB"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           DISPLAY FUNCTION DISPLAY-OF(WS-N)
           STOP RUN.
