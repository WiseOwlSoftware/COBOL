      *>--- conformance-case
      *> id: 2002-FMT-13_16_25_1
      *> rules: [2002-FMT-13.16.25.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.1 (GLOBAL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-ITEM PIC X(5) VALUE "HELLO" IS GLOBAL.
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY G-ITEM
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
