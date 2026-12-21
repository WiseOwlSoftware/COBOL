      *>--- conformance-case
      *> id: SR-8_4_3_11_3-1
      *> rules: [SR-8.4.3.11.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR1 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "HELLO".
       01 P USAGE POINTER.
       01 B PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF W
           IF P = ADDRESS OF W
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFF"
           END-IF
           SET ADDRESS OF B TO P
           DISPLAY B
           MOVE "WORLD" TO B
           DISPLAY W
           STOP RUN.
