      *>--- conformance-case
      *> id: 2002-GR-8_6-p1
      *> rules: [2002-GR-8.6-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6 p1 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SHARED PIC X(5) GLOBAL VALUE "HELLO".
       PROCEDURE DIVISION.
           CALL "INNER"
           DISPLAY WS-SHARED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY WS-SHARED
           MOVE "WORLD" TO WS-SHARED
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
