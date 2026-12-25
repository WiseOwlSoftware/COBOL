      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p7
      *> rules: [2002-GR-8.6.2-p7, 2014-SR-8.6.2-p6, 2014-GR-8.6.2-p7,
      *>    2002-SR-8.6.2-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.2 p7 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-ITEM EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
           MOVE "AAAAA" TO SHARED-ITEM
           CALL "SUBPRG"
           DISPLAY SHARED-ITEM
           STOP RUN.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-ITEM EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY SHARED-ITEM
           MOVE "BBBBB" TO SHARED-ITEM
           GOBACK.
       END PROGRAM SUBPRG.
