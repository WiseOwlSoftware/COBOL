      *>--- conformance-case
      *> id: 2002-GR-13_16_25_3-2
      *> rules: [2002-GR-13.16.25.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.3 GR2 (GLOBAL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-ITEM PIC X(5) GLOBAL VALUE "HELLO".
       PROCEDURE DIVISION.
           CALL "INNER"
           DISPLAY G-ITEM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY G-ITEM
           CALL "INNER2"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
           MOVE "WORLD" TO G-ITEM
           DISPLAY G-ITEM
           EXIT PROGRAM.
       END PROGRAM INNER2.
       END PROGRAM INNER.
       END PROGRAM OUTER.
