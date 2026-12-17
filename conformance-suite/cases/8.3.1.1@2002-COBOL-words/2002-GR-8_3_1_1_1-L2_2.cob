      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L2_2
      *> rules: [2002-GR-8.3.1.1.1-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 GRL2.2 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO SHARED-ITEM
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY SHARED-ITEM
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
