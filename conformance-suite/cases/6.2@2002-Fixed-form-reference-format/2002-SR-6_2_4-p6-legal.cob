      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p6-legal
      *> rules: [2002-SR-6.2.4-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p6 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NLCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(4) VALUE N"AB"-
           "CD".
       01 WS-LEN PIC 9.
       PROCEDURE DIVISION.
           IF WS-NAT = N"ABCD"
              DISPLAY "CONTINUED OK"
           ELSE
              DISPLAY "CONTINUED BAD"
           END-IF
           MOVE FUNCTION LENGTH(N"WX"-
              "YZ") TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
