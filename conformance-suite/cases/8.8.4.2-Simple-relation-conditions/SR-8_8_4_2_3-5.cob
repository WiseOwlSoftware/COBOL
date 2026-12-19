      *>--- conformance-case
      *> id: SR-8_8_4_2_3-5
      *> rules: [SR-8.8.4.2.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.3 SR5 (Simple relation conditions). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM   PIC X(4) VALUE "ABCD".
       01  P1        USAGE POINTER.
       01  P2        USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL
           SET P2 TO NULL
           IF P1 = P2
               DISPLAY "NULLS EQUAL"
           ELSE
               DISPLAY "NULLS UNEQUAL"
           END-IF
           SET P1 TO ADDRESS OF WS-ITEM
           IF P1 NOT = P2
               DISPLAY "ADDR NOT NULL"
           ELSE
               DISPLAY "ADDR IS NULL"
           END-IF
           SET P2 TO P1
           IF P1 = P2
               DISPLAY "SAME ADDRESS"
           ELSE
               DISPLAY "DIFFERENT ADDRESS"
           END-IF
           STOP RUN.
