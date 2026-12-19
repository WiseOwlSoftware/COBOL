      *>--- conformance-case
      *> id: SR-8_4_3_11_3-4
      *> rules: [SR-8.4.3.11.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR4 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 BB PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       01 P USAGE POINTER.
       01 X PIC 1(8) USAGE BIT BASED.
       PROCEDURE DIVISION.
           MOVE B"00000000" TO BB(1) BB(2) BB(3)
           SET P TO ADDRESS OF BB(1 + 1)
           SET ADDRESS OF X TO P
           MOVE B"10100101" TO X
           IF BB(2) = B"10100101"
              DISPLAY "BB2 SET"
           ELSE
              DISPLAY "BB2 NOT SET"
           END-IF
           IF BB(1) = B"00000000" AND BB(3) = B"00000000"
              DISPLAY "OTHERS ZERO"
           ELSE
              DISPLAY "OTHERS CHANGED"
           END-IF
           IF P = ADDRESS OF BB(2)
              DISPLAY "SAME ADDRESS"
           ELSE
              DISPLAY "DIFFERENT ADDRESS"
           END-IF
           STOP RUN.
