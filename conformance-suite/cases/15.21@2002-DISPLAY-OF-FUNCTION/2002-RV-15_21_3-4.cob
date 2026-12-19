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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: RV4:
      *> length is the number of character positions required to hold
      *> the converted argument; it depends on the number of characters
      *> in argument-1, so N(5) gives 5; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOFLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(5) VALUE N"HELLO".
       01 WS-NAT3 PIC N(3) VALUE N"ABC".
       01 WS-LEN PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(WS-NAT))
               TO WS-LEN
           DISPLAY WS-LEN
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(WS-NAT3))
               TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
