      *>--- conformance-case
      *> id: SR-14_9_39_3-27
      *> rules: [SR-14.9.39.3-27]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR27 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 PTR-1 USAGE POINTER.
       01 PTR-2 USAGE POINTER.
       01 BX PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET PTR-1 TO ADDRESS OF WS-X
           SET PTR-2 TO PTR-1
           IF PTR-2 = PTR-1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           SET ADDRESS OF BX TO PTR-2
           DISPLAY BX
           SET PTR-2 TO NULL
           IF PTR-2 = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
