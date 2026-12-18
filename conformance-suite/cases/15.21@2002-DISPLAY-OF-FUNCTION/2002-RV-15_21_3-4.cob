      *>--- conformance-case
      *> id: 2002-RV-15_21_3-4
      *> rules: [2002-RV-15.21.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.21.3 RV4 (DISPLAY-OF function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOFLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(5) VALUE N"HELLO".
       01 WS-LEN PIC 9(4).
       01 WS-TXT PIC X(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(WS-NAT))
               TO WS-LEN
           DISPLAY WS-LEN
           MOVE FUNCTION DISPLAY-OF(WS-NAT) TO WS-TXT
           DISPLAY WS-TXT
           STOP RUN.
