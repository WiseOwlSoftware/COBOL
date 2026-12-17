      *>--- conformance-case
      *> id: 2002-GR-8_6_4-p1
      *> rules: [2002-GR-8.6.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.4 p1 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REAL PIC X(5) VALUE "HELLO".
       01 WS-BASED PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF WS-BASED TO ADDRESS OF WS-REAL
           DISPLAY WS-BASED
           MOVE "WORLD" TO WS-BASED
           DISPLAY WS-REAL
           IF ADDRESS OF WS-BASED = ADDRESS OF WS-REAL
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
