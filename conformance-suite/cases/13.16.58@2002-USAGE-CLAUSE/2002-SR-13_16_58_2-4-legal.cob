      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-4-legal
      *> rules: [2002-SR-13.16.58.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR4 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR4:
      *> an item under USAGE BIT 'shall be specified only with a picture
      *> character-string that describes a boolean data item'; but D4
      *> and D3 are boolean items and are DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) USAGE BIT VALUE B"1010".
       01 G USAGE BIT.
          05 G1 PIC 1(3) VALUE B"101".
          05 G2 PIC 1 VALUE B"0".
       01 D4 PIC 1(4) VALUE B"0000".
       01 D3 PIC 1(3) VALUE B"000".
       PROCEDURE DIVISION.
           MOVE B1 TO D4.
           IF D4 = B"1010"
               DISPLAY "D4 1010"
           ELSE
               DISPLAY "D4 OTHER"
           END-IF.
           MOVE G1 TO D3.
           IF D3 = B"101"
               DISPLAY "D3 101"
           ELSE
               DISPLAY "D3 OTHER"
           END-IF.
           IF G2 = B"0"
               DISPLAY "G2 ZERO"
           ELSE
               DISPLAY "G2 ONE"
           END-IF.
           STOP RUN.
