      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p2
      *> rules: [2002-SR-8.4.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p2 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "INNER"
           DISPLAY WS-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY WS-X
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
