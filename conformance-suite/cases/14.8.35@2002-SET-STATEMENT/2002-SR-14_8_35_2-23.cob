      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-23
      *> rules: [2002-SR-14.8.35.2-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR23 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1        TYPEDEF PIC X(5).
       01 WS-X      TYPE T1.
       01 P1        USAGE POINTER TO T1.
       01 P2        USAGE POINTER TO T1.
       01 B-ITEM    TYPE T1 BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-X
           SET P1 TO ADDRESS OF WS-X
           SET P2 TO P1
           IF P2 = P1
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           SET ADDRESS OF B-ITEM TO P2
           DISPLAY B-ITEM
           STOP RUN.
