      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-9
      *> rules: [2002-GR-13.16.61.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR9 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ELEM PIC X(3) VALUE "ABC" OCCURS 3 TIMES.
           05 GRP OCCURS 2 TIMES.
               10 SUB PIC 9(2) VALUE 42.
       01  SUB-E1 PIC Z9.
       01  SUB-E2 PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY ELEM (1) ELEM (2) ELEM (3)
           MOVE SUB (1) TO SUB-E1
           MOVE SUB (2) TO SUB-E2
           DISPLAY SUB-E1 SUB-E2
           STOP RUN.
