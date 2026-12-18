      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-22
      *> rules: [2002-SR-14.8.35.2-22]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR22 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(5) VALUE "HELLO".
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET P1 TO ADDRESS OF SRC
           SET P2 TO P1
           SET ADDRESS OF B TO P2
           DISPLAY B
           MOVE "WORLD" TO B
           DISPLAY SRC
           IF P2 = P1
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
