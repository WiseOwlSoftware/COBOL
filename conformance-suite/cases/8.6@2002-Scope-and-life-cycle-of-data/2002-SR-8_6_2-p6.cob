      *>--- conformance-case
      *> id: 2002-SR-8_6_2-p6
      *> rules: [2002-SR-8.6.2-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.2 p6 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-ITEM GLOBAL PIC X(5) VALUE "OUTER".
       01 E-ITEM EXTERNAL GLOBAL PIC X(3).
       01 L-ITEM PIC X(5) VALUE "LOCAL".
       PROCEDURE DIVISION.
           CALL "INNER"
           DISPLAY G-ITEM
           DISPLAY E-ITEM
           DISPLAY L-ITEM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L-ITEM PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
           DISPLAY G-ITEM
           DISPLAY L-ITEM
           MOVE "CHGED" TO G-ITEM
           MOVE "EXT" TO E-ITEM
           MOVE "XXXXX" TO L-ITEM
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER.
