      *>--- conformance-case
      *> id: 2002-AR-15_53_2-1
      *> rules: [2002-AR-15.53.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53.2 AR1 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC A(3) VALUE "XYZ".
       01 WS-ALNUM PIC X(3) VALUE "ABC".
       01 WS-NAT   PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF(WS-ALNUM) TO WS-NAT
           IF WS-NAT = N"ABC"
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           MOVE FUNCTION NATIONAL-OF(WS-ALPHA) TO WS-NAT
           IF WS-NAT = N"XYZ"
               DISPLAY "ALPHA OK"
           ELSE
               DISPLAY "ALPHA BAD"
           END-IF
           STOP RUN.
