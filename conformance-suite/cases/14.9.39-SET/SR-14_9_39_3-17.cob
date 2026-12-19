      *>--- conformance-case
      *> id: SR-14_9_39_3-17
      *> rules: [SR-14.9.39.3-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR17 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(4) VALUE "ABCD".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B-ITEM PIC X(4) BASED.
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF WS-ITEM
           SET P2 TO P1
           IF P2 = P1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           SET ADDRESS OF B-ITEM TO P2
           DISPLAY B-ITEM
           SET P2 TO NULL
           IF P2 = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
