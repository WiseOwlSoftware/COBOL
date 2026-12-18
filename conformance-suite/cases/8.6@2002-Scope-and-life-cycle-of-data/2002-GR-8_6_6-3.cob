      *>--- conformance-case
      *> id: 2002-GR-8_6_6-3
      *> rules: [2002-GR-8.6.6-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.6 GR3 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VAL PIC X(5) VALUE "AAAAA".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE WS-VAL
           DISPLAY WS-VAL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ITEM PIC X(5).
       PROCEDURE DIVISION USING LK-ITEM.
           DISPLAY LK-ITEM
           MOVE "BBBBB" TO LK-ITEM
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
