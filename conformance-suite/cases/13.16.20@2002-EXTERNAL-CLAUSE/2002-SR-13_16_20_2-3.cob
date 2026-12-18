      *>--- conformance-case
      *> id: 2002-SR-13_16_20_2-3
      *> rules: [2002-SR-13.16.20.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR3 (EXTERNAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(5) IS EXTERNAL AS "SHARED1".
       PROCEDURE DIVISION.
           MOVE "HELLO" TO A-ITEM
           CALL "PROGB"
           DISPLAY A-ITEM
           STOP RUN.
       END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC X(5) IS EXTERNAL AS "SHARED1".
       PROCEDURE DIVISION.
           DISPLAY B-ITEM
           MOVE "WORLD" TO B-ITEM
           GOBACK.
       END PROGRAM PROGB.
