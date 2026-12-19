      *>--- conformance-case
      *> id: GR-14_9_39_4-12
      *> rules: [GR-14.9.39.4-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.4 GR12 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B-X PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET P1 P2 TO ADDRESS OF WS-X
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFF"
           END-IF
           IF P1 = ADDRESS OF WS-X
               DISPLAY "P1 OK"
           ELSE
               DISPLAY "P1 BAD"
           END-IF
           SET ADDRESS OF B-X TO P2
           DISPLAY B-X
           STOP RUN.
